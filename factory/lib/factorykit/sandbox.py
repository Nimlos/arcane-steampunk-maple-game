"""The judge's sandbox: the gate's checks, the game under capture, and module downloads.

On macOS it is sandbox-exec with the .sb profiles in runtime/sandbox/; elsewhere it is
bubblewrap, with the same profiles described in bwrap.py. Profiles match real paths, so
every path passed to the sandbox is resolved. The judge's
sandboxes have no network: modules are downloaded before they start (download_modules,
itself sandboxed under the "download" profile), and GOPROXY=off keeps Go from trying.
"""
import functools
import os
import shutil
import signal
import subprocess
import sys
import tempfile
from pathlib import Path

from . import bwrap, gitx
from .config import RUNTIME

PROFILES = RUNTIME / "sandbox"
MACOS = sys.platform == "darwin"
NAME = "sandbox-exec" if MACOS else "bwrap"


def available() -> bool:
    """True when the sandbox can start here. It may not inside another sandbox."""
    return _sandbox_exec_available() if MACOS else bwrap.available()


@functools.cache
def _sandbox_exec_available() -> bool:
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


def wrap(argv: list[str], profile: str, params: dict[str, str],
         cwd: Path | None = None) -> list[str]:
    """argv, run under the named profile. cwd is the folder argv will run in: bwrap binds
    it and starts there; sandbox-exec doesn't need it."""
    if not MACOS:
        return bwrap.argv(argv, profile, params, cwd)
    out = ["sandbox-exec", "-f", str(PROFILES / f"{profile}.sb")]
    for key, value in params.items():
        out += ["-D", f"{key}={value}"]
    return out + list(argv)


def remove_tree(folder: Path, ignore_errors: bool = False) -> None:
    """Remove folder, also the read-only folders go mod download leaves. Follows no link."""
    folder = Path(folder)
    if folder.is_symlink() or folder.is_file():
        folder.unlink()
        return
    if not folder.exists():
        return
    os.chmod(folder, 0o755)
    for parent, dirs, _ in os.walk(folder):
        for d in dirs:
            path = os.path.join(parent, d)
            if not os.path.islink(path):
                os.chmod(path, 0o755)
    shutil.rmtree(folder, ignore_errors=ignore_errors)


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


def allowed_env(base: dict) -> dict:
    """Only the allow-listed variables of base: PATH, locale, terminal, user, and time zone."""
    return {k: v for k, v in base.items() if k in _KEEP or k.startswith("LC_")}


def guest_env(base: dict, judge: Path) -> dict:
    """The game's whole env: allow-listed, with HOME and TMPDIR in judge/home and judge/tmp,
    the only folders the guest profile lets it write."""
    env = allowed_env(base)
    for name in ("home", "tmp"):
        (judge / name).mkdir(parents=True, exist_ok=True)
    env.update({"HOME": str(judge / "home"), "TMPDIR": str(judge / "tmp")})
    return env


def _base_env(base: dict, judge: Path) -> dict:
    """Only the allow-listed variables of base, plus a scrubbed git and gh setup.

    HOME is a fresh folder inside judge, so nothing in the real home is found by default.
    """
    env = allowed_env(base)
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

    Each download runs under the "download" profile: network, but writes only inside cache,
    on real paths, so a symlink planted in a worker-writable cache can't lead a write out.
    Without the sandbox, or with cache or its mod, tmp, or home folder a symlink, nothing
    runs and the exit code is 1.

    A download still running after timeout seconds (default DOWNLOAD_TIMEOUT) is killed with
    its whole process group: exit 124, and no later module is tried. Returns the first
    non-zero exit code (or 0) and the combined log.
    """
    timeout = DOWNLOAD_TIMEOUT if timeout is None else timeout
    if not available():
        return 1, f"{NAME} unavailable: no module download without it\n"
    linked = [p for p in (cache, cache / "mod", cache / "tmp", cache / "home") if p.is_symlink()]
    if linked:
        return 1, f"refusing to download into {linked[0]}: it is a symlink\n"
    tmp = cache / "tmp"
    tmp.mkdir(parents=True, exist_ok=True)
    env = _base_env(os.environ, cache)
    env.update({"GOPROXY": "https://proxy.golang.org", "GOFLAGS": goflags,
                "TMPDIR": str(tmp), "GOTMPDIR": str(tmp)})
    profile = {"CACHE": str(cache.resolve()), "HOME": str(Path.home().resolve())}
    code, log = 0, ""
    for module in modules:
        argv = wrap(["go", "mod", "download"], "download", profile, cwd=module)
        done, out, _ = run_bounded(argv, module, env, timeout)
        log += f"== {module}\n{out}"
        if done is None:
            return code or 124, log + f"== go mod download timed out after {timeout:g}s\n"
        if done and not code:
            code = done
    return code, log
