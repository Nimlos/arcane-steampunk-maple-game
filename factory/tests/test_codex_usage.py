import json
import sys
import tempfile
import time
import unittest
from datetime import datetime
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, codex_usage, config, loop, workers  # noqa: E402
from test_board import CFG, FakeGitHub, issue_card  # noqa: E402
from test_loop import PASS, Script  # noqa: E402


LIMIT = "You’ve hit your usage limit. Upgrade or try again at 3:20 PM."
ERROR = json.dumps({"type": "turn.failed", "error": {"message": LIMIT}})


class UsageTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.jobs = Path(tmp.name)
        self.card = self.jobs / "50"
        self.card.mkdir()
        (self.card / "issue.md").write_text("storyboard")

    def test_usage_only_from_runtime(self):
        data = {"input_tokens": 626705, "cached_input_tokens": 588416,
                "output_tokens": 17094, "reasoning_output_tokens": 3842}
        stdout = json.dumps({"type": "turn.completed", "usage": data})
        tool = json.dumps({"type": "item.completed", "item": {"text": ERROR}})
        self.assertEqual(codex_usage.events(tool + "\n" + stdout), (data, ""))
        self.assertEqual(codex_usage.events(ERROR), ({}, LIMIT))

    def test_reset_time_and_fallback(self):
        now = datetime(2026, 12, 12, 13, 51).timestamp()
        self.assertEqual(codex_usage.retry_at(LIMIT, now),
                         datetime(2026, 12, 12, 15, 21).timestamp())
        self.assertEqual(codex_usage.retry_at("try again at 00:15", now),
                         datetime(2026, 12, 13, 0, 16).timestamp())
        self.assertEqual(codex_usage.retry_at("no reset yet", now), now + 1800)

    def test_queue_holds_artist_only_and_wakes_on_expiry(self):
        gh = FakeGitHub([issue_card(1), issue_card(2, labels=["implementer:artist"]),
                         issue_card(3, labels=["implementer:artist"], status="In progress")])
        with mock.patch.object(config, "JOBS", self.jobs):
            codex_usage.pause(self.jobs, time.time() + 60)
            lines = board.queue(gh, CFG)
            self.assertEqual([line.split()[0] for line in lines], ["start", "hold", "hold"])
            with mock.patch("time.time", return_value=time.time() + 100):
                lines = board.queue(gh, CFG)
                self.assertEqual([line.split()[0] for line in lines], ["start", "start", "resume"])

    def test_quota_preserves_round_and_resumes_at_failed_step(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["PASS"])
        deps = first.deps()
        attempts = []

        def work(role, kind, n, inputs, out):
            attempts.append(kind)
            if kind != "verify":
                return first.work(role, kind, n, inputs, out)
            with mock.patch.object(workers.artist, "run", return_value=(1, ERROR, "")):
                return workers.run_worker(config.role(CFG, role), kind, self.jobs,
                                          self.card, {}, inputs, out)

        deps.work = work
        status = loop.run_loop(self.card, "artist", 3, deps)
        self.assertTrue(status.startswith("WAITING: Codex usage limit"), status)
        self.assertEqual(attempts, ["implement", "review", "verify"])
        self.assertEqual(first.published, 0)
        self.assertIsNone(json.loads((self.card / "loop.json").read_text())["result"])
        self.assertIn("retry_at", json.loads((self.card / "runs.jsonl").read_text()))
        second = Script(gate=[PASS], verify=["PASS"])
        with mock.patch("time.time", return_value=codex_usage.deadline(self.jobs) + 1):
            status = loop.run_loop(self.card, "artist", 3, second.deps(), resume=True)
        self.assertEqual(status, "READY #7")
        self.assertEqual(second.kinds(), ["verify"])
        self.assertEqual(second.calls[0][2], 1)

    def test_old_review_failure_can_be_retried_without_redrawing(self):
        (self.card / "loop.json").write_text(json.dumps({
            "result": "NEEDS-HUMAN: artist-review gave no verdict"}))
        feedback = self.card / "feedback-1.md"
        feedback.write_text("retry review")
        self.assertEqual(loop.pick_start(self.card), "review")
        feedback.write_text("change the attack poses")
        self.assertEqual(loop.pick_start(self.card), "implement")
