"""Tests of tools/racket-eval.rkt, the evaluator of the knitr racket engine.

Each test writes chunk files to a temporary folder, runs the evaluator on
them, and checks its output: a marker line (U+001F and the position of the
form's last character) before each form, then the form's printed value.
"""

import pathlib
import subprocess
import tempfile
import unittest

EVAL = pathlib.Path(__file__).resolve().parents[2] / "tools" / "racket-eval.rkt"
MARK = "\x1f"


class RacketEvalTest(unittest.TestCase):
    """Run racket-eval.rkt on small chunks."""

    def run_eval(self, chunk, *priors):
        """Return the exit status and output of the evaluator on `chunk`."""
        with tempfile.TemporaryDirectory() as tmp:
            paths = []
            for i, text in enumerate((chunk, *priors)):
                path = pathlib.Path(tmp) / f"chunk{i}.rkt"
                path.write_text(text, encoding="utf-8")
                paths.append(str(path))
            done = subprocess.run(
                ["racket", str(EVAL), *paths],
                capture_output=True, text=True, check=False)
        return done.returncode, done.stdout

    def test_plain_chunk(self):
        status, out = self.run_eval("(define x 2)\n(* x 4)\n")
        self.assertEqual(status, 0)
        self.assertEqual(out, f"{MARK}12\n{MARK}20\n8\n")

    def test_leading_lang_line(self):
        # The line is skipped, and positions still count from the file's start.
        status, out = self.run_eval("#lang racket\n(* 3 4)\n")
        self.assertEqual(status, 0)
        self.assertEqual(out, f"{MARK}20\n12\n")

    def test_lang_line_alone(self):
        status, out = self.run_eval("#lang racket\n")
        self.assertEqual(status, 0)
        self.assertEqual(out, "")

    def test_lang_line_in_earlier_chunk(self):
        status, out = self.run_eval("(* x 4)\n", "#lang racket\n(define x 3)\n")
        self.assertEqual(status, 0)
        self.assertEqual(out, f"{MARK}7\n12\n")

    def test_other_lang_still_fails(self):
        status, out = self.run_eval("#lang racket/base\n(* 3 4)\n")
        self.assertEqual(status, 1)
        self.assertIn("#lang", out)


if __name__ == "__main__":
    unittest.main()
