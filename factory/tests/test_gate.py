import importlib.machinery
import importlib.util
import os
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import config, gitx, sandbox  # noqa: E402
from test_gitx import commit, make_repo  # noqa: E402
from test_sandbox import slow_go, wait_gone  # noqa: E402

GATE = Path(__file__).resolve().parents[1] / "bin" / "gate"
loader = importlib.machinery.SourceFileLoader("factory_gate", str(GATE))
spec = importlib.util.spec_from_loader("factory_gate", loader)
gate = importlib.util.module_from_spec(spec)
loader.exec_module(gate)


class ProtectedTest(unittest.TestCase):
    def test_added_file_under_protected_path_is_blocked(self):
        self.assertTrue(gate.is_protected("A", "assets/golden/new/sprite.lua", ["assets/golden/*"]))

    def test_modified_protected_file_is_blocked(self):
        self.assertTrue(gate.is_protected("M", "assets/palette.lua", ["assets/palette.lua"]))

    def test_deleted_protected_file_is_blocked(self):
        self.assertTrue(gate.is_protected("D", "assets/golden/hat/render.png", ["assets/golden/*"]))

    def test_unprotected_path_passes(self):
        self.assertFalse(gate.is_protected("A", "assets/sprites/rat/sprite.lua", ["assets/golden/*"]))


