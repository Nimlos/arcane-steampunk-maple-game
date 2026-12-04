import importlib.machinery
import importlib.util
import io
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import unittest
import zlib
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import capture, sandbox  # noqa: E402

FIXTURE = Path(__file__).resolve().parent / "fixtures" / "capture-game"
GO_MOD = "module x\n\ngo 1.27.0\n\nrequire github.com/hajimehoshi/ebiten/v2 {}\n"
HOLD_RIGHT = '{"screen": [320, 180], "steps": [{"advance": 1}, {"snapshot": "a"}]}'

BIN = Path(__file__).resolve().parents[1] / "bin" / "capture"
_loader = importlib.machinery.SourceFileLoader("factory_capture_bin", str(BIN))
_spec = importlib.util.spec_from_loader("factory_capture_bin", _loader)
capture_bin = importlib.util.module_from_spec(_spec)
_loader.exec_module(capture_bin)


class Done:
    """A finished subprocess.run."""

    def __init__(self, returncode=0, stdout=""):
        self.returncode, self.stdout = returncode, stdout


class FakeHost:
    """Stands in for subprocess.Popen of the capture host.

    It writes `stdout` and `stderr` to the files it is given, creates a PNG for each
    "snapshot <name>" line in the -out folder, and exits with `code`. With hang, its
    first wait raises TimeoutExpired.
    """

    calls = []
    code, stdout, stderr, hang, pngs = 0, "", "", False, True

    def __init__(self, argv, **kw):
        FakeHost.calls.append((argv, kw))
        self.pid = 4242
        out = Path(argv[argv.index("-out") + 1])
        out.mkdir(parents=True, exist_ok=True)
        for line in self.stdout.splitlines() if self.pngs else ():
            (out / f"{line.split()[1]}.png").write_bytes(b"png")
        kw["stdout"].write(self.stdout.encode())
        kw["stderr"].write(self.stderr.encode())
        self.waits = 0

    def wait(self, timeout=None):
        self.waits += 1
        if self.hang and self.waits == 1:
            raise subprocess.TimeoutExpired("host", timeout)
        return -9 if self.hang else self.code


class CaptureTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.worktree, self.out, self.judge = self.root / "wt", self.root / "out", self.root / "judge"
        self.worktree.mkdir()
        self.judge.mkdir()
        FakeHost.calls = []
        FakeHost.code, FakeHost.stdout, FakeHost.stderr = 0, "", ""
        FakeHost.hang, FakeHost.pngs = False, True

    def first_line(self):
        return (self.out / "capture.md").read_text().splitlines()[0]

    def text(self):
        return (self.out / "capture.md").read_text()

    def add_game(self, version="v2.10.6", scenarios=("hold-right",)):
        (self.worktree / "go.mod").write_text(GO_MOD.format(version))
        (self.worktree / "scenarios").mkdir(exist_ok=True)
        for name in scenarios:
            (self.worktree / "scenarios" / f"{name}.json").write_text(HOLD_RIGHT)

    def patched(self, run=None, download=(0, "ok\n"), available=True):
        """Patch everything capture starts, so no test needs Go, a sandbox, or a window."""
        run = run or mock.Mock(return_value=Done())
        patches = [
            mock.patch.object(capture.sandbox, "available", return_value=available),
            mock.patch.object(capture.sandbox, "download_modules", return_value=download),
            mock.patch.object(capture, "host_binary", return_value=Path("/factory/host")),
            mock.patch.object(capture.subprocess, "run", run),
            mock.patch.object(capture.subprocess, "Popen", FakeHost),
            mock.patch.object(capture.os, "killpg"),
            mock.patch.object(capture, "SOCKET_ROOT", str(self.root)),  # the gate's sandbox denies /tmp
        ]
        for p in patches:
            p.start()
            self.addCleanup(p.stop)
        return run

    # ebiten_version

    def test_ebiten_version_reads_indirect_requires(self):
        self.assertEqual(capture.ebiten_version(
            "require (\n\tgithub.com/hajimehoshi/ebiten/v2 v2.10.6 // indirect\n)"), "v2.10.6")

    def test_ebiten_version_reads_a_single_require_line(self):
        self.assertEqual(capture.ebiten_version(GO_MOD.format("v2.9.10")), "v2.9.10")

    def test_ebiten_version_ignores_replace_and_other_modules(self):
        go_mod = ("module x\n\nrequire github.com/hajimehoshi/ebiten v1.12.0\n"
                  "replace github.com/hajimehoshi/ebiten/v2 v2.10.6 => ../fork\n")
        self.assertIsNone(capture.ebiten_version(go_mod))

    def test_ebiten_version_reads_the_host_go_mod(self):
        host = (capture.HOST_SRC / "go.mod").read_text()
        self.assertEqual(capture.ebiten_version(host), "v2.10.6")

    # Steps before the guest runs

    def test_no_scenarios_passes(self):
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual((r.verdict, self.first_line()), ("PASS", "CAPTURE: PASS"))
        self.assertIn("no scenarios", (self.out / "capture.md").read_text())

    def test_no_scenarios_passes_without_a_sandbox(self):
        run = self.patched(available=False)
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "PASS")
        run.assert_not_called()

    def test_scenarios_without_go_mod_fail(self):
        self.add_game()
        (self.worktree / "go.mod").unlink()
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual((r.verdict, self.first_line()), ("FAIL", "CAPTURE: FAIL"))
        self.assertIn("go.mod", r.lines[0])

    def test_version_mismatch_fails(self):
        self.add_game(version="v2.9.10")
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("Ebitengine v2.9.10 in go.mod; the capture host has v2.10.6", self.text())

    def test_go_mod_without_ebitengine_fails(self):
        self.add_game()
        (self.worktree / "go.mod").write_text("module x\n\ngo 1.27.0\n")
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("in go.mod; the capture host has v2.10.6", self.text())

    def test_out_dir_is_emptied_first(self):
        (self.out / "old").mkdir(parents=True)
        (self.out / "old" / "x.png").write_text("stale")
        capture.capture(self.worktree, self.out, self.judge)
        self.assertFalse((self.out / "old").exists())

    def test_symlinked_out_dir_is_replaced_not_followed(self):
        target = self.root / "elsewhere"
        target.mkdir()
        (target / "keep.txt").write_text("keep")
        self.out.symlink_to(target)
        capture.capture(self.worktree, self.out, self.judge)
        self.assertTrue((target / "keep.txt").exists())
        self.assertFalse(self.out.is_symlink())

    def test_without_a_sandbox_scenarios_fail_and_nothing_runs(self):
        self.add_game()
        run = self.patched(available=False)
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("sandbox-exec unavailable", self.text())
        run.assert_not_called()
        capture.sandbox.download_modules.assert_not_called()
        self.assertEqual(FakeHost.calls, [])

    def test_failed_module_download_fails(self):
        self.add_game()
        self.patched(download=(1, "proxy said no\n"))
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("module download failed (exit 1)", self.text())
        self.assertIn("proxy said no", self.text())
        self.assertEqual(FakeHost.calls, [])

    def test_crashed_module_download_fails(self):
        self.add_game()
        self.patched()
        capture.sandbox.download_modules.side_effect = subprocess.CalledProcessError(128, ["git"])
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("module download crashed", self.text())

    def test_guest_builds_sandboxed_with_the_judge_env(self):
        self.add_game()
        run = self.patched(run=mock.Mock(return_value=Done(1, "a\nundefined: foo\n")))
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "secret"}):
            r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("building the guest failed (exit 1)", self.text())
        self.assertIn("undefined: foo", self.text())
        argv, kw = run.call_args.args[0], run.call_args.kwargs
        # The build profile can't write the worktree (its .git pointer) or the module cache.
        self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "build.sb")])
        self.assertEqual(argv[-7:], ["go", "build", "-tags", "ebitenginevmguest", "-o",
                                     str(self.judge / "bin" / "guest"), "./cmd/game"])
        self.assertEqual((kw["cwd"], kw["env"]["GOPROXY"]), (self.worktree, "off"))
        self.assertEqual(kw["env"]["GOCACHE"], str(self.judge / "go-build"))
        self.assertNotIn("GITHUB_TOKEN", kw["env"])
        self.assertEqual(FakeHost.calls, [])

    # Running the scenarios

    def test_sockets_go_in_a_short_folder(self):
        self.assertEqual(Path(capture.SOCKET_ROOT).resolve(), Path("/private/tmp"))

    def test_each_scenario_runs_the_host_with_a_sandboxed_guest(self):
        self.add_game(scenarios=("hold-right", "jump"))
        self.patched()
        FakeHost.stdout = "snapshot start\nsnapshot moved\n"
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "secret"}):
            r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "PASS", self.text())
        frames = self.out / "hold-right"
        self.assertEqual(r.lines[0], f"PASS hold-right: {frames / 'start.png'}, {frames / 'moved.png'}")
        self.assertTrue(r.lines[1].startswith("PASS jump: "))
        self.assertEqual(len(FakeHost.calls), 2)
        argv, kw = FakeHost.calls[0]
        sock = Path(argv[argv.index("-sock") + 1])
        self.assertEqual(argv[:3], ["/factory/host", "-scenario",
                                    str(self.worktree / "scenarios" / "hold-right.json")])
        self.assertEqual(argv[argv.index("-out") + 1], str(frames))
        self.assertEqual(sock.parent.parent, self.root)
        self.assertTrue(sock.parent.name.startswith("vg"), sock)
        self.assertFalse(sock.parent.exists())
        guest = argv[argv.index("--") + 1:]
        self.assertEqual(guest[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "guest.sb")])
        self.assertIn(f"SOCKET={sock}", guest)
        self.assertIn(f"JUDGE={self.judge}", guest)
        self.assertIn(f"HOME={Path.home().resolve()}", guest)
        self.assertEqual(guest[-1], str(self.judge / "bin" / "guest"))
        self.assertTrue(kw["start_new_session"])
        self.assertNotIn("GITHUB_TOKEN", kw["env"])
        self.assertIn("snapshot start", (frames / "run.log").read_text())
        capture.os.killpg.assert_called_with(4242, mock.ANY)

    def test_invalid_scenario_fails_with_the_host_reason(self):
        self.add_game()
        self.patched()
        FakeHost.code, FakeHost.stderr = 2, 'scenario: step 1: unknown gamepad button "Z"\n'
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(r.lines[0], 'FAIL hold-right: scenario: step 1: unknown gamepad button "Z"')
        self.assertIn('    scenario: step 1: unknown gamepad button "Z"', r.lines[1:])

    def test_failed_run_fails_with_its_last_log_line_and_tail(self):
        self.add_game()
        self.patched()
        FakeHost.code, FakeHost.stderr = 1, "guest says hi\npanic: boom\nhost: guest session failed\n"
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.lines[0], "FAIL hold-right: exit 1: host: guest session failed")
        self.assertIn("    panic: boom", r.lines)

    def test_missing_snapshot_png_fails(self):
        self.add_game()
        self.patched()
        FakeHost.stdout, FakeHost.pngs = "snapshot start\n", False
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("start.png", r.lines[0])

    def test_timeout_kills_the_process_group(self):
        self.add_game()
        self.patched()
        FakeHost.hang = True
        r = capture.capture(self.worktree, self.out, self.judge, timeout=5)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(r.lines[0], "FAIL hold-right: timed out after 5s")
        capture.os.killpg.assert_called_with(4242, capture.signal.SIGKILL)

    def test_symlinked_scenario_fails_without_running(self):
        self.add_game(scenarios=())
        secret = self.root / "secret.json"
        secret.write_text(HOLD_RIGHT)
        (self.worktree / "scenarios" / "leak.json").symlink_to(secret)
        self.patched()
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("FAIL leak: ", r.lines[0])
        self.assertIn("symlink", r.lines[0])
        self.assertEqual(FakeHost.calls, [])

    def test_scenario_with_an_unsafe_name_fails_without_running(self):
        self.add_game(scenarios=("bad name",))
        self.patched()
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("name must match", r.lines[0])
        self.assertEqual(FakeHost.calls, [])

    def test_host_build_failure_fails(self):
        self.add_game()
        self.patched()
        capture.host_binary.side_effect = subprocess.CalledProcessError(1, ["go"], output="bad host")
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("building the capture host failed", self.text())


