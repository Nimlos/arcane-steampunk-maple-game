import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import rules  # noqa: E402


def facts(**overrides):
    """A Ready card that passes every check, with overrides."""
    base = dict(
        issue=12, status="Ready", open=True, ready_by_owner=True,
        edited_after_ready=False, implementer="coder", legacy_label=False,
        blocked_by=[], slots_free=2, lock_alive=False, loop_result=None,
        evidence_current=False, pr_state=None, pending_feedback=False,
        devops_verdict=None, reason_given=False,
    )
    base.update(overrides)
    return rules.Facts(**base)


class ClassifyReadyTest(unittest.TestCase):
    def test_owner_ready_card_starts(self):
        line = rules.classify(facts())
        self.assertEqual((line.action, line.note), ("start", "implementer:coder"))
        self.assertEqual((line.issue, line.status), (12, "Ready"))
        rules.check_move(facts(), "In progress")

    def test_latest_ready_move_by_factory_is_skipped(self):
        f = facts(ready_by_owner=False)
        self.assertEqual(rules.classify(f).action, "skip")
        with self.assertRaisesRegex(rules.Refused, "owner"):
            rules.check_move(f, "In progress")

    def test_edited_after_ready_is_refused(self):
        f = facts(edited_after_ready=True)
        self.assertEqual(rules.classify(f).action, "refuse")
        with self.assertRaisesRegex(rules.Refused, "edited"):
            rules.check_move(f, "In progress")

    def test_closed_issue_is_refused(self):
        self.assertEqual(rules.classify(facts(open=False)).action, "refuse")

    def test_missing_implementer_label_is_refused(self):
        f = facts(implementer=None)
        self.assertEqual(rules.classify(f).action, "refuse")
        with self.assertRaisesRegex(rules.Refused, "implementer"):
            rules.check_move(f, "In progress")

    def test_legacy_label_is_skipped(self):
        f = facts(legacy_label=True)
        line = rules.classify(f)
        self.assertEqual((line.action, line.note), ("skip", "labeled factory (legacy pipeline)"))
        with self.assertRaisesRegex(rules.Refused, "legacy"):
            rules.check_move(f, "In progress")

    def test_blocked_card_waits(self):
        line = rules.classify(facts(blocked_by=[2, 5]))
        self.assertEqual((line.action, line.note), ("blocked", "blocked by #2, #5"))
        with self.assertRaisesRegex(rules.Refused, "blocked by #2, #5"):
            rules.check_move(facts(blocked_by=[2, 5]), "In progress")

    def test_no_slot_holds(self):
        line = rules.classify(facts(slots_free=0))
        self.assertEqual((line.action, line.note), ("hold", "no free slot"))
        with self.assertRaisesRegex(rules.Refused, "slot"):
            rules.check_move(facts(slots_free=0), "In progress")

    def test_every_failure_is_named(self):
        with self.assertRaises(rules.Refused) as cm:
            rules.check_move(facts(ready_by_owner=False, blocked_by=[2]), "In progress")
        msg = str(cm.exception)
        self.assertIn("#12", msg)
        self.assertIn("owner", msg)
        self.assertIn("blocked by #2", msg)

    def test_ready_to_needs_human_needs_a_reason(self):
        rules.check_move(facts(reason_given=True), "Needs human")
        with self.assertRaisesRegex(rules.Refused, "reason"):
            rules.check_move(facts(), "Needs human")


class ClassifyOtherTest(unittest.TestCase):
    def test_backlog_and_done_have_no_line(self):
        self.assertIsNone(rules.classify(facts(status="Backlog")))
        self.assertIsNone(rules.classify(facts(status="Done")))

    def test_off_board_has_no_line(self):
        self.assertIsNone(rules.classify(facts(status=None)))

    def test_in_progress(self):
        c = lambda **k: rules.classify(facts(status="In progress", **k))
        self.assertEqual(c(lock_alive=True, loop_result="READY").action, "running")
        self.assertEqual(c(loop_result="READY", pr_state="OPEN").action, "ready")
        self.assertEqual(c(loop_result="NEEDS-HUMAN").action, "needs-human")
        self.assertEqual(c().action, "resume")

    def test_in_progress_ready_note_names_pr(self):
        line = rules.classify(facts(status="In progress", loop_result="READY", pr_number=47))
        self.assertEqual(line.note, "PR #47")

    def test_in_progress_ready_note_is_empty_without_a_pr(self):
        line = rules.classify(facts(status="In progress", loop_result="READY"))
        self.assertEqual(line.note, "")

    def test_merging(self):
        c = lambda **k: rules.classify(facts(status="Merging", **k))
        self.assertEqual(c(pr_state="MERGED").action, "done")
        self.assertEqual(c(pr_state="CLOSED").action, "needs-human")
        self.assertEqual(c(pr_state="CLOSED").note, "PR closed without merging")
        self.assertEqual(c(pr_state="OPEN", lock_alive=True).action, "running")
        self.assertEqual(c(pr_state="OPEN").action, "babysit")

    def test_a_merged_pr_is_done_from_any_status(self):
        for status in ("Backlog", "Ready", "In progress", "Merging", "Needs human"):
            with self.subTest(status=status):
                line = rules.classify(facts(status=status, pr_state="MERGED", lock_alive=True,
                                            pending_feedback=True))
                self.assertEqual((line.action, line.status), ("done", status))
        self.assertIsNone(rules.classify(facts(status="Done", pr_state="MERGED")))

    def test_needs_human(self):
        c = lambda **k: rules.classify(facts(status="Needs human", **k))
        self.assertEqual(c(pending_feedback=True).action, "feedback")
        self.assertEqual(c(pending_feedback=True, slots_free=0).action, "hold")
        self.assertEqual(c().action, "wait")


