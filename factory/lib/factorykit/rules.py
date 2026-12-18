"""Board rules: which moves are allowed and what the PM does with each card.

Pure functions over a Facts record. No I/O.
"""
from dataclasses import dataclass

STATUSES = ("Backlog", "Ready", "In progress", "Merging", "Needs human", "Done")
STEPS = ("Implementing", "Reviewing", "Verifying")

FEEDBACK_VERDICTS = ("RECHECK", "FIX-ROUND")


class Refused(Exception):
    """A move the rules don't allow."""


@dataclass
class Facts:
    issue: int
    status: str | None            # None: not on the board
    open: bool
    ready_by_owner: bool          # the LATEST status change is the owner's move to Ready
    edited_after_ready: bool      # body edited after that Ready move
    implementer: str | None       # the single implementer:<name> label, else None
    legacy_label: bool
    blocked_by: list[int]         # open blockers
    slots_free: int               # concurrency minus cards In progress
    lock_alive: bool
    loop_result: str | None       # "READY" | "NEEDS-HUMAN" | None, from loop.json
    evidence_current: bool        # evidence.json patch id equals the PR head's
    pr_state: str | None          # "OPEN" | "MERGED" | "CLOSED" | None
    pending_feedback: bool        # a feedback file newer than the last loop start
    devops_verdict: str | None    # verb of the latest devops-<k>.md, if newer than the loop
    reason_given: bool            # the move came with a reason on stdin
    art_hold: str = ""
    pr_number: int | None = None  # the card's PR number, if it has one


@dataclass
class QueueLine:
    action: str
    issue: int
    status: str
    note: str


def _start_failures(f):
    """Why a Ready card can't start, in table order."""
    out = []
    if not f.open:
        out.append("the issue is closed")
    if f.legacy_label:
        out.append("labeled factory (legacy pipeline)")
    if not f.ready_by_owner:
        out.append("not moved to Ready by the owner")
    if f.edited_after_ready:
        out.append("edited after it was moved to Ready")
    if not f.implementer:
        out.append("needs exactly one implementer label")
    if f.art_hold:
        out.append(f.art_hold)
    if f.blocked_by:
        out.append(_blocked(f))
    if f.slots_free <= 0:
        out.append("no free slot")
    return out


def _blocked(f):
    return "blocked by " + ", ".join(f"#{n}" for n in f.blocked_by)


def _requirements(f, target):
    """The unmet requirements for the move, or None if no rule covers it."""
    src = f.status
    if target == "Done":  # Done → Done too: GitHub's own workflow moves a merged card first
        return [] if f.pr_state == "MERGED" else ["the PR isn't merged"]
    if src == "Ready" and target == "In progress":
        return _start_failures(f)
    if src in ("Merging", "Needs human") and target == "In progress":
        out = []
        if f.art_hold:
            out.append(f.art_hold)
        if f.blocked_by:
            out.append(_blocked(f))
        if f.slots_free <= 0:
            out.append("no free slot")
        if not (f.pending_feedback
                or (src == "Merging" and f.devops_verdict in FEEDBACK_VERDICTS)):
            out.append("no pending feedback or devops verdict asking for another round")
        return out
    if src == "In progress" and target == "Merging":
        out = []
        if not f.evidence_current:
            out.append("no evidence for the PR's current head")
        if f.pr_state != "OPEN":
            out.append("the PR isn't open")
        return out
    if target == "Needs human" and src in ("Ready", "In progress", "Merging"):
        return [] if f.reason_given else ["no reason given"]
    if src == "Needs human" and target == "Backlog":
        return [] if f.reason_given else ["no reason given"]
    return None


def check_move(f, target):
    """Raise Refused, naming every missing requirement, unless the move is allowed."""
    if f.status is None:
        raise Refused(f"refused: #{f.issue} isn't on the board")
    head = f"refused: #{f.issue} {f.status} → {target}"
    if f.status not in STATUSES:
        raise Refused(f"{head}: {f.status!r} isn't a board status")
    if target not in STATUSES:
        raise Refused(f"{head}: {target!r} isn't a board status")
    if f.status == target and target != "Done":
        raise Refused(f"{head}: the card is already {target}")
    missing = _requirements(f, target)
    if missing is None:
        raise Refused(f"{head}: that move isn't allowed")
    if missing:
        raise Refused(f"{head}: " + "; ".join(missing))


def classify(f):
    """The PM's next action for the card, or None for Done, off the board, or a plain Backlog.

    A merged PR makes any other card done, whatever else is true of it.
    """
    def line(action, note=""):
        return QueueLine(action, f.issue, f.status, note)

    if f.status in (None, "Done"):
        return None
    if f.pr_state == "MERGED":
        return line("done")
    if f.status == "Ready":
        if f.legacy_label:
            return line("skip", "labeled factory (legacy pipeline)")
        if not f.ready_by_owner:
            return line("skip", "not moved to Ready by the owner")
        problems = []
        if not f.open:
            problems.append("the issue is closed")
        if f.edited_after_ready:
            problems.append("edited after it was moved to Ready")
        if not f.implementer:
            problems.append("needs exactly one implementer label")
        if problems:
            return line("refuse", "; ".join(problems))
        if f.blocked_by:
            return line("blocked", _blocked(f))
        if f.slots_free <= 0:
            return line("hold", "no free slot")
        if f.art_hold:
            return line("hold", f.art_hold)
        return line("start", f"implementer:{f.implementer}")
    if f.status == "In progress":
        if f.lock_alive:
            return line("running")
        if f.loop_result == "READY":
            return line("ready", f"PR #{f.pr_number}" if f.pr_number is not None else "")
        if f.loop_result == "NEEDS-HUMAN":
            return line("needs-human")
        if f.art_hold or f.blocked_by:
            return line("hold", f.art_hold or _blocked(f))
        return line("resume")
    if f.status == "Merging":
        if f.pr_state == "CLOSED":
            return line("needs-human", "PR closed without merging")
        if f.lock_alive:
            return line("running")
        if f.devops_verdict in FEEDBACK_VERDICTS and (f.art_hold or f.blocked_by):
            return line("hold", f.art_hold or _blocked(f))
        return line("babysit")
    if f.status == "Needs human":
        if f.pending_feedback:
            if f.art_hold or f.blocked_by:
                return line("hold", f.art_hold or _blocked(f))
            return line("feedback") if f.slots_free > 0 else line("hold", "no free slot")
        return line("wait")
    return None
