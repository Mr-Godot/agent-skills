"""Tests for skills/audit-before-run/scripts/verify-install.sh."""

from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "verify-install.sh"


class VerifyInstallTests(unittest.TestCase):
    def test_backup_and_compare_file_and_bundle(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            built = base / "myapp"
            built.write_bytes(b"binary-content-v1")
            installed = base / "installed" / "myapp"
            installed.parent.mkdir()
            installed.write_bytes(b"binary-content-v1")

            # Compare matching files
            res = subprocess.run(["bash", str(SCRIPT), "compare", str(built), str(installed)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)
            self.assertIn("OK hashes match", res.stdout)

            # Backup existing artifact
            backup = base / "backups" / "myapp.bak"
            res = subprocess.run(["bash", str(SCRIPT), "backup", str(installed), str(backup)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)
            self.assertIn("OK backup verified", res.stdout)
            self.assertTrue(backup.is_file())

            # Refuses overwriting existing backup
            res = subprocess.run(["bash", str(SCRIPT), "backup", str(installed), str(backup)], capture_output=True, text=True)
            self.assertNotEqual(res.returncode, 0)

            # Detects mismatch
            installed.write_bytes(b"tampered-binary")
            res = subprocess.run(["bash", str(SCRIPT), "compare", str(built), str(installed)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 1)
            self.assertIn("FAIL", res.stderr)

    def test_directory_bundle_hash(self):
        with tempfile.TemporaryDirectory() as tmp:
            base = Path(tmp)
            bundle = base / "App.app"
            (bundle / "Contents" / "MacOS").mkdir(parents=True)
            (bundle / "Contents" / "Info.plist").write_text("<plist/>", encoding="utf-8")
            (bundle / "Contents" / "MacOS" / "app").write_bytes(b"\x7fELF")

            backup = base / "App.app.bak"
            res = subprocess.run(["bash", str(SCRIPT), "backup", str(bundle), str(backup)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)

            res = subprocess.run(["bash", str(SCRIPT), "compare", str(bundle), str(backup)], capture_output=True, text=True)
            self.assertEqual(res.returncode, 0, res.stderr)


if __name__ == "__main__":
    unittest.main()
