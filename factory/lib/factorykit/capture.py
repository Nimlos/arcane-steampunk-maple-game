"""Capture: replay a branch's committed scenarios against its game and save the frames.

The host (factory/capture) is factory code: it is built from this checkout, unsandboxed, and
runs with a hidden window, its own temporary HOME and TMPDIR, and an allow-listed env. The
guest is the branch's cmd/game, built with -tags ebitenginevmguest under the "build"
profile and run under the "guest" profile with an env the host is given explicitly, so
worker-written code never gets the network, credentials, or writes outside its judge/home
and judge/tmp.

At most MAX_SCENARIOS scenarios run, and all of them share CAPTURE_BUDGET seconds.

capture() writes <out_dir>/capture.md: "CAPTURE: PASS" or "CAPTURE: FAIL", then one line per
scenario, "PASS <stem>: <png paths>" or "FAIL <stem>: <reason>" with the log tail indented
under it. Each scenario's frames and run.log are in <out_dir>/<stem>/.
"""
import os
import re
import shutil
import subprocess
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path

from . import config, gitx, sandbox
from .scenario_check import MAX_SCENARIOS

HOST_SRC = config.FACTORY / "capture"
EBITEN = "github.com/hajimehoshi/ebiten/v2"
TAIL = 40
# macOS caps a Unix socket path at about 104 bytes, so each socket gets a short folder here.
SOCKET_ROOT = "/tmp"
HOST_DISPLAY = ("DISPLAY", "XAUTHORITY")  # the host only, never the guest
_STEM = re.compile(r"^[A-Za-z0-9_-]+$")
CAPTURE_BUDGET = 15 * 60.0  # seconds for all of a capture's scenarios together
_clock = time.monotonic
_SNAPSHOT = re.compile(r"^snapshot ([a-z0-9-]+)$")
# Images the offline gallery shows, as the branch changes them: studies, drawn assets and scene layouts.
GALLERY_IMAGE = re.compile(r"docs/art/studies/[A-Za-z0-9_-]+/[A-Za-z0-9_-]+\.png"
                           r"|docs/art/scenes/[a-z0-9][a-z0-9-]{0,63}/scene\.json"
                           r"|assets/(sprites|gear)/[A-Za-z0-9_-]+/render\.png")
# The trusted checkout's runner, interpreter and pixelaite: never the branch's.
GALLERY_CHECK = config.REPO / "tools/art/gallery_check.py"
VENV_PYTHON = config.REPO / ".venv/bin/python"
PX_LUA = config.REPO / "tools/pixelaite/px/px.lua"
GALLERY_BUDGET = 5 * 60.0  # seconds for the whole gallery check
_GALLERY_FILE = re.compile(r"[A-Za-z0-9_-]+\.(png|md)")
# The dot keeps it apart from every scenario's frames folder: _STEM allows no dot.
GALLERY_DIR = "gallery.out"
# Where `playwright install chromium` puts browsers for the real HOME; the sandboxed
# HOME is the judge's, so the path is passed explicitly.
BROWSERS = Path.home() / ("Library/Caches/ms-playwright" if sandbox.MACOS else ".cache/ms-playwright")
_GALLERY_MAX_BYTES = 16 * 1024 * 1024


@dataclass
class CaptureResult:
    verdict: str
    lines: list[str]


class HostBuildError(Exception):
    """The capture host didn't build. The message is the reason; log is go build's output."""

    def __init__(self, message: str, log: str = ""):
        super().__init__(message)
        self.log = log


def ebiten_version(go_mod: str) -> str | None:
    """The Ebitengine version that go_mod requires, direct or // indirect; None without one."""
    in_block = False
    for raw in go_mod.splitlines():
        line = raw.split("//", 1)[0].strip()
        if in_block:
            if line == ")":
                in_block = False
                continue
            fields = line.split()
        elif line == "require (":
            in_block = True
            continue
        elif line.startswith("require "):
            fields = line.split()[1:]
        else:
            continue
        if len(fields) == 2 and fields[0] == EBITEN:
            return fields[1]
    return None


