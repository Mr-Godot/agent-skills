"""Unit tests for bin/herdr-operator."""

import importlib.machinery
import importlib.util
import io
import json
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

REPO_ROOT = Path(__file__).resolve().parent.parent
CLI_PATH = REPO_ROOT / "bin" / "herdr-operator"

loader = importlib.machinery.SourceFileLoader("herdr_operator", str(CLI_PATH))
spec = importlib.util.spec_from_loader("herdr_operator", loader)
app = importlib.util.module_from_spec(spec)
loader.exec_module(app)


class FakeSession:
    def __init__(self, workspaces=None, agents=None, name="demo", running=True):
        self.name = name
        self.binary = "/usr/local/bin/herdr"
        self.workspaces = workspaces if workspaces is not None else []
        self.agents = agents if agents is not None else []
        self.running = running
        self.calls = []

    def is_running(self):
        return self.running

    def ensure_server(self, cwd):
        self.calls.append(("ensure_server", str(cwd)))
        self.running = True

    def call(self, *args, timeout=15):
        self.calls.append(args)
        if args[:2] == ("workspace", "list"):
            return {"result": {"workspaces": self.workspaces}}
        if args[:2] == ("pane", "list"):
            return {"result": {"panes": [{"pane_id": "w2:p1"}]}}
        if args[:2] == ("workspace", "create"):
            label = args[args.index("--label") + 1]
            pane_id = f"w{len(self.workspaces) + 1}:p1"
            self.workspaces.append({"label": label, "workspace_id": f"w{len(self.workspaces) + 1}"})
            return {"result": {"root_pane": {"pane_id": pane_id}}}
        if args[:2] == ("agent", "list"):
            return {"result": {"agents": self.agents}}
        if args[:2] == ("agent", "start"):
            name = args[2]
            kind = args[args.index("--kind") + 1]
            pane = args[args.index("--pane") + 1]
            self.agents.append({"name": name, "agent": kind, "pane_id": pane, "status": "idle"})
            return {"result": {"ok": True}}
        return {}


class ValidationTests(unittest.TestCase):
    def test_project_name_blocks_traversal_and_shell_chars(self):
        for bad in ["../escape", "a..b", "a/b", "x;rm", "a b", "-start", ""]:
            with self.assertRaises(ValueError):
                app.valid_project_name(bad)

    def test_project_name_allows_mixed_case_and_separators(self):
        for good in ["acme-app", "Project_01", "v2.alpha"]:
            self.assertEqual(app.valid_project_name(good), good)

    def test_agent_name_validation(self):
        self.assertEqual(app.valid_agent_name("backend_1"), "backend_1")
        for bad in ["Backend", "1bad", "has space", "a" * 33]:
            with self.assertRaises(ValueError):
                app.valid_agent_name(bad)

    def test_kind_validation_supports_herdr_kinds(self):
        for kind in ("claude", "codex", "agy", "gemini", "grok", "opencode", "omp", "hermes"):
            self.assertEqual(app.valid_kind(kind), kind)
        with self.assertRaises(ValueError):
            app.valid_kind("not-a-real-harness")
        self.assertEqual(app.valid_kind("custom-bot", allow_unknown=True), "custom-bot")


class IsolationAndPolicyTests(unittest.TestCase):
    def test_cross_session_guard_blocks_foreign_session(self):
        env = {"HERDR_ENV": "1", "HERDR_SESSION": "alpha"}
        with patch.dict(os.environ, env, clear=True):
            with self.assertRaises(RuntimeError):
                app.check_cross_session_guard("beta", allow_cross_session=False)
            # Same session (case-insensitive) is permitted
            app.check_cross_session_guard("Alpha", allow_cross_session=False)
            # Explicit human override is permitted
            app.check_cross_session_guard("beta", allow_cross_session=True)

    def test_cross_session_guard_allows_outside_herdr(self):
        with patch.dict(os.environ, {}, clear=True):
            app.check_cross_session_guard("beta", allow_cross_session=False)

    def test_inherited_herdr_env_stripped_on_session_init(self):
        dirty = {
            "HERDR_SOCKET_PATH": "/tmp/wrong.sock",
            "HERDR_PANE_ID": "w9:p9",
            "HERDR_SESSION": "wrong",
            "PATH": os.environ.get("PATH", ""),
        }
        with patch.dict(os.environ, dirty, clear=True):
            session = app.HerdrSession("example", binary="/bin/true")
        for key in app.HERDR_ENV_VARS:
            self.assertNotIn(key, session.env)

    def test_approval_gated_kind_refused(self):
        fake = FakeSession()
        with self.assertRaises(RuntimeError):
            app.start_agent(fake, "marketing", "w2:p1", "hermes")
        self.assertEqual(fake.calls, [])

    def test_workspace_reuse_and_duplicate_label_refusal(self):
        fake = FakeSession(workspaces=[{"label": "Backend", "workspace_id": "w2"}])
        self.assertEqual(app.ensure_workspace(fake, "Backend", Path("/tmp")), "w2:p1")
        self.assertFalse(any(c[:2] == ("workspace", "create") for c in fake.calls))

        dup = FakeSession(workspaces=[{"label": "Backend"}, {"label": "Backend"}])
        with self.assertRaises(RuntimeError):
            app.ensure_workspace(dup, "Backend", Path("/tmp"))

    def test_existing_agent_idempotent_and_kind_mismatch_preserved(self):
        fake = FakeSession(agents=[{"name": "operator", "pane_id": "w1:p1", "agent": "claude"}])
        self.assertEqual(app.start_agent(fake, "operator", "w1:p1", "claude"), "already running")
        with self.assertRaises(RuntimeError):
            app.start_agent(fake, "operator", "w1:p1", "codex")


