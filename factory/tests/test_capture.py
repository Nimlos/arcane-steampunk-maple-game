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


class FakeRuns:
    """Stands in for sandbox.run_bounded, which capture runs every build and host through.

    A call without -scenario is a build and returns `build`. A host call creates a PNG for
    each "snapshot <name>" line of `stdout` in its -out folder and returns (code, stdout,
    stderr), or (None, ...) as a timeout with hang.
    """

    def __init__(self):
        self.calls: list[tuple[list[str], dict]] = []
        self.build = (0, "", "")
        self.code, self.stdout, self.stderr, self.hang, self.pngs = 0, "", "", False, True

    def __call__(self, argv, cwd, env=None, timeout=None, merge=True):
        self.calls.append((list(argv), {"cwd": cwd, "env": env, "timeout": timeout,
                                        "merge": merge}))
        if "-scenario" not in argv:
            return self.build
        out = Path(argv[argv.index("-out") + 1])
        out.mkdir(parents=True, exist_ok=True)
        if self.hang:
            return None, self.stdout, self.stderr
        for line in self.stdout.splitlines() if self.pngs else ():
            (out / f"{line.split()[1]}.png").write_bytes(b"png")
        return self.code, self.stdout, self.stderr

    def hosts(self):
        return [c for c in self.calls if "-scenario" in c[0]]

    def builds(self):
        return [c for c in self.calls if "-scenario" not in c[0]]


class CaptureTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name).resolve()
        self.worktree, self.out, self.judge = self.root / "wt", self.root / "out", self.root / "judge"
        patcher = mock.patch.object(tempfile, "tempdir", str(self.root))  # unrun socket filters
        patcher.start()
        self.addCleanup(patcher.stop)
        self.worktree.mkdir()
        self.judge.mkdir()
        self.runs = FakeRuns()

    def first_line(self):
        return (self.out / "capture.md").read_text().splitlines()[0]

    def text(self):
        return (self.out / "capture.md").read_text()

    def add_game(self, version="v2.10.6", scenarios=("hold-right",)):
        (self.worktree / "go.mod").write_text(GO_MOD.format(version))
        (self.worktree / "scenarios").mkdir(exist_ok=True)
        for name in scenarios:
            (self.worktree / "scenarios" / f"{name}.json").write_text(HOLD_RIGHT)

    def patched(self, download=(0, "ok\n"), available=True):
        """Patch everything capture starts, so no test needs Go, a sandbox, or a window."""
        patches = [
            mock.patch.object(capture.sandbox, "available", return_value=available),
            mock.patch.object(capture.sandbox, "download_modules", return_value=download),
            mock.patch.object(capture, "host_binary", return_value=Path("/factory/host")),
            mock.patch.object(capture.sandbox, "run_bounded", self.runs),
            mock.patch.object(capture, "SOCKET_ROOT", str(self.root)),  # the gate's sandbox denies /tmp
        ]
        for p in patches:
            p.start()
            self.addCleanup(p.stop)
        return self.runs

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
        runs = self.patched(available=False)
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "PASS")
        self.assertEqual(runs.calls, [])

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
        runs = self.patched(available=False)
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn(f"{sandbox.NAME} unavailable", self.text())
        self.assertEqual(runs.calls, [])
        capture.sandbox.download_modules.assert_not_called()

    def test_failed_module_download_fails(self):
        self.add_game()
        self.patched(download=(1, "proxy said no\n"))
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("module download failed (exit 1)", self.text())
        self.assertIn("proxy said no", self.text())
        self.assertEqual(self.runs.calls, [])

    def test_crashed_module_download_fails(self):
        self.add_game()
        self.patched()
        capture.sandbox.download_modules.side_effect = subprocess.CalledProcessError(128, ["git"])
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("module download crashed", self.text())

    def test_guest_builds_sandboxed_with_the_judge_env(self):
        self.add_game()
        runs = self.patched()
        runs.build = (1, "a\nundefined: foo\n", "")
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "secret"}):
            r = capture.capture(self.worktree, self.out, self.judge, build_timeout=99)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("building the guest failed (exit 1)", self.text())
        self.assertIn("undefined: foo", self.text())
        [(argv, kw)] = runs.builds()
        self.assertEqual(kw["timeout"], 99)
        # The build profile can't write the worktree (its .git pointer) or the module cache.
        self.assertIn(sandbox.NAME, argv)
        if sys.platform == "darwin":
            self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "build.sb")])
        self.assertEqual(argv[-7:], ["go", "build", "-tags", "ebitenginevmguest", "-o",
                                     str(self.judge / "bin" / "guest"), "./cmd/game"])
        self.assertEqual((kw["cwd"], kw["env"]["GOPROXY"]), (self.worktree, "off"))
        self.assertEqual(kw["env"]["GOCACHE"], str(self.judge / "go-build"))
        self.assertNotIn("GITHUB_TOKEN", kw["env"])
        self.assertEqual(runs.hosts(), [])

    def test_a_guest_build_that_hangs_fails_with_its_timeout(self):
        self.add_game()
        runs = self.patched()
        runs.build = (None, "compiling\n", "")
        r = capture.capture(self.worktree, self.out, self.judge, build_timeout=120)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("building the guest timed out after 2 minutes", self.text())
        self.assertEqual(runs.hosts(), [])

    def test_the_build_timeout_defaults_to_checks_timeout_minutes(self):
        self.add_game()
        runs = self.patched()
        runs.build = (1, "", "")
        capture.capture(self.worktree, self.out, self.judge)
        [(_, kw)] = runs.builds()
        self.assertEqual(kw["timeout"], capture.config.load()["checks_timeout_minutes"] * 60)

    # Running the scenarios

    def test_sockets_go_in_a_short_folder(self):
        root = Path(capture.SOCKET_ROOT).resolve()
        self.assertEqual(root, Path("/tmp").resolve())
        self.assertLess(len(str(root)), 20)

    def test_only_the_host_gets_the_display(self):
        # Linux's window server needs DISPLAY and XAUTHORITY; the sandboxed guest never sees them.
        self.add_game()
        runs = self.patched()
        runs.stdout = "snapshot start\n"
        with mock.patch.dict(os.environ, {"DISPLAY": ":99", "XAUTHORITY": "/x/auth"}):
            capture.capture(self.worktree, self.out, self.judge)
        argv, kw = runs.hosts()[0]
        self.assertEqual((kw["env"]["DISPLAY"], kw["env"]["XAUTHORITY"]), (":99", "/x/auth"))
        guest_env = [argv[i + 1] for i, a in enumerate(argv) if a == "-env"]
        self.assertFalse([e for e in guest_env if e.startswith(("DISPLAY=", "XAUTHORITY="))])

    def test_each_scenario_runs_the_host_with_a_sandboxed_guest(self):
        self.add_game(scenarios=("hold-right", "jump"))
        runs = self.patched()
        runs.stdout = "snapshot start\nsnapshot moved\n"
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "secret"}):
            r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "PASS", self.text())
        frames = self.out / "hold-right"
        self.assertEqual(r.lines[0], f"PASS hold-right: {frames / 'start.png'}, {frames / 'moved.png'}")
        self.assertTrue(r.lines[1].startswith("PASS jump: "))
        self.assertEqual(len(runs.hosts()), 2)
        argv, kw = runs.hosts()[0]
        sock = Path(argv[argv.index("-sock") + 1])
        self.assertEqual(argv[:3], ["/factory/host", "-scenario",
                                    str(self.worktree / "scenarios" / "hold-right.json")])
        self.assertEqual(argv[argv.index("-out") + 1], str(frames))
        self.assertEqual(sock.parent.parent, self.root)
        self.assertTrue(sock.parent.name.startswith("vg"), sock)
        self.assertFalse(sock.parent.exists())
        guest = argv[argv.index("--") + 1:]
        self.assertEqual(guest[0], sandbox.NAME)
        if sys.platform == "darwin":
            self.assertEqual(guest[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "guest.sb")])
            self.assertIn(f"SOCKET={sock}", guest)
            self.assertIn(f"JUDGE={self.judge}", guest)
            self.assertIn(f"HOME={Path.home().resolve()}", guest)
        else:
            self.assertIn(str(sock.parent), guest)
            self.assertIn(str(self.judge / "tmp"), guest)
        self.assertEqual(guest[-1], str(self.judge / "bin" / "guest"))
        self.assertFalse(kw["merge"])  # stdout carries the snapshot lines
        self.assertNotIn("GITHUB_TOKEN", kw["env"])
        self.assertIn("snapshot start", (frames / "run.log").read_text())

    def test_invalid_scenario_fails_with_the_host_reason(self):
        self.add_game()
        runs = self.patched()
        runs.code, runs.stderr = 2, 'scenario: step 1: unknown gamepad button "Z"\n'
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(r.lines[0], 'FAIL hold-right: scenario: step 1: unknown gamepad button "Z"')
        self.assertIn('    scenario: step 1: unknown gamepad button "Z"', r.lines[1:])

    def test_failed_run_fails_with_its_last_log_line_and_tail(self):
        self.add_game()
        runs = self.patched()
        runs.code, runs.stderr = 1, "guest says hi\npanic: boom\nhost: guest session failed\n"
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.lines[0], "FAIL hold-right: exit 1: host: guest session failed")
        self.assertIn("    panic: boom", r.lines)

    def test_missing_snapshot_png_fails(self):
        self.add_game()
        runs = self.patched()
        runs.stdout, runs.pngs = "snapshot start\n", False
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("start.png", r.lines[0])

    def test_scenarios_beyond_the_cap_fail_without_running(self):
        names = [f"s{i:02}" for i in range(capture.MAX_SCENARIOS + 2)]
        self.add_game(scenarios=names)
        runs = self.patched()
        runs.stdout = "snapshot a\n"
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(len(runs.hosts()), capture.MAX_SCENARIOS)
        for name in names[-2:]:
            self.assertIn(f"FAIL {name}: more than {capture.MAX_SCENARIOS} scenarios; capture "
                          f"runs the first {capture.MAX_SCENARIOS}", r.lines)

    def test_scenarios_share_one_time_budget(self):
        self.add_game(scenarios=("a", "b"))
        runs = self.patched()
        runs.stdout = "snapshot a\n"
        clock = iter([0.0, 0.0, 100.0, 1000.0])  # start, before a, before b, ...
        with mock.patch.object(capture, "CAPTURE_BUDGET", 150.0), \
                mock.patch.object(capture, "_clock", lambda: next(clock)):
            r = capture.capture(self.worktree, self.out, self.judge, timeout=120)
        self.assertEqual([kw["timeout"] for _, kw in runs.hosts()], [120, 50.0])
        self.assertTrue(r.lines[1].startswith("PASS b"), r.lines)

    def test_a_scenario_after_the_budget_ran_out_fails_without_running(self):
        self.add_game(scenarios=("a", "b"))
        runs = self.patched()
        runs.stdout = "snapshot a\n"
        clock = iter([0.0, 0.0, 1000.0])
        with mock.patch.object(capture, "CAPTURE_BUDGET", 150.0), \
                mock.patch.object(capture, "_clock", lambda: next(clock)):
            r = capture.capture(self.worktree, self.out, self.judge, timeout=120)
        self.assertEqual(len(runs.hosts()), 1)
        self.assertEqual(r.lines[1],
                         f"FAIL b: the capture's time budget of {sandbox.minutes(150.0)} ran out")

    def test_the_host_gets_its_own_home_and_the_guest_an_explicit_env(self):
        self.add_game()
        runs = self.patched()
        runs.stdout = "snapshot a\n"
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "secret", "LC_ALL": "C"}):
            capture.capture(self.worktree, self.out, self.judge)
        argv, kw = runs.hosts()[0]
        home, tmp = Path(kw["env"]["HOME"]), Path(kw["env"]["TMPDIR"])
        for folder in (home, tmp):
            self.assertFalse(folder.is_relative_to(self.judge), folder)
            self.assertFalse(folder.exists(), folder)  # removed after the capture
        self.assertNotIn("GITHUB_TOKEN", kw["env"])
        guest_env = [argv[i + 1] for i, a in enumerate(argv[:argv.index("--")]) if a == "-env"]
        self.assertIn(f"HOME={self.judge / 'home'}", guest_env)
        self.assertIn(f"TMPDIR={self.judge / 'tmp'}", guest_env)
        self.assertIn("LC_ALL=C", guest_env)
        self.assertFalse(any(e.startswith(("GITHUB_TOKEN=", "GOCACHE=", "GH_CONFIG_DIR="))
                             for e in guest_env), guest_env)
        self.assertTrue((self.judge / "home").is_dir() and (self.judge / "tmp").is_dir())

    def test_a_scenario_that_times_out_fails(self):
        self.add_game()
        runs = self.patched()
        runs.hang = True
        r = capture.capture(self.worktree, self.out, self.judge, timeout=5)
        self.assertEqual(r.verdict, "FAIL")
        self.assertEqual(r.lines[0], "FAIL hold-right: timed out after 5s")
        self.assertEqual(runs.hosts()[0][1]["timeout"], 5)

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
        self.assertEqual(self.runs.hosts(), [])

    def test_scenario_with_an_unsafe_name_fails_without_running(self):
        self.add_game(scenarios=("bad name",))
        self.patched()
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("name must match", r.lines[0])
        self.assertEqual(self.runs.hosts(), [])

    def test_host_build_failure_fails(self):
        self.add_game()
        self.patched()
        capture.host_binary.side_effect = capture.HostBuildError(
            "building the capture host failed (exit 1)", "bad host")
        r = capture.capture(self.worktree, self.out, self.judge)
        self.assertEqual(r.verdict, "FAIL")
        self.assertIn("building the capture host failed (exit 1)", self.text())
        self.assertIn("bad host", self.text())