def host_binary(timeout: float | None = None) -> Path:
    """Build the capture host into factory/jobs/.capture-host/host and return its path.

    It is factory code, so it builds unsandboxed with the normal Go caches. It builds next to
    the target and is renamed into place, so two captures never run a half-written binary.
    A build that fails or runs past timeout seconds raises HostBuildError.
    """
    timeout = config.checks_timeout(config.load()) if timeout is None else timeout
    out = config.JOBS / ".capture-host" / "host"
    out.parent.mkdir(parents=True, exist_ok=True)
    tmp = out.with_name(f"host.{os.getpid()}")
    code, log, _ = sandbox.run_bounded(["go", "build", "-o", str(tmp), "."], HOST_SRC, None,
                                       timeout)
    if code is None or code:
        tmp.unlink(missing_ok=True)
        why = (f"timed out after {sandbox.minutes(timeout)}" if code is None
               else f"failed (exit {code})")
        raise HostBuildError(f"building the capture host {why}", log)
    os.replace(tmp, out)
    return out


def _tail(log: str) -> list[str]:
    return [f"    {line}" for line in log.rstrip().splitlines()[-TAIL:]]


def _fail(reason: str, log: str = "") -> CaptureResult:
    return CaptureResult("FAIL", [f"FAIL: {reason}", *_tail(log)])


def _empty(folder: Path) -> None:
    """Remove folder, whatever it is, and create it empty."""
    if folder.is_symlink() or folder.is_file():
        folder.unlink()
    elif folder.exists():
        shutil.rmtree(folder)
    folder.mkdir(parents=True)


def _check_go_mod(worktree: Path) -> str | None:
    """Why the worktree's Ebitengine can't talk to the host, or None when the versions match."""
    ours = ebiten_version((HOST_SRC / "go.mod").read_text())
    go_mod = worktree / "go.mod"
    if go_mod.is_symlink() or not go_mod.is_file():
        return f"no go.mod at the worktree root; the capture host has Ebitengine {ours}"
    theirs = ebiten_version(go_mod.read_text())
    if theirs != ours:
        return f"Ebitengine {theirs or 'not required'} in go.mod; the capture host has {ours}"
    return None


def _build_guest(worktree: Path, judge: Path, timeout: float) -> tuple[Path | None, str]:
    """(guest binary, log) after downloading modules and building cmd/game sandboxed.

    The binary is None on failure, and the log says why. The build gets timeout seconds.
    """
    try:
        code, log = sandbox.download_modules(worktree, judge)
    except (subprocess.CalledProcessError, OSError) as e:
        return None, f"module download crashed: {e}"
    if code:
        return None, f"module download failed (exit {code})\n{log}"
    guest = judge / "bin" / "guest"
    guest.parent.mkdir(parents=True, exist_ok=True)
    argv = sandbox.wrap(
        ["go", "build", "-tags", "ebitenginevmguest", "-o", str(guest), "./cmd/game"],
        "build", sandbox.params(worktree, judge), cwd=worktree.resolve(),
    )
    code, log, _ = sandbox.run_bounded(argv, worktree, sandbox.judge_env(os.environ, judge),
                                       timeout)
    if code is None:
        return None, f"building the guest timed out after {sandbox.minutes(timeout)}\n{log}"
    if code:
        return None, f"building the guest failed (exit {code})\n{log}"
    return guest, ""


