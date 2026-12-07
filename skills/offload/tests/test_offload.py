"""Tests for skills/offload/scripts/colab-claude-run.sh."""

import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "colab-claude-run.sh"


class OffloadRunnerTests(unittest.TestCase):
    def _make_repo(self, base: Path) -> Path:
        repo = base / "sample-repo"
        repo.mkdir()
        subprocess.run(["git", "init", "-b", "main"], cwd=repo, check=True, capture_output=True)
        subprocess.run(["git", "config", "user.name", "Tester"], cwd=repo, check=True)
        subprocess.run(["git", "config", "user.email", "test@example.com"], cwd=repo, check=True)
        (repo / "README.md").write_text("# Sample\n", encoding="utf-8")
        subprocess.run(["git", "add", "."], cwd=repo, check=True)
        subprocess.run(["git", "commit", "-m", "init"], cwd=repo, check=True, capture_output=True)
        return repo

    def test_dry_run_packs_git_bundle_cleanly(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            repo = self._make_repo(base)
            brief = base / "brief.md"
            brief.write_text("Run tests.\n", encoding="utf-8")
            out = base / "out"
            res = subprocess.run(
                ["bash", str(SCRIPT), "test-job", str(repo), str(brief), str(out), "--dry-run"],
                capture_output=True,
                text=True,
            )
            self.assertEqual(res.returncode, 0, res.stderr)
            self.assertIn("[dry-run]", res.stdout)
            self.assertIn("mode=bundle", res.stdout)

    def test_deny_pattern_blocks_with_exit_3(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            secret_dir = base / "client-secret-repo"
            secret_dir.mkdir()
            brief = base / "brief.md"
            brief.write_text("Brief.\n", encoding="utf-8")
            out = base / "out"
            env = os.environ.copy()
            env["OFFLOAD_DENY_PATTERNS"] = "client-secret"
            res = subprocess.run(
                ["bash", str(SCRIPT), "job", str(secret_dir), str(brief), str(out), "--dry-run"],
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(res.returncode, 3)
            self.assertIn("REFUSED", res.stderr)

    def test_no_offload_marker_blocks_with_exit_3(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            repo = base / "protected"
            repo.mkdir()
            (repo / ".no-offload").write_text("", encoding="utf-8")
            brief = base / "brief.md"
            brief.write_text("Brief.\n", encoding="utf-8")
            out = base / "out"
            res = subprocess.run(
                ["bash", str(SCRIPT), "job", str(repo), str(brief), str(out), "--dry-run"],
                capture_output=True,
                text=True,
            )
            self.assertEqual(res.returncode, 3)

    def test_missing_token_fails_without_dry_run(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            repo = self._make_repo(base)
            brief = base / "brief.md"
            brief.write_text("Brief.\n", encoding="utf-8")
            out = base / "out"
            env = os.environ.copy()
            env["CLAUDE_OAUTH_TOKEN_FILE"] = str(base / "nonexistent-token")
            res = subprocess.run(
                ["bash", str(SCRIPT), "job", str(repo), str(brief), str(out)],
                env=env,
                capture_output=True,
                text=True,
            )
            self.assertEqual(res.returncode, 1)
            self.assertIn("Missing Claude OAuth token", res.stderr)


if __name__ == "__main__":
    unittest.main()
