import io
import json
import sys
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, config, coordinator, rules, spending  # noqa: E402
from test_board import BoardTest, CFG, issue_card  # noqa: E402


class CoordinatorTest(BoardTest):
    def setUp(self):
        super().setUp()
        self.pm = coordinator.Coordinator(self.fake)
        self.pm.launch = mock.Mock()
        patch = mock.patch("builtins.print")
        patch.start()
        self.addCleanup(patch.stop)

    def test_owner_pickup_once_and_resume(self):
        line = next(x for x in board.queue_lines(self.fake, CFG) if x.issue == 12)
        self.pm.dispatch(line)
        self.pm.launch.assert_called_once_with(12, "implement")
        self.assertTrue(board.read_card(12))
        self.pm.active[12] = (None, None)
        resume = rules.QueueLine("resume", 12, "In progress", "")
        self.pm.dispatch(resume)
        self.pm.launch.assert_called_once()
        self.pm.active.clear()
        self.pm.dispatch(resume)
        self.pm.launch.assert_called_with(12, "implement", "--resume")

    def test_hold_and_wait_do_nothing(self):
        for action in ("hold", "blocked", "skip", "wait", "running"):
            self.pm.dispatch(rules.QueueLine(action, 12, "Ready", ""))
        self.pm.launch.assert_not_called()
        self.assertFalse(self.fake.status_writes)

    def test_recover_loop_reason(self):
        self.fake.issues[12].status = "In progress"
        board.pickup(self.fake, CFG, issue_card())
        (board.card_dir(12) / "loop.json").write_text('{"result":"NEEDS-HUMAN: budget reached"}')
        self.pm.dispatch(rules.QueueLine("needs-human", 12, "In progress", ""))
        self.assertIn("budget reached", self.fake.comments[-1][-1])

    def test_recheck_persists_across_restart(self):
        self.fake.issues[12].status = "Merging"
        board.pickup(self.fake, CFG, issue_card())
        (board.card_dir(12) / "devops-1.md").write_text("RECHECK: changed diff")
        self.pm.dispatch(rules.QueueLine("babysit", 12, "Merging", ""))
        self.pm.launch.assert_called_once_with(12, "implement")

    def test_wait_does_not_trigger_immediate_retry_or_comment(self):
        child = mock.Mock(returncode=0)
        self.pm.active[12] = child, io.StringIO("WAITING: CI running")
        self.assertFalse(self.pm.reap())
        self.assertFalse(self.pm.active)
        self.assertFalse(self.fake.comments)

    def test_run_failure_does_not_publish_stderr(self):
        child = mock.Mock(returncode=1)
        self.pm.active[12] = child, io.StringIO("run: private details")
        self.assertTrue(self.pm.reap())
        self.assertNotIn("private details", self.fake.comments[-1][-1])

    def test_usage_summary_and_limits_ignore_codex(self):
        board.pickup(self.fake, CFG, issue_card())
        folder = board.card_dir(12)
        runs = [{"runtime": "claude", "cost_usd": 1.5, "usage": {"output_tokens": 20}},
                {"runtime": "claude", "cost_usd": 1},
                {"runtime": "codex", "usage": {"output_tokens": 1234}}]
        (folder / "runs.jsonl").write_text("".join(json.dumps(r) + "\n" for r in runs))
        used = spending.total(folder)
        self.assertEqual((used.usd, used.output, used.missing), (2.5, 20, 1))
        self.assertTrue(used.exhausted({"output_tokens": 20}))
        self.assertTrue(used.exhausted({"usd": 2}))
        self.assertIsNone(used.exhausted({"usd": 3}))
        self.assertIn("20 output", board.summary(self.fake, [12])[0])
