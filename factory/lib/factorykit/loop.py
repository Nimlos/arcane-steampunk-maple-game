"""The implementer loop: implement, gate, review, and verify a card until it passes.

The loop is a script, not a model, so its rules hold whatever model runs a step.
Each round is a round-<N>/ folder in the card folder. A step whose worker changes
the branch after the gate, leaves uncommitted changes, or gives no verdict twice,
can't pass the round.
"""
import contextlib
import functools
import importlib.machinery
import importlib.util
import json
import os
import subprocess
import sys
import time
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Callable

from . import art_intake, board, capacity, config, gitx, rules, scene_delivery, spending, ui_refs, workers
from . import capture as capture_mod
from .github import GitHub, GitHubError, IssueCard, PullRequest
from .workers import VERDICTS, WorkerResult

GATE = config.FACTORY / "bin" / "gate"
STEP = dict(zip(("implement", "review", "verify"), rules.STEPS))
FAILED = {"review": "CHANGES", "verify": "FAIL"}  # the verdict a changed tree turns a PASS into


class QuotaPause(Exception):
    """A provider is out of capacity: leave the attempt unfinished for the PM to resume.

    args: (provider, its capacity entry). The round, its files, and the step's retries
    stay as they were: the resumed attempt runs the interrupted step again.
    """

    def __init__(self, provider: str, entry: dict):
        super().__init__(provider, entry)
        self.provider, self.entry = provider, entry

    def line(self) -> str:
        return "WAITING: " + capacity.describe(self.provider, self.entry)


class ReferenceFailure(Exception):
    """The trusted UI archive could not be rendered before a worker call."""


class BudgetReached(Exception):
    """Stop the card before starting another paid call."""


class ApiRefused(Exception):
    """The API refused a worker for a reason the owner must fix. The message is the status line."""


class GuardTripped(Exception):
    """A worker changed git config or hooks. The message is the loop's status line."""


class Refused(Exception):
    """run won't work on the card: not picked up, in the wrong status, or locked by another run."""


def require_status(gh: GitHub, issue: int, wanted: str) -> IssueCard:
    """The issue's card, if it is on the board in the wanted status. Raises Refused."""
    found = board._issue(gh, issue)
    status = board._status(found)
    if status is None:
        raise Refused(f"#{issue} isn't on the board")
    if status != wanted:
        raise Refused(f"#{issue} is {status}, not {wanted}")
    return found


@dataclass
class Deps:
    work: Callable[[str, str, int, list[Path], Path], WorkerResult]  # (role, kind, round, inputs, out)
    gate: Callable[[Path], Any]  # writes the out file, returns a GateResult
    step: Callable[[str, int], None]  # (Step, round) on the board
    head: Callable[[], str]
    clean: Callable[[], bool]  # no staged, unstaged, or untracked changes
    publish: Callable[[str], PullRequest]  # push the gated head, then reuse or open the PR
    guard: Callable[[], list[str]]  # guarded git paths changed since the baseline; runs no git
    capture: Callable[[Path], Any]  # (round-<n>/frames) writes capture.md, returns a CaptureResult
    runtime: Callable[[str], str] = lambda role: config.role(config.load(), role).runtime
    scene_check: Callable[[Path], dict] | None = None


@functools.cache
def gate_module():
    """factory/bin/gate as a module: gate_worktree, read_gate, and GateResult."""
    loader = importlib.machinery.SourceFileLoader("factory_gate", str(GATE))
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader("factory_gate", loader))
    loader.exec_module(module)
    return module


def guard_baseline(card_dir: Path, worktree: Path) -> None:
    """Record the guarded git files of the worktree in card_dir/git-guard.json.

    First it makes an empty config.worktree where there is none. Workers' settings deny
    writes to it, and Claude Code's Linux sandbox enforces a deny by mounting over the path:
    for a missing file it leaves an empty one behind, which would trip the guard. An empty
    config.worktree changes nothing for git.
    """
    git_dir, common = gitx.git_dirs(worktree)
    for path in {common / "config.worktree", git_dir / "config.worktree"}:
        if not path.exists() and not path.is_symlink():
            path.touch()
    _write_json(card_dir / "git-guard.json", {
        "git_dir": str(git_dir), "common_dir": str(common), "worktree": str(worktree),
        "files": gitx.guard_snapshot(git_dir, common, worktree),
    })


