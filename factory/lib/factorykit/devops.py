"""The DevOps pass: sync a Merging card's branch, gate it, and merge only the checked head.

The pass is a script. It merges the head that review and verification passed, or a clean
sync of it with the same patch id, and nothing else. Anything that needs judgment stops
the pass with NEEDS-HUMAN.
"""
import json
import subprocess
from collections.abc import Sequence
from dataclasses import dataclass
from pathlib import Path
from typing import Any, Callable

from . import board, gitx, loop
from .github import GitHub, GitHubError, PullRequest

NOTED = ("RECHECK", "FIX-ROUND", "NEEDS-HUMAN")  # the results written as devops-<k>.md


@dataclass
class DevopsDeps:
    pr: Callable[[], PullRequest | None]
    sync: Callable[[], str]  # merge origin/<base> in: "clean", "up-to-date", or "conflict" (aborted)
    head: Callable[[], str]
    patch_id: Callable[[str], str | None]  # a commit's patch id against origin/<base>
    gate: Callable[[Path], Any]  # writes the out file, returns a GateResult
    guard: Callable[[], list[str]]  # guarded git paths changed since the baseline; runs no git
    push: Callable[[str], bool]  # push this sha; False when git rejects it as non-fast-forward
    merge: Callable[[str], None]  # gh pr merge --match-head-commit <head>


def write_note(card_dir: Path, k: int, line: str, details: Sequence[str] = ()) -> None:
    """Write devops-<k>.md: the status line first, then the facts behind it."""
    body = "".join(f"- {d}\n" for d in details)
    (card_dir / f"devops-{k}.md").write_text(line + "\n" + (f"\n{body}" if body else ""))


def babysit(card_dir: Path, deps: DevopsDeps, base: str = "main") -> str:
    """Run one pass and return its status line.

    MERGED, WAITING: <what>, RECHECK: <why>, or NEEDS-HUMAN: <why>. Every RECHECK and
    NEEDS-HUMAN is also written as devops-<k>.md. The head that merges is either the
    evidence head or a sync of it that kept the patch id and passed the gate here.
    """
    k = board.next_number(card_dir, "devops")
    evidence = board._read_json(card_dir / "evidence.json")
    if not board.evidence_ok(evidence):
        line = "NEEDS-HUMAN: evidence.json is malformed"
        write_note(card_dir, k, line)
        return line
    verified, patch = evidence["head"], evidence["patch_id"]
    facts = [f"Verified head {verified[:7]}, patch id {patch}"]

    def done(line: str) -> str:
        if board._first_word(line) in NOTED:
            write_note(card_dir, k, line, facts)
        return line

    pr = deps.pr()
    if pr is None:
        return done("NEEDS-HUMAN: the branch has no PR")
    facts.append(f"PR #{pr.number} is {pr.state} at {pr.head[:7]}")
    if pr.state == "MERGED":
        return done("MERGED")
    if pr.state != "OPEN":
        return done("NEEDS-HUMAN: PR closed without merging")
    if pr.head != verified:
        pr_patch = deps.patch_id(pr.head)
        if pr_patch != patch:
            # Not a RECHECK: the loop reviews the worktree's head, which lacks these commits.
            facts.append(f"The PR head's patch id is {pr_patch}")
            return done("NEEDS-HUMAN: the PR has commits from outside the factory")

    if deps.sync() == "conflict":
        return done(f"NEEDS-HUMAN: merge conflict with {base}")
    head = deps.head()
    if head != verified:
        # Gate a head the loop didn't check. evidence.json moves to it only after it passes,
        # so a head that matches the evidence has always passed a gate.
        head_patch = deps.patch_id(head)
        facts.append(f"Synced head {head[:7]}, patch id {head_patch}")
        if head_patch != patch:
            return done("RECHECK: the sync changed the PR's diff")
        checks = card_dir / f"devops-{k}.checks.md"
        g = deps.gate(checks)
        changed = deps.guard()  # the gate ran branch code: check before git runs again
        if changed:
            return done("NEEDS-HUMAN: gate changed git config or hooks: " + ", ".join(changed))
        if g.verdict != "PASS":
            return done(f"NEEDS-HUMAN: gate failed after syncing, see {checks.name}")
        evidence.update(head=head, base=g.base, synced_from=verified)
        (card_dir / "evidence.json").write_text(json.dumps(evidence, indent=2) + "\n")

    if pr.head != head:
        if not deps.push(head):
            return done("NEEDS-HUMAN: push rejected; the PR branch has commits the worktree lacks")
        pr = deps.pr()
        if pr is None or pr.head != head:
            return done("WAITING: the PR doesn't show the pushed head yet")
    if pr.checks == "pending":
        return done("WAITING: CI running")
    if pr.checks == "fail":
        return done("NEEDS-HUMAN: CI failed")
    deps.merge(head)
    return done("MERGED")