def _scenario(host: Path, guest: Path, scenario: Path, worktree: Path, out_dir: Path,
              judge: Path, env: dict, guest_env: dict, timeout: float) -> list[str]:
    """Run one scenario. Its capture.md line, with the log tail under a FAIL.

    The host runs with env; it gives the guest exactly guest_env, plus its endpoint.
    """
    stem = scenario.stem
    if not _STEM.match(stem):
        return [f"FAIL {scenario.name}: the file name must match {_STEM.pattern}"]
    if scenario.is_symlink() or not scenario.resolve().is_relative_to(worktree):
        return [f"FAIL {stem}: the scenario is a symlink or outside the worktree"]
    frames = out_dir / stem
    frames.mkdir()
    sock_dir = Path(tempfile.mkdtemp(prefix="vg", dir=SOCKET_ROOT)).resolve()
    try:
        sock = sock_dir / "g.sock"
        guest_argv = sandbox.wrap([str(guest)], "guest", sandbox.params(worktree, judge, SOCKET=sock),
                                  cwd=worktree.resolve())
        env_flags = [a for k, v in sorted(guest_env.items()) for a in ("-env", f"{k}={v}")]
        argv = [str(host), "-scenario", str(scenario), "-out", str(frames), "-sock", str(sock),
                *env_flags, "--", *guest_argv]
        try:
            # The host leads a new process group, which the sandbox and the guest join, and
            # the whole group is killed afterwards, so nothing the guest started outlives it.
            code, stdout, stderr = sandbox.run_bounded(argv, worktree, env, timeout, merge=False)
        except OSError as e:
            code, stdout, stderr = 1, "", f"starting the capture host failed: {e}\n"
    finally:
        shutil.rmtree(sock_dir, ignore_errors=True)
    log = stdout + stderr
    (frames / "run.log").write_text(log)

    if code is None:
        return [f"FAIL {stem}: timed out after {timeout:g}s", *_tail(log)]
    if code == 2:
        first = (stderr.splitlines() or ["scenario: invalid"])[0]
        return [f"FAIL {stem}: {first}", *_tail(log)]
    if code:
        last = next((line for line in reversed(log.splitlines()) if line.strip()), "no output")
        return [f"FAIL {stem}: exit {code}: {last}", *_tail(log)]
    names = [m.group(1) for m in map(_SNAPSHOT.match, stdout.splitlines()) if m]
    pngs = [frames / f"{name}.png" for name in names]
    missing = [p.name for p in pngs if not p.is_file()]
    if not names or missing:
        return [f"FAIL {stem}: the host reported no snapshots or missed {', '.join(missing)}",
                *_tail(log)]
    return [f"PASS {stem}: {', '.join(str(p) for p in pngs)}"]


def _capture(worktree: Path, out_dir: Path, judge: Path, timeout: float,
             build_timeout: float) -> CaptureResult:
    scenarios = sorted((worktree / "scenarios").glob("*.json"))
    if not scenarios:
        return CaptureResult("PASS", ["no scenarios"])
    why = _check_go_mod(worktree)
    if why:
        return _fail(why)
    if not sandbox.available():
        return _fail(f"{sandbox.NAME} unavailable: capture runs no game without it")
    guest, log = _build_guest(worktree, judge, build_timeout)
    if guest is None:
        return _fail(log.splitlines()[0], log)
    try:
        host = host_binary(build_timeout)
    except HostBuildError as e:
        return _fail(str(e), e.log)
    except OSError as e:
        return _fail(f"building the capture host failed: {e}")
    guest_env = sandbox.guest_env(os.environ, judge)
    # The scenarios/ suite exercises the pumping station even when the game opens in Caelbridge.
    guest_env["ARCANE_EXPEDITION"] = "pump"
    scratch = Path(tempfile.mkdtemp(prefix="capture-host-"))
    try:
        env = sandbox.allowed_env(os.environ)
        # The host is factory code and opens the window: on Linux it needs the X display.
        env.update({k: os.environ[k] for k in HOST_DISPLAY if k in os.environ})
        for name, var in (("home", "HOME"), ("tmp", "TMPDIR")):
            (scratch / name).mkdir()
            env[var] = str(scratch / name)
        lines = []
        deadline = _clock() + CAPTURE_BUDGET
        for i, scenario in enumerate(scenarios):
            if i >= MAX_SCENARIOS:
                lines.append(f"FAIL {scenario.stem}: more than {MAX_SCENARIOS} scenarios; "
                             f"capture runs the first {MAX_SCENARIOS}")
                continue
            left = deadline - _clock()
            if left <= 0:
                lines.append(f"FAIL {scenario.stem}: the capture's time budget of "
                             f"{sandbox.minutes(CAPTURE_BUDGET)} ran out")
                continue
            lines += _scenario(host, guest, scenario, worktree, out_dir, judge, env, guest_env,
                               min(timeout, left))
    finally:
        shutil.rmtree(scratch, ignore_errors=True)
    ok = all(not line.startswith("FAIL ") for line in lines)
    return CaptureResult("PASS" if ok else "FAIL", lines)


def gallery_images(worktree: Path) -> list[str]:
    """The gallery images the branch changes against origin/<base_branch>, sorted.

    A changed source counts for its image too: timing and tags live in the Lua.
    """
    base = f"origin/{config.load()['base_branch']}"
    images = set()
    for path in gitx.changed_paths(worktree, base, "HEAD"):
        if path.endswith("/sprite.lua"):
            path = path[:-len("sprite.lua")] + "render.png"
        elif path.endswith(".lua"):
            path = path[:-len(".lua")] + ".png"
        if GALLERY_IMAGE.fullmatch(path) and (worktree / path).is_file():
            images.add(path)
    return sorted(images)


