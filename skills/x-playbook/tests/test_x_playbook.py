"""Tests for skills/x-playbook/scripts/lint-draft.py."""

import importlib.util
from pathlib import Path
import unittest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "lint-draft.py"
spec = importlib.util.spec_from_file_location("lint_draft", SCRIPT)
mod = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mod)


class XPlaybookLinterTests(unittest.TestCase):
    def test_clean_root_post_passes(self):
        res = mod.lint_draft(
            "Built a zero-dep CLI that isolates multi-agent terminal sessions. Docs and tests: https://github.com/example/repo"
        )
        self.assertEqual(res["verdict"], "PASS")
        self.assertEqual(res["blocks"], [])
        self.assertEqual(res["warnings"], [])

    def test_blocks_engagement_bait_and_shorteners(self):
        res = mod.lint_draft("Like if you agree and reply 'GUIDE' to get the PDF: https://bit.ly/abc123")
        self.assertEqual(res["verdict"], "BLOCK")
        joined = "\n".join(res["blocks"])
        self.assertIn("Engagement bait", joined)
        self.assertIn("URL shortener", joined)

    def test_warns_on_hashtags_em_dash_and_link_mentions(self):
        res = mod.lint_draft("Check this out — @someone https://example.com #ai #coding")
        self.assertEqual(res["verdict"], "WARN")
        joined = "\n".join(res["warnings"])
        self.assertIn("hashtags", joined.lower())
        self.assertIn("@mention", joined)
        self.assertIn("em-dash", joined)

    def test_warns_on_link_in_reply(self):
        res = mod.lint_draft("Here is my tool https://example.com", is_reply=True)
        self.assertEqual(res["verdict"], "WARN")
        self.assertTrue(any("14-day" in w for w in res["warnings"]))


if __name__ == "__main__":
    unittest.main()
