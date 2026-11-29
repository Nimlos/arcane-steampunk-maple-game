"""Headless workers: one AI process that implements, reviews, or verifies one card.

Workers hold no GitHub credentials and never push. They commit locally; the
factory's scripts push and open PRs.
"""
import json
import os
import signal
import subprocess
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path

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


def codex_argv(role: Role, worktree: Path, card_dir: Path) -> list[str]:
    """The Codex argv. Unused: its sandbox can read gh configs and reach any host."""
    return [
        "codex", "exec", "-m", role.model,
        "-c", f"model_reasoning_effort={role.effort}",
        "-c", "sandbox_workspace_write.network_access=true",
        "--sandbox", "workspace-write", "--json",
        "-C", str(worktree), "--add-dir", str(card_dir), "-",
    ]


def command(role: Role, worktree: Path, card_dir: Path) -> list[str]:
    """The argv that starts the role's runtime, sandboxed, reading the prompt from stdin."""
    if role.runtime == "claude":
        return [
            "claude", "-p", "--model", role.model, "--effort", role.effort,
            "--output-format", "json", "--permission-mode", "dontAsk",
            "--settings", str(RUNTIME / "claude-worker.json"),
            "--add-dir", str(card_dir),
        ]
    if role.runtime == "codex":
        raise ValueError("codex workers are disabled until their sandbox denies credential "
                         "reads and limits network")
    raise ValueError(f"unknown runtime '{role.runtime}'")


def parse_cost(runtime: str, stdout: str) -> float | None:
    """The run's cost in USD, or None when the runtime doesn't report one."""
    if runtime != "claude":
        return None  # Codex reports tokens, which aren't priced yet.
    try:
        cost = json.loads(stdout).get("total_cost_usd")
    except (ValueError, AttributeError):
        return None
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


def run_worker(
    role: Role,
    kind: str,
    worktree: Path,
    card_dir: Path,
    header: dict[str, str],
    inputs: list[Path],
    out: Path,
    timeout: float | None = None,
) -> WorkerResult:
    """Run one worker to the end, log it, and read its verdict from out.

    A worker still running after timeout seconds is stopped: exit code -1, no verdict.
    """
    prompt = build_prompt(role, header, inputs, out, VERDICTS[kind])
    out.parent.mkdir(parents=True, exist_ok=True)
    out.unlink(missing_ok=True)  # The verdict must come from this run.
    started = datetime.now(timezone.utc).isoformat(timespec="seconds")
    t0 = time.monotonic()
    code, stdout, stderr = _run(
        command(role, worktree, card_dir), prompt, worktree, worker_env(os.environ, card_dir),
        timeout,
    )
    seconds = round(time.monotonic() - t0, 1)
    out.with_suffix(".run.log").write_text(f"== stdout\n{stdout}\n== stderr\n{stderr}")
    if code == -1:
        out.unlink(missing_ok=True)  # A stopped worker's file may be half written.
    first_line = ""
    if out.is_file():
        lines = out.read_text().splitlines()
        first_line = lines[0].strip() if lines else ""
    verdict = first_line.split()[0].rstrip(":") if first_line else None
    cost = parse_cost(role.runtime, stdout)
    run = {
        "role": role.name, "runtime": role.runtime, "model": role.model, "effort": role.effort,
        "started": started, "seconds": seconds, "exit_code": code,
        "cost_usd": cost, "verdict": verdict,
    }
    with open(card_dir / "runs.jsonl", "a") as f:
        f.write(json.dumps(run) + "\n")
    return WorkerResult(verdict, first_line, cost, code)
