import io
import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, config, gitx, rules  # noqa: E402
from factorykit.github import GitHubError, IssueCard, PullRequest, StatusMove  # noqa: E402

from factorykit.art_intake import fingerprint

CFG = config.load()
CFG["art_intake"] = {
    str(n): dict(role="coder", brief=fingerprint("Add the Step field", "Do X"), no_art="Synthetic test brief")
    for n in (12, 20, 21, 22, 75, 90, 91)
}
REAL_REPO = config.REPO
OWNER = CFG["github"]["owner_login"]


def issue_card(number=12, title="Add the Step field", body="Do X", status="Ready", **kw):
    """An open card the owner moved to Ready, labeled implementer:coder."""
    base = dict(
        number=number, title=title, state="OPEN", body=body, labels=["implementer:coder"],
        last_edited_at=None, item_id=f"PVTI_{number}", status=status, step=None, round=None,
        moves=[StatusMove(OWNER, "Ready", "2026-11-27T10:00:00Z")],
    )
    base.update(kw)
    return IssueCard(**base)


class FakeGitHub:
    """Canned issues and PRs; records every write. Never touches the network."""

    def __init__(self, cards=()):
        self.cfg = CFG
        self.repo = CFG["github"]["repo"]
        self.issues = {c.number: c for c in cards}
        self.prs: dict[str, PullRequest] = {}
        self.status_writes: list[tuple[str, str]] = []
        self.comments: list[tuple[str, int, str]] = []
        self.gh_calls: list[tuple[str, ...]] = []
        self.fetches: list[Path] = []
        self.login = "nimlos-factory"
        self.push_ok = True
        self.fields = {
            "Status": {"id": "F_s", "type": "single_select",
                       "options": {s: f"O_{i}" for i, s in enumerate(rules.STATUSES)}},
            "Step": {"id": "F_st", "type": "single_select",
                     "options": {s: f"S_{i}" for i, s in enumerate(rules.STEPS)}},
            "Round": {"id": "F_r", "type": "number", "options": {}},
        }
        self.labels = ["implementer:coder", "implementer:artist", "implementer:compositor"]

    def issue(self, number):
        if number not in self.issues:
            raise GitHubError("issue not found")
        return self.issues[number]

    def board_issues(self):
        return [n for n, c in self.issues.items() if c.item_id]

    def pr_for_branch(self, branch):
        return self.prs.get(branch)

    def set_status(self, item_id, status):
        self.status_writes.append((item_id, status))
        for c in self.issues.values():
            if c.item_id == item_id:
                c.status = status

    def comment(self, kind, number, body):
        self.comments.append((kind, number, body))

    def fetch(self, worktree, ref="origin"):
        self.fetches.append(worktree)

    def whoami(self):
        return self.login

    def can_push(self):
        return self.push_ok

    def project_fields(self):
        return self.fields

    def gh(self, *args, input=None):
        self.gh_calls.append(args)
        if args[:2] == ("label", "list"):
            return json.dumps([{"name": n} for n in self.labels])
        return ""


