"""Checks for logica's optional shorthand rules and their scope."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class ShorthandTests(unittest.TestCase):
    def setUp(self):
        if not shutil.which('pdftotext'):
            self.skipTest('Poppler pdftotext is required for shorthand output checks')
        folder = tempfile.TemporaryDirectory(prefix='logical-shorthands-')
        self.addCleanup(folder.cleanup)
        self.folder = Path(folder.name)

    def render(self, pages):
        source = self.folder / 'check.typ'
        source.write_text(
            f'#import "{ROOT / "lib.typ"}": logical-shorthands\n'
            '#set page(width: 150mm, height: 30mm, margin: 5mm)\n'
            + '\n#pagebreak()\n'.join(pages)
        )
        output = self.folder / 'check.pdf'
        result = subprocess.run(
            ['typst', 'compile', '--root', '/', str(source), str(output)],
            capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn('warning:', result.stderr)
        result = subprocess.run(
            ['pdftotext', '-layout', str(output), '-'], capture_output=True, text=True,
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        return [' '.join(page.split()) for page in result.stdout.split('\f')[:-1]]

    def test_turnstile_family(self):
        # Assert the intended Unicode output across contexts and overlapping rules.
        mapping = (
            ('|-', '⊢'), ('|!-', '⊬'), ('|=', '⊨'), ('|!=', '⊭'),
            ('||-', '⊩'), ('||!-', '⊮'), ('||=', '⊫'), ('||!=', '⊯'),
            ('|||-', '⊪'), ('|==', '⫢'),
        )
        pages, expected = [], []
        for shorthand, symbol in mapping:
            for expression in (f'Gamma {shorthand} phi', shorthand,
                               f'Gamma {shorthand}_L phi',
                               f'frac(Gamma {shorthand} phi, x)'):
                pages.append(f'#logical-shorthands[$ {expression} $]')
                expected.append(symbol)
        actual = self.render(pages)
        self.assertEqual(len(actual), len(expected))
        for index, (text, symbol) in enumerate(zip(actual, expected)):
            with self.subTest(case=index):
                self.assertEqual([c for c in text if c in '⊢⊬⊨⊭⊩⊮⊫⊯⊪⫢'], [symbol])
                self.assertNotIn('|', text)
                self.assertNotIn('‖', text)

    def test_scope_and_modal_operators(self):
        actual = self.render([
            '#logical-shorthands[$ [] phi -> <> phi quad Gamma |- phi $]',
            '$ [] phi -> <> phi quad Gamma |- phi $',
            '#{\n show: logical-shorthands\n $ [] phi -> <> phi quad Gamma |- phi $\n}',
        ])
        self.assertEqual(len(actual), 3)
        for index in (0, 2):
            for symbol in ('□', '◇', '⊢'):
                self.assertEqual(actual[index].count(symbol), 1)
        for symbol in ('□', '◇', '⊢'):
            self.assertNotIn(symbol, actual[1])
        self.assertIn('|', actual[1])

    def test_spaced_bars_remain_available(self):
        actual = self.render([
            '#logical-shorthands[$ || -x || $]',
            '#logical-shorthands[$ ||x|| = 1 $]',
            '#logical-shorthands[$ |x| - y $]',
            '#logical-shorthands[$ A || B $]',
        ])
        self.assertEqual(len(actual), 4)
        self.assertTrue(all(not any(c in text for c in '⊢⊬⊨⊭⊩⊮⊫⊯⊪⫢') for text in actual))
        self.assertEqual(actual[0].count('‖'), 2)
        self.assertEqual(actual[1].count('‖'), 2)
        self.assertEqual(actual[2].count('|'), 2)
        self.assertEqual(actual[3].count('‖'), 1)


if __name__ == '__main__':
    unittest.main()
