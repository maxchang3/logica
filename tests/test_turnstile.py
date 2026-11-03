"""Turnstile regression checks. Run: python3 -m unittest discover -s tests -v"""
import json
import math
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
MODULE = ROOT / "lib.typ"
INK = "#12ab34"


class TurnstileTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="logica-turnstile-")
        self.addCleanup(self.tmp.cleanup)
        self.folder = Path(self.tmp.name)

    def source(self, body):
        path = self.folder / "check.typ"
        path.write_text(
            f'#import "{MODULE}": turnstile\n'
            '#set page(width: auto, height: auto, margin: 0pt)\n'
            '#set text(size: 12pt)\n' + body
        )
        return path

    def run_typst(self, *args):
        return subprocess.run(
            ["typst", *map(str, args), "--root", "/"],
            capture_output=True, text=True,
        )

    def pdf_text(self, source, name="copy", options=()):
        if not shutil.which("pdftotext"):
            self.skipTest("Poppler pdftotext is required for PDF copy checks")
        output = self.folder / f"{name}.pdf"
        result = self.run_typst("compile", source, output)
        self.assertEqual(result.returncode, 0, result.stderr)
        extracted = subprocess.run(
            ["pdftotext", *options, str(output), "-"], capture_output=True, text=True,
        )
        self.assertEqual(extracted.returncode, 0, extracted.stderr)
        return extracted.stdout, output

    def test_pdf_unicode_mapping(self):
        # This expected mapping is a semantic contract, not a shape/font test.
        positive = {(1, 1, 0): "⊢", (1, 2, 0): "⊨", (2, 1, 0): "⊩",
                    (2, 2, 0): "⊫", (3, 1, 0): "⊪", (1, 3, 0): "⫢", (0, 1, 1): "⊣"}
        negative = {(1, 1, 0): "⊬", (1, 2, 0): "⊭", (2, 1, 0): "⊮", (2, 2, 0): "⊯"}
        pages, expected = [], []
        for font in ("New Computer Modern Math", "STIX Two Math"):
            for left in range(4):
                for horizontal in range(4):
                    for right in range(4):
                        for negated in (False, True):
                            pages.append(f'''#show math.equation: set text(font: "{font}")
#math.equation(block: true, turnstile(left: {left}, horizontal: {horizontal}, right: {right}, negated: {str(negated).lower()}))''')
                            expected.append((negative if negated else positive).get((left, horizontal, right), ""))
        src = self.source('#set page(width: 100mm, height: 20mm, margin: 2mm)\n' + "\n#pagebreak()\n".join(pages))
        extracted, _ = self.pdf_text(src, options=("-layout",))
        actual = [text.strip() for text in extracted.split("\f")[:-1]]
        self.assertEqual(len(actual), len(expected))
        self.assertEqual(actual, expected)

    def test_pdf_copy_overrides_labels_and_scripts(self):
        src = self.source('''#set page(width: 150mm, height: auto, margin: 10mm)
$ turnstile(copy-text: #none) $
$ turnstile(left: 3, horizontal: 3, right: 3, copy-text: "CUSTOM") $
$ turnstile(copy-text: "") $
$ turnstile(below: "LOWER", above: "UPPER") $
$ script(turnstile(horizontal: 2)) quad sscript(turnstile(negated: #true)) $
''')
        extracted, _ = self.pdf_text(src)
        for token in ("CUSTOM", "LOWER", "UPPER", "⊢", "⊨", "⊬"):
            self.assertEqual(extracted.count(token), 1, extracted)

    def test_pdf_selection_width_and_invisible_layer(self):
        prefix = '#set page(width: 120mm, height: 30mm, margin: 5mm)\n'
        src = self.source(prefix + '$ turnstile() quad turnstile(width: #3em) $')
        bounds, _ = self.pdf_text(src, options=("-bbox",))
        words = [node for node in ET.fromstring(bounds).iter() if node.tag.endswith("}word") and node.text == "⊢"]
        self.assertEqual(len(words), 2)
        widths = [float(node.get("xMax")) - float(node.get("xMin")) for node in words]
        self.assertGreater(widths[1], 4 * widths[0])
        if not shutil.which("pdftoppm"):
            self.skipTest("Poppler pdftoppm is required for raster equivalence")
        rasters = []
        for mode in ("auto", "none"):
            src = self.source(prefix + f'$ turnstile(horizontal: 2, negated: #true, below: L, above: n, copy-text: #{mode}) $')
            _, output = self.pdf_text(src, name=mode)
            raster = self.folder / mode
            result = subprocess.run(["pdftoppm", "-r", "150", "-singlefile", "-png", str(output), str(raster)], capture_output=True, text=True)
            self.assertEqual(result.returncode, 0, result.stderr)
            rasters.append(raster.with_suffix(".png").read_bytes())
        self.assertEqual(*rasters, "Transparent copy layer changed rendered pixels")

    def metrics(self, body):
        src = self.source('''#show box: it => {
  metadata((w: it.width.length.pt(), h: it.height.length.pt()))
  it
}
''' + body)
        result = self.run_typst("eval", "query(metadata).map(it => it.value)", "--in", src)
        self.assertEqual(result.returncode, 0, result.stderr)
        return json.loads(result.stdout)

    def test_math_scaling_and_font_sizes(self):
        for font in ("New Computer Modern Math", "STIX Two Math"):
            normal_sizes = []
            for size in (8, 12, 24):
                with self.subTest(font=font, size=size):
                    frames = self.metrics(f'''#set text(size: {size}pt)
#show math.equation: set text(font: "{font}")
$ turnstile() quad script(turnstile()) quad sscript(turnstile()) $
$ tack.r quad script(tack.r) quad sscript(tack.r) $
#context metadata((
  script: measure($script(tack.r)$).width / measure($tack.r$).width,
  sscript: measure($sscript(tack.r)$).width / measure($tack.r$).width,
))
''')
                    full, script, sscript, native = frames
                    normal_sizes.append(full)
                    for dimension in ("w", "h"):
                        self.assertAlmostEqual(script[dimension] / full[dimension], native["script"], delta=0.003)
                        self.assertAlmostEqual(sscript[dimension] / full[dimension], native["sscript"], delta=0.003)
            for dimension in ("w", "h"):
                self.assertAlmostEqual(normal_sizes[1][dimension] / normal_sizes[0][dimension], 1.5, delta=0.003)
                self.assertAlmostEqual(normal_sizes[2][dimension] / normal_sizes[0][dimension], 3, delta=0.003)

    def test_math_axis_and_manual_baseline(self):
        # Check the baseline of the final drawing against font MATH AxisHeight,
        # including each font's script scaling and explicit baseline overrides.
        for font, font_axis in (("New Computer Modern Math", 0.25), ("STIX Two Math", 0.258)):
            for size in (8, 12, 24):
                with self.subTest(font=font, size=size):
                    pages = []
                    expected_baselines = []
                    for style in ("inline", "display", "script", "sscript"):
                        for args, baseline in (("", None), ("baseline: auto", None),
                                               ("baseline: 0.1em", 0.1), ("baseline: 0pt", 0),
                                               ("baseline: -0.1em", -0.1), ("baseline: 3pt", "absolute")):
                            pages.append(f'#math.equation(block: true, math.{style}(turnstile({args})))')
                            expected_baselines.append(baseline)
                    src = self.source(f'''#set text(size: {size}pt)
#show math.equation: set text(font: "{font}")
#show box: it => {{
  if it.width.length > 0pt {{
    metadata((height: it.height.length.pt(), baseline: it.baseline.shift.length.pt()))
  }}
  it
}}
''' + "\n".join(pages))
                    result = self.run_typst("eval", "query(metadata).map(it => it.value)", "--in", src)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    frames = json.loads(result.stdout)
                    self.assertEqual(len(frames), len(expected_baselines))
                    for frame, expected in zip(frames, expected_baselines):
                        em = frame["height"] / 0.72
                        baseline = (frame["height"] / 2 - font_axis * em if expected is None
                                    else 3 if expected == "absolute" else expected * em)
                        self.assertAlmostEqual(frame["baseline"], baseline, places=6)

    def test_baseline_includes_labels(self):
        src = self.source('''#show box: it => {
  if it.width.length > 0pt {
    metadata((height: it.height.length.pt(), baseline: it.baseline.shift.length.pt()))
  }
  it
}
$ turnstile(baseline: #2pt)
  quad turnstile(baseline: #2pt, above: "Upper", below: frac(1, 2))
  quad turnstile(above: "Label", below: "Label") $
''')
        result = self.run_typst("eval", "query(metadata).map(it => it.value)", "--in", src)
        self.assertEqual(result.returncode, 0, result.stderr)
        plain, labeled, automatic = json.loads(result.stdout)
        self.assertGreater(labeled["height"], plain["height"])
        self.assertEqual(plain["baseline"], 2)
        self.assertEqual(labeled["baseline"], 2)
        # Equal upper/lower text bounds make the labeled drawing symmetric.
        self.assertAlmostEqual(automatic["height"] / 2 - automatic["baseline"], 3, places=6)

    def test_label_extension_and_empty_labels(self):
        frames = self.metrics('''
$ turnstile() quad turnstile(below: L) quad turnstile(below: "A much longer logic name") $
$ turnstile(above: "A much longer logic name") quad turnstile(below: #[]) $
''')
        plain, short, long, above, empty = frames
        self.assertGreaterEqual(short["w"], plain["w"])
        self.assertGreater(long["w"], short["w"])
        self.assertAlmostEqual(long["w"], above["w"])
        self.assertEqual(plain, empty)

    def test_relation_spacing(self):
        src = self.source('''#context {
  for style in (math.inline, math.script, math.sscript) {
    let drawn = measure($style(A turnstile() B)$).width - measure($style(turnstile())$).width
    let native = measure($style(A tack.r B)$).width - measure($style(tack.r)$).width
    assert(calc.abs(drawn - native) < 0.01pt, message: "relation spacing differs")
  }
}
''')
        result = self.run_typst("compile", src, self.folder / "spacing.svg")
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_color_inheritance_and_override(self):
        src = self.source('''#set text(fill: rgb("245a9a"))
$ turnstile(horizontal: 2, negated: #true) quad turnstile(paint: #rgb("ab1234")) $
''')
        output = self.folder / "color.svg"
        result = self.run_typst("compile", src, output)
        self.assertEqual(result.returncode, 0, result.stderr)
        paths = list(ET.parse(output).getroot().iter("{http://www.w3.org/2000/svg}path"))
        for color, count in (("#245a9a", 4), ("#ab1234", 2)):
            self.assertEqual(sum(p.get("fill") == color or p.get("stroke") == color for p in paths), count)

    def test_rejected_parameters(self):
        cases = {
            "left: -1": "line counts",
            "horizontal: 4": "line counts",
            "right: 1.5": "line counts",
            'left: "2"': "line counts",
            "negated: 1": "boolean",
            "copy-text: 42": "copy-text",
            "baseline: none": "baseline",
            "baseline: 50%": "baseline",
            "baseline: top": "baseline",
            'baseline: "2pt"': "baseline",
            "width: 0em": "dimensions",
            "height: -1em": "dimensions",
            "thickness: 0pt": "dimensions",
            "gap: -0.1em": "dimensions",
            "label-gap: -1pt": "dimensions",
            "label-padding: -1pt": "dimensions",
        }
        for args, message in cases.items():
            with self.subTest(args=args):
                src = self.source(f'#math.equation(block: true, turnstile({args}))')
                result = self.run_typst("compile", src, self.folder / "invalid.svg")
                self.assertNotEqual(result.returncode, 0)
                self.assertIn(message, result.stderr)

    def test_strokes_stay_inside_layout_bounds(self):
        # Render actual strokes, then compare their SVG geometry with page bounds.
        # In block math with zero margins, the page is the symbol's layout box.
        cases = []
        for font in ("New Computer Modern Math", "STIX Two Math"):
            for left in range(4):
                for horizontal in range(4):
                    for right in range(4):
                        for negated in (False, True):
                            cases.append((font, left, horizontal, right, negated, ""))
        for left, horizontal, right in ((1, 1, 0), (0, 1, 1), (3, 3, 3), (0, 0, 0)):
            for negated in (False, True):
                for extra in ("width: 0.05em, thickness: 0.12em,", "height: 0.1em, gap: 0pt,"):
                    cases.append(("STIX Two Math", left, horizontal, right, negated, extra))
        pages = []
        for font, left, horizontal, right, negated, extra in cases:
            pages.append(f'''#show math.equation: set text(font: "{font}")
#math.equation(block: true, turnstile(left: {left}, horizontal: {horizontal}, right: {right},
  negated: {str(negated).lower()}, {extra} copy-text: none, paint: rgb("12ab34")))''')
        src = self.source("\n#pagebreak()\n".join(pages))
        result = self.run_typst("compile", src, self.folder / "bounds-{p}.svg")
        self.assertEqual(result.returncode, 0, result.stderr)
        for index, case in enumerate(cases, 1):
            with self.subTest(case=case):
                root = ET.parse(self.folder / f"bounds-{index}.svg").getroot()
                _, _, w, h = map(float, root.attrib["viewBox"].split())
                strokes = list(self.stroke_bounds(root))
                self.assertEqual(len(strokes), sum(case[1:4]) + int(case[4]))
                for x0, y0, x1, y1 in strokes:
                    self.assertGreaterEqual(x0, -0.001)
                    self.assertGreaterEqual(y0, -0.001)
                    self.assertLessEqual(x1, w + 0.001)
                    self.assertLessEqual(y1, h + 0.001)

    def stroke_bounds(self, element, dx=0, dy=0):
        transform = element.get("transform", "")
        if transform:
            match = re.fullmatch(r"translate\(([-\d.]+)(?:[ ,]+([-\d.]+))?\)", transform)
            self.assertIsNotNone(match, f"Unexpected transform: {transform}")
            dx += float(match[1])
            dy += float(match[2] or 0)
        if element.get("fill") == INK:
            # Typst emits rectangles as M 0 0 v H h W v -H Z.
            match = re.fullmatch(r"M 0 0v ([\d.]+)h ([\d.]+)v -[\d.]+Z\s*", element.get("d", ""))
            self.assertIsNotNone(match, element.attrib)
            yield dx, dy, dx + float(match[2]), dy + float(match[1])
        if element.get("stroke") == INK:
            match = re.fullmatch(r"M 0 0l ([-\d.]+) ([-\d.]+)", element.get("d", ""))
            self.assertIsNotNone(match, element.attrib)
            x, y = float(match[1]), float(match[2])
            radius = float(element.get("stroke-width")) / 2
            norm = math.hypot(x, y)
            # Butt caps: offset only perpendicular to the line direction.
            rx, ry = radius * abs(y) / norm, radius * abs(x) / norm
            yield dx + min(0, x) - rx, dy + min(0, y) - ry, dx + max(0, x) + rx, dy + max(0, y) + ry
        for child in element:
            yield from self.stroke_bounds(child, dx, dy)


if __name__ == "__main__":
    unittest.main()
