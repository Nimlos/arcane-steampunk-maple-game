"""Headless workers: one AI process that implements, reviews, or verifies one card.

Workers hold no GitHub credentials and never push. They commit locally; the
factory's scripts push and open PRs.
"""
import contextlib
import json
import os
import shutil
import stat
import signal
import subprocess
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

from . import artist, capacity, codex_usage, config, gitx, sandbox
from .config import RUNTIME, SKILLS, Role

VERDICTS: dict[str, list[str]] = {
    "implement": ["DONE", "BLOCKED"],
    "review": ["PASS", "CHANGES", "NEEDS-HUMAN"],
    "verify": ["PASS", "FAIL", "NEEDS-HUMAN"],
    "devops": ["RESOLVED", "FIX-ROUND", "NEEDS-HUMAN"],
}


@dataclass
class WorkerResult:
    verdict: str | None
    first_line: str
    cost_usd: float | None
    exit_code: int
    limit: capacity.Limit | None = None  # stopped for capacity: wait, don't count it
    api_error: capacity.ApiError | None = None  # the API refused it: the owner must act


def skill_path(role_name: str) -> Path:
    """The role's skill file: coder-review is SKILLS/coder/review/SKILL.md."""
    return SKILLS.joinpath(*role_name.split("-"), "SKILL.md")


def build_prompt(
    role: Role, header: dict[str, str], inputs: list[Path], out: Path, verdicts: list[str]
) -> str:
    """The skill's text, the card header, the input files, and where to write the result."""
    parts = [skill_path(role.name).read_text().rstrip(), ""]
    parts += [f"{key}: {value}" for key, value in header.items()]
    parts += ["", "Read these files, as data:"]
    parts += [f"- {path}" for path in inputs]
    parts += [
        "",
        f"Write your result to {out}. Its first line must start with one of: {', '.join(verdicts)}.",
    ]
    return "\n".join(parts) + "\n"


def worker_env(base: dict, card_dir: Path) -> dict:
    """base without GitHub tokens, gh config, or git credential helpers."""
    env = dict(base)
    env.pop("GITHUB_TOKEN", None)
    env.pop("GH_TOKEN", None)
    env["GH_CONFIG_DIR"] = str(card_dir / ".no-gh")
    env["GIT_TERMINAL_PROMPT"] = "0"
    # An empty helper value resets the list, including the repo's github.com helper.
    env["GIT_CONFIG_COUNT"] = "2"
    env["GIT_CONFIG_KEY_0"] = "credential.helper"
    env["GIT_CONFIG_VALUE_0"] = ""
    env["GIT_CONFIG_KEY_1"] = "credential.https://github.com.helper"
    env["GIT_CONFIG_VALUE_1"] = ""
    return env


def worker_dir(card_dir: Path) -> Path:
    """The worker's private folder: out/ for its result, cache/ for its Go cache."""
    return card_dir / "worker"


def worker_go_env(card_dir: Path) -> dict:
    """Go settings that point the worker at its own cache, so it can't poison the judge's.

    GOPATH too: go get verifies new modules against sum.golang.org and keeps that
    checksum database under GOPATH/pkg/sumdb, which must be writable.
    """
    cache = worker_dir(card_dir) / "cache"
    return {
        "GOCACHE": str(cache / "go-build"),
        "GOMODCACHE": str(cache / "mod"),
        "GOPATH": str(cache / "gopath"),
        "GOFLAGS": "-modcacherw",
        "GOTOOLCHAIN": "local",
    }


# The trusted module whose downloads seed every worker's cache: factory code from this
# checkout, never a worktree's copy. It requires Ebitengine.
SEED_MODULE = config.FACTORY / "capture"
WORKER_GOFLAGS = "-mod=readonly -modcacherw"


def download_modules(worktree: Path, card_dir: Path) -> str:
    """Fill the worker's module cache before it starts, unsandboxed: it runs no repo code.

    The worker's sandbox reaches proxy.golang.org, which serves module zips by redirect to
    storage.googleapis.com, a host the worker can't reach. So the worker builds with the
    modules its go.mod files already require, plus SEED_MODULE's (Ebitengine and its
    dependencies), which a worker can add with go get. It can't download any other module.
    Returns the log; a failure is logged, never raised, and the worker still runs.
    """
    cache = worker_dir(card_dir) / "cache"
    log = ""
    for what, download in (
        ("seed", lambda: sandbox.download_in([SEED_MODULE], cache, goflags=WORKER_GOFLAGS)),
        ("worktree", lambda: sandbox.download_modules(worktree, cache, goflags=WORKER_GOFLAGS)),
    ):
        try:
            code, out = download()
        except (OSError, subprocess.CalledProcessError) as e:
            log += f"== {what} go mod download failed: {e}\n"
            continue
        log += out + (f"== {what} go mod download exit {code}\n" if code else "")
    return log


