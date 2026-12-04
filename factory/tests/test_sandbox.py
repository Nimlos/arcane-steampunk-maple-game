import os
import signal
import socket
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
sys.path.insert(0, str(Path(__file__).resolve().parent))

from factorykit import sandbox  # noqa: E402
from test_gitx import make_repo  # noqa: E402

def fake_go(test: unittest.TestCase, folder: Path, body: str) -> None:
    """Put a `go` running body first on PATH for the test. exec, so a kill ends it."""
    bin_dir = folder / "fake-bin"
    bin_dir.mkdir()
    go = bin_dir / "go"
    go.write_text(f"#!/bin/sh\n{body}\n")
    go.chmod(0o755)
    patcher = mock.patch.dict(os.environ, {"PATH": f"{bin_dir}:{os.environ['PATH']}"})
    patcher.start()
    test.addCleanup(patcher.stop)


def slow_go(test: unittest.TestCase, folder: Path, timeout: float = 0.5) -> None:
    """A `go` that never finishes, and a download timeout of timeout seconds."""
    fake_go(test, folder, "exec sleep 30")
    patcher = mock.patch.object(sandbox, "DOWNLOAD_TIMEOUT", timeout)
    patcher.start()
    test.addCleanup(patcher.stop)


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

    def test_go_modules_runs_no_fsmonitor(self):
        repo = make_repo(self.root)
        marker = self.root / "ran"
        script = self.root / "fsmonitor"
        script.write_text(f"#!/bin/sh\ntouch {marker}\n")
        script.chmod(0o755)
        subprocess.run(["git", "config", "core.fsmonitor", str(script)], cwd=repo, check=True)
        sandbox.go_modules(repo)
        self.assertFalse(marker.exists())

    @SKIP
    def test_checks_cannot_write_the_worktree_git_pointer(self):
        pointer = self.worktree / ".git"
        pointer.write_text("gitdir: /real\n")
        r = self.run_boxed(["sh", "-c", f"echo 'gitdir: /planted' > {pointer}"])
        self.assertNotEqual(r.returncode, 0)
        r = self.run_boxed(["rm", "-f", str(pointer)])
        self.assertNotEqual(r.returncode, 0)
        self.assertEqual(pointer.read_text(), "gitdir: /real\n")
        r = self.run_boxed(["touch", str(self.worktree / "ok")])  # control
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_checks_cannot_create_a_worktree_git_pointer(self):
        r = self.run_boxed(["sh", "-c", f"echo 'gitdir: /planted' > {self.worktree / '.git'}"])
        self.assertNotEqual(r.returncode, 0)
        self.assertFalse((self.worktree / ".git").exists())

    @SKIP
    def test_build_profile_writes_only_the_judge_build_folders(self):
        for name in ("go-build", "tmp", "home", "bin"):
            (self.judge / name).mkdir()
            r = self.run_boxed(["touch", str(self.judge / name / "x")], "build")
            self.assertEqual(r.returncode, 0, (name, r.stderr))
        for path in (self.worktree / "x", self.judge / "x", self.judge / "mod" / "x"):
            path.parent.mkdir(exist_ok=True)
            r = self.run_boxed(["touch", str(path)], "build")
            self.assertNotEqual(r.returncode, 0, path)
            self.assertFalse(path.exists(), path)

    def test_every_profile_denies_the_same_credential_reads(self):
        def block(profile):
            text = (sandbox.PROFILES / f"{profile}.sb").read_text()
            start = text.index("(deny mach-lookup")
            return text[start:text.index("(deny file-write*)")]
        for profile in ("guest", "build"):
            self.assertEqual(block(profile), block("checks"), profile)


def wait_gone(pid: int, seconds: float = 3.0) -> bool:
    """True once no process has pid (launchd reaps orphans), polling up to seconds."""
    deadline = time.monotonic() + seconds
    while time.monotonic() < deadline:
        try:
            os.kill(pid, 0)
        except ProcessLookupError:
            return True
        time.sleep(0.05)
    return False