class CheckMoveTest(unittest.TestCase):
    def test_pm_cannot_move_to_ready(self):
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="Needs human", reason_given=True), "Ready")

    def test_backlog_only_moves_to_done_by_merge(self):
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="Backlog", reason_given=True), "In progress")
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="Backlog", reason_given=True), "Needs human")

    def test_merging_needs_evidence_for_the_current_head(self):
        rules.check_move(facts(status="In progress", evidence_current=True, pr_state="OPEN"), "Merging")
        with self.assertRaisesRegex(rules.Refused, "evidence"):
            rules.check_move(facts(status="In progress", evidence_current=False, pr_state="OPEN"), "Merging")
        with self.assertRaisesRegex(rules.Refused, "PR"):
            rules.check_move(facts(status="In progress", evidence_current=True, pr_state="CLOSED"), "Merging")

    def test_there_is_no_in_review_status(self):
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="In progress"), "In review")
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="In review"), "In progress")

    def test_move_to_current_status_is_refused(self):
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="In progress"), "In progress")

    def test_merging_back_to_in_progress_needs_devops_verdict(self):
        f = lambda **k: facts(status="Merging", **k)
        rules.check_move(f(devops_verdict="RECHECK"), "In progress")
        rules.check_move(f(devops_verdict="FIX-ROUND"), "In progress")
        rules.check_move(f(pending_feedback=True), "In progress")
        with self.assertRaisesRegex(rules.Refused, "feedback"):
            rules.check_move(f(devops_verdict="MERGE"), "In progress")
        with self.assertRaisesRegex(rules.Refused, "slot"):
            rules.check_move(f(devops_verdict="RECHECK", slots_free=0), "In progress")

    def test_needs_human_back_to_in_progress_needs_feedback(self):
        f = lambda **k: facts(status="Needs human", **k)
        rules.check_move(f(pending_feedback=True), "In progress")
        with self.assertRaisesRegex(rules.Refused, "feedback"):
            rules.check_move(f(devops_verdict="RECHECK"), "In progress")

    def test_closed_pr_needs_human(self):
        self.assertEqual(rules.classify(facts(status="Merging", pr_state="CLOSED")).action, "needs-human")

    def test_merged_pr_moves_to_done_from_any_status(self):
        for status in ("Backlog", "Ready", "In progress", "Merging", "Needs human"):
            rules.check_move(facts(status=status, pr_state="MERGED"), "Done")
        with self.assertRaisesRegex(rules.Refused, "merged"):
            rules.check_move(facts(status="Merging", pr_state="OPEN"), "Done")
        rules.check_move(facts(status="Done", pr_state="MERGED"), "Done")  # GitHub moved it
        with self.assertRaisesRegex(rules.Refused, "merged"):
            rules.check_move(facts(status="Done", pr_state="CLOSED"), "Done")
        with self.assertRaisesRegex(rules.Refused, "already"):
            rules.check_move(facts(status="Merging", reason_given=True), "Merging")

    def test_done_is_final(self):
        with self.assertRaises(rules.Refused):
            rules.check_move(facts(status="Done", reason_given=True), "Needs human")

    def test_needs_human_needs_a_reason(self):
        for status in ("In progress", "Merging"):
            rules.check_move(facts(status=status, reason_given=True), "Needs human")
            with self.assertRaisesRegex(rules.Refused, "reason"):
                rules.check_move(facts(status=status), "Needs human")

    def test_benching_needs_a_reason(self):
        rules.check_move(facts(status="Needs human", reason_given=True), "Backlog")
        with self.assertRaisesRegex(rules.Refused, "reason"):
            rules.check_move(facts(status="Needs human"), "Backlog")

    def test_off_board_card_is_refused(self):
        with self.assertRaisesRegex(rules.Refused, "isn't on the board"):
            rules.check_move(facts(status=None), "In progress")


if __name__ == "__main__":
    unittest.main()