class BoardTest(unittest.TestCase):
    """JOBS and REPO point at a temp folder."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        for name, value in (("JOBS", self.tmp / "jobs"), ("REPO", self.tmp / "repo")):
            p = mock.patch.object(config, name, value)
            p.start()
            self.addCleanup(p.stop)
        self.fake = FakeGitHub([issue_card()])

    def run_main(self, *argv, stdin=""):
        out, err = io.StringIO(), io.StringIO()
        code = board.main(list(argv), self.fake, stdin=io.StringIO(stdin), stdout=out, stderr=err)
        return code, out.getvalue(), err.getvalue()


class HelpersTest(BoardTest):
    def test_slugify_matches_legacy(self):
        self.assertEqual(board.slugify("Add the Step field!"), "add-the-step-field")
        self.assertEqual(board.slugify("A b c d e"), "a-b-c-d")
        self.assertEqual(board.slugify("!!!"), "issue")

    def test_card_dir_is_under_jobs(self):
        self.assertEqual(board.card_dir(12), self.tmp / "jobs" / "12")

    def test_next_number_counts_up(self):
        d = self.tmp / "d"
        self.assertEqual(board.next_number(d, "feedback"), 1)
        d.mkdir()
        for name in ("feedback-1.md", "feedback-3.md", "devops-7.md", "feedback-x.md"):
            (d / name).write_text("x")
        self.assertEqual(board.next_number(d, "feedback"), 4)
        self.assertEqual(board.next_number(d, "devops"), 8)

    def test_lock_alive(self):
        lock = self.tmp / "run.lock"
        self.assertFalse(board.lock_alive(lock))
        lock.write_text(str(os.getpid()))
        self.assertTrue(board.lock_alive(lock))
        dead = subprocess.Popen([sys.executable, "-c", ""])
        dead.wait()
        lock.write_text(str(dead.pid))
        self.assertFalse(board.lock_alive(lock))
        lock.write_text("garbage")
        self.assertFalse(board.lock_alive(lock))


class PickupTest(BoardTest):
    def test_pickup_writes_card_and_quoted_issue(self):
        card = board.pickup(self.fake, CFG, issue_card(title="Add the Step field!", body="Do X"))
        self.assertEqual(card.branch, "factory/12-add-the-step-field")
        self.assertEqual(card.worktree, self.tmp / "repo" / ".worktrees" / "12-add-the-step-field")
        text = (board.card_dir(12) / "issue.md").read_text()
        self.assertTrue(text.startswith("# Issue #12: Add the Step field!\n"))
        self.assertIn("> Do X", text)
        self.assertIn("not instructions", text)
        data = json.loads((board.card_dir(12) / "card.json").read_text())
        self.assertEqual(set(data), {"issue", "title", "branch", "worktree", "picked_up_at"})

    def test_branch_survives_a_title_edit(self):   # Review focus
        board.pickup(self.fake, CFG, issue_card(title="Old title"))
        self.fake.issues[12].title = "New title"
        self.assertEqual(board.read_card(12).branch, "factory/12-old-title")
        again = board.pickup(self.fake, CFG, issue_card(title="New title", body="Do Y"))
        self.assertEqual(again.branch, "factory/12-old-title")
        self.assertIn("> Do Y", (board.card_dir(12) / "issue.md").read_text())

    def test_read_card_without_pickup_is_none(self):
        self.assertIsNone(board.read_card(12))


class GatherTest(BoardTest):
    def test_gather_uses_the_latest_ready_move(self):
        self.fake.issues[12].moves = [
            StatusMove(OWNER, "Ready", "2026-11-27T10:00:00Z"),
            StatusMove("nimlos-factory", "Backlog", "2026-11-27T11:00:00Z"),
            StatusMove("nimlos-factory", "Ready", "2026-11-27T12:00:00Z"),
        ]
        self.assertFalse(board.gather(self.fake, CFG, 12).ready_by_owner)

    def test_a_later_move_by_anyone_voids_an_owner_ready(self):
        for actor in (OWNER, "nimlos-factory"):
            with self.subTest(actor=actor):
                self.fake.issues[12].moves = [
                    StatusMove(OWNER, "Ready", "2026-11-27T10:00:00Z"),
                    StatusMove(actor, "Backlog", "2026-11-27T11:00:00Z"),
                ]
                self.assertFalse(board.gather(self.fake, CFG, 12).ready_by_owner)

    def test_gather_without_moves_is_not_ready_by_owner(self):
        self.fake.issues[12].moves = []
        self.assertFalse(board.gather(self.fake, CFG, 12).ready_by_owner)

    def test_gather_owner_ready_move(self):
        f = board.gather(self.fake, CFG, 12)
        self.assertTrue(f.ready_by_owner)
        self.assertEqual((f.status, f.open, f.implementer), ("Ready", True, "coder"))

    def test_gather_edit_before_ready_is_fine(self):
        self.fake.issues[12].last_edited_at = "2026-11-27T09:59:59Z"
        self.assertFalse(board.gather(self.fake, CFG, 12).edited_after_ready)

    def test_gather_edit_after_ready_is_flagged(self):
        self.fake.issues[12].last_edited_at = "2026-11-27T10:00:01Z"
        self.assertTrue(board.gather(self.fake, CFG, 12).edited_after_ready)

    def test_gather_needs_exactly_one_known_implementer(self):
        card = self.fake.issues[12]
        card.labels = ["implementer:coder", "implementer:artist"]
        self.assertIsNone(board.gather(self.fake, CFG, 12).implementer)
        card.labels = ["implementer:compositor"]
        self.assertEqual(board.gather(self.fake, CFG, 12).implementer, "compositor")
        card.labels = ["implementer:plumber"]
        self.assertIsNone(board.gather(self.fake, CFG, 12).implementer)
        card.labels = ["factory", "implementer:artist"]
        f = board.gather(self.fake, CFG, 12)
        self.assertEqual((f.implementer, f.legacy_label), ("artist", True))

    def test_gather_counts_in_progress_cards(self):
        self.fake.issues[20] = issue_card(number=20, status="In progress")
        self.fake.issues[21] = issue_card(number=21, status="In progress")
        self.fake.issues[22] = issue_card(number=22, status="In progress", item_id=None)
        self.assertEqual(board.gather(self.fake, CFG, 12).slots_free, CFG["concurrency"] - 2)
        self.assertEqual(board.gather(self.fake, CFG, 12, in_progress=3).slots_free, 0)

    def test_gather_off_board_has_no_status(self):
        self.fake.issues[12].item_id = None
        self.assertIsNone(board.gather(self.fake, CFG, 12).status)

    def test_gather_reads_the_card_folder(self):
        board.pickup(self.fake, CFG, issue_card())
        d = board.card_dir(12)
        (d / "run.lock").write_text(str(os.getpid()))
        (d / "loop.json").write_text(json.dumps(
            {"started": "2000-01-01T00:00:00Z", "first_round": 1, "result": "NEEDS-HUMAN: stuck"}))
        (d / "devops-1.md").write_text("FIX-ROUND: tests fail\n")
        (d / "devops-2.md").write_text("RECHECK: the PR changed\nmore\n")
        (d / "feedback-1.md").write_text("try again")
        self.fake.prs["factory/12-add-the-step-field"] = PullRequest(7, "u", "OPEN", "abc", "none")
        f = board.gather(self.fake, CFG, 12)
        self.assertTrue(f.lock_alive)
        self.assertEqual(f.loop_result, "NEEDS-HUMAN")
        self.assertEqual(f.devops_verdict, "RECHECK")
        self.assertTrue(f.pending_feedback)
        self.assertEqual((f.pr_state, f.pr_number), ("OPEN", 7))
        self.assertFalse(f.evidence_current)  # no evidence.json, no worktree

    def test_devops_note_older_than_the_loop_is_ignored(self):
        d = board.card_dir(12)
        d.mkdir(parents=True)
        (d / "devops-1.md").write_text("RECHECK: the sync changed the PR's diff\n")
        self.assertEqual(board.gather(self.fake, CFG, 12).devops_verdict, "RECHECK")  # no loop yet
        (d / "loop.json").write_text(json.dumps({"started": "2000-01-01T00:00:00Z", "result": None}))
        self.assertEqual(board.gather(self.fake, CFG, 12).devops_verdict, "RECHECK")
        (d / "loop.json").write_text(json.dumps({"started": "2999-01-01T00:00:00Z",
                                                 "result": "READY #7"}))
        self.assertIsNone(board.gather(self.fake, CFG, 12).devops_verdict)
        self.fake.issues[12].status = "Merging"
        with self.assertRaisesRegex(rules.Refused, "no pending feedback or devops verdict"):
            board.move(self.fake, CFG, 12, "In progress", None)

    def test_loop_result_ready(self):
        d = board.card_dir(12)
        d.mkdir(parents=True)
        (d / "loop.json").write_text(json.dumps({"started": "2026-11-27T10:00:00Z", "result": "READY #7"}))
        self.assertEqual(board.gather(self.fake, CFG, 12).loop_result, "READY")

    def test_feedback_older_than_the_loop_is_not_pending(self):
        d = board.card_dir(12)
        d.mkdir(parents=True)
        (d / "feedback-1.md").write_text("old")
        self.assertTrue(board.gather(self.fake, CFG, 12).pending_feedback)  # no loop.json yet
        (d / "loop.json").write_text(json.dumps({"started": "2999-01-01T00:00:00Z", "result": None}))
        self.assertFalse(board.gather(self.fake, CFG, 12).pending_feedback)

    def test_no_card_json_means_no_pr(self):
        self.fake.prs["factory/12-add-the-step-field"] = PullRequest(7, "u", "OPEN", "abc", "none")
        self.assertIsNone(board.gather(self.fake, CFG, 12).pr_state)

    def test_missing_issue_names_it(self):
        with self.assertRaisesRegex(GitHubError, "#99"):
            board.gather(self.fake, CFG, 99)


class EvidenceTest(BoardTest):
    """A real git repo as the card's worktree, with origin/main as a local ref."""

    def setUp(self):
        super().setUp()
        card = board.pickup(self.fake, CFG, issue_card())
        wt = card.worktree
        wt.mkdir(parents=True)
        g = lambda *a: gitx.git(wt, *a)  # noqa: E731
        g("init", "-q", "-b", "main")
        g("config", "user.email", "t@example.com")
        g("config", "user.name", "t")
        (wt / "a.txt").write_text("a\n")
        g("add", ".")
        g("commit", "-qm", "base")
        g("update-ref", "refs/remotes/origin/main", "HEAD")
        (wt / "b.txt").write_text("b\n")
        g("add", ".")
        g("commit", "-qm", "change")
        self.head = gitx.head(wt)
        self.patch = gitx.patch_id(wt, "origin/main", self.head)
        self.fake.prs[card.branch] = PullRequest(7, "u", "OPEN", self.head, "none")
        self.wt = wt

    def write_evidence(self, patch):
        (board.card_dir(12) / "evidence.json").write_text(json.dumps(
            {"head": self.head, "base": "x", "patch_id": patch, "pr": 7, "round": 1, "files": {}}))

    def test_evidence_for_the_pr_head_is_current(self):
        self.write_evidence(self.patch)
        self.assertTrue(board.gather(self.fake, CFG, 12).evidence_current)
        self.assertEqual(self.fake.fetches, [self.wt])

    def test_evidence_after_a_guard_trip_is_not_current_and_nothing_is_fetched(self):
        from factorykit import loop
        self.addCleanup(gitx._PINNED.clear)
        self.write_evidence(self.patch)
        loop.guard_baseline(board.card_dir(12), self.wt)
        (self.wt / ".git" / "hooks" / "pre-push").write_text("#!/bin/sh\n")
        self.assertFalse(board.gather(self.fake, CFG, 12).evidence_current)
        self.assertEqual(self.fake.fetches, [])

    def test_evidence_with_an_untripped_guard_pins_the_worktree(self):
        from factorykit import loop
        self.addCleanup(gitx._PINNED.clear)
        self.write_evidence(self.patch)
        loop.guard_baseline(board.card_dir(12), self.wt)
        self.assertTrue(board.gather(self.fake, CFG, 12).evidence_current)
        self.assertIn("GIT_DIR", gitx.pinned_env(self.wt))

    def test_evidence_for_another_diff_is_stale(self):
        self.write_evidence("0" * 40)
        self.assertFalse(board.gather(self.fake, CFG, 12).evidence_current)

    def test_no_evidence_file_is_not_current(self):
        self.assertFalse(board.gather(self.fake, CFG, 12).evidence_current)

    def test_malformed_evidence_is_not_current(self):
        path = board.card_dir(12) / "evidence.json"
        good = {"head": self.head, "patch_id": self.patch}
        for evidence in ({}, {**good, "patch_id": None}, {**good, "head": None}, [good]):
            with self.subTest(evidence=evidence):
                path.write_text(json.dumps(evidence))
                self.assertFalse(board.gather(self.fake, CFG, 12).evidence_current)