class CliLifecycleTests(unittest.TestCase):
    def test_init_area_add_rm_list_and_doctor(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            op_home = tmp_path / "op-home"
            api_dir = tmp_path / "acme-api"
            web_dir = tmp_path / "acme-web"
            api_dir.mkdir()
            web_dir.mkdir()

            with patch.dict(os.environ, {"HERDR_OPERATOR_HOME": str(op_home)}):
                rc = app.main(["init", "acme", "--root", str(api_dir), "--area", "backend", "--kind", "claude"])
                self.assertEqual(rc, 0)

                profile_dir = op_home / "profiles" / "acme"
                for fname in ("profile.json", "OPERATOR.md", "decisions.md", "CLAUDE.md", "AGENTS.md", "GEMINI.md"):
                    self.assertTrue((profile_dir / fname).is_file(), f"Missing {fname}")

                # Init refuses overwrite
                with self.assertRaises(ValueError):
                    app.main(["init", "acme", "--root", str(api_dir)])

                # Add second area
                rc = app.main(["area", "add", "acme", "web", "--cwd", str(web_dir), "--kind", "codex"])
                self.assertEqual(rc, 0)

                _, data = app.load_profile("acme")
                self.assertIn("backend", data["areas"])
                self.assertIn("web", data["areas"])
                self.assertEqual(data["areas"]["web"]["kind"], "codex")

                # List JSON output
                buf = io.StringIO()
                with patch("sys.stdout", buf):
                    rc = app.main(["list", "--json"])
                self.assertEqual(rc, 0)
                listed = json.loads(buf.getvalue())
                self.assertEqual(len(listed), 1)
                self.assertEqual(listed[0]["name"], "acme")

                # Doctor passes when mocked herdr binary succeeds
                with patch.object(app.shutil, "which", return_value="/usr/local/bin/herdr"), \
                     patch.object(app.subprocess, "run") as mock_run:
                    mock_run.return_value.returncode = 0
                    mock_run.return_value.stdout = "herdr 0.9.5\n"
                    mock_run.return_value.stderr = ""
                    report = app.evaluate_doctor("acme", home=op_home)
                self.assertTrue(report["ok"], report)

                # Remove area
                rc = app.main(["area", "rm", "acme", "web"])
                self.assertEqual(rc, 0)
                _, data = app.load_profile("acme")
                self.assertNotIn("web", data["areas"])

    def test_up_detach_with_fake_session_and_status(self):
        with tempfile.TemporaryDirectory() as tmp:
            tmp_path = Path(tmp)
            op_home = tmp_path / "op-home"
            api_dir = tmp_path / "api"
            api_dir.mkdir()

            fake = FakeSession(name="demo")
            with patch.dict(
                os.environ,
                {"HERDR_OPERATOR_HOME": str(op_home), "HERDR_ENV": "", "HERDR_SESSION": ""},
                clear=False,
            ):
                app.main(["init", "demo", "--root", str(api_dir), "--area", "api", "--kind", "claude"])
                with patch.object(app, "HerdrSession", return_value=fake):
                    rc = app.main(["up", "demo", "--start", "api", "--detach"])
                    self.assertEqual(rc, 0)
                    agent_names = {a["name"] for a in fake.agents}
                    self.assertEqual(agent_names, {"operator", "api"})

                    buf = io.StringIO()
                    with patch("sys.stdout", buf):
                        rc = app.main(["status", "demo", "--json"])
                    self.assertEqual(rc, 0)
                    status = json.loads(buf.getvalue())
                    self.assertTrue(status["server_running"])
                    self.assertEqual(status["areas"][0]["area"], "api")
                    self.assertTrue(status["areas"][0]["live"])


if __name__ == "__main__":
    unittest.main()