def _printable(line: str) -> str:
    return "".join(c if c.isprintable() else "?" for c in line)[:500]


def _gallery(worktree: Path, out_dir: Path, judge: Path, images: list[str],
             timeout: float, *, attest=False) -> list[str]:
    """Play the branch's changed gallery images in the offline gallery; capture.md lines.

    gallery_check.py runs worker-written Lua and opens worker PNGs in Chromium, so it runs
    under the "checks" profile: no network, writes only in the worktree and judge, and
    Chromium's temp files in judge/tmp. Its report and screenshots are copied to
    out_dir/GALLERY_DIR as plain files.
    """
    if not sandbox.available():
        return [f"FAIL gallery: {sandbox.NAME} unavailable: the gallery check runs nothing without it"]
    work = judge / "gallery"
    sandbox.remove_tree(work)
    work.mkdir(parents=True)
    env = sandbox.judge_env(os.environ, judge)
    env.update({
        "PIXELAITE_PX": str(PX_LUA),
        "PYTHONDONTWRITEBYTECODE": "1",
        "PLAYWRIGHT_BROWSERS_PATH": os.environ.get("PLAYWRIGHT_BROWSERS_PATH", str(BROWSERS)),
    })
    argv = sandbox.wrap([str(VENV_PYTHON), str(GALLERY_CHECK),
                         "--out", str(work), *(["--attest-scene"] if attest else []), *images],
                        "checks", sandbox.params(worktree, judge), cwd=worktree)
    code, log, _ = sandbox.run_bounded(argv, worktree, env, timeout)
    report = work / "gallery.md"
    text = ""
    if (report.is_file() and not report.is_symlink()
            and report.stat().st_size <= _GALLERY_MAX_BYTES):
        text = report.read_text(errors="replace")
    kept = out_dir / GALLERY_DIR
    kept.mkdir()
    for path in sorted(work.iterdir()):
        if (_GALLERY_FILE.fullmatch(path.name) and not path.is_symlink() and path.is_file()
                and path.stat().st_size <= _GALLERY_MAX_BYTES):
            shutil.copyfile(path, kept / path.name)
    found = [_printable(line) for line in text.splitlines()[1:]
             if line.startswith(("PASS ", "FAIL "))][:200]
    if code is None:
        return [f"FAIL gallery: timed out after {timeout:g}s", *_tail(log)]
    failed = [f"FAIL gallery {line[5:]}" for line in found if line.startswith("FAIL ")]
    if code or not text.startswith("GALLERY: PASS\n") or failed:
        return failed or [f"FAIL gallery: exit {code}", *_tail(log)]
    return [f"PASS gallery {line[5:]}" for line in found] or ["FAIL gallery: no clips checked"]


def capture(worktree: Path, out_dir: Path, judge: Path, timeout: float = 120.0,
            build_timeout: float | None = None, *, attest=False) -> CaptureResult:
    """Run every scenarios/*.json of worktree into out_dir, play the branch's changed gallery
    images (see _gallery), and write out_dir/capture.md.

    out_dir starts empty, so frames from an earlier, interrupted run never survive. timeout
    is per scenario; build_timeout is per build, by default config's checks_timeout_minutes.
    """
    _empty(Path(out_dir))  # before resolving, so a symlinked out_dir is replaced, not followed
    worktree, out_dir, judge = Path(worktree).resolve(), Path(out_dir).resolve(), Path(judge).resolve()
    if build_timeout is None:
        build_timeout = config.checks_timeout(config.load())
    result = _capture(worktree, out_dir, judge, timeout, build_timeout)
    try:
        images = gallery_images(worktree)
    except (subprocess.CalledProcessError, OSError) as e:
        images, result = [], CaptureResult("FAIL", [*result.lines, f"FAIL gallery: {e}"])
    if images:
        lines = _gallery(worktree, out_dir, judge, images, GALLERY_BUDGET, attest=attest)
        game = [] if result.lines == ["no scenarios"] else result.lines
        ok = result.verdict == "PASS" and not any(line.startswith("FAIL ") for line in lines)
        result = CaptureResult("PASS" if ok else "FAIL", [*game, *lines])
    (out_dir / "capture.md").write_text("\n".join([f"CAPTURE: {result.verdict}", *result.lines]) + "\n")
    return result
