"""Headless workers: one AI process that implements, reviews, or verifies one card.

Workers hold no GitHub credentials and never push. They commit locally; the
factory's scripts push and open PRs.
"""
import json
import os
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
        return [
            "codex", "exec", "-m", role.model,
            "-c", f"model_reasoning_effort={role.effort}",
            "-c", "sandbox_workspace_write.network_access=true",
            "--sandbox", "workspace-write", "--json",
            "-C", str(worktree), "--add-dir", str(card_dir), "-",
        ]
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


def run_worker(
    role: Role,
    kind: str,
    worktree: Path,
    card_dir: Path,
    header: dict[str, str],
    inputs: list[Path],
    out: Path,
) -> WorkerResult:
    """Run one worker to the end, log it, and read its verdict from out."""
    prompt = build_prompt(role, header, inputs, out, VERDICTS[kind])
    out.parent.mkdir(parents=True, exist_ok=True)
    out.unlink(missing_ok=True)  # The verdict must come from this run.
    started = datetime.now(timezone.utc).isoformat(timespec="seconds")
    t0 = time.monotonic()
    res = subprocess.run(
        command(role, worktree, card_dir), input=prompt, cwd=worktree,
        env=worker_env(os.environ, card_dir), capture_output=True, text=True,
    )
    seconds = round(time.monotonic() - t0, 1)
    out.with_suffix(".run.log").write_text(
        f"== stdout\n{res.stdout}\n== stderr\n{res.stderr}"
    )
    first_line = ""
    if out.is_file():
        lines = out.read_text().splitlines()
        first_line = lines[0].strip() if lines else ""
    verdict = first_line.split()[0].rstrip(":") if first_line else None
    cost = parse_cost(role.runtime, res.stdout)
    run = {
        "role": role.name, "runtime": role.runtime, "model": role.model, "effort": role.effort,
        "started": started, "seconds": seconds, "exit_code": res.returncode,
        "cost_usd": cost, "verdict": verdict,
    }
    with open(card_dir / "runs.jsonl", "a") as f:
        f.write(json.dumps(run) + "\n")
    return WorkerResult(verdict, first_line, cost, res.returncode)