def guard_changes(card_dir: Path) -> list[str]:
    """Guarded paths added, changed, or removed since the baseline, sorted. Runs no git."""
    return gitx.guard_changes(card_dir / "git-guard.json")


def pin_worktree(card_dir: Path) -> None:
    """Pin the card's worktree to the git dir in its baseline, so trusted git ignores .git."""
    gitx.pin_from_guard(card_dir / "git-guard.json")


def guard_precheck(folder: Path, issue: int) -> None:
    """Refuse the card when its git guard already tripped. Runs before any git command.

    The baseline is sticky: the loop never rewrites it, so a planted hook stays caught.
    """
    if not (folder / "git-guard.json").exists():
        return
    changed = guard_changes(folder)
    if changed:
        raise Refused(
            f"#{issue}: git config or hooks changed since the baseline: {', '.join(changed)}. "
            f"Inspect them, then delete {folder / 'git-guard.json'} once the repo is clean.")


def _now() -> str:
    return datetime.now(timezone.utc).isoformat(timespec="seconds")


def _write_json(path: Path, data: dict) -> None:
    path.write_text(json.dumps(data, indent=2) + "\n")


def _first_line(path: Path) -> str:
    try:
        lines = path.read_text().splitlines()
    except OSError:
        return ""
    return lines[0].strip() if lines else ""


def _reason(line: str) -> str:
    """The text after a line's verdict word: 'BLOCKED: why' gives 'why'."""
    parts = line.split(None, 1)
    return parts[1].strip() if len(parts) > 1 else ""


def _highest_round(card_dir: Path) -> int:
    return max(board._numbered(card_dir, "round", "").keys(), default=0)


def _first_inputs(card_dir: Path, since: str | None) -> list[Path]:
    """The newest feedback, else the newest DevOps notes, written after the previous attempt began."""
    for prefix in ("feedback", "devops"):
        newest = board._newest(card_dir, prefix)
        if newest is None:
            continue
        written = datetime.fromtimestamp(newest.stat().st_mtime, timezone.utc)
        if since is None or written > board._time(since):
            return [newest]
    return []


def _failing_file(round_dir: Path) -> Path:
    """The file that failed a finished round: checks.md, frames/capture.md, review.md, or verify.md."""
    if _first_line(round_dir / "checks.md") != "GATE: PASS":
        return round_dir / "checks.md"
    if _first_line(round_dir / "frames" / "capture.md") != "CAPTURE: PASS":
        return round_dir / "frames" / "capture.md"
    if board._first_word(_first_line(round_dir / "review.md")) != "PASS":
        return round_dir / "review.md"
    return round_dir / "verify.md"


