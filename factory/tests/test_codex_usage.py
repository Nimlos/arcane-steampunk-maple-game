import json
import sys
import tempfile
import time
import unittest
from datetime import datetime
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, capacity, codex_usage, config, loop, workers  # noqa: E402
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
        self.assertEqual(codex_usage.events(tool + "\n" + stdout), ({**data, "uncached_input_tokens": 38289}, "", 0))
        self.assertEqual(codex_usage.events(ERROR), ({}, LIMIT, 0))

    def test_render_iterations_count_visible_successes_once(self):
        item = {"type": "command_execution", "command": "python art.py --root /tmp/a study a.lua",
                "aggregated_output": "rendered a.png\nrendered b.png\n"}
        stdout = "\n".join(json.dumps({"type": event, "item": payload}) for event, payload in [
            ("item.started", item), ("item.completed", item),
            ("item.completed", {**item, "command": "python art.py lint"}),
            ("item.completed", {**item, "aggregated_output": "art: invalid"}),
            ("item.completed", {**item, "type": "agent_message"}),
        ])
        self.assertEqual(codex_usage.events(stdout + "\n" + ERROR), ({}, LIMIT, 2))

    def test_missing_or_invalid_cache_is_unknown(self):
        for cached in (None, -1, 11, True):
            stdout = json.dumps({"type": "turn.completed", "usage": {
                "input_tokens": 10, "cached_input_tokens": cached}})
            self.assertNotIn("uncached_input_tokens", codex_usage.events(stdout)[0])

    def test_direct_study_records_worker_metrics(self):
        import runpy
        script = Path(__file__).resolve().parents[1] / "bin/artist-study"
        (self.jobs / ".git").touch()
        folder = self.jobs / "direct"
        folder.mkdir()
        def execute(role, kind, tree, header, inputs, result, timeout, runner, *, delivery):
            self.assertIsNone(delivery)
            self.assertEqual(inputs[0].read_text(), "storyboard")
            result.write_text("DONE: study")
            return 0, json.dumps({"type": "turn.completed", "usage": {
                "input_tokens": 40, "cached_input_tokens": 25, "output_tokens": 7,
                "reasoning_output_tokens": 2}}), ""

        with mock.patch.object(workers.artist, "run", side_effect=execute), \
                mock.patch("tempfile.mkdtemp", return_value=str(folder)), \
                mock.patch.object(config, "FACTORY", self.jobs), \
                mock.patch("builtins.print"), \
                mock.patch.object(sys, "argv", [str(script), str(self.jobs), str(self.card / "issue.md")]):
            self.assertEqual(runpy.run_path(str(script))["main"](), 0)
        run = json.loads((folder / "runs.jsonl").read_text())
        history = json.loads((self.jobs / "study-runs.jsonl").read_text())
        self.assertEqual(history, {**run, "study_worktree": self.jobs.name})
        self.assertEqual(run["usage"]["uncached_input_tokens"], 15)
        self.assertEqual(run["render_iterations"], 0)
        self.assertEqual(run["effort"], "high")
        self.assertTrue(run["model"])
        self.assertGreaterEqual(run["seconds"], 0)

    def test_reset_time_and_fallback(self):
        """Codex prints the host's wall clock, without a zone."""
        now = datetime(2026, 12, 12, 13, 51).timestamp()
        self.assertEqual(capacity.parse_reset(LIMIT, now),
                         datetime(2026, 12, 12, 15, 20).timestamp())
        self.assertEqual(capacity.parse_reset("try again at 00:15", now),
                         datetime(2026, 12, 13, 0, 15).timestamp())
        limit = capacity.Limit("codex", "usage", "no reset yet", None)
        self.assertEqual(capacity.wait_until(limit, 0, now), now + 1800)

    def test_queue_holds_codex_assembly_only_and_wakes_on_expiry(self):
        gh = FakeGitHub([issue_card(1), issue_card(2, labels=["implementer:compositor"]),
                         issue_card(3, labels=["implementer:compositor"], status="In progress")])
        # These fixture jobs have already passed the separate art admission check.
        with mock.patch.object(config, "JOBS", self.jobs), \
                mock.patch.object(board.art_intake, "card_hold", return_value=""):
            capacity.record(self.jobs, capacity.Limit("codex", "usage", LIMIT, time.time() + 60),
                            50, time.time())
            lines = board.queue(gh, CFG)
            self.assertEqual([line.split()[0] for line in lines], ["start", "hold", "hold"])
            with mock.patch("time.time", return_value=time.time() + 60 + capacity.BUFFER + 1):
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
        self.assertEqual(json.loads((self.card / "runs.jsonl").read_text())["limit"]["provider"],
                         "codex")
        second = Script(gate=[PASS], verify=["PASS"])
        until = capacity.paused(self.jobs, "codex", time.time())["until"]
        with mock.patch("time.time", return_value=until + 1):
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