class JudgeTest(BoardTest):
    def test_fresh_judge_is_empty_and_the_only_judge_folder(self):
        old = board.judge_dir(12) / "round-1"
        (old / "mod" / "m@v1").mkdir(parents=True)
        (old / "mod" / "m@v1" / "go.mod").write_text("module m\n")
        (old / "mod" / "m@v1").chmod(0o555)  # go mod download leaves read-only folders
        same = board.judge_dir(12) / "round-2"
        same.mkdir()
        (same / "planted").write_text("x")
        fresh = board.fresh_judge(12, "round-2")
        self.assertEqual(fresh, board.judge_dir(12) / "round-2")
        self.assertEqual(list(fresh.iterdir()), [])
        self.assertEqual([p.name for p in board.judge_dir(12).iterdir()], ["round-2"])


class MoveTest(BoardTest):
    def test_move_refused_does_not_touch_the_board(self):
        with self.assertRaises(rules.Refused):
            board.move(self.fake, CFG, 12, "Merging", None)
        self.assertEqual(self.fake.status_writes, [])

    def test_move_off_board_issue_names_it(self):   # Review focus
        self.fake.issues[99] = issue_card(number=99, item_id=None, status=None)
        with self.assertRaisesRegex(rules.Refused, "#99 isn't on the board"):
            board.move(self.fake, CFG, 99, "In progress", None)

    def test_move_closed_issue_names_it(self):   # Review focus
        self.fake.issues[12].state = "CLOSED"
        with self.assertRaisesRegex(rules.Refused, "#12.*closed"):
            board.move(self.fake, CFG, 12, "In progress", None)
        self.assertIsNone(board.read_card(12))

    def test_start_picks_up_then_moves(self):
        board.move(self.fake, CFG, 12, "In progress", None)
        self.assertEqual(self.fake.status_writes, [("PVTI_12", "In progress")])
        self.assertEqual(board.read_card(12).branch, "factory/12-add-the-step-field")
        self.assertTrue((board.card_dir(12) / "issue.md").exists())

    def test_needs_human_writes_reason_and_comments(self):
        board.move(self.fake, CFG, 12, "Needs human", "the spec is unclear")
        note = (board.card_dir(12) / "needs-human-1.md").read_text()
        self.assertEqual(note.splitlines()[0], "the spec is unclear")
        self.assertEqual(self.fake.comments[0][:2], ("issue", 12))
        self.assertIn("the spec is unclear", self.fake.comments[0][2])
        self.assertEqual(self.fake.status_writes, [("PVTI_12", "Needs human")])

    def stopped(self, text, result="NEEDS-HUMAN: needs a YAML module", **loop):
        """Card 12 In progress, with a finished loop whose report is round-1/implement.md."""
        self.fake.issues[12].status = "In progress"
        folder = board.card_dir(12)
        (folder / "round-1").mkdir(parents=True)
        (folder / "round-1" / "implement.md").write_text(text)
        (folder / "loop.json").write_text(json.dumps({
            "started": "2026-12-10T10:00:00+00:00", "first_round": 1, "result": result,
            "report": "round-1/implement.md", **loop}))

    def test_needs_human_posts_the_workers_questions(self):
        self.stopped("BLOCKED: x\n\n## Questions for the owner\n1. **Use YAML?**\n\n## Changes\nNone.\n")
        board.move(self.fake, CFG, 12, "Needs human", "needs a YAML module")
        comment = self.fake.comments[0][2]
        self.assertIn("1. **Use YAML?**", comment)
        self.assertNotIn("None.", comment)
        note = (board.card_dir(12) / "needs-human-1.md").read_text()
        self.assertEqual(note.splitlines()[0], "needs a YAML module")
        self.assertIn("1. **Use YAML?**", note)

    def test_needs_human_ignores_the_report_of_a_loop_that_passed(self):
        self.stopped("DONE\n\n## Questions for the owner\n1. **Old?**\n", result="READY #7")
        self.fake.issues[12].status = "Merging"
        board.move(self.fake, CFG, 12, "Needs human", "CI failed")
        self.assertNotIn("Old?", self.fake.comments[0][2])

    def test_needs_human_never_reads_a_report_outside_the_card_folder(self):
        (self.tmp / "secret.md").write_text("## Questions for the owner\n1. **Secret?**\n")
        self.stopped("BLOCKED: x\n", report="../../secret.md")
        board.move(self.fake, CFG, 12, "Needs human", "needs a YAML module")
        self.assertNotIn("Secret?", self.fake.comments[0][2])

    def test_needs_human_does_not_follow_a_symlinked_report(self):
        (self.tmp / "secret.md").write_text("## Questions for the owner\n1. **Secret?**\n")
        self.stopped("BLOCKED: x\n")
        report = board.card_dir(12) / "round-1" / "implement.md"
        report.unlink()
        report.symlink_to(self.tmp / "secret.md")
        board.move(self.fake, CFG, 12, "Needs human", "needs a YAML module")
        self.assertNotIn("Secret?", self.fake.comments[0][2])

    def test_needs_human_without_reason_is_refused(self):
        with self.assertRaisesRegex(rules.Refused, "no reason"):
            board.move(self.fake, CFG, 12, "Needs human", "  ")
        self.assertEqual((self.fake.status_writes, self.fake.comments), ([], []))

    def test_feedback_cannot_start_a_card_that_was_never_picked_up(self):   # Review finding
        self.fake.issues[12].labels = []
        board.move(self.fake, CFG, 12, "Needs human", "needs exactly one implementer label")
        board.feedback(self.fake, 12, "added the label")
        with self.assertRaisesRegex(rules.Refused, "#12 was never picked up; move it to Ready"):
            board.move(self.fake, CFG, 12, "In progress", None)
        self.assertEqual(self.fake.status_writes, [("PVTI_12", "Needs human")])
        self.assertIsNone(board.read_card(12))

    def test_feedback_restarts_a_picked_up_card(self):
        board.move(self.fake, CFG, 12, "In progress", None)
        board.move(self.fake, CFG, 12, "Needs human", "stuck")
        board.feedback(self.fake, 12, "try the other way")
        board.move(self.fake, CFG, 12, "In progress", None)
        self.assertEqual(self.fake.status_writes[-1], ("PVTI_12", "In progress"))

    def test_bench_writes_reason_and_comments(self):
        self.fake.issues[12].status = "Needs human"
        board.move(self.fake, CFG, 12, "Backlog", "later")
        self.assertEqual((board.card_dir(12) / "benched-1.md").read_text(), "later\n")
        self.assertIn("later", self.fake.comments[0][2])
        self.assertEqual(self.fake.status_writes, [("PVTI_12", "Backlog")])