class _Attempt:
    """One attempt's rounds. While replaying, a step whose file holds a verdict isn't rerun."""

    def __init__(self, card_dir: Path, implementer: str, deps: Deps, replay: bool):
        self.card_dir = card_dir
        self.implementer = implementer
        self.deps = deps
        self.replay = replay

    def role(self, kind: str) -> str:
        return self.implementer if kind == "implement" else f"{self.implementer}-{kind}"

    def worker(self, kind: str, n: int, inputs: list[Path]) -> WorkerResult | None:
        """The step's result, with one retry; None when it gave no allowed verdict."""
        out = self.card_dir / f"round-{n}" / f"{kind}.md"
        if self.replay:
            line = _first_line(out)
            verdict = board._first_word(line)
            if verdict in VERDICTS[kind]:
                return WorkerResult(verdict, line, None, 0)
            self.replay = False
        jobs, role = self.card_dir.parent, self.role(kind)
        provider = self.deps.runtime(role)
        entry = capacity.paused(jobs, provider, time.time())
        if entry:
            raise QuotaPause(provider, entry)
        self.deps.step(STEP[kind], n)
        for _ in range(2):  # a capacity stop raises before it can use the second try
            result = self.deps.work(role, kind, n, inputs, out)
            self.check_guard(role)
            if result.limit is not None:
                issue = int(self.card_dir.name) if self.card_dir.name.isdigit() else None
                raise QuotaPause(result.limit.provider,
                                 capacity.record(jobs, result.limit, issue, time.time()))
            if result.api_error is not None:
                raise ApiRefused(f"NEEDS-HUMAN: {role}: {result.api_error.line()}")
            if result.verdict in VERDICTS[kind]:
                capacity.clear(jobs, provider, time.time())
                return result
        return None

    def check_guard(self, who: str) -> None:
        """Raise GuardTripped when who changed guarded git files. Runs no git in a
        repository, so it runs before any git command can follow a planted hook or pointer."""
        changed = self.deps.guard()
        if changed:
            raise GuardTripped(f"NEEDS-HUMAN: {who} changed git config or hooks: "
                               + ", ".join(changed))

    def gate(self, n: int):
        """Run the gate. On a replay its file on disk isn't trusted, so it always reruns.

        Replay of the later steps goes on only while the new head equals the head in the old
        checks.md; with no readable old head, or a different one, they rerun.
        """
        out = self.card_dir / f"round-{n}" / "checks.md"
        old_head = None
        if self.replay:
            try:
                old_head = gate_module().read_gate(out).head
            except (OSError, KeyError):
                pass
        g = self.deps.gate(out)
        if old_head is None or g.head != old_head:
            self.replay = False
        return g

    def capture(self, folder: Path) -> bool:
        """Run capture into folder/frames. An exception counts as a failed capture."""
        out_dir = folder / "frames"
        try:
            self.deps.capture(out_dir)
        except Exception as e:
            out_dir.mkdir(parents=True, exist_ok=True)
            (out_dir / "capture.md").write_text(
                f"CAPTURE: FAIL\n\ncapture raised {type(e).__name__}: {e}\n")
        return _first_line(out_dir / "capture.md") == "CAPTURE: PASS"

    def round(self, n: int, carry: list[Path], implement: bool, recovery=None) -> tuple[str | None, Path | None]:
        """Run round n: (status line, the worker's report or None) when the loop ends, else
        (None, the failing file)."""
        folder = self.card_dir / f"round-{n}"
        folder.mkdir(parents=True, exist_ok=True)  # a round that starts at review has no worker yet
        issue = self.card_dir / "issue.md"
        if implement:
            r = self.worker("implement", n, [issue, *carry])
            if r is None:
                return f"NEEDS-HUMAN: {self.role('implement')} gave no verdict", None
            if r.verdict == "BLOCKED":
                why = _reason(r.first_line) or f"{self.role('implement')} is blocked"
                return f"NEEDS-HUMAN: {why}", folder / "implement.md"
        g = self.gate(n)
        self.check_guard("gate")  # the gate ran branch code, if sandboxed
        if g.verdict != "PASS":
            return None, folder / "checks.md"
        if recovery is not None:
            original = gate_module().read_gate(recovery / "checks.md")
            if g.head != original.head or g.patch_id != original.patch_id or not self.deps.clean():
                return "NEEDS-HUMAN: compositor recovery head or patch changed", folder / "checks.md"
            if self.deps.scene_check:
                (folder / "implement.md").write_bytes((recovery / "implement.md").read_bytes())
        captured = self.capture(folder)
        self.check_guard("capture")
        if not captured:
            if self.deps.scene_check:
                return "NEEDS-HUMAN: compositor-review: capture failure, inspect tooling", folder / "frames/capture.md"
            return None, folder / "frames" / "capture.md"
        own = [p for p in (folder / "implement.md", folder / "checks.md") if p.exists()]
        fresh_roles = False
        if recovery is not None:
            def motion(source):
                return [line for line in (source / "frames/capture.md").read_text().splitlines()
                        if line.startswith("PASS gallery ") and "-motion.md sha256 " in line]
            previous = motion(recovery)
            # A missing baseline is recoverable only after a recorded evidence
            # failure and only against the independent studio reference. Never
            # credit earlier roles or waive a changed successful motion index.
            failed = _first_line(recovery / "frames/capture.md") == "CAPTURE: FAIL"
            prior = board._read_json(recovery / "scene-proof.json")
            missing = not previous and isinstance(prior, dict) and prior.get("route") == "EVIDENCE"
            fresh_roles = bool(self.deps.scene_check and (failed or missing))
            if not fresh_roles and (not previous or previous != motion(folder)):
                return "NEEDS-HUMAN: motion evidence changed during recovery", folder / "frames/capture.md"
            # Keep the handoff with this round for replay and any later authorised recheck.
            if not self.deps.scene_check:
                (folder / "implement.md").write_bytes((recovery / "implement.md").read_bytes())
                if folder / "implement.md" not in own:
                    own.append(folder / "implement.md")
        review_key = None
        restored = False
        if self.deps.scene_check:
            proof_file = folder / "scene-proof.json"
            try:
                proof = self.deps.scene_check(folder)
                review_key = scene_delivery.review_key(proof, g, folder, issue)
                _write_json(proof_file, proof)
                if self.deps.head() != g.head or not self.deps.clean():
                    raise ValueError("candidate changed since gate")
                if (recovery or self.replay) and not fresh_roles:
                    restored = scene_delivery.restore_review(recovery or folder, folder, review_key, proof)
                own.append(proof_file)
            except (OSError, KeyError, TypeError, IndexError, AttributeError, ValueError) as exc:
                route = ("INTAKE" if isinstance(exc, scene_delivery.IntakeError) else
                         "DIFFERENCE" if isinstance(exc, scene_delivery.Difference) else "EVIDENCE")
                reason = " ".join(str(exc).split())[:300]
                _write_json(proof_file, dict(route=route, reason=reason))
                return f"NEEDS-HUMAN: compositor-review: {route} {reason}", proof_file
        # A resumed compositor revalidates the evidence identity before using packet checkpoints.
        if self.implementer == "compositor":
            self.replay = False
        # The reviewer never reads the verifier's findings, nor the verifier the reviewer's.
        # Both compositor roles receive gallery frames. A carried checks.md or capture.md is
        # an earlier round's: only the implementer needs it.
        stale = {"checks.md", "capture.md"}
        for kind, other in (("review", {"verify.md", *stale}), ("verify", {"review.md", *stale})):
            if restored and kind == "review":
                continue
            role = self.role(kind)
            out = folder / f"{kind}.md"
            extra = [folder / "frames" / "capture.md"] if kind == "verify" else []
            try:
                r = self.worker(kind, n, [issue, *(p for p in carry if p.name not in other),
                                          *own, *extra])
            except QuotaPause:
                # A worker that changed the branch before its limit doesn't get to keep the
                # change through the wait: the round fails as it would after a verdict. The
                # next round's implementer then waits for the pause.
                if self.deps.head() != g.head or not self.deps.clean():
                    out.write_text(f"{FAILED[kind]}: {role} changed the branch or left "
                                   "changes, then stopped on a usage or rate limit\n")
                    return None, out
                raise
            if r is None:
                return f"NEEDS-HUMAN: {role} gave no verdict", None
            if r.verdict == "NEEDS-HUMAN":
                return f"NEEDS-HUMAN: {role}: {_reason(r.first_line) or 'no reason given'}", out
            head = self.deps.head()
            if head != g.head:
                why = (f"changed the branch: HEAD was {g.head[:7]} at the gate and is "
                       f"{head[:7]} now")
            elif not self.deps.clean():
                why = "left uncommitted changes in the worktree"
            else:
                why = None
            if why:
                out.write_text(f"{FAILED[kind]}: {role} {why}\n\n" + out.read_text())
                return None, out
            if r.verdict != "PASS":
                return None, out
            if review_key:
                if not scene_delivery.valid_pass(out.read_text(), proof):
                    return f"NEEDS-HUMAN: {role}: invalid technical report", out
                if kind == "review":
                    scene_delivery.record_review(folder, review_key)
        pr = self.deps.publish(g.head)
        if pr.head != g.head:
            return "NEEDS-HUMAN: the PR head isn't the gated commit", None
        _write_json(self.card_dir / "evidence.json", {
            "head": g.head, "base": g.base, "patch_id": g.patch_id, "pr": pr.number, "round": n,
            "files": {**{name: f"round-{n}/{name}.md" for name in ("checks", "review", "verify")},
                      "capture": f"round-{n}/frames/capture.md"},
        })
        return f"READY #{pr.number}", None


