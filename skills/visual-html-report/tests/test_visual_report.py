"""Tests for skills/visual-html-report/scripts/validate-report.py."""

import importlib.util
from pathlib import Path
import tempfile
import unittest

SKILL_DIR = Path(__file__).resolve().parent.parent
VALIDATOR_PATH = SKILL_DIR / "scripts" / "validate-report.py"
DEMO_HTML = SKILL_DIR / "examples" / "demo-architecture-report.html"

spec = importlib.util.spec_from_file_location("validate_report", VALIDATOR_PATH)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)


class VisualReportValidatorTests(unittest.TestCase):
    def test_demo_report_passes_all_gates(self):
        errors = mod.validate_html(DEMO_HTML)
        self.assertEqual(errors, [])

    def test_catches_em_dash_and_missing_credit_and_bad_table(self):
        bad_html = """<!DOCTYPE html>
<html><body>
<p>Bad prose — with em dash.</p>
<table><tr><th>Name</th></tr><tr><td>A</td></tr></table>
<ul><li>1</li><li>2</li><li>3</li><li>4</li><li>5</li><li>6</li></ul>
<img src="local/missing.png">
</body></html>
"""
        with tempfile.TemporaryDirectory() as tmp:
            p = Path(tmp) / "bad.html"
            p.write_text(bad_html, encoding="utf-8")
            errors = mod.validate_html(p)
        joined = "\n".join(errors)
        self.assertIn("em-dash", joined)
        self.assertIn("<svg>", joined)
        self.assertIn("instead of '#'", joined)
        self.assertIn("max 5", joined)
        self.assertIn("self-contained", joined)
        self.assertIn("https://x.com/Mr_Godot", joined)


if __name__ == "__main__":
    unittest.main()