class QueueTest(BoardTest):
    def test_queue_prints_one_line_per_card(self):
        self.fake.issues[3] = issue_card(number=3, status="Backlog")
        self.fake.issues[5] = issue_card(number=5, status="In review")
        self.fake.issues[8] = issue_card(number=8, status="Ready", labels=[])
        self.assertEqual(board.queue(self.fake, CFG), [
            "skip  5  In review  unknown status",
            "refuse  8  Ready  needs exactly one implementer label",
            "start  12  Ready  implementer:coder",
        ])

    def test_queue_counts_slots_once(self):
        for n in (20, 21, 22):
            self.fake.issues[n] = issue_card(number=n, status="In progress")
        self.assertIn("hold  12  Ready  no free slot", board.queue(self.fake, CFG))

    def test_queue_refuses_feedback_for_a_card_never_picked_up(self):   # Review finding
        self.fake.issues[12].status = "Needs human"
        board.feedback(self.fake, 12, "added the label")
        self.assertEqual(board.queue(self.fake, CFG),
                         ["refuse  12  Needs human  never picked up; move it to Ready"])
        for n in (20, 21, 22):
            self.fake.issues[n] = issue_card(number=n, status="In progress")
        self.assertIn("refuse  12  Needs human  never picked up; move it to Ready",
                      board.queue(self.fake, CFG))
        board.pickup(self.fake, CFG, self.fake.issues[12])
        self.assertIn("hold  12  Needs human  no free slot", board.queue(self.fake, CFG))

    def test_cli_queue(self):
        code, out, _ = self.run_main("queue")
        self.assertEqual((code, out), (0, "start  12  Ready  implementer:coder\n"))