def run_loop(card_dir: Path, implementer: str, max_rounds: int, deps: Deps,
             start: str = "implement", resume: bool = False) -> str:
    """Run one attempt and return its status line: READY #<pr>, NEEDS-HUMAN: <reason>, or
    WAITING: <provider> <limit> until <time>.

    WAITING leaves the attempt unfinished, with loop.json's waiting naming the provider: a
    worker stopped on a usage or rate limit (see capacity), or one was paused already. The
    step's retries and the attempt's rounds aren't used up; resume runs the step again.

    A new attempt gets max_rounds rounds, numbered after the highest existing one. With
    resume, the unfinished attempt in loop.json continues at its current round's first
    missing file, with the start and first-round inputs it began with. loop.json's report
    names the file behind a NEEDS-HUMAN, for the note to the owner (see questions.compose).
    """
    path = card_dir / "loop.json"
    state = board._read_json(path)
    replay = bool(resume and state and state.get("first_round"))
    if replay:
        if state.get("result"):
            return state["result"]
        first = state["first_round"]
        start = state.get("start", start)
        extra = [card_dir / name for name in state.get("inputs", [])]
        n = max(first, _highest_round(card_dir))
    else:
        first = n = _highest_round(card_dir) + 1
        extra = _first_inputs(card_dir, (state or {}).get("started"))

    recovery = None
    if start == "compositor-review-only":
        if implementer != "compositor":
            raise Refused("review-only recovery requires a compositor")
        recovery = card_dir / f"round-{first - 1}"
        status = _first_line(recovery / "frames/capture.md")
        if (not _first_line(recovery / "implement.md").startswith("DONE")
                or _first_line(recovery / "checks.md") != "GATE: PASS"
                or (status != "CAPTURE: PASS" and not (deps.scene_check and status == "CAPTURE: FAIL"))):
            raise Refused("missing prior compositor handoff or gate evidence")
        if not replay:
            (card_dir / f"round-{first}").mkdir()
            _write_json(card_dir / f"round-{first}/prior-loop.json", state)
        max_rounds = 1

    if not replay:
        state = {"started": _now(), "first_round": first, "result": None,
                 "start": start, "inputs": [p.name for p in extra]}
        (card_dir / "evidence.json").unlink(missing_ok=True)  # it was for an earlier attempt
        _write_json(path, state)
    attempt = _Attempt(card_dir, implementer, deps, replay=replay)

    def wait(e: QuotaPause) -> str:
        before = state.get("waiting") or {}
        since = before.get("since") if before.get("provider") == e.provider else None
        state["waiting"] = {"provider": e.provider, "round": n, "since": since or _now(),
                            "line": e.line()}
        _write_json(path, state)
        return e.line()

    # In a pause, stop before the gate runs for nothing: on a resume's replay, or on a new
    # attempt that starts at review.
    for role in (attempt.role(k) for k in STEP):
        entry = capacity.paused(card_dir.parent, deps.runtime(role), time.time())
        if entry:
            return wait(QuotaPause(deps.runtime(role), entry))
    carry = extra if n == first else [_failing_file(card_dir / f"round-{n - 1}")]
    while True:
        try:
            line, failing = attempt.round(
                n, carry, implement=recovery is None and not (n == first and start == "review"), recovery=recovery)
        except QuotaPause as e:
            return wait(e)
        except (GuardTripped, ApiRefused, BudgetReached, ReferenceFailure) as e:
            line, failing = str(e), None
            break
        if line:
            break
        if n >= first + max_rounds - 1:
            line = f"NEEDS-HUMAN: {failing.relative_to(card_dir)}: {_first_line(failing)}"
            break
        n, carry = n + 1, [failing]
    state["result"] = line
    state.pop("waiting", None)
    state["report"] = str(failing.relative_to(card_dir)) if failing else None
    _write_json(path, state)
    return line