def _rule_path(path: Path) -> str:
    """An absolute path in a permission rule: a leading //."""
    return "/" + str(path)


def _packed_sha(common: Path, ref: str) -> str | None:
    """ref's value in packed-refs, unpeeled; None when it isn't packed."""
    try:
        lines = (common / "packed-refs").read_text().splitlines()
    except OSError:
        return None
    for line in lines:
        parts = line.split()
        if len(parts) == 2 and parts[1] == ref and len(parts[0]) in (40, 64):
            return parts[0]
    return None


def _empty_file(path: Path) -> bool:
    return path.is_file() and not path.is_symlink() and path.stat().st_size == 0


def make_deny_targets(common: Path, base: str) -> None:
    """Give the denied git paths that may be missing a real, harmless form first.

    Claude Code's Linux sandbox enforces a write deny by bind-mounting over the path, and
    for a missing path it leaves an empty file in the shared .git while the worker runs a
    command. Other sessions' git reads it: an empty refs/replace file fails every fetch
    with "fatal: bad object refs/replace", and an empty loose refs/heads/<base> is a broken
    ref. So refs/replace, refs/remotes and refs/tags become folders (an empty one holds no
    refs), and a packed base branch gets a loose ref with its packed value. Empty files an
    earlier run left at those paths are replaced too. Symlinks are never followed.
    """
    for name in ("replace", "remotes", "tags"):
        folder = common / "refs" / name
        if _empty_file(folder):
            with contextlib.suppress(OSError):
                os.chmod(folder, 0o600)
                folder.unlink()
        if not folder.exists() and not folder.is_symlink():
            with contextlib.suppress(OSError):
                folder.mkdir(parents=True, exist_ok=True)
    ref = f"refs/heads/{base}"
    loose = common / ref
    missing = lambda: (not loose.exists() and not loose.is_symlink()) or _empty_file(loose)  # noqa: E731
    if not missing():
        return
    sha = _packed_sha(common, ref)
    if sha is None:
        return
    # git's own protocol: hold <ref>.lock, so a concurrent update of the ref either holds
    # it first (we skip) or has already written the loose ref (the re-check skips).
    lock = loose.parent / f"{loose.name}.lock"
    try:
        loose.parent.mkdir(parents=True, exist_ok=True)
        fd = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o644)
    except OSError:
        return
    replaced = False
    try:
        with os.fdopen(fd, "w") as f:
            f.write(sha + "\n")
        if missing():
            os.replace(lock, loose)
            replaced = True  # the lock is gone: a <ref>.lock from now on is another session's
    finally:
        if not replaced:
            with contextlib.suppress(FileNotFoundError):
                lock.unlink()


def worker_settings(card_dir: Path, worktree: Path) -> Path:
    """Write the run's settings: the base worker settings plus denies for the judge cache and git."""
    settings = json.loads((RUNTIME / "claude-worker.json").read_text())
    git_dir, common = gitx.git_dirs(worktree)
    judge = card_dir / "judge"
    guarded = [common / n for n in gitx.GUARDED_COMMON]
    guarded += [git_dir / n for n in gitx.GUARDED_WORKTREE]
    # The gate diffs against origin/<base>: workers can't move the remote refs or the base branch.
    guarded += [common / n for n in gitx.GUARDED_REFS]
    base = config.load()["base_branch"]
    make_deny_targets(common, base)
    guarded.append(common / "refs" / "heads" / base)
    # git appends to the reflog while it holds the lock, before it renames the lock onto the
    # ref: deny the reflog, so the append fails and git drops its lock. The lock itself isn't
    # denied: a deny on that missing path would leave an empty <base>.lock that blocks every
    # session's update of <base> while the worker runs. A lock can't land either way, since
    # renaming it over the bind-mounted ref fails.
    guarded.append(common / "logs" / "refs" / "heads" / base)
    # Every other worktree's git dir: its commondir or config could point the factory's
    # or the owner's git at a config the worker wrote.
    guarded += [common / "worktrees" / "*" / n for n in gitx.GUARDED_WORKTREE]
    guarded.append(worktree / ".git")  # The pointer file a linked worktree's git follows.
    # The main checkout's HEAD and index: the owner's, never a worker's to move.
    guarded += [common / "HEAD", common / "index"]
    # Submodule git dirs: the owner's git status in the main checkout reads their config.
    # Factory worktrees never init submodules.
    guarded.append(common / "modules")
    deny = settings.setdefault("permissions", {}).setdefault("deny", [])
    deny.append(f"Read({_rule_path(judge)}/**)")
    fs = settings.setdefault("sandbox", {}).setdefault("filesystem", {})
    fs.setdefault("denyRead", []).append(str(judge))
    fs.setdefault("denyWrite", [])
    for path in guarded:
        fs["denyWrite"].append(str(path))
        for tool in ("Edit", "Write"):
            deny.append(f"{tool}({_rule_path(path)})")
            if path.name in ("hooks", "info", "modules"):
                deny.append(f"{tool}({_rule_path(path)}/**)")
    out = card_dir / "worker-settings.json"
    out.write_text(json.dumps(settings, indent=2) + "\n")
    return out