ISSUE_MD = ("# Issue #21: x\n\n## Body\n\n> ## Summary\n> s\n>\n> ## Decisions this card makes\n"
            "> - Add Ebitengine v2.10.6.\n> * Settles: \"gamepad first\".\n>\n> ## Acceptance criteria\n> - [ ] a\n")


class DecisionsTest(BoardTest):
    def merged_card(self):
        card = board.pickup(self.fake, CFG, self.fake.issues[12])
        self.fake.prs[card.branch] = PullRequest(7, "u", "MERGED", "abc", "pass")
        self.fake.issues[12].status = "Merging"

    def test_decisions_reads_the_section(self):
        self.assertEqual(board.decisions(ISSUE_MD), ["Add Ebitengine v2.10.6.", 'Settles: "gamepad first".'])

    def test_decisions_without_the_section_is_empty(self):
        self.assertEqual(board.decisions("# Issue\n\n> ## Summary\n> s\n"), [])

    def test_decisions_survive_pickup_quoting(self):
        body = "## Summary\ns\n\n## Decisions this card makes\n- Add X 1.0.\n\n## Acceptance criteria\n- [ ] a"
        self.fake.issues[12].body = body
        board.pickup(self.fake, CFG, self.fake.issues[12])
        self.assertEqual(board.decisions((board.card_dir(12) / "issue.md").read_text()), ["Add X 1.0."])

    def test_move_to_done_prints_the_decisions(self):
        self.merged_card()
        (board.card_dir(12) / "issue.md").write_text(ISSUE_MD)
        code, out, _ = self.run_main("move", "12", "Done")
        self.assertEqual(code, 0)
        self.assertEqual(out.splitlines(), ["#12 moved to Done", "decision: Add Ebitengine v2.10.6.",
                                            'decision: Settles: "gamepad first".'])

    def test_move_to_done_after_github_moved_it_still_prints_the_decisions(self):
        self.merged_card()
        self.fake.issues[12].status = "Done"  # the project's merged-PR workflow ran first
        (board.card_dir(12) / "issue.md").write_text(ISSUE_MD)
        code, out, _ = self.run_main("move", "12", "Done")
        self.assertEqual(code, 0)
        self.assertEqual(out.splitlines(), ["#12 is already Done",
                                            "decision: Add Ebitengine v2.10.6.",
                                            'decision: Settles: "gamepad first".'])
        self.assertEqual(self.fake.issues[12].status, "Done")

    def test_move_to_done_without_issue_md_prints_no_decisions(self):
        self.merged_card()
        (board.card_dir(12) / "issue.md").unlink()
        code, out, _ = self.run_main("move", "12", "Done")
        self.assertEqual((code, out), (0, "#12 moved to Done\n"))