def _contains(worktree: Path, commit: str) -> bool:
    """True when the commit is HEAD or one of its ancestors."""
    try:
        gitx.git(worktree, "merge-base", "--is-ancestor", commit, "HEAD")
    except subprocess.CalledProcessError:
        return False
    return True


def make_deps(gh: GitHub, cfg: dict, card: board.Card, worktree: Path) -> DevopsDeps:
    """The real pass: git in the worktree, the gate, and GitHub as the factory account."""
    base = f"origin/{cfg['base_branch']}"
    seen: dict[str, PullRequest | None] = {}

    def pr() -> PullRequest | None:
        seen["pr"] = gh.pr_for_branch(card.branch)
        return seen["pr"]

    def sync() -> str:
        before = gitx.head(worktree)
        try:
            gitx.git(worktree, "merge", "--no-edit", base)
        except subprocess.CalledProcessError:
            if not gitx.git(worktree, "rev-parse", "-q", "--verify", "MERGE_HEAD", check=False):
                raise  # git refused to start the merge: not a conflict
            gitx.git(worktree, "merge", "--abort")
            return "conflict"
        return "up-to-date" if gitx.head(worktree) == before else "clean"

    def push(head: str) -> bool:
        try:
            gh.push(worktree, card.branch, head)
        except GitHubError:
            remote = seen.get("pr")
            if remote is not None and not _contains(worktree, remote.head):
                return False  # git rejected it as non-fast-forward
            raise
        return True

    def merge(head: str) -> None:
        # The owner may have moved the card out of Merging while the pass synced and gated.
        loop.require_status(gh, card.issue, "Merging")
        gh.merge_pr(seen["pr"].number, head)

    return DevopsDeps(
        pr=pr,
        sync=sync,
        head=lambda: gitx.head(worktree),
        patch_id=lambda commit: gitx.patch_id(worktree, base, commit),
        # devops-<k>.checks.md judges in a fresh judge/devops-<k>.
        gate=lambda out: loop.gate_module().gate_worktree(
            worktree, out, board.fresh_judge(card.issue, out.name.split(".")[0])),
        guard=lambda: loop.guard_changes(board.card_dir(card.issue)),
        push=push,
        merge=merge,
    )


def run(gh: GitHub, cfg: dict, issue: int) -> str:
    """run devops: take the card's lock, fetch, run one pass, and return its status line.

    Refuses a card that isn't Merging.
    """
    card = board.read_card(issue)
    if card is None:
        raise loop.Refused(f"#{issue} was never picked up")
    folder = board.card_dir(issue)
    with loop.hold_lock(folder, issue):
        loop.require_status(gh, issue, "Merging")
        if board._read_json(folder / "evidence.json") is None:
            line = f"NEEDS-HUMAN: no evidence for #{issue}; run implement first"
            write_note(folder, board.next_number(folder, "devops"), line)
            return line
        loop.guard_precheck(folder, issue)
        if card.worktree.is_dir():
            loop.pin_worktree(folder)
            gh.fetch(card.worktree)
            worktree = card.worktree
        else:
            worktree = loop.ensure_worktree(gh, cfg, card)  # fetches too
        if not (folder / "git-guard.json").exists():
            loop.guard_baseline(folder, worktree)
        loop.pin_worktree(folder)
        return babysit(folder, make_deps(gh, cfg, card, worktree), base=cfg["base_branch"])