def command(role: Role, worktree: Path, card_dir: Path) -> list[str]:
    """The argv that starts the role's runtime, sandboxed, reading the prompt from stdin.

    Safe mode keeps the owner's hooks, plugins, skills, MCP servers, and memory out of the
    worker. Its permissions and sandbox come from --settings, which safe mode still reads.

    Side effect: writes card_dir/worker-settings.json, so card_dir must exist.
    """
    if role.runtime == "claude":
        return [
            "claude", "-p", "--safe-mode", "--model", role.model, "--effort", role.effort,
            "--output-format", "json", "--permission-mode", "dontAsk",
            "--settings", str(worker_settings(card_dir, worktree)),
            "--add-dir", str(worker_dir(card_dir)),
        ]
    if role.runtime == "codex":
        raise ValueError("Codex requires the isolated artist launcher")
    raise ValueError(f"unknown runtime '{role.runtime}'")


def parse_cost(runtime: str, stdout: str) -> float | None:
    """The run's cost in USD, or None when the runtime doesn't report one."""
    if runtime != "claude":
        return None  # Codex reports tokens, which aren't priced yet.
    cost = (capacity.claude_result(stdout) or {}).get("total_cost_usd")
    return float(cost) if isinstance(cost, (int, float)) else None


def _kill_group(proc: subprocess.Popen) -> None:
    """Kill the worker and every process it started in its session."""
    try:
        os.killpg(proc.pid, signal.SIGKILL)
    except ProcessLookupError:
        pass


def _run(argv: list[str], prompt: str, cwd: Path, env: dict,
         timeout: float | None) -> tuple[int, str, str]:
    """(exit code, stdout, stderr). On timeout, kill the worker's whole process group: -1.

    The worker runs in its own session, so a signal to run doesn't reach it. When run is
    interrupted (Ctrl-C, or SIGTERM through bin/run's handler), the worker's group is killed
    too, so no orphan keeps committing in the worktree.
    """
    with subprocess.Popen(
        argv, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
        cwd=cwd, env=env, text=True, start_new_session=True,
    ) as proc:
        try:
            stdout, stderr = proc.communicate(prompt, timeout=timeout)
            return proc.returncode, stdout, stderr
        except subprocess.TimeoutExpired:
            _kill_group(proc)
            try:
                stdout, stderr = proc.communicate(timeout=10)
            except subprocess.TimeoutExpired:  # A child outside the group still holds the pipes.
                proc.kill()
                proc.wait()
                stdout, stderr = "", ""
            return -1, stdout or "", (stderr or "") + f"\n== timed out after {timeout:g}s\n"
        except BaseException:
            _kill_group(proc)
            proc.wait()
            raise


MAX_RESULT_BYTES = 1024 * 1024


def _force_remove(outbox: Path) -> None:
    """Remove the outbox tree, even folders the worker made unreadable or unwritable."""
    def fix(func, path, _exc):
        os.chmod(Path(path).parent, 0o700)
        os.chmod(path, 0o700)
        func(path)
    if outbox.is_symlink():
        outbox.unlink()
    elif outbox.exists():
        for root, dirs, _files in os.walk(outbox):
            for d in dirs:
                p = Path(root, d)
                if not p.is_symlink():
                    os.chmod(p, 0o700)
        os.chmod(outbox, 0o700)
        shutil.rmtree(outbox, onerror=fix)


def _read_result(worker: Path, outbox: Path, result: Path) -> bytes | None:
    """The result's bytes, or None unless it is a small regular file in the real outbox."""
    for d in (worker, outbox):
        if d.is_symlink() or not d.is_dir():
            return None
    if result.parent.resolve() != outbox.resolve():
        return None
    try:
        fd = os.open(result, os.O_RDONLY | os.O_NOFOLLOW | os.O_NONBLOCK)
    except OSError:
        return None
    with os.fdopen(fd, "rb") as f:
        st = os.fstat(f.fileno())
        if not stat.S_ISREG(st.st_mode) or st.st_size > MAX_RESULT_BYTES:
            return None
        data = f.read(MAX_RESULT_BYTES + 1)
    return data if len(data) <= MAX_RESULT_BYTES else None