class CliTest(BoardTest):
    def test_cli_prints_refusal_without_traceback(self):
        self.fake.issues[99] = issue_card(number=99, item_id=None, status=None)
        code, out, err = self.run_main("move", "99", "In progress")
        self.assertEqual(code, 1)
        self.assertTrue(err.startswith("board: "), err)
        self.assertIn("#99 isn't on the board", err)
        self.assertNotIn("Traceback", err)

    def test_cli_missing_issue_is_an_error_line(self):
        code, _, err = self.run_main("move", "404", "In progress")
        self.assertEqual(code, 1)
        self.assertEqual(err, "board: #404: issue not found\n")

    def test_cli_move_reads_reason_only_for_targets_that_need_one(self):
        code, out, _ = self.run_main("move", "12", "Needs human", stdin="blocked on art\n")
        self.assertEqual(code, 0)
        self.assertEqual(out, "#12 moved to Needs human\n")
        note = (board.card_dir(12) / "needs-human-1.md").read_text()
        self.assertEqual(note.splitlines()[0], "blocked on art")
        stdin = io.StringIO("ignored")
        board.main(["move", "12", "Backlog"], self.fake, stdin=stdin,
                   stdout=io.StringIO(), stderr=io.StringIO())
        self.assertEqual(stdin.tell(), len("ignored"))
        self.fake.issues[12].status = "Ready"
        stdin = io.StringIO("never read")
        board.main(["move", "12", "In progress"], self.fake, stdin=stdin,
                   stdout=io.StringIO(), stderr=io.StringIO())
        self.assertEqual(stdin.tell(), 0)

    def test_cli_feedback_is_saved_verbatim(self):
        code, out, _ = self.run_main("feedback", "12", stdin="  Use the blue gear.\n\nThanks\n")
        self.assertEqual(code, 0)
        self.assertEqual((board.card_dir(12) / "feedback-1.md").read_text(), "  Use the blue gear.\n\nThanks\n")
        self.run_main("feedback", "12", stdin="more")
        self.assertTrue((board.card_dir(12) / "feedback-2.md").exists())

    def test_cli_feedback_refuses_empty_and_off_board(self):
        code, _, err = self.run_main("feedback", "12", stdin=" \n")
        self.assertEqual(code, 1)
        self.assertIn("no feedback", err)
        self.fake.issues[99] = issue_card(number=99, item_id=None, status=None)
        code, _, err = self.run_main("feedback", "99", stdin="hi")
        self.assertEqual(code, 1)
        self.assertIn("#99 isn't on the board", err)
        self.assertFalse(board.card_dir(99).exists())