def ensure_worktree(gh: GitHub, cfg: dict, card: board.Card) -> Path:
    """Fetch origin, then reuse the card's worktree or add it on its branch.

    The branch and path come from card.json, never from the issue's current title.
    """
    gh.fetch(config.REPO)
    if card.worktree.is_dir():
        return card.worktree
    gitx.git(config.REPO, "worktree", "prune")
    branch = gitx.git(config.REPO, "rev-parse", "--verify", "--quiet",
                      f"refs/heads/{card.branch}", check=False)
    if branch:
        gitx.git(config.REPO, "worktree", "add", str(card.worktree), card.branch)
    else:
        gitx.git(config.REPO, "worktree", "add", "-b", card.branch, str(card.worktree),
                 f"origin/{cfg['base_branch']}")
    return card.worktree


PR_WAIT = (5, 2.0)  # tries and seconds between them, for GitHub to show a pushed head


def publish(gh: GitHub, card: board.Card, worktree: Path, head: str) -> PullRequest:
    """Push head to the branch, then reuse its open PR or open one. Refuses unless In progress.

    GitHub can show the old head for a moment after a push, so an open PR at another head is
    asked for again a few times. The PR is returned as GitHub last showed it: the caller
    checks its head.
    """
    require_status(gh, card.issue, "In progress")
    gh.push(worktree, card.branch, head)
    pr = gh.pr_for_branch(card.branch)
    if pr is None or pr.state != "OPEN":
        return gh.create_pr(card.branch, card.title,
                            f"Closes #{card.issue}\n\nBuilt by the factory.")
    tries, delay = PR_WAIT
    for _ in range(tries - 1):
        if pr.head == head:
            break
        time.sleep(delay)
        pr = gh.pr_for_branch(card.branch) or pr
    return pr


