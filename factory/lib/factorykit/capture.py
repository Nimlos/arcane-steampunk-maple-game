"""Capture: replay a branch's committed scenarios against its game and save the frames.

The host (factory/capture) is factory code: it is built from this checkout, unsandboxed, and
runs with a hidden window. The guest is the branch's cmd/game, built with
-tags ebitenginevmguest under the "checks" profile and run under the "guest" profile, so
worker-written code never gets the network, credentials, or writes outside the judge folder.

capture() writes <out_dir>/capture.md: "CAPTURE: PASS" or "CAPTURE: FAIL", then one line per
scenario, "PASS <stem>: <png paths>" or "FAIL <stem>: <reason>" with the log tail indented
under it. Each scenario's frames and run.log are in <out_dir>/<stem>/.
"""
import os
import re
import shutil
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

from . import config, sandbox

HOST_SRC = config.FACTORY / "capture"
EBITEN = "github.com/hajimehoshi/ebiten/v2"
TAIL = 40
# macOS caps a Unix socket path at about 104 bytes, so each socket gets a short folder here.
SOCKET_ROOT = "/tmp"
_STEM = re.compile(r"^[A-Za-z0-9_-]+$")
_SNAPSHOT = re.compile(r"^snapshot ([a-z0-9-]+)$")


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
        "build", sandbox.params(worktree, judge),
    )
    code, log, _ = sandbox.run_bounded(argv, worktree, sandbox.judge_env(os.environ, judge),
                                       timeout)
    if code is None:
        return None, f"building the guest timed out after {sandbox.minutes(timeout)}\n{log}"
    if code:
        return None, f"building the guest failed (exit {code})\n{log}"
    return guest, ""


def _scenario(host: Path, guest: Path, scenario: Path, worktree: Path, out_dir: Path,
              judge: Path, env: dict, timeout: float) -> list[str]:
    """Run one scenario. Its capture.md line, with the log tail under a FAIL."""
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
        guest_argv = sandbox.wrap([str(guest)], "guest", sandbox.params(worktree, judge, SOCKET=sock))
        argv = [str(host), "-scenario", str(scenario), "-out", str(frames), "-sock", str(sock),
                "--", *guest_argv]
        try:
            # The host leads a new process group, which sandbox-exec and the guest join, and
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
        return _fail("sandbox-exec unavailable: capture runs no game without it")
    guest, log = _build_guest(worktree, judge, build_timeout)
    if guest is None:
        return _fail(log.splitlines()[0], log)
    try:
        host = host_binary(build_timeout)
    except HostBuildError as e:
        return _fail(str(e), e.log)
    except OSError as e:
        return _fail(f"building the capture host failed: {e}")
    # The guest inherits the host's env: allow-listed, with HOME and TMPDIR inside judge.
    env = sandbox.judge_env(os.environ, judge)
    lines = []
    for scenario in scenarios:
        lines += _scenario(host, guest, scenario, worktree, out_dir, judge, env, timeout)
    ok = all(not line.startswith("FAIL ") for line in lines)
    return CaptureResult("PASS" if ok else "FAIL", lines)


def capture(worktree: Path, out_dir: Path, judge: Path, timeout: float = 120.0,
            build_timeout: float | None = None) -> CaptureResult:
    """Run every scenarios/*.json of worktree into out_dir, and write out_dir/capture.md.

    out_dir starts empty, so frames from an earlier, interrupted run never survive. timeout
    is per scenario; build_timeout is per build, by default config's checks_timeout_minutes.
    """
    _empty(Path(out_dir))  # before resolving, so a symlinked out_dir is replaced, not followed
    worktree, out_dir, judge = Path(worktree).resolve(), Path(out_dir).resolve(), Path(judge).resolve()
    if build_timeout is None:
        build_timeout = config.checks_timeout(config.load())
    result = _capture(worktree, out_dir, judge, timeout, build_timeout)
    (out_dir / "capture.md").write_text("\n".join([f"CAPTURE: {result.verdict}", *result.lines]) + "\n")
    return result