class HostBinaryTest(unittest.TestCase):
    def build(self, result):
        runs = FakeRuns()
        runs.build = result
        with tempfile.TemporaryDirectory() as tmp, \
                mock.patch.object(capture.config, "JOBS", Path(tmp)), \
                mock.patch.object(capture.sandbox, "run_bounded", runs), \
                mock.patch.object(capture.os, "replace") as replace:
            try:
                return capture.host_binary(timeout=60), runs, replace, Path(tmp)
            except capture.HostBuildError as e:
                return e, runs, replace, Path(tmp)

    def test_builds_the_factory_host_unsandboxed_into_jobs(self):
        path, runs, replace, jobs = self.build((0, "", ""))
        self.assertEqual(path, jobs / ".capture-host" / "host")
        [(argv, kw)] = runs.calls
        self.assertEqual(argv[:2], ["go", "build"])
        self.assertNotIn(sandbox.NAME, argv)
        self.assertEqual((kw["cwd"], kw["env"], kw["timeout"]), (capture.HOST_SRC, None, 60))
        replace.assert_called_once()

    def test_a_failed_host_build_raises_with_its_log(self):
        err, _, replace, _ = self.build((2, "syntax error\n", ""))
        self.assertEqual((str(err), err.log), ("building the capture host failed (exit 2)",
                                               "syntax error\n"))
        replace.assert_not_called()

    def test_a_host_build_that_hangs_raises_a_timeout(self):
        err, _, replace, _ = self.build((None, "", ""))
        self.assertEqual(str(err), "building the capture host timed out after 1 minute")
        replace.assert_not_called()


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

    def test_a_capture_that_raises_writes_a_fail_and_exits_1(self):
        with tempfile.TemporaryDirectory() as tmp:
            out_dir = Path(tmp) / "out"
            out = io.StringIO()
            with mock.patch.object(capture_bin.capture, "capture",
                                   side_effect=RuntimeError("no window server")), \
                    redirect_stdout(out):
                code = capture_bin.main([tmp, str(out_dir)])
            self.assertEqual((code, out.getvalue()), (1, "CAPTURE: FAIL\n"))
            self.assertIn("capture raised RuntimeError: no window server",
                          (out_dir / "capture.md").read_text())

    def test_sigterm_exits_through_finally_blocks(self):
        with self.assertRaises(SystemExit) as stop:
            capture_bin._on_sigterm(capture_bin.signal.SIGTERM, None)
        self.assertEqual(stop.exception.code, 143)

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