def make_deps(gh: GitHub, cfg: dict, card: board.Card, worktree: Path, item_id: str) -> Deps:
    """The real steps: workers in the worktree, the gate, the board, and GitHub."""
    folder = board.card_dir(card.issue)
    timeout = cfg["worker_timeout_minutes"] * 60
    references: dict[int, Path] = {}
    delivery = scene_delivery.for_card(cfg, card.issue)

    def work(role: str, kind: str, n: int, inputs: list[Path], out: Path) -> WorkerResult:
        if kind == "implement":
            check_launch(cfg, require_status(gh, card.issue, "In progress"), worktree)
        header = {
            "Card": f"#{card.issue} {card.title}",
            "Branch": card.branch,
            "Worktree": str(worktree),
            "Base": f"origin/{cfg['base_branch']}",
            "Round": str(n),
            "Port": str(config.port(cfg, card.issue)),
        }
        if delivery and kind in ("review", "verify"):
            header["SceneProof"] = delivery.pin
        selected = config.role(cfg, role)
        remaining = None
        if selected.runtime == "claude":
            budget = cfg.get("claude_card_budget", {})
            used = spending.total(folder)
            reason = used.exhausted(budget)
            if reason:
                raise BudgetReached(f"NEEDS-HUMAN: {reason}")
            if "usd" in budget:
                remaining = budget["usd"] - used.usd
            first = (board._read_json(folder / "loop.json") or {}).get("first_round", n)
            if role == "coder" and (card.issue in cfg.get("opus_coder_issues", [])
                                    or n >= first + 2):
                selected = config.Role(role, "claude", cfg["tiers"]["claude"]["high"],
                                       selected.effort)
        if role in ("coder", "coder-verify") and ui_refs.requested(folder / "issue.md"):
            if n not in references:
                try:
                    references[n] = ui_refs.prepare(config.REPO, out.parent)
                except (OSError, subprocess.SubprocessError) as e:
                    raise ReferenceFailure(
                        "NEEDS-HUMAN: factory could not render approved #114 references. "
                        "Check the main checkout UI archive, .venv and Chromium before retrying."
                    ) from e
            inputs = [*inputs, references[n]]
        return workers.run_worker(selected, kind, worktree, folder, header,
                                  inputs, out, timeout=timeout, remaining_usd=remaining,
                                  delivery=delivery if kind == "implement" else None)

    def step(name: str, n: int) -> None:
        try:
            gh.set_step(item_id, name, n)
        except GitHubError as e:  # The board's Step is a display; the loop goes on.
            print(f"run: couldn't set #{card.issue}'s Step to {name}: {e}", file=sys.stderr)

    def gate(out: Path):
        # A worker can write the shared .git, so refresh origin/* as the factory account first.
        try:
            gh.fetch(worktree)
        except GitHubError as e:
            return gate_module().fail_gate(worktree, out, f"fetch before the gate failed: {e}")
        # round-<n>/checks.md judges in a fresh judge/round-<n>, which the capture reuses.
        return gate_module().gate_worktree(worktree, out,
                                           board.fresh_judge(card.issue, out.parent.name))

    return Deps(
        work=work,
        gate=gate,
        step=step,
        head=lambda: gitx.head(worktree),
        clean=lambda: gitx.is_clean(worktree),
        publish=lambda head: publish(gh, card, worktree, head),
        guard=lambda: guard_changes(folder),
        # round-<n>/frames captures with the judge/round-<n> its gate just filled.
        capture=lambda out: capture_mod.capture(
            worktree, out, board.judge_dir(card.issue) / out.parent.name,
            **({"attest": True} if delivery else {})),
        scene_check=(lambda folder: scene_delivery.compare(delivery, worktree, folder)) if delivery else None,
    )


