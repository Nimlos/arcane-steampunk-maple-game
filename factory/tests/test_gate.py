import importlib.machinery
import importlib.util
import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import gitx  # noqa: E402
from test_gitx import commit, make_repo  # noqa: E402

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


class WorktreeGateTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        tmp = Path(self._tmp.name)
        self.repo = make_repo(tmp)
        gitx.git(self.repo, "checkout", "-q", "-b", "feature")
        self.out = tmp / "gate.md"
        self.stub = tmp / "checks.sh"
        self.set_checks(0)
        old = gate.CHECKS
        gate.CHECKS = self.stub
        self.addCleanup(setattr, gate, "CHECKS", old)

    def set_checks(self, code):
        self.stub.write_text(f"#!/bin/bash\necho stub checks\nexit {code}\n")

    def test_worktree_gate_fails_on_forbidden_path(self):
        commit(self.repo, "assets/palette.lua", "x\n")
        r = gate.gate_worktree(self.repo, self.out)
        self.assertEqual((r.verdict, r.forbidden), ("FAIL", ["assets/palette.lua"]))

    def test_worktree_gate_fails_on_non_ascii_forbidden_path(self):
        commit(self.repo, "assets/golden/caf\u00e9.png", "x\n")
        r = gate.gate_worktree(self.repo, self.out)
        self.assertEqual((r.verdict, r.forbidden), ("FAIL", ["assets/golden/caf\u00e9.png"]))

    def test_worktree_gate_fails_when_the_factory_changes_itself(self):
        commit(self.repo, "factory/bin/board", "x\n")
        self.assertEqual(gate.gate_worktree(self.repo, self.out).forbidden, ["factory/bin/board"])

    def test_worktree_gate_passes_an_ordinary_change(self):
        commit(self.repo, "docs/x.md", "x\n")
        r = gate.gate_worktree(self.repo, self.out)
        self.assertEqual((r.verdict, r.forbidden), ("PASS", []))
        self.assertEqual(gate.read_gate(self.out), r)
        self.assertTrue(self.out.read_text().startswith("GATE: PASS\nHEAD: "))
        self.assertIn("stub checks", self.out.with_suffix(".log").read_text())

    def test_worktree_gate_fails_on_uncommitted_changes(self):
        commit(self.repo, "docs/x.md", "x\n")
        (self.repo / "dirty.txt").write_text("x")
        self.assertEqual(gate.gate_worktree(self.repo, self.out).verdict, "FAIL")

    def test_worktree_gate_fails_when_checks_fail(self):
        commit(self.repo, "docs/x.md", "x\n")
        self.set_checks(1)
        r = gate.gate_worktree(self.repo, self.out)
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
            gate.gate_worktree(self.repo, self.out)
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

    def test_empty_patch_id_round_trips_as_none(self):
        r = gate.gate_worktree(self.repo, self.out)
        self.assertIsNone(r.patch_id)
        self.assertEqual(gate.read_gate(self.out), r)


if __name__ == "__main__":
    unittest.main()
