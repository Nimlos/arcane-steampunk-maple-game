"""macOS sandbox-exec profiles for the judge: the gate's checks and the game under capture.

Profiles match real paths, so every path passed to sandbox-exec is resolved. The sandbox
has no network: modules are downloaded before it starts (download_modules), and
GOPROXY=off keeps Go from trying.
"""
import functools
import os
import subprocess
from pathlib import Path

from .config import RUNTIME
from .workers import worker_env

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


def judge_env(base: dict, judge: Path) -> dict:
    """The scrubbed env with Go's caches and temp folders inside judge, and no module proxy."""
    env = worker_env(base, judge)
    tmp = judge / "tmp"
    for folder in (judge / "go-build", judge / "mod", tmp):
        folder.mkdir(parents=True, exist_ok=True)
    env.update({
        "GOCACHE": str(judge / "go-build"),
        "GOMODCACHE": str(judge / "mod"),
        "GOPROXY": "off",
        "GOFLAGS": "-count=1",
        "GOTOOLCHAIN": "local",
        "GOENV": "off",
        "TMPDIR": str(tmp),
        "GOTMPDIR": str(tmp),
    })
    return env


def go_modules(worktree: Path) -> list[Path]:
    """Folders holding a go.mod, found the way checks.sh finds them."""
    out = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "--", "*go.mod"],
        cwd=worktree, capture_output=True, text=True, check=True,
    ).stdout
    return sorted({(worktree / line).parent for line in out.splitlines() if line})


def download_modules(worktree: Path, judge: Path) -> tuple[int, str]:
    """go mod download in each module, unsandboxed (it runs no repo code).

    Returns the first non-zero exit code (or 0) and the combined log.
    """
    env = judge_env(os.environ, judge)
    env.update({"GOPROXY": os.environ.get("GOPROXY", "https://proxy.golang.org,direct"),
                "GOFLAGS": "-mod=readonly"})
    code, log = 0, ""
    for module in go_modules(worktree):
        done = subprocess.run(
            ["go", "mod", "download"], cwd=module, env=env, text=True,
            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
        )
        log += f"== {module}\n{done.stdout}"
        if done.returncode and not code:
            code = done.returncode
    return code, log