class HostBinaryTest(unittest.TestCase):
    def test_builds_the_factory_host_unsandboxed_into_jobs(self):
        with tempfile.TemporaryDirectory() as tmp, \
                mock.patch.object(capture.config, "JOBS", Path(tmp)), \
                mock.patch.object(capture.subprocess, "run", return_value=Done()) as run, \
                mock.patch.object(capture.os, "replace") as replace:
            path = capture.host_binary()
            self.assertEqual(path, Path(tmp) / ".capture-host" / "host")
        argv, kw = run.call_args.args[0], run.call_args.kwargs
        self.assertEqual(argv[:2], ["go", "build"])
        self.assertNotIn("sandbox-exec", argv)
        self.assertEqual(kw["cwd"], capture.HOST_SRC)
        self.assertNotIn("env", kw)
        replace.assert_called_once()


class CaptureBinTest(unittest.TestCase):
    def run_bin(self, verdict, argv):
        out = io.StringIO()
        seen = {}

        def fake(worktree, out_dir, judge):
            seen["judge"] = Path(judge)
            (Path(judge) / "mod" / "m").mkdir(parents=True)
            (Path(judge) / "mod" / "m").chmod(0o555)  # module cache folders are read-only
            Path(out_dir).mkdir(parents=True, exist_ok=True)
            (Path(out_dir) / "capture.md").write_text(f"CAPTURE: {verdict}\nline\n")
            return capture.CaptureResult(verdict, ["line"])

        with mock.patch.object(capture_bin.capture, "capture", side_effect=fake), redirect_stdout(out):
            code = capture_bin.main(argv)
        return code, out.getvalue(), seen["judge"]

    def test_prints_the_first_line_and_exits_by_verdict(self):
        with tempfile.TemporaryDirectory() as tmp:
            code, out, judge = self.run_bin("FAIL", [tmp, str(Path(tmp) / "out")])
            self.assertEqual((code, out), (1, "CAPTURE: FAIL\n"))
            self.assertFalse(judge.exists())
            code, out, _ = self.run_bin("PASS", [tmp, str(Path(tmp) / "out2")])
            self.assertEqual((code, out), (0, "CAPTURE: PASS\n"))

    def test_keeps_a_given_judge_folder(self):
        with tempfile.TemporaryDirectory() as tmp:
            judge = Path(tmp) / "judge"
            judge.mkdir()
            _, _, seen = self.run_bin("PASS", [tmp, str(Path(tmp) / "out"), "--judge", str(judge)])
            self.assertEqual(seen, judge)
            self.assertTrue(judge.exists())
            (judge / "mod" / "m").chmod(0o755)