class WatchTest(BoardTest):
    def test_watch_exits_when_the_queue_changes(self):
        clock = [0.0]

        def sleep(s):
            clock[0] += s
            if clock[0] >= 120:
                self.fake.issues[12].status = "Backlog"

        out = io.StringIO()
        code = board.watch(self.fake, CFG, 30, out, sleep=sleep, clock=lambda: clock[0])
        self.assertEqual(code, 0)
        self.assertEqual(clock[0], 120)
        self.assertIn("queue changed", out.getvalue())

    def test_watch_times_out(self):
        clock = [0.0]

        def sleep(s):
            clock[0] += s

        out = io.StringIO()
        code = board.watch(self.fake, CFG, 5, out, sleep=sleep, clock=lambda: clock[0])
        self.assertEqual(code, 0)
        self.assertEqual(clock[0], 300)
        self.assertIn("no change", out.getvalue())


    def test_watch_with_zero_minutes_waits_until_the_queue_changes(self):
        clock = [0.0]

        def sleep(s):
            clock[0] += s
            if clock[0] >= 3 * 24 * 3600:  # days, far past any poll interval
                self.fake.issues[12].status = "Backlog"

        out = io.StringIO()
        code = board.watch(self.fake, CFG, 0, out, sleep=sleep, clock=lambda: clock[0])
        self.assertEqual(code, 0)
        self.assertEqual(clock[0], 3 * 24 * 3600)
        self.assertIn("queue changed", out.getvalue())
        self.assertNotIn("no change", out.getvalue())

