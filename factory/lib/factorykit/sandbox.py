"""macOS sandbox-exec profiles for the judge: the gate's checks and the game under capture.

Profiles match real paths, so every path passed to sandbox-exec is resolved. The sandbox
has no network: modules are downloaded before it starts (download_modules), and
GOPROXY=off keeps Go from trying.
"""
import functools
import os
import signal
import subprocess
import tempfile
from pathlib import Path

from . import gitx
from .config import RUNTIME

PROFILES = RUNTIME / "sandbox"


@functools.cache
def available() -> bool:
    """True when sandbox-exec can start here. It can't inside another sandbox."""
    try:
        done = subprocess.run(
            ["sandbox-exec", "-p", "(version 1)(allow default)", "/usr/bin/true"],
            capture_output=True,
        )
    except OSError:
        return False
    return done.returncode == 0


def params(worktree: Path, judge: Path, **extra: Path) -> dict[str, str]:
    """The profile parameters: WORKTREE, JUDGE, HOME, and any extra, as real paths."""
    values = {"WORKTREE": worktree, "JUDGE": judge, "HOME": Path.home(), **extra}
    return {key: str(Path(value).resolve()) for key, value in values.items()}


def wrap(argv: list[str], profile: str, params: dict[str, str]) -> list[str]:
    """argv, run under the named profile."""
    out = ["sandbox-exec", "-f", str(PROFILES / f"{profile}.sb")]
    for key, value in params.items():
        out += ["-D", f"{key}={value}"]
    return out + list(argv)


def minutes(seconds: float) -> str:
    """seconds as "1 minute" or "20 minutes"."""
    m = seconds / 60
    return f"{m:g} minute" + ("" if m == 1 else "s")


def kill_group(pid: int) -> None:
    """SIGKILL every process in the group pid leads; nothing when it is gone."""
    try:
        os.killpg(pid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass


def run_bounded(argv: list[str], cwd: Path, env: dict | None = None,
                timeout: float | None = None, merge: bool = True) -> tuple[int | None, str, str]:
    """(exit code, or None after a timeout; stdout; stderr) of argv in a new process group.

    Output goes to temp files, not pipes, so a child that keeps them open can't hang the call.
    The whole group is killed when argv exits, times out, or the caller is interrupted, so
    nothing argv started outlives the call. With merge, stderr goes into stdout and the
    returned stderr is empty. env None inherits ours.
    """
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        proc = subprocess.Popen(argv, cwd=cwd, env=env, stdin=subprocess.DEVNULL, stdout=out,
                                stderr=out if merge else err, start_new_session=True)
        code = None
        try:
            code = proc.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            pass
        finally:
            kill_group(proc.pid)
            if code is None:
                proc.wait()
        out.seek(0)
        err.seek(0)
        return code, out.read().decode(errors="replace"), err.read().decode(errors="replace")


_KEEP = ("PATH", "LANG", "TERM", "USER", "LOGNAME", "TZ")


def _base_env(base: dict, judge: Path) -> dict:
    """Only the allow-listed variables of base, plus a scrubbed git and gh setup.

    HOME is a fresh folder inside judge, so nothing in the real home is found by default.
    """
    env = {k: v for k, v in base.items() if k in _KEEP or k.startswith("LC_")}
    home = judge / "home"
    for folder in (home, judge / "mod"):
        folder.mkdir(parents=True, exist_ok=True)
    env.update({
        "HOME": str(home),
        "GH_CONFIG_DIR": str(judge / ".no-gh"),
        "GIT_TERMINAL_PROMPT": "0",
        "GIT_CONFIG_NOSYSTEM": "1",
        "GIT_CONFIG_GLOBAL": "/dev/null",
        "GOWORK": "off",
        "GOTOOLCHAIN": "local",
        "GOENV": "off",
        "GOMODCACHE": str(judge / "mod"),
    })
    return env


def judge_env(base: dict, judge: Path) -> dict:
    """An allow-listed env with Go's caches and temp folders inside judge, and no module proxy."""
    env = _base_env(base, judge)
    tmp = judge / "tmp"
    for folder in (judge / "go-build", tmp):
        folder.mkdir(parents=True, exist_ok=True)
    env.update({
        "GOCACHE": str(judge / "go-build"),
        "GOPROXY": "off",
        "GOFLAGS": "-count=1",
        "TMPDIR": str(tmp),
        "GOTMPDIR": str(tmp),
    })
    return env


def go_modules(worktree: Path) -> list[Path]:
    """Folders holding a go.mod, found the way checks.sh finds them."""
    out = gitx.git(worktree, "ls-files", "--cached", "--others", "--exclude-standard", "--",
                   "*go.mod")
    return sorted({(worktree / line).parent for line in out.splitlines() if line})


DOWNLOAD_TIMEOUT = 600.0


def download_modules(worktree: Path, cache: Path, goflags: str = "-mod=readonly",
                     timeout: float | None = None) -> tuple[int, str]:
    """go mod download in each module of worktree into cache/mod, unsandboxed.

    It runs no repo code, but the go.mod files may be worker-written. The gate passes the
    judge folder as cache; workers pass their own cache folder (workers.download_modules).
    Returns the first non-zero exit code (or 0) and the combined log.
    """
    return download_in(go_modules(worktree), cache, goflags, timeout)


def download_in(modules: list[Path], cache: Path, goflags: str = "-mod=readonly",
                timeout: float | None = None) -> tuple[int, str]:
    """go mod download in each of modules into cache/mod, through proxy.golang.org only.

    A download still running after timeout seconds (default DOWNLOAD_TIMEOUT) is killed with
    its whole process group: exit 124, and no later module is tried. Returns the first
    non-zero exit code (or 0) and the combined log.
    """
    timeout = DOWNLOAD_TIMEOUT if timeout is None else timeout
    env = _base_env(os.environ, cache)
    env.update({"GOPROXY": "https://proxy.golang.org", "GOFLAGS": goflags})
    code, log = 0, ""
    for module in modules:
        done, out, _ = run_bounded(["go", "mod", "download"], module, env, timeout)
        log += f"== {module}\n{out}"
        if done is None:
            return code or 124, log + f"== go mod download timed out after {timeout:g}s\n"
        if done and not code:
            code = done
    return code, log