def read_png(path):
    """(width, height, rows of RGB tuples) of an 8-bit, non-interlaced RGB or RGBA PNG."""
    data = Path(path).read_bytes()
    assert data[:8] == b"\x89PNG\r\n\x1a\n"
    pos, idat = 8, b""
    while pos < len(data):
        n, kind = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype, _, _, interlace = struct.unpack(">IIBBBBB", body)
            assert depth == 8 and ctype in (2, 6) and not interlace, (depth, ctype, interlace)
        elif kind == b"IDAT":
            idat += body
        pos += 12 + n
    bpp = 3 if ctype == 2 else 4
    raw, stride, prev, rows = zlib.decompress(idat), w * bpp, bytearray(w * bpp), []
    for y in range(h):
        f, line = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b, c = prev[i], prev[i - bpp] if i >= bpp else 0
            if f == 1:
                line[i] = (line[i] + a) & 255
            elif f == 2:
                line[i] = (line[i] + b) & 255
            elif f == 3:
                line[i] = (line[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append([tuple(line[x * bpp:x * bpp + 3]) for x in range(w)])
        prev = line
    return w, h, rows


def first_white_x(path):
    _, _, rows = read_png(path)
    xs = [x for row in rows for x, px in enumerate(row) if min(px) > 200]
    return min(xs) if xs else None


@unittest.skipUnless(os.environ.get("FACTORY_CAPTURE_E2E") == "1",
                     "needs a window server; set FACTORY_CAPTURE_E2E=1")
class CaptureEndToEndTest(unittest.TestCase):
    """Builds the host and the fixture game and runs them for real. Needs a window server."""

    @classmethod
    def setUpClass(cls):
        cls._tmp = tempfile.TemporaryDirectory()
        cls.root = Path(cls._tmp.name).resolve()
        cls.judge = cls.root / "judge"  # shared, so Ebitengine builds once
        cls.judge.mkdir()

    @classmethod
    def tearDownClass(cls):
        for folder, dirs, _ in os.walk(cls.root):
            for d in dirs:
                p = Path(folder) / d
                if not p.is_symlink():
                    p.chmod(0o755)
        cls._tmp.cleanup()

    def setUp(self):
        self.worktree = Path(tempfile.mkdtemp(dir=self.root)) / "wt"
        shutil.copytree(FIXTURE, self.worktree)
        subprocess.run(["git", "init", "-q"], cwd=self.worktree, check=True)
        self.out = self.worktree.parent / "out"

    def test_fixture_frames_show_the_square_moving(self):
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "PASS", (self.out / "capture.md").read_text())
        start, moved = self.out / "hold-right" / "start.png", self.out / "hold-right" / "moved.png"
        self.assertTrue(start.is_file() and moved.is_file())
        sx, mx = first_white_x(start), first_white_x(moved)
        self.assertIsNotNone(sx)
        self.assertGreater(mx, sx)
        if os.environ.get("FACTORY_CAPTURE_KEEP"):
            keep = Path(os.environ["FACTORY_CAPTURE_KEEP"])
            keep.mkdir(parents=True, exist_ok=True)
            shutil.copy(start, keep / "start.png")
            shutil.copy(moved, keep / "moved.png")

    def test_invalid_scenario_fails_only_that_scenario(self):
        (self.worktree / "scenarios" / "bad.json").write_text(
            '{"screen": [320, 180], "steps": [{"press": "gamepad:Z"}, {"snapshot": "x"}]}')
        r = capture.capture(self.worktree, self.out, self.judge)
        text = (self.out / "capture.md").read_text()
        self.assertEqual(r.verdict, "FAIL", text)
        self.assertIn("FAIL bad: scenario: ", text)
        self.assertIn("unknown gamepad button", text)
        self.assertIn("PASS hold-right: ", text)

    def test_guest_that_never_connects_times_out(self):
        (self.worktree / "cmd" / "game" / "main.go").write_text(
            "package main\n\nimport (\n\t\"time\"\n\n\t\"github.com/hajimehoshi/ebiten/v2\"\n)\n\n"
            "type g struct{}\n\n"
            "func (g) Update() error              { return nil }\n"
            "func (g) Draw(*ebiten.Image)         {}\n"
            "func (g) Layout(int, int) (int, int) { return 320, 180 }\n\n"
            "func main() {\n\ttime.Sleep(time.Hour)\n\t_ = ebiten.RunGame(g{})\n}\n")
        r = capture.capture(self.worktree, self.out, self.judge, timeout=5)
        text = (self.out / "capture.md").read_text()
        self.assertEqual(r.verdict, "FAIL", text)
        self.assertIn("timed out", text)
        left = subprocess.run(["pgrep", "-f", str(self.judge / "bin" / "guest")],
                              capture_output=True, text=True)
        self.assertEqual(left.stdout, "")


if __name__ == "__main__":
    unittest.main()