class GateGitTest(unittest.TestCase):
    def test_gate_git_runs_no_fsmonitor(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            repo = make_repo(root)
            marker, script = root / "ran", root / "fsmonitor"
            script.write_text(f"#!/bin/sh\ntouch {marker}\n")
            script.chmod(0o755)
            subprocess.run(["git", "config", "core.fsmonitor", str(script)], cwd=repo, check=True)
            gate.git(repo, "status", "--porcelain")
            self.assertFalse(marker.exists())


skip_unless_sandbox = unittest.skipUnless(
    sandbox.available(), f"{sandbox.NAME} can't start here (already sandboxed)")
REAL_WRAP = sandbox.wrap  # setUp patches the module's wrap and available


class WorktreeGateTest(unittest.TestCase):
    def setUp(self):
        # Most tests don't test the sandbox: pass argv through, so they also run inside it.
        for name, new in (("available", mock.Mock(return_value=True)),
                          ("wrap", lambda argv, profile, params, cwd=None: argv)):
            patcher = mock.patch.object(gate.sandbox, name, new)
            patcher.start()
            self.addCleanup(patcher.stop)
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        tmp = Path(self._tmp.name)
        self.repo = make_repo(tmp)
        gitx.git(self.repo, "checkout", "-q", "-b", "feature")
        self.out = tmp / "gate.md"
        self.judge = tmp / "judge"
        self.stub = tmp / "checks.sh"
        self.set_checks(0)
        old = gate.CHECKS
        gate.CHECKS = self.stub
        self.addCleanup(setattr, gate, "CHECKS", old)

    def set_checks(self, code):
        self.stub.write_text(f"#!/bin/bash\necho stub checks\nexit {code}\n")

    def test_worktree_gate_fails_on_forbidden_path(self):
        commit(self.repo, "assets/palette.lua", "x\n")
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual((r.verdict, r.forbidden), ("FAIL", ["assets/palette.lua"]))

    def test_worktree_gate_fails_on_non_ascii_forbidden_path(self):
        commit(self.repo, "assets/golden/caf\u00e9.png", "x\n")
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual((r.verdict, r.forbidden), ("FAIL", ["assets/golden/caf\u00e9.png"]))

    def test_worktree_gate_fails_when_the_factory_changes_itself(self):
        commit(self.repo, "factory/bin/board", "x\n")
        self.assertEqual(gate.gate_worktree(self.repo, self.out, self.judge).forbidden, ["factory/bin/board"])

    def test_worktree_gate_passes_an_ordinary_change(self):
        commit(self.repo, "docs/x.md", "x\n")
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual((r.verdict, r.forbidden), ("PASS", []))
        self.assertEqual(gate.read_gate(self.out), r)
        self.assertTrue(self.out.read_text().startswith("GATE: PASS\nHEAD: "))
        self.assertIn("stub checks", self.out.with_suffix(".log").read_text())

    def test_worktree_gate_fails_on_uncommitted_changes(self):
        commit(self.repo, "docs/x.md", "x\n")
        (self.repo / "dirty.txt").write_text("x")
        self.assertEqual(gate.gate_worktree(self.repo, self.out, self.judge).verdict, "FAIL")

    def test_checks_that_leave_the_worktree_dirty_fail_the_gate(self):
        commit(self.repo, "docs/x.md", "x\n")
        self.stub.write_text(f"#!/bin/bash\necho made > {self.repo.resolve()}/generated.txt\n")
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("checks.sh left the worktree dirty", self.out.read_text())

    def test_worktree_gate_fails_when_checks_fail(self):
        commit(self.repo, "docs/x.md", "x\n")
        self.set_checks(1)
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(gate.read_gate(self.out), r)

    def test_worktree_checks_get_no_github_credentials(self):
        self.stub.write_text(
            "#!/bin/bash\n"
            'echo "token=${GITHUB_TOKEN:-unset} gh_token=${GH_TOKEN:-unset}"\n'
            'echo "config=${GH_CONFIG_DIR:-unset}"\n'
            'echo "helper=$(git config --get credential.helper)"\n'
        )
        gitx.git(self.repo, "config", "credential.helper", "parent-helper")
        parent = {"GITHUB_TOKEN": "parent-token", "GH_TOKEN": "parent-gh-token",
                  "GH_CONFIG_DIR": str(self.repo / "parent-gh")}
        with mock.patch.dict(os.environ, parent):
            gate.gate_worktree(self.repo, self.out, self.judge)
        log = self.out.with_suffix(".log").read_text()
        self.assertIn("token=unset gh_token=unset", log)
        self.assertNotIn("parent", log)
        config_dir = log.split("config=", 1)[1].split("\n", 1)[0]
        self.assertFalse(Path(config_dir).exists(), config_dir)
        self.assertIn("helper=\n", log)

    def test_legacy_checks_keep_the_parent_environment(self):
        self.stub.write_text('#!/bin/bash\necho "token=${GITHUB_TOKEN:-unset}"\n')
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "parent-token"}):
            code, log, _ = gate.run_checks(self.repo)
        self.assertEqual((code, log), (0, "token=parent-token\n"))

    def test_worktree_gate_fails_on_github_workflow(self):
        commit(self.repo, ".github/workflows/ci.yml", "x\n")
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual((r.verdict, r.forbidden), ("FAIL", [".github/workflows/ci.yml"]))

    def test_checks_get_the_judge_go_cache(self):
        self.stub.write_text('#!/bin/bash\necho "GOCACHE=$GOCACHE GOPROXY=$GOPROXY"\n')
        gate.gate_worktree(self.repo, self.out, self.judge)
        log = self.out.with_suffix(".log").read_text()
        self.assertIn(f"GOCACHE={(self.judge / 'go-build').resolve()}", log)
        self.assertIn("GOPROXY=off", log)

    @skip_unless_sandbox
    def test_checks_cannot_write_outside_worktree_and_judge(self):
        outside = Path(self._tmp.name) / "outside"
        outside.mkdir()
        self.stub.write_text(f"#!/bin/bash\ntouch {outside.resolve()}/planted\n")
        with mock.patch.object(gate.sandbox, "wrap", REAL_WRAP):
            r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertFalse((outside / "planted").exists())

    def test_failed_module_download_fails_the_gate(self):
        with mock.patch.object(gate.sandbox, "download_modules", return_value=(1, "boom")):
            r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("boom", self.out.with_suffix(".log").read_text())
        self.assertIn("module download", self.out.read_text())

    def test_hung_module_download_fails_the_gate(self):
        commit(self.repo, "go.mod", "module x\n")
        slow_go(self, Path(self._tmp.name))
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("timed out after 0.5s", self.out.with_suffix(".log").read_text())
        self.assertIn("module download", self.out.read_text())

    def test_crashed_module_download_fails_the_gate(self):
        err = subprocess.CalledProcessError(128, ["git", "ls-files"])
        with mock.patch.object(gate.sandbox, "download_modules", side_effect=err):
            r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("ls-files", self.out.with_suffix(".log").read_text())

    def test_no_sandbox_means_no_checks(self):
        self.stub.write_text(f"#!/bin/bash\ntouch {self.repo.resolve()}/ran\n")
        with mock.patch.object(gate.sandbox, "available", return_value=False):
            r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn(f"{sandbox.NAME} unavailable", self.out.read_text())
        self.assertIn(f"{sandbox.NAME} unavailable", self.out.with_suffix(".log").read_text())
        self.assertFalse((self.repo / "ran").exists())

    def test_checks_that_leave_a_background_child_return_and_leave_nothing(self):
        pidfile = Path(self._tmp.name) / "child.pid"
        self.stub.write_text(f"#!/bin/bash\nsleep 300 & echo $! > {pidfile}\necho done\n")
        start = time.monotonic()
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertLess(time.monotonic() - start, 30)
        self.assertEqual(r.verdict, "PASS", self.out.read_text())
        self.assertTrue(wait_gone(int(pidfile.read_text())))

    def test_checks_that_hang_fail_with_a_timeout_and_leave_nothing(self):
        pidfile = Path(self._tmp.name) / "child.pid"
        self.stub.write_text(f"#!/bin/bash\nsleep 300 & echo $! > {pidfile}\nsleep 300\n")
        with mock.patch.object(gate.config, "checks_timeout", return_value=0.5):
            r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("checks.sh timed out after", self.out.read_text())
        self.assertTrue(wait_gone(int(pidfile.read_text())))

    def test_checks_get_the_configured_timeout(self):
        seen = []
        with mock.patch.object(gate.sandbox, "run_bounded",
                               lambda argv, cwd, env, timeout: seen.append(timeout) or (0, "", "")):
            gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertEqual(seen, [config.load()["checks_timeout_minutes"] * 60])

    def test_empty_patch_id_round_trips_as_none(self):
        r = gate.gate_worktree(self.repo, self.out, self.judge)
        self.assertIsNone(r.patch_id)
        self.assertEqual(gate.read_gate(self.out), r)


if __name__ == "__main__":
    unittest.main()