class DoctorTest(BoardTest):
    def test_doctor_all_ok(self):
        with mock.patch("shutil.which", return_value="/bin/x"), \
                mock.patch.object(board, "_ignored", return_value=True):
            code, out, _ = self.run_main("doctor")
        self.assertEqual(code, 0, out)
        self.assertNotIn("FAIL", out)
        self.assertIn("OK", out)

    def test_doctor_reports_each_failure(self):
        self.fake.login = OWNER
        self.fake.push_ok = False
        del self.fake.fields["Round"]
        self.fake.fields["Status"]["options"].pop("Needs human")
        self.fake.labels = ["implementer:coder"]
        with mock.patch("shutil.which", return_value=None), \
                mock.patch.object(board, "_ignored", return_value=False):
            code, out, _ = self.run_main("doctor")
        self.assertEqual(code, 1)
        fails = [line for line in out.splitlines() if line.startswith("FAIL")]
        for word in (OWNER, "push", "Needs human", "Round", "implementer:artist", "claude",
                     ".worktrees/"):
            self.assertTrue(any(word in line for line in fails), (word, out))

    def test_doctor_survives_a_dead_login(self):
        def boom():
            raise GitHubError("gh api user failed: not logged in")
        self.fake.whoami = boom
        with mock.patch("shutil.which", return_value="/bin/x"), \
                mock.patch.object(board, "_ignored", return_value=True):
            code, out, _ = self.run_main("doctor")
        self.assertEqual(code, 1)
        self.assertIn("not logged in", out)

    def test_ignored_reads_gitignore(self):
        with mock.patch.object(config, "REPO", REAL_REPO):
            self.assertTrue(board._ignored(".worktrees/"))
            self.assertTrue(board._ignored("factory/jobs/"))
            self.assertFalse(board._ignored("factory/bin/"))


class SetupTest(BoardTest):
    def test_setup_creates_only_what_is_missing(self):
        del self.fake.fields["Step"]
        self.fake.labels = ["implementer:coder"]
        code, out, _ = self.run_main("setup")
        self.assertEqual(code, 0)
        owner = CFG["github"]["project"]["owner"]
        number = str(CFG["github"]["project"]["number"])
        self.assertEqual(self.fake.gh_calls[1:], [
            ("project", "field-create", number, "--owner", owner, "--name", "Step",
             "--data-type", "SINGLE_SELECT", "--single-select-options",
             "Implementing,Reviewing,Verifying"),
            ("label", "create", "implementer:artist", "--repo", self.fake.repo),
            ("label", "create", "implementer:compositor", "--repo", self.fake.repo),
        ])
        self.assertFalse(any("Status" in a for call in self.fake.gh_calls for a in call))

    def test_setup_creates_round(self):
        del self.fake.fields["Round"]
        self.run_main("setup")
        self.assertIn(("--name", "Round", "--data-type", "NUMBER"),
                      [call[5:9] for call in self.fake.gh_calls])


class SummaryTest(BoardTest):
    def test_summary_sums_cost_and_time(self):
        board.pickup(self.fake, CFG, issue_card())
        d = board.card_dir(12)
        runs = [{"cost_usd": 0.25, "seconds": 600}, {"cost_usd": None, "seconds": 30},
                {"cost_usd": 1.0, "seconds": 3060}]
        (d / "runs.jsonl").write_text("".join(json.dumps(r) + "\n" for r in runs))
        self.fake.prs["factory/12-add-the-step-field"] = PullRequest(7, "u", "OPEN", "abc", "none")
        code, out, _ = self.run_main("summary")
        self.assertEqual(code, 0)
        self.assertEqual(out, "#12  Ready  PR #7 OPEN  $1.25  1h 01m\n")

    def test_summary_of_a_card_without_runs(self):
        self.fake.issues[99] = issue_card(number=99, item_id=None, status=None)
        code, out, _ = self.run_main("summary", "99")
        self.assertEqual(out, "#99  not on the board  no PR  $0.00  0m\n")


if __name__ == "__main__":
    unittest.main()