class RunBoundedTest(unittest.TestCase):
    """run_bounded: its own process group, output in files, a timeout, and a group kill."""

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.pidfile = self.root / "child.pid"

    def sleeper(self, then: str) -> list[str]:
        """sh that starts a background sleeper holding stdout, records its pid, then runs then."""
        return ["sh", "-c", f"sleep 300 & echo $! > {self.pidfile}; {then}"]

    def child(self) -> int:
        return int(self.pidfile.read_text())

    def test_a_background_child_holding_stdout_neither_hangs_nor_survives(self):
        start = time.monotonic()
        code, out, err = sandbox.run_bounded(self.sleeper("echo done"), self.root, None, 30)
        self.assertLess(time.monotonic() - start, 10)
        self.assertEqual((code, out, err), (0, "done\n", ""))
        self.assertTrue(wait_gone(self.child()))

    def test_a_timeout_kills_the_whole_group(self):
        code, out, _ = sandbox.run_bounded(self.sleeper("echo started; sleep 300"), self.root,
                                           None, 0.5)
        self.assertIsNone(code)
        # sh may report its killed child before it dies itself: only the start is certain.
        self.assertTrue(out.startswith("started\n"), out)
        self.assertTrue(wait_gone(self.child()))

    def test_an_interrupt_kills_the_group_and_propagates(self):
        def interrupt(signum, frame):
            raise KeyboardInterrupt
        old = signal.signal(signal.SIGALRM, interrupt)
        self.addCleanup(signal.signal, signal.SIGALRM, old)
        try:
            signal.setitimer(signal.ITIMER_REAL, 0.5)
            with self.assertRaises(KeyboardInterrupt):
                sandbox.run_bounded(self.sleeper("sleep 300"), self.root, None, 30)
        finally:
            signal.setitimer(signal.ITIMER_REAL, 0)
        self.assertTrue(wait_gone(self.child()))

    def test_streams_are_merged_unless_asked_apart(self):
        argv = ["sh", "-c", "echo out; echo err >&2; exit 3"]
        self.assertEqual(sandbox.run_bounded(argv, self.root, None, 10), (3, "out\nerr\n", ""))
        self.assertEqual(sandbox.run_bounded(argv, self.root, None, 10, merge=False),
                         (3, "out\n", "err\n"))

    def test_minutes_reads_naturally(self):
        self.assertEqual(sandbox.minutes(60), "1 minute")
        self.assertEqual(sandbox.minutes(1200), "20 minutes")
        self.assertEqual(sandbox.minutes(30), "0.5 minutes")


class DownloadTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.cache = self.root / "cache"
        self.mods = [self.root / "a", self.root / "b"]
        for m in self.mods:
            m.mkdir()

    def test_download_in_runs_go_mod_download_in_each_module_into_the_cache(self):
        fake_go(self, self.root, 'echo "$PWD $GOMODCACHE $GOPROXY $GOFLAGS $*"')
        code, log = sandbox.download_in(self.mods, self.cache, goflags="-x")
        self.assertEqual(code, 0)
        for m in self.mods:
            self.assertIn(f"{m} {self.cache / 'mod'} https://proxy.golang.org -x mod download",
                          log)

    def test_a_hung_download_kills_its_whole_group(self):
        pidfile = self.root / "child.pid"
        fake_go(self, self.root, f"sleep 300 & echo $! > {pidfile}; exec sleep 300")
        code, _ = sandbox.download_in(self.mods[:1], self.cache, timeout=0.5)
        self.assertEqual(code, 124)
        self.assertTrue(wait_gone(int(pidfile.read_text())))

    def test_a_download_that_hangs_is_killed_and_stops_the_rest(self):
        slow_go(self, self.root)
        code, log = sandbox.download_in(self.mods, self.cache)
        self.assertEqual(code, 124)
        self.assertIn(f"== {self.mods[0]}\n", log)
        self.assertIn("go mod download timed out after 0.5s", log)
        self.assertNotIn(str(self.mods[1]), log)

    def test_explicit_timeout_wins(self):
        fake_go(self, self.root, "exec sleep 30")
        code, log = sandbox.download_in(self.mods[:1], self.cache, timeout=0.2)
        self.assertEqual(code, 124)
        self.assertIn("timed out after 0.2s", log)

    def test_download_modules_downloads_the_worktree_modules(self):
        with mock.patch.object(sandbox, "go_modules", return_value=self.mods), \
             mock.patch.object(sandbox, "download_in", return_value=(0, "")) as dl:
            sandbox.download_modules(self.root, self.cache, goflags="-y", timeout=5)
        dl.assert_called_once_with(self.mods, self.cache, "-y", 5)


if __name__ == "__main__":
    unittest.main()
