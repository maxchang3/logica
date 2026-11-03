"""Corner quote layout, measurement, and PDF text regression checks."""
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
IDENTITY = (1, 0, 0, 1, 0, 0)


def compose(a, b):
    return (a[0]*b[0] + a[2]*b[1], a[1]*b[0] + a[3]*b[1],
            a[0]*b[2] + a[2]*b[3], a[1]*b[2] + a[3]*b[3],
            a[0]*b[4] + a[2]*b[5] + a[4], a[1]*b[4] + a[3]*b[5] + a[5])


def svg_elements(element, parent=IDENTITY):
    if element.tag.endswith('}defs'):
        return
    matrix = parent
    for name, args in re.findall(r'(\w+)\(([^)]*)\)', element.get('transform', '')):
        values = [float(x) for x in re.findall(r'[-+]?(?:\d*\.\d+|\d+)(?:e[-+]?\d+)?', args)]
        if name == 'matrix':
            local = tuple(values)
        elif name == 'translate':
            local = (1, 0, 0, 1, values[0], values[1] if len(values) > 1 else 0)
        elif name == 'scale':
            local = (values[0], 0, 0, values[-1], 0, 0)
        else:
            raise AssertionError(f'Unexpected SVG transform: {name}')
        matrix = compose(matrix, local)
    yield element, matrix
    for child in element:
        yield from svg_elements(child, matrix)


def visible_glyphs(root):
    result = []
    for element, matrix in svg_elements(root):
        if not element.tag.endswith('}use') or element.get('fill') == '#00000000':
            continue
        matrix = compose(matrix, (1, 0, 0, 1, float(element.get('x', 0)), float(element.get('y', 0))))
        result.append((element.get('{http://www.w3.org/1999/xlink}href'), matrix))
    return result


class CornerquoteTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix='logica-cornerquote-')
        self.addCleanup(temporary.cleanup)
        self.folder = Path(temporary.name)

    def source(self, body):
        path = self.folder / 'check.typ'
        path.write_text(f'#import "{ROOT / "lib.typ"}": cornerquote\n'
                        '#set page(width: auto, height: auto, margin: 10pt)\n'
                        '#set text(size: 20pt)\n' + body)
        return path

    def compile(self, source, output):
        result = subprocess.run(['typst', 'compile', str(source), str(output), '--root', '/'],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn('warning:', result.stderr)

    def test_body_layout_and_minimum_height(self):
        # Compare the actual glyph positions, not measurements of detached copies.
        cases = ('$phi$', '$2^2$', '$x/y$', '$sum_(i=1)^n x_i$', '$x_(y_(z))$',
                 '$phi -> psi$', '$-x$', '$a+b$', '$sqrt(x^2+y^2)$', '$mat(1,2;3,4)$')
        pages = []
        for font in ('New Computer Modern Math', 'STIX Two Math'):
            for style in ('inline', 'display', 'script', 'sscript'):
                for expression in cases:
                    pages.append(f'''#set text(font: "{font}")
#let body = {expression}.body
#math.equation(block: true, math.{style}(body + h(1em) + cornerquote(body)))''')
        self.compile(self.source('\n#pagebreak()\n'.join(pages)), self.folder / 'pair-{p}.svg')
        for page in range(1, len(pages) + 1):
            with self.subTest(page=page):
                root = ET.parse(self.folder / f'pair-{page}.svg').getroot()
                glyphs = visible_glyphs(root)
                self.assertEqual(len(glyphs) % 2, 0)
                count = len(glyphs) // 2
                self.assertGreater(count, 0)
                offset = glyphs[count][1][4] - glyphs[0][1][4]
                for (left_id, a), (right_id, b) in zip(glyphs[:count], glyphs[count:]):
                    self.assertEqual(left_id, right_id)
                    for i in range(4):
                        self.assertAlmostEqual(a[i], b[i], places=6)
                    self.assertAlmostEqual(a[5], b[5], places=6)
                    self.assertAlmostEqual(b[4] - a[4], offset, places=6)
                if (page - 1) % len(cases) == 0:
                    corners = [(e, m) for e, m in svg_elements(root)
                               if e.get('stroke-linecap') == 'square' and 'h ' in e.get('d', '')]
                    self.assertEqual(len(corners), 2)
                    for element, matrix in corners:
                        em = float(element.get('stroke-width')) / .045
                        self.assertAlmostEqual(glyphs[count][1][5] - matrix[5], .7 * em, places=6)

    def test_detached_measurement(self):
        # Separate ascent/depth probes avoid paragraph-edge assumptions.
        self.compile(self.source('''#let edge(body, above: true) = {
  let ref = box(width: 0pt, height: 1000pt, baseline: if above { top } else { bottom })
  measure(text(top-edge: "bounds", bottom-edge: "bounds", [#body#ref])).height - 1000pt
}
#context {
  for font in ("New Computer Modern Math", "STIX Two Math") {
    set text(font: font)
    for style in (math.inline, math.display, math.script, math.sscript) {
      for body in ($phi$.body, $2^2$.body, $x/y$.body, $sum_(i=1)^n x_i$.body, $x_(y_(z))$.body) {
        let plain = math.equation(style(body))
        let quoted = math.equation(style(cornerquote(body)))
        let em = measure(math.equation(style(h(1em)))).width
        assert(calc.abs(edge(quoted) - calc.max(edge(plain), .7 * em)) < .01pt)
        assert(calc.abs(edge(quoted, above: false) - edge(plain, above: false)) < .01pt)
        assert(calc.abs(measure(quoted).width - measure(plain).width - .56 * em) < .01pt)
      }
    }
  }
}
'''), self.folder / 'measure.pdf')

    def test_context_nesting_and_outer_alignment(self):
        cases = [
            ('#set text(fill: rgb("245a9a"))\n$ cornerquote(#[]) $', 4),
            ('$ cornerquote(#context $x/y$) $', 4),
            ('$ cornerquote(cornerquote(#context $x/y$)) $', 8),
            ('$ ' + 'cornerquote(' * 8 + 'x/y' + ')' * 8 + ' $', 32),
            ('$ a &= cornerquote(x/y) \\ b &= cornerquote(sum_(i=1)^n x_i) $', 8),
            ('$ cornerquote(x/y) / cornerquote(a/b) $', 8),
            ('#let q = $cornerquote(x/y)$\n#context measure(q)\n#q', 4),
            ('$ cornerquote(mat(1,2;3,4)) $', 4),
        ]
        self.compile(self.source('\n#pagebreak()\n'.join(body for body, _ in cases)),
                     self.folder / 'edge-{p}.svg')
        for page, (_, expected) in enumerate(cases, 1):
            root = ET.parse(self.folder / f'edge-{page}.svg').getroot()
            corners = [e for e in root.iter() if e.get('stroke-linecap') == 'square']
            self.assertEqual(len(corners), expected)
            if page == 1:
                self.assertTrue(all(e.get('stroke') == '#245a9a' for e in corners))

    def test_internal_layout_breaks_are_rejected(self):
        for body in ('$ cornerquote(x \\ y) $', '$ cornerquote(x &= 1) $'):
            result = subprocess.run(['typst', 'compile', str(self.source(body)),
                                     str(self.folder / 'invalid.pdf'), '--root', '/'],
                                    capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn('cornerquote expects a single math expression', result.stderr)

    def test_pdf_copy_includes_corner_quotes(self):
        if not shutil.which('pdftotext'):
            self.skipTest('Poppler pdftotext is required for PDF copy checks')
        source = self.source('''#let Prov = math.op("Prov")
$ cornerquote(phi -> psi) $
$ cornerquote(2^2) $
$ Prov_T (cornerquote(Prov_T (cornerquote(phi)))) $
$ X_(cornerquote(phi)) $
''')
        output = self.folder / 'copy.pdf'
        self.compile(source, output)
        result = subprocess.run(['pdftotext', '-layout', str(output), '-'],
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertEqual(result.stdout.count('⌜'), 5)
        self.assertEqual(result.stdout.count('⌝'), 5)
        self.assertIn('Prov', result.stdout)


if __name__ == '__main__':
    unittest.main()