def pick_start(folder: Path) -> str:
    """Start at review for a requested review retry or a new DevOps RECHECK."""
    previous = board._read_json(folder / "loop.json") or {}
    inputs = _first_inputs(folder, previous.get("started"))
    if inputs and inputs[0].name.startswith("feedback-"):
        request = inputs[0].read_text().strip().lower().removeprefix(f"#{folder.name}:").strip()
        if request.rstrip(".!") == "retry compositor review only":
            if not (previous.get("result") or "").startswith(
                    ("NEEDS-HUMAN: compositor-review:", "NEEDS-HUMAN: compositor-verify:")):
                raise Refused("review-only recovery requires a stopped compositor inspection")
            return "compositor-review-only"
    if previous.get("result") == "NEEDS-HUMAN: artist-review gave no verdict":
        # Older PM versions treated an exhausted quota as a failed review.
        inputs = _first_inputs(folder, previous.get("started"))
        if inputs and inputs[0].name.startswith("feedback-"):
            request = inputs[0].read_text().strip().lower().rstrip(".!")
            if request in ("retry review", "resume review", "try again"):
                return "review"
    newest = board._newest(folder, "devops")
    if newest is None or not newest.read_text().startswith("RECHECK"):
        return "implement"
    state = folder / "loop.json"
    if state.exists() and newest.stat().st_mtime <= state.stat().st_mtime:
        return "implement"
    return "review"


@contextlib.contextmanager
def hold_lock(folder: Path, issue: int):
    """Hold the card's run.lock for the block. Refuses while a live process holds it."""
    path = folder / "run.lock"
    if board.lock_alive(path):
        raise Refused(f"#{issue} is already running (pid {path.read_text().strip()})")
    path.unlink(missing_ok=True)  # a dead run's lock
    try:
        fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
    except FileExistsError:
        raise Refused(f"#{issue} is already running") from None
    mine = str(os.getpid())
    with os.fdopen(fd, "w") as f:
        f.write(mine)
    try:
        yield
    finally:
        with contextlib.suppress(OSError):
            if path.read_text() == mine:
                path.unlink()


def preflight(worktree: Path, branch: str, cfg: dict) -> None:
    """Check trusted git facts without discarding recoverable partial implementation work."""
    if gitx.git(worktree, "branch", "--show-current") != branch:
        raise Refused("preflight: wrong worktree branch")
    base = "origin/" + cfg["base_branch"]
    if not gitx.git(worktree, "merge-base", "HEAD", base, check=False):
        raise Refused(f"preflight: missing or unrelated base {base}")
    paths = gitx.git(worktree, "diff", "--no-renames", "--name-only", "-z", "HEAD").split("\0")
    paths += gitx.git(worktree, "ls-files", "-oz", "--exclude-standard").split("\0")
    if gitx.matching(paths, cfg["forbidden_paths"]):
        raise Refused("preflight: worktree has uncommitted changes to protected files")


def check_launch(cfg, found, worktree):
    reason = art_intake.card_hold(cfg, found, worktree)
    if reason or found.blocked_by_open:
        raise Refused(f"#{found.number} {reason or 'open issue blockers'}")


def implement(gh: GitHub, cfg: dict, issue: int, resume: bool = False) -> str:
    """run implement: take the lock, set up the worktree, run the loop, return its status line."""
    card = board.read_card(issue)
    if card is None:
        raise Refused(f"#{issue} was never picked up")
    folder = board.card_dir(issue)
    with hold_lock(folder, issue):
        found = require_status(gh, issue, "In progress")
        implementer = board._implementer(cfg, found.labels)
        if implementer is None:
            raise Refused(f"#{issue} needs exactly one implementer label (implementer:<name>)")
        check_launch(cfg, found, None)
        guard_precheck(folder, issue)
        worktree = ensure_worktree(gh, cfg, card)
        check_launch(cfg, found, worktree)
        if not (folder / "git-guard.json").exists():
            guard_baseline(folder, worktree)
        pin_worktree(folder)
        if implementer == "coder":
            preflight(worktree, card.branch, cfg)
        deps = make_deps(gh, cfg, card, worktree, found.item_id)
        return run_loop(folder, implementer, cfg["max_rounds"], deps,
                        start=pick_start(folder), resume=resume)
