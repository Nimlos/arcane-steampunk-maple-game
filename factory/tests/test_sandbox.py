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
    """Put a `go` running body first on PATH for the test. exec, so a kill ends it.

    Downloads then run unsandboxed (wrap passes argv through), so the test also runs inside
    the gate's sandbox, where a nested sandbox may not start.
    """
    bin_dir = folder / "fake-bin"
    bin_dir.mkdir()
    go = bin_dir / "go"
    go.write_text(f"#!/bin/sh\n{body}\n")
    go.chmod(0o755)
    for patcher in (mock.patch.dict(os.environ, {"PATH": f"{bin_dir}:{os.environ['PATH']}"}),
                    mock.patch.object(sandbox, "available", return_value=True),
                    mock.patch.object(sandbox, "wrap", lambda argv, profile, params, cwd=None: argv)):
        patcher.start()
        test.addCleanup(patcher.stop)


def slow_go(test: unittest.TestCase, folder: Path, timeout: float = 0.5) -> None:
    """A `go` that never finishes, and a download timeout of timeout seconds."""
    fake_go(test, folder, "exec sleep 30")
    patcher = mock.patch.object(sandbox, "DOWNLOAD_TIMEOUT", timeout)
    patcher.start()
    test.addCleanup(patcher.stop)


SKIP = unittest.skipUnless(sandbox.available(), f"{sandbox.NAME} can't start here (already sandboxed)")


class SandboxTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.worktree = self.root / "wt"
        self.judge = self.root / "judge"
        self.home = self.root / "home"
        for d in (self.worktree, self.judge, self.home, self.root / "vg"):
            d.mkdir()
        (self.worktree / ".git").write_text("gitdir: /real\n")

    def run_boxed(self, argv, profile="checks"):
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, SOCKET=self.root / "vg" / "g.sock",
                           CACHE=self.root / "cache")
        return subprocess.run(sandbox.wrap(argv, profile, p), capture_output=True, text=True)

    @unittest.skipUnless(sys.platform == "darwin", "sandbox-exec is macOS only")
    def test_wrap_builds_sandbox_exec_argv(self):
        argv = sandbox.wrap(["bash", "x.sh"], "checks", {"WORKTREE": "/w", "JUDGE": "/j"})
        self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "checks.sb")])
        self.assertIn("WORKTREE=/w", argv)
        self.assertEqual(argv[-2:], ["bash", "x.sh"])

    @unittest.skipIf(sys.platform == "darwin", "bwrap is Linux only")
    def test_wrap_builds_bwrap_argv(self):
        p = sandbox.params(self.worktree, self.judge, HOME=self.home)
        with mock.patch.object(tempfile, "tempdir", str(self.root)):  # the filter stays unrun
            argv = sandbox.wrap(["bash", "x.sh"], "checks", p, cwd=self.worktree)
        self.assertIn("bwrap", argv)  # behind the shell that hands bwrap the socket filter
        self.assertEqual(argv[-3:], ["--", "bash", "x.sh"])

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
    def test_guest_writes_only_judge_tmp_and_home(self):
        for name in ("tmp", "home"):
            (self.judge / name).mkdir(exist_ok=True)
            r = self.run_boxed(["touch", str(self.judge / name / "x")], "guest")
            self.assertEqual(r.returncode, 0, (name, r.stderr))
        for path in (self.worktree / "a", self.judge / "b", self.judge / "mod" / "c",
                     self.judge / "go-build" / "d", self.judge / "bin" / "e"):
            path.parent.mkdir(exist_ok=True)
            r = self.run_boxed(["touch", str(path)], "guest")
            self.assertNotEqual(r.returncode, 0, path)
            self.assertFalse(path.exists(), path)

    @SKIP
    def test_checks_cannot_write_the_judge_module_cache(self):
        (self.judge / "mod").mkdir()
        r = self.run_boxed(["touch", str(self.judge / "mod" / "planted")])
        self.assertNotEqual(r.returncode, 0)
        self.assertFalse((self.judge / "mod" / "planted").exists())
        r = self.run_boxed(["touch", str(self.judge / "go-build-ok")])  # control
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_download_profile_writes_only_the_cache(self):
        cache = self.root / "cache"
        (cache / "mod").mkdir(parents=True)
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, CACHE=cache)
        ok = subprocess.run(sandbox.wrap(["touch", str(cache / "mod" / "x")], "download", p),
                            capture_output=True, text=True)
        self.assertEqual(ok.returncode, 0, ok.stderr)
        for path in (self.worktree / "x", self.judge / "x", self.root / "x"):
            r = subprocess.run(sandbox.wrap(["touch", str(path)], "download", p),
                               capture_output=True, text=True)
            self.assertNotEqual(r.returncode, 0, path)
            self.assertFalse(path.exists(), path)

    @SKIP
    def test_download_profile_cannot_write_through_a_planted_symlink(self):
        cache, outside = self.root / "cache", self.root / "outside"
        (cache / "mod").mkdir(parents=True)
        outside.mkdir()
        (cache / "mod" / "link").symlink_to(outside)
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, CACHE=cache)

        def write(path):
            return subprocess.run(sandbox.wrap(["sh", "-c", f"echo x > {path}"], "download", p),
                                  capture_output=True, text=True)
        ok = write(cache / "mod" / "ok")  # control
        self.assertEqual(ok.returncode, 0, ok.stderr)
        self.assertNotEqual(write(cache / "mod" / "link" / "f").returncode, 0)
        self.assertFalse((outside / "f").exists())

    @SKIP
    def test_download_profile_cannot_read_credentials(self):
        cache = self.root / "cache"
        cache.mkdir()
        secret = self.home / ".config" / "gh" / "hosts.yml"
        secret.parent.mkdir(parents=True)
        secret.write_text("secret\n")
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, CACHE=cache)
        fine = self.home / "ok.txt"
        fine.write_text("fine\n")
        ok = subprocess.run(sandbox.wrap(["cat", str(fine)], "download", p),
                            capture_output=True, text=True)
        self.assertEqual((ok.returncode, ok.stdout), (0, "fine\n"), ok.stderr)  # control
        r = subprocess.run(sandbox.wrap(["cat", str(secret)], "download", p),
                           capture_output=True, text=True)
        self.assertNotEqual(r.returncode, 0)
        self.assertNotIn("secret", r.stdout)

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
        # macOS denies the connect; Linux gives the sandbox its own empty loopback.
        self.assertRegex(r.stderr, "ermission" if sys.platform == "darwin" else "refused|unreachable")

    @SKIP
    def test_sandboxed_command_cannot_read_credential_folders(self):
        ok = self.home / "ok.txt"
        ok.write_text("fine\n")
        self.assertEqual(self.run_boxed(["cat", str(ok)]).returncode, 0)  # control
        own = ("Library/Application Support/x",) if sys.platform == "darwin" else (
            ".local/share/keyrings/login.keyring",)
        for rel in (".config/gh/hosts.yml", ".aws/credentials", ".claude/x", ".claude.json",
                    ".npmrc", *own):
            path = self.home / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("secret\n")
            r = self.run_boxed(["cat", str(path)])
            self.assertNotEqual(r.returncode, 0, rel)
            self.assertNotIn("secret", r.stdout)

    @SKIP
    @unittest.skipUnless(sys.platform == "darwin", "the Keychain is macOS only")
    def test_sandboxed_command_cannot_reach_the_keychain(self):
        for profile in ("checks", "guest"):
            # find-generic-password exits 44 ("not found") even when securityd is refused, so
            # list-keychains is the check: it fails once the mach lookup is denied.
            r = self.run_boxed(["security", "list-keychains"], profile)
            self.assertNotEqual(r.returncode, 0, profile)
            self.assertNotIn("keychain-db", r.stdout)
            r = self.run_boxed(["security", "find-generic-password", "-s", "nonexistent"], profile)
            self.assertIn("SecKeychainSearchCreateFromAttributes", r.stderr, profile)

    def listen(self, path):
        try:
            srv = socket.socket(socket.AF_UNIX)
        except PermissionError:  # inside the gate's own sandbox, which refuses Unix sockets
            self.skipTest("Unix sockets are refused here (already sandboxed)")
        srv.bind(str(path))
        srv.listen()
        self.addCleanup(srv.close)

    def connect(self, path, profile):
        return self.run_boxed([sys.executable, "-c",
                               f"import socket; socket.socket(socket.AF_UNIX).connect({str(path)!r})"],
                              profile)

    @SKIP
    def test_sandboxed_command_cannot_reach_host_sockets(self):
        (self.root / "run").mkdir()  # outside the guest's own socket folder, root/vg
        path = self.root / "run" / "agent.sock"  # stands in for ssh-agent, D-Bus, X11
        self.listen(path)
        for profile in ("checks", "build", "guest", "download"):
            self.assertNotEqual(self.connect(path, profile).returncode, 0, profile)

    @SKIP
    def test_offline_profiles_cannot_reach_sockets_in_home(self):
        # IBus keeps a D-Bus in ~/.cache/ibus; snaps keep sockets under /var/snap.
        (self.home / ".cache").mkdir()
        path = self.home / ".cache" / "bus.sock"
        self.listen(path)
        for profile in ("checks", "build", "guest"):
            self.assertNotEqual(self.connect(path, profile).returncode, 0, profile)

    @SKIP
    def test_checks_can_still_make_a_socketpair(self):
        r = self.run_boxed([sys.executable, "-c", "import socket; socket.socketpair()"])
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_guest_can_reach_its_socket(self):
        (self.root / "s").mkdir()
        sock = self.root / "s" / "g.sock"
        self.listen(sock)
        p = sandbox.params(self.worktree, self.judge, HOME=self.home, SOCKET=sock)
        code = f"import socket; socket.socket(socket.AF_UNIX).connect({str(sock)!r})"
        r = subprocess.run(sandbox.wrap([sys.executable, "-c", code], "guest", p),
                           capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_writable_folders_made_after_wrap_are_writable(self):
        # capture builds the argv before judge_env creates the folders
        argv = sandbox.wrap(["touch", str(self.judge / "go-build" / "x")], "build",
                            sandbox.params(self.worktree, self.judge, HOME=self.home))
        (self.judge / "go-build").mkdir(exist_ok=True)
        r = subprocess.run(argv, capture_output=True, text=True)
        self.assertEqual(r.returncode, 0, r.stderr)

    @SKIP
    def test_command_starts_in_its_cwd(self):
        p = sandbox.params(self.worktree, self.judge, HOME=self.home)
        r = subprocess.run(sandbox.wrap(["pwd"], "checks", p, cwd=self.worktree), cwd=self.worktree,
                           capture_output=True, text=True)
        self.assertEqual(r.stdout.strip(), str(self.worktree), r.stderr)

    @SKIP
    def test_timeout_kills_processes_inside_the_sandbox(self):
        marker = self.judge / "late"
        argv = sandbox.wrap(["sh", "-c", f"(sleep 2; touch {marker}) & wait"], "checks",
                            sandbox.params(self.worktree, self.judge, HOME=self.home))
        code, _, _ = sandbox.run_bounded(argv, self.worktree, None, 0.5)
        self.assertIsNone(code)
        time.sleep(3)
        self.assertFalse(marker.exists())

    @unittest.skipIf(sys.platform == "darwin", "bwrap is Linux only")
    def test_available_is_false_when_bwrap_cannot_start(self):
        from factorykit import bwrap
        bwrap.available.cache_clear()
        self.addCleanup(bwrap.available.cache_clear)
        with mock.patch.dict(os.environ, {"PATH": str(self.root)}):
            self.assertFalse(sandbox.available())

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
        (self.worktree / ".git").unlink()
        r = self.run_boxed(["sh", "-c", f"echo 'gitdir: /planted' > {self.worktree / '.git'}"])
        self.assertNotEqual(r.returncode, 0)
        self.assertFalse((self.worktree / ".git").exists())

    @SKIP
    def test_build_profile_writes_only_the_judge_build_folders(self):
        for name in ("go-build", "tmp", "home", "bin"):
            (self.judge / name).mkdir(exist_ok=True)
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
        for profile in ("guest", "build", "download"):
            self.assertEqual(block(profile), block("checks"), profile)

    def test_remove_tree_removes_read_only_folders_without_following_links(self):
        keep = self.root / "keep"
        keep.mkdir()
        (keep / "f").write_text("x")
        tree = self.root / "tree"
        (tree / "mod" / "m@v1").mkdir(parents=True)
        (tree / "mod" / "m@v1" / "go.mod").write_text("module m\n")
        (tree / "mod" / "link").symlink_to(keep)
        for d in (tree / "mod" / "m@v1", tree / "mod"):
            d.chmod(0o555)
        sandbox.remove_tree(tree)
        self.assertFalse(tree.exists())
        self.assertTrue((keep / "f").exists())
        self.assertEqual(oct(keep.stat().st_mode & 0o777), oct(0o755))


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

    def test_download_in_runs_each_download_under_the_download_profile(self):
        seen = []
        with mock.patch.object(sandbox, "available", return_value=True), \
                mock.patch.object(sandbox, "run_bounded",
                                  lambda argv, cwd, env, timeout: seen.append((argv, env)) or (0, "", "")):
            code, _ = sandbox.download_in(self.mods[:1], self.cache)
        self.assertEqual(code, 0)
        [(argv, env)] = seen
        self.assertEqual(argv[0], sandbox.NAME)
        if sys.platform == "darwin":
            self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "download.sb")])
            self.assertIn(f"CACHE={self.cache.resolve()}", argv)
        else:
            self.assertIn(["--bind", str(self.cache.resolve()), str(self.cache.resolve())],
                          [argv[i:i + 3] for i in range(len(argv))])
        self.assertEqual(argv[-3:], ["go", "mod", "download"])
        self.assertEqual(env["TMPDIR"], str(self.cache / "tmp"))
        self.assertTrue((self.cache / "tmp").is_dir())

    def test_download_in_refuses_without_a_sandbox(self):
        with mock.patch.object(sandbox, "available", return_value=False), \
                mock.patch.object(sandbox, "run_bounded") as run:
            code, log = sandbox.download_in(self.mods, self.cache)
        self.assertEqual(code, 1)
        self.assertIn(f"{sandbox.NAME} unavailable", log)
        run.assert_not_called()

    def test_download_in_refuses_a_symlinked_cache_folder(self):
        outside = self.root / "outside"
        outside.mkdir()
        for name in ("", "mod", "tmp", "home"):
            with self.subTest(folder=name or "cache"):
                cache = self.root / f"cache-{name or 'root'}"
                if name:
                    cache.mkdir()
                    (cache / name).symlink_to(outside)
                else:
                    cache.symlink_to(outside)
                with mock.patch.object(sandbox, "available", return_value=True), \
                        mock.patch.object(sandbox, "run_bounded") as run:
                    code, log = sandbox.download_in(self.mods, cache)
                self.assertEqual(code, 1)
                self.assertIn("symlink", log)
                run.assert_not_called()
                self.assertEqual(list(outside.iterdir()), [])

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