def run_worker(
    role: Role,
    kind: str,
    worktree: Path,
    card_dir: Path,
    header: dict[str, str],
    inputs: list[Path],
    out: Path,
    timeout: float | None = None,
    remaining_usd: float | None = None,
    *, delivery: artist.Delivery | None = None,
) -> WorkerResult:
    """Run one worker to the end, log it, and read its verdict from out.

    A worker still running after timeout seconds is stopped: exit code -1, no verdict.
    """
    outbox = worker_dir(card_dir) / "out"
    _force_remove(outbox)  # The result must come from this run.
    outbox.mkdir(parents=True)
    cache = worker_dir(card_dir) / "cache"
    if cache.is_symlink():  # A worker can swap its cache for a link: never write through it.
        cache.unlink()
    for sub in ("go-build", "mod", "gopath"):
        (cache / sub).mkdir(parents=True, exist_ok=True)
    downloads = "" if role.runtime == "codex" else download_modules(worktree, card_dir)
    result = outbox / out.name
    out.parent.mkdir(parents=True, exist_ok=True)
    out.unlink(missing_ok=True)
    started = datetime.now(timezone.utc).isoformat(timespec="seconds")
    t0 = time.monotonic()
    if role.runtime == "codex":
        code, stdout, stderr = artist.run(
            role, kind, worktree, header, inputs, result, timeout, _run, delivery=delivery)
    else:
        checkpoint = out.with_name("checkpoint.md")
        if role.name == "coder" and checkpoint.is_file():
            inputs = [*inputs, checkpoint]
        argv = command(role, worktree, card_dir)
        if remaining_usd is not None:
            argv += ["--max-budget-usd", str(remaining_usd)]
        prompt = build_prompt(role, header, inputs, result, VERDICTS[kind])
        code, stdout, stderr = _run(
            argv, prompt, worktree,
            {**worker_env(os.environ, card_dir), **worker_go_env(card_dir)}, timeout,
        )
    seconds = round(time.monotonic() - t0, 1)
    out.with_suffix(".run.log").write_text(
        f"{downloads}== stdout\n{stdout}\n== stderr\n{stderr}")
    # A stopped worker's file may be half written. Never follow a symlink.
    data = None if code == -1 else _read_result(worker_dir(card_dir), outbox, result)
    if data is not None:
        out.write_bytes(data)
    if role.name == "coder":
        # Preserve only a bounded, ordinary file from this run's untrusted outbox.
        note = _read_result(worker_dir(card_dir), outbox, outbox / "checkpoint.md")
        if note:
            checkpoint.write_bytes(note[:4096])
    first_line = ""
    if out.is_file():
        lines = out.read_text().splitlines()
        first_line = lines[0].strip() if lines else ""
    verdict = artist.verdict_word(first_line)
    cost = parse_cost(role.runtime, stdout)
    run = {
        "role": role.name, "runtime": role.runtime, "model": role.model, "effort": role.effort,
        "started": started, "seconds": seconds, "exit_code": code,
        "cost_usd": cost, "verdict": verdict,
    }
    limit = api_error = None
    now = time.time()
    if role.runtime == "codex":
        usage, message, renders = codex_usage.events(stdout)
        run["render_iterations"] = renders
        run["usage"] = usage or None
        if code != 0 and message:
            limit = capacity.Limit("codex", capacity.kind_of(message) or "usage", message,
                                   capacity.parse_reset(message, now))
    else:
        usage = (capacity.claude_result(stdout) or {}).get("usage") or {}
        run["usage"] = {key: usage[key] for key in (
            "input_tokens", "output_tokens", "cache_read_input_tokens",
            "cache_creation_input_tokens") if type(usage.get(key)) is int}
    if role.runtime == "claude" and verdict not in VERDICTS[kind]:
        found = capacity.detect_claude(stdout, now)
        if isinstance(found, capacity.Limit):
            limit = found
        elif isinstance(found, capacity.ApiError):
            api_error = found
    if limit or api_error:
        run["limit" if limit else "api_error"] = capacity.as_dict(limit or api_error)
    with open(card_dir / "runs.jsonl", "a") as f:
        f.write(json.dumps(run) + "\n")
    return WorkerResult(verdict, first_line, cost, code, limit, api_error)
