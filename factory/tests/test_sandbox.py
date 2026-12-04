import socket
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))

from factorykit import sandbox  # noqa: E402
from test_gitx import make_repo  # noqa: E402

SKIP = unittest.skipUnless(sandbox.available(), "sandbox-exec can't start here (already sandboxed)")


class SandboxTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.worktree = self.root / "wt"
        self.judge = self.root / "judge"
        self.home = self.root / "home"
        for d in (self.worktree, self.judge, self.home):
            d.mkdir()

    def run_boxed(self, argv, profile="checks"):
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, SOCKET=self.root / "s")
        return subprocess.run(sandbox.wrap(argv, profile, p), capture_output=True, text=True)

    def test_wrap_builds_sandbox_exec_argv(self):
        argv = sandbox.wrap(["bash", "x.sh"], "checks", {"WORKTREE": "/w", "JUDGE": "/j"})
        self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "checks.sb")])
        self.assertIn("WORKTREE=/w", argv)
        self.assertEqual(argv[-2:], ["bash", "x.sh"])

    def test_params_resolve_symlinks(self):
        p = sandbox.params(Path("/tmp"), Path("/tmp"))
        self.assertEqual(p["WORKTREE"], str(Path("/tmp").resolve()))

    def test_judge_env_points_go_at_the_judge_cache(self):
        base = {"GITHUB_TOKEN": "t", "ANTHROPIC_API_KEY": "k", "AWS_SECRET_ACCESS_KEY": "s",
                "PATH": "/bin", "LC_ALL": "C", "HOME": "/real"}
        env = sandbox.judge_env(base, self.judge)
        self.assertEqual(env["GOCACHE"], str(self.judge / "go-build"))
        self.assertEqual((env["GOPROXY"], env["GOFLAGS"], env["GOTOOLCHAIN"]), ("off", "-count=1", "local"))
        for name in ("GITHUB_TOKEN", "ANTHROPIC_API_KEY", "AWS_SECRET_ACCESS_KEY"):
            self.assertNotIn(name, env)
        self.assertEqual((env["PATH"], env["LC_ALL"]), ("/bin", "C"))
        self.assertEqual(env["HOME"], str(self.judge / "home"))
        self.assertEqual((env["GOWORK"], env["GIT_CONFIG_GLOBAL"]), ("off", "/dev/null"))
        self.assertFalse(Path(env["GH_CONFIG_DIR"]).exists())
        self.assertTrue((self.judge / "tmp").is_dir())

    @SKIP
    def test_sandboxed_command_can_write_worktree_and_judge(self):
        r = self.run_boxed(["touch", str(self.worktree / "a"), str(self.judge / "b")])
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_sandboxed_command_cannot_write_elsewhere(self):
        other = self.root / "other"
        other.mkdir()
        r = self.run_boxed(["touch", str(other / "x")])
        self.assertNotEqual(r.returncode, 0)
        self.assertFalse((other / "x").exists())

    @SKIP
    def test_guest_can_write_judge_but_not_worktree(self):
        r = self.run_boxed(["touch", str(self.worktree / "a")], "guest")
        self.assertNotEqual(r.returncode, 0)
        r = self.run_boxed(["touch", str(self.judge / "b")], "guest")
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_sandboxed_command_has_no_network(self):
        server = socket.socket()
        self.addCleanup(server.close)
        server.bind(("127.0.0.1", 0))
        server.listen()
        code = ("import socket; socket.create_connection(('127.0.0.1', %d), 3)"
                % server.getsockname()[1])
        self.assertEqual(subprocess.run(["python3", "-c", code]).returncode, 0)  # control
        r = self.run_boxed(["python3", "-c", code])
        self.assertNotEqual(r.returncode, 0)
        self.assertIn("ermission", r.stderr)

    @SKIP
    def test_sandboxed_command_cannot_read_credential_folders(self):
        ok = self.home / "ok.txt"
        ok.write_text("fine\n")
        self.assertEqual(self.run_boxed(["cat", str(ok)]).returncode, 0)  # control
        for rel in (".config/gh/hosts.yml", ".aws/credentials", ".claude/x", ".claude.json",
                    ".npmrc", "Library/Application Support/x"):
            path = self.home / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("secret\n")
            r = self.run_boxed(["cat", str(path)])
            self.assertNotEqual(r.returncode, 0, rel)
            self.assertNotIn("secret", r.stdout)

    @SKIP
    def test_sandboxed_command_cannot_reach_the_keychain(self):
        for profile in ("checks", "guest"):
            # find-generic-password exits 44 ("not found") even when securityd is refused, so
            # list-keychains is the check: it fails once the mach lookup is denied.
            r = self.run_boxed(["security", "list-keychains"], profile)
            self.assertNotEqual(r.returncode, 0, profile)
            self.assertNotIn("keychain-db", r.stdout)
            r = self.run_boxed(["security", "find-generic-password", "-s", "nonexistent"], profile)
            self.assertIn("SecKeychainSearchCreateFromAttributes", r.stderr, profile)

    def test_go_modules_finds_untracked_modules(self):
        repo = make_repo(self.root)
        (repo / "a").mkdir()
        (repo / "a" / "go.mod").write_text("module a\n")
        self.assertEqual(sandbox.go_modules(repo), [repo / "a"])


if __name__ == "__main__":
    unittest.main()
