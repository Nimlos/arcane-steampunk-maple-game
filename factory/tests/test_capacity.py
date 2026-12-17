"""Usage and rate limits pause the factory's jobs instead of failing them.

Every clock here is fake and every API answer canned: no test reaches a real provider.
"""
import json
import os
import sys
import tempfile
import threading
import unittest
from datetime import datetime, timedelta, timezone
from pathlib import Path
from unittest import mock
from zoneinfo import ZoneInfo

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, capacity, config, loop, workers  # noqa: E402
from factorykit.workers import WorkerResult  # noqa: E402
from test_board import CFG, FakeGitHub, issue_card  # noqa: E402
from test_loop import PASS, Script  # noqa: E402

CPH = ZoneInfo("Europe/Copenhagen")
UTC = timezone.utc

# The result `claude -p --output-format json` printed for jobs #75 and #90, verbatim.
REAL_75 = (
    '{"duration_api_ms":0,"stop_reason":"stop_sequence","session_id":"2ce2f62b-e100-432d-981c-'
    'aa02bf79b27d","total_cost_usd":0,"usage":{"output_tokens_details":{"thinking_tokens":0},'
    '"input_tokens":0,"cache_creation_input_tokens":0,"cache_read_input_tokens":0,"output_token'
    's":0,"server_tool_use":{"web_search_requests":0,"web_fetch_requests":0},"service_tier":"st'
    'andard","cache_creation":{"ephemeral_1h_input_tokens":0,"ephemeral_5m_input_tokens":0},"in'
    'ference_geo":"","iterations":[],"speed":"standard","fallback_credit":null},"modelUsage":{}'
    ',"permission_denials":[],"terminal_reason":"api_error","fast_mode_state":"off","fast_mode_'
    'disabled_reason":"sdk_opt_in_required","subagent_stats":{"spawned":0,"requested":{"backgro'
    'und":0,"foreground":0,"unset":0},"started_in_background":0,"max_depth":0,"spawned_by_subag'
    'ents":0,"completed":0,"failed":0,"killed":{"parent":0,"user":0,"system":0},"refused":{"dep'
    'th_limit":0,"concurrency_limit":0,"budget":0},"by_type":{}},"safety_stops":0,"is_error":tr'
    'ue,"num_turns":1,"subtype":"success","api_error_status":429,"api_error_type":"rate_limit_e'
    'rror","api_error_origin":"first_party","api_error":"usage_limit_reached","result":"You\'ve'
    ' hit your 5-hour limit · resets 8:10pm (Europe/Copenhagen)","type":"result","duration_ms":'
    '344,"uuid":"be39e12b-dd93-4f2a-aa19-e99eb824af21","queued_turn_count":0,"result_index":0,'
    '"credential_expires_at":"2027-01-08T23:10:24.531Z"}')
# When #75 stopped: 16:20 UTC, 17:20 in Copenhagen. Its limit reset at 20:10 Copenhagen.
HIT_75 = datetime(2026, 12, 14, 16, 20, 21, tzinfo=UTC).timestamp()
RESET_75 = datetime(2026, 12, 14, 20, 10, tzinfo=CPH).timestamp()


def result(**fields) -> str:
    """A Claude CLI error result with the given fields."""
    return json.dumps({"type": "result", "is_error": True, "subtype": "success", **fields})


TEMP_429 = result(api_error_status=429, api_error_type="rate_limit_error",
                  result="API Error: 429 rate_limit_error: Number of requests has exceeded your rate limit")
OVERLOADED = result(api_error_status=529, api_error_type="overloaded_error",
                    result="API Error: 529 Overloaded")
AUTH = result(api_error_status=401, api_error_type="authentication_error",
              result="Invalid API key · Please run /login")


def at(year, month, day, hour, minute, zone=CPH) -> float:
    return datetime(year, month, day, hour, minute, tzinfo=zone).timestamp()


class DetectTest(unittest.TestCase):
    def test_the_75_and_90_result_is_a_usage_limit_with_its_reset(self):
        found = capacity.detect_claude(REAL_75, HIT_75)
        self.assertIsInstance(found, capacity.Limit)
        self.assertEqual((found.provider, found.kind), ("claude", "usage"))
        self.assertEqual(found.message, "You've hit your 5-hour limit · resets 8:10pm (Europe/Copenhagen)")
        self.assertEqual(found.reset_at, RESET_75)
        self.assertEqual(capacity.wait_until(found, 0, HIT_75), RESET_75 + capacity.BUFFER)

    def test_temporary_429_and_overload_have_no_reset(self):
        for stdout, kind in ((TEMP_429, "rate"), (OVERLOADED, "unavailable"),
                             (result(api_error_status=503, result="API Error: 503"), "unavailable")):
            with self.subTest(kind):
                found = capacity.detect_claude(stdout, HIT_75)
                self.assertIsInstance(found, capacity.Limit)
                self.assertEqual(found.kind, kind)
                self.assertIsNone(found.reset_at)

    def test_timeouts_are_temporary_and_unknown_errors_keep_the_usual_retry(self):
        for stdout in (result(api_error_status=408, api_error_type="timeout_error", result="timeout"),
                       result(api_error_type="api_connection_error", result="ECONNRESET")):
            with self.subTest(stdout):
                found = capacity.detect_claude(stdout, HIT_75)
                self.assertIsInstance(found, capacity.Limit)
                self.assertEqual(found.kind, "unavailable")
        self.assertIsNone(capacity.detect_claude(
            result(api_error_status=409, api_error_type="conflict", result="?"), HIT_75))

    def test_codex_error_events_name_their_kind(self):
        from factorykit import codex_usage
        for message, kind in (
                ("You've hit your usage limit. Upgrade to Pro or try again at Dec 19th, 2026 3:14 PM.", "usage"),
                ("exceeded retry limit, last status: 429 Too Many Requests", "rate"),
                ("unexpected status 503 Service Unavailable", "unavailable"),
                ("stream error: model overloaded", "unavailable")):
            for event in ("turn.failed", "error"):
                with self.subTest(message=message, event=event):
                    payload = ({"type": event, "error": {"message": message}} if event == "turn.failed"
                               else {"type": event, "message": message})
                    self.assertEqual(codex_usage.events(json.dumps(payload))[1], message)
                    self.assertEqual(capacity.kind_of(message), kind)
        for other in ("sandbox denied a write", "failed to write 500 bytes"):
            self.assertEqual(codex_usage.events(json.dumps({"type": "error", "message": other}))[1], "")

    def test_codex_worker_rate_limit_and_overload_pause(self):
        with tempfile.TemporaryDirectory() as tmp:
            card = Path(tmp) / "59"
            card.mkdir()
            for message, kind in (("exceeded retry limit, last status: 429 Too Many Requests", "rate"),
                                  ("unexpected status 503 Service Unavailable", "unavailable")):
                stdout = json.dumps({"type": "turn.failed", "error": {"message": message}})
                with self.subTest(kind), \
                        mock.patch.object(workers.artist, "run", return_value=(1, stdout, "")):
                    r = workers.run_worker(config.role(CFG, "artist"), "implement", card, card,
                                           {}, [], card / "round-1" / "implement.md")
                self.assertEqual((r.limit.provider, r.limit.kind, r.limit.reset_at),
                                 ("codex", kind, None))

    def test_authentication_and_other_api_errors_are_not_capacity(self):
        found = capacity.detect_claude(AUTH, HIT_75)
        self.assertIsInstance(found, capacity.ApiError)
        self.assertEqual(found.line(), "Claude API error 401 authentication_error: "
                                       "Invalid API key · Please run /login")
        bad = capacity.detect_claude(result(api_error_status=400, api_error_type="invalid_request_error",
                                            result="model not found"), HIT_75)
        self.assertIsInstance(bad, capacity.ApiError)

    def test_only_an_error_result_counts(self):
        words = json.dumps({"type": "result", "is_error": False,
                            "result": "Note: you've hit your 5-hour limit · resets 8pm"})
        self.assertIsNone(capacity.detect_claude(words, HIT_75))
        self.assertIsNone(capacity.detect_claude("not json at all", HIT_75))
        self.assertIsNone(capacity.detect_claude(result(result="Reached max turns"), HIT_75))
        # A stream: the last result line counts.
        stream = '{"type":"system"}\n' + REAL_75 + "\n"
        self.assertIsInstance(capacity.detect_claude(stream, HIT_75), capacity.Limit)


class ResetTest(unittest.TestCase):
    def reset(self, message, now, local=CPH):
        return capacity.parse_reset(message, now, local)

    def test_reported_zone_wins_over_local(self):
        now = at(2026, 12, 14, 12, 0, UTC)
        self.assertEqual(self.reset("resets 8:10pm (Europe/Copenhagen)", now, UTC),
                         at(2026, 12, 14, 20, 10))
        self.assertEqual(self.reset("resets 8pm (America/New_York)", now, UTC),
                         at(2026, 12, 14, 20, 0, ZoneInfo("America/New_York")))
        self.assertEqual(self.reset("try again at 3:20 PM.", now, UTC), at(2026, 12, 14, 15, 20, UTC))

    def test_overnight_reset_is_tomorrow(self):
        now = at(2026, 12, 14, 23, 30)
        self.assertEqual(self.reset("resets 1am (Europe/Copenhagen)", now), at(2026, 12, 15, 1, 0))
        self.assertEqual(self.reset("try again at 00:15", now), at(2026, 12, 15, 0, 15))
        # A reset a few minutes past is the one that just happened, not tomorrow's.
        self.assertEqual(self.reset("resets 11:25pm", now), at(2026, 12, 14, 23, 25))

    def test_longer_limits_name_a_day(self):
        now = at(2026, 12, 14, 17, 0)  # a Monday
        self.assertEqual(self.reset("You've hit your weekly limit · resets Dec 18, 5pm (Europe/Copenhagen)", now),
                         at(2026, 12, 18, 17, 0))
        self.assertEqual(self.reset("resets Thursday 9am", now), at(2026, 12, 17, 9, 0))
        self.assertEqual(self.reset("resets Mon 9am", now), at(2026, 12, 21, 9, 0))
        self.assertEqual(self.reset("resets Jan 2, 9am", at(2026, 12, 30, 12, 0)), at(2027, 1, 2, 9, 0))
        self.assertEqual(self.reset("resets at 2026-12-16T03:00:00Z", now), at(2026, 12, 16, 3, 0, UTC))
        # Codex names the year of a reset on another day.
        self.assertEqual(self.reset("try again at Dec 19th, 2026 3:14 PM.", now), at(2026, 12, 19, 15, 14))
        self.assertIsNone(self.reset("try again at Dec 19th, 2027 3:14 PM.", now))  # a year away

    def test_missing_or_malformed_reset_is_none(self):
        now = at(2026, 12, 14, 17, 0)
        for message in ("You've hit your limit", "resets soon", "resets 25:00", "resets 13pm",
                        "resets 8:75", "resets 5", "resets 8pm (Mars/Olympus_Mons)",
                        "resets Feb 30, 9am", "resets Mar 3, 5pm",  # 79 days: misread
                        "resets at 2026-13-40T00:00:00Z", ""):
            with self.subTest(message):
                self.assertIsNone(self.reset(message, now))


class StateTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.jobs = Path(tmp.name)

    def limit(self, kind="rate", reset_at=None, provider="claude"):
        return capacity.Limit(provider, kind, f"{kind} limit", reset_at)

    def test_backoff_without_reset_doubles_to_its_cap(self):
        now = 1_000_000.0
        waits = []
        for _ in range(6):
            entry = capacity.record(self.jobs, self.limit(), 12, now)
            waits.append(entry["until"] - now)
            now = entry["until"] + 1  # the pause ended; the next worker hits the limit again
        self.assertEqual(waits, [300, 600, 1200, 2400, 3600, 3600])
        capacity.clear(self.jobs, "claude", now)  # a worker gave a verdict
        self.assertEqual(capacity.record(self.jobs, self.limit(), 12, now)["until"] - now, 300)

    def test_usage_limit_without_reset_waits_longer(self):
        entry = capacity.record(self.jobs, self.limit("usage"), 12, 0.0)
        self.assertEqual(entry["until"], 30 * 60)

    def test_known_reset_waits_for_it_plus_buffer(self):
        entry = capacity.record(self.jobs, self.limit("usage", RESET_75), 75, HIT_75)
        self.assertEqual(entry["until"], RESET_75 + capacity.BUFFER)
        self.assertEqual(entry["strikes"], 0)

    def test_concurrent_workers_share_one_pause(self):
        start = threading.Barrier(8)
        errors = []

        def hit(issue):
            try:
                start.wait()
                capacity.record(self.jobs, self.limit(), issue, 1_000_000.0)
            except Exception as e:  # pragma: no cover - reported below
                errors.append(e)

        threads = [threading.Thread(target=hit, args=(n,)) for n in range(70, 78)]
        for t in threads:
            t.start()
        for t in threads:
            t.join()
        self.assertEqual(errors, [])
        entry = capacity.paused(self.jobs, "claude", 1_000_000.0)
        self.assertEqual(entry["issues"], list(range(70, 78)))
        self.assertEqual(entry["strikes"], 1)  # one backoff step for one limit, not eight
        self.assertEqual(entry["until"], 1_000_000.0 + 300)

    def test_a_later_reset_extends_a_running_pause(self):
        capacity.record(self.jobs, self.limit(), 75, 0.0)
        entry = capacity.record(self.jobs, self.limit("usage", 7200.0), 90, 10.0)
        self.assertEqual((entry["until"], entry["issues"]), (7200.0 + capacity.BUFFER, [75, 90]))
        # An earlier one never shortens it.
        entry = capacity.record(self.jobs, self.limit("rate", 100.0), 91, 20.0)
        self.assertEqual(entry["until"], 7200.0 + capacity.BUFFER)

    def test_providers_pause_apart(self):
        capacity.record(self.jobs, self.limit(provider="codex"), 59, 0.0)
        self.assertIsNone(capacity.paused(self.jobs, "claude", 1.0))
        self.assertIsNotNone(capacity.paused(self.jobs, "codex", 1.0))
        self.assertEqual(capacity.providers(CFG, "coder"), ["claude"])
        self.assertEqual(capacity.providers(CFG, "artist"), ["codex"])

    def test_clear_keeps_a_running_pause(self):
        capacity.record(self.jobs, self.limit(), 75, 0.0)
        capacity.clear(self.jobs, "claude", 10.0)
        self.assertIsNotNone(capacity.paused(self.jobs, "claude", 10.0))
        capacity.clear(self.jobs, "claude", 10_000.0)
        self.assertEqual(json.loads((self.jobs / capacity.STATE).read_text()), {})

    def test_an_older_pms_codex_deadline_still_holds(self):
        (self.jobs / capacity.LEGACY_CODEX).write_text("5000")
        self.assertEqual(capacity.paused(self.jobs, "codex", 100.0)["until"], 5000.0)
        capacity.clear(self.jobs, "codex", 6000.0)
        self.assertFalse((self.jobs / capacity.LEGACY_CODEX).exists())

    def test_a_damaged_state_file_holds_nothing(self):
        (self.jobs / capacity.STATE).write_text("{not json")
        self.assertIsNone(capacity.paused(self.jobs, "claude", 0.0))
        (self.jobs / capacity.STATE).write_text('["claude"]')
        self.assertEqual(capacity.pauses(self.jobs, 0.0), {})
        capacity.record(self.jobs, self.limit(), 1, 0.0)  # and is replaced by the next limit
        self.assertIsNotNone(capacity.paused(self.jobs, "claude", 1.0))

    def test_status_lines_name_reason_cards_and_time_left(self):
        capacity.record(self.jobs, self.limit("usage", RESET_75), 75, HIT_75)
        capacity.record(self.jobs, self.limit("usage", RESET_75), 90, HIT_75 + 5)
        [line] = capacity.status_lines(self.jobs, HIT_75 + 60)
        until = capacity.clock(RESET_75 + capacity.BUFFER)
        self.assertEqual(line, f"Claude usage limit until {until} (2h 51m left): "
                               "waiting #75, #90. usage limit")
        self.assertEqual(capacity.status_lines(self.jobs, RESET_75 + capacity.BUFFER), [])


class LoopTest(unittest.TestCase):
    """The loop and the queue, with the real run_worker reading canned CLI output."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.jobs = Path(tmp.name)
        self.card = self.jobs / "75"
        self.card.mkdir()
        (self.card / "issue.md").write_text("# Issue #75\n")
        self.now = HIT_75
        clock = mock.patch("time.time", side_effect=lambda: self.now)
        clock.start()
        self.addCleanup(clock.stop)

    def claude(self, stdout, role="coder", kind="implement", n=1, code=1):
        """Run the real run_worker on canned CLI output: no process, no API."""
        out = self.card / f"round-{n}" / f"{kind}.md"
        with mock.patch.object(workers, "command", return_value=["true"]), \
                mock.patch.object(workers, "download_modules", return_value=""), \
                mock.patch.object(workers, "_run", return_value=(code, stdout, "")):
            return workers.run_worker(config.role(CFG, role), kind, self.card, self.card, {},
                                      [], out)

    def with_api(self, script, answers):
        """script's deps, where a kind's queued CLI answers come first, through run_worker."""
        deps = script.deps()
        real = deps.work

        def work(role, kind, n, inputs, out):
            if answers.get(kind):
                return self.claude(answers[kind].pop(0), role, kind, n)
            return real(role, kind, n, inputs, out)

        deps.work = work
        return deps

    def state(self):
        return json.loads((self.card / "loop.json").read_text())

    def test_real_75_result_waits_without_needs_human(self):
        s = Script()
        line = loop.run_loop(self.card, "coder", 3, self.with_api(s, {"implement": [REAL_75]}))
        until = RESET_75 + capacity.BUFFER
        self.assertEqual(line, f"WAITING: Claude usage limit until {capacity.clock(until)}")
        state = self.state()
        self.assertIsNone(state["result"])
        self.assertEqual(state["waiting"]["provider"], "claude")
        self.assertEqual(state["waiting"]["round"], 1)
        run = json.loads((self.card / "runs.jsonl").read_text())
        self.assertEqual(run["limit"]["kind"], "usage")
        self.assertEqual(run["limit"]["reset_at"], RESET_75)
        self.assertEqual(capacity.paused(self.jobs, "claude", self.now)["issues"], [75])

    def test_restart_while_waiting_then_resume_exactly_once(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["PASS"])
        line = loop.run_loop(self.card, "coder", 3,
                             self.with_api(first, {"verify": [REAL_75]}))
        self.assertTrue(line.startswith("WAITING: Claude usage limit"), line)
        self.assertEqual(first.kinds(), ["implement", "review"])  # verify hit the API limit

        # The PM restarts: a new process reads only the files. While the pause runs the
        # queue holds the card, and an early resume runs nothing, not even the gate.
        gh = FakeGitHub([issue_card(75, status="In progress")])
        with mock.patch.object(config, "JOBS", self.jobs):
            [held] = board.queue(gh, CFG)
        self.assertEqual(held.split("  ")[:2], ["hold", "75"])
        self.assertIn("Claude usage limit until", held)
        early = Script(gate=[PASS])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, early.deps(), resume=True), line)
        self.assertEqual((early.kinds(), early.last_gate), ([], None))

        self.now = RESET_75 + capacity.BUFFER + 1
        with mock.patch.object(config, "JOBS", self.jobs):
            [resume] = board.queue(gh, CFG)
        self.assertEqual(resume.split("  ")[:2], ["resume", "75"])
        second = Script(gate=[PASS], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, second.deps(), resume=True),
                         "READY #7")
        self.assertEqual(second.kinds(), ["verify"])  # implement and review aren't rerun
        self.assertEqual(second.calls[0][2], 1)  # in the same round
        self.assertNotIn("waiting", self.state())
        # A second resume finds the attempt finished and starts no worker.
        third = Script()
        self.assertEqual(loop.run_loop(self.card, "coder", 3, third.deps(), resume=True),
                         "READY #7")
        self.assertEqual(third.kinds(), [])

    def test_a_running_card_is_never_dispatched_twice(self):
        (self.card / "run.lock").write_text(str(os.getpid()))
        gh = FakeGitHub([issue_card(75, status="In progress")])
        with mock.patch.object(config, "JOBS", self.jobs), \
                mock.patch.object(board, "card_dir", side_effect=lambda n: self.jobs / str(n)):
            [line] = board.queue(gh, CFG)
        self.assertEqual(line.split("  ")[0], "running")
        with self.assertRaises(loop.Refused):
            with loop.hold_lock(self.card, 75):
                pass

    def test_waiting_spends_no_retry_or_round(self):
        # Last round of three: the coder gives no verdict once, then hits the limit.
        for n in (1, 2, 3):
            (self.card / f"round-{n}" / "frames").mkdir(parents=True)
        (self.card / "round-2" / "checks.md").write_text("GATE: PASS\n")
        (self.card / "round-2" / "frames" / "capture.md").write_text("CAPTURE: PASS\n")
        (self.card / "round-2" / "review.md").write_text("PASS\n")
        (self.card / "loop.json").write_text(json.dumps(
            {"started": "2026-12-14T10:00:00+00:00", "first_round": 1, "result": None,
             "start": "implement", "inputs": []}))
        (self.card / "round-2" / "verify.md").write_text("FAIL: the hit box is off\n")
        s = Script()
        line = loop.run_loop(self.card, "coder", 3,
                             self.with_api(s, {"implement": ["", REAL_75]}), resume=True)
        self.assertTrue(line.startswith("WAITING"), line)

        self.now = RESET_75 + capacity.BUFFER + 1
        # After the pause the step has both its tries again, and round 3 is still the last.
        s = Script(implement=[None, "DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, s.deps(), resume=True), "READY #7")
        self.assertEqual([c[2] for c in s.calls], [3, 3, 3, 3])
        self.assertIn(str(self.card / "round-2" / "verify.md"), s.inputs("implement"))
        self.assertFalse((self.card / "round-4").exists())

    def test_a_limit_on_the_first_try_spends_neither_try(self):
        s = Script(implement=["DONE"])
        loop.run_loop(self.card, "coder", 3, self.with_api(s, {"implement": [REAL_75]}))
        self.assertEqual(s.kinds(), [])  # the second try never ran
        self.assertEqual(len((self.card / "runs.jsonl").read_text().splitlines()), 1)

    def test_a_new_review_start_in_a_pause_runs_no_gate(self):
        capacity.record(self.jobs, capacity.Limit("claude", "usage", "limit", None), 12, self.now)
        s = Script(gate=[PASS])
        self.assertTrue(loop.run_loop(self.card, "coder", 3, s.deps(), start="review")
                        .startswith("WAITING"))
        self.assertIsNone(s.last_gate)

    def test_a_reviewer_change_before_its_limit_fails_the_round(self):
        s = Script(implement=["DONE"], gate=[PASS], heads=["h2"])
        line = loop.run_loop(self.card, "coder", 3, self.with_api(s, {"review": [REAL_75]}))
        self.assertTrue(line.startswith("WAITING"), line)  # round 2's coder waits
        self.assertTrue((self.card / "round-1" / "review.md").is_file())
        review = (self.card / "round-1" / "review.md").read_text()
        self.assertTrue(review.startswith("CHANGES: coder-review changed the branch"), review)
        self.assertEqual(self.state()["waiting"]["round"], 2)
        self.now = RESET_75 + capacity.BUFFER + 1
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, s.deps(), resume=True), "READY #7")
        self.assertIn(str(self.card / "round-1" / "review.md"), s.inputs("implement"))

    def test_existing_work_in_the_round_is_kept(self):
        s = Script(implement=["DONE"], gate=[PASS])
        loop.run_loop(self.card, "coder", 3, self.with_api(s, {"review": [TEMP_429]}))
        implement = (self.card / "round-1" / "implement.md").read_text()
        self.now += 301
        s = Script(gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, s.deps(), resume=True), "READY #7")
        self.assertEqual((self.card / "round-1" / "implement.md").read_text(), implement)
        self.assertEqual(s.kinds(), ["review", "verify"])

    def test_temporary_429_backs_off_and_a_verdict_clears_it(self):
        s = Script()
        line = loop.run_loop(self.card, "coder", 3, self.with_api(s, {"implement": [TEMP_429]}))
        self.assertEqual(line, "WAITING: Claude rate limit until "
                               + capacity.clock(HIT_75 + 300))
        self.now += 301
        s = Script()
        loop.run_loop(self.card, "coder", 3, self.with_api(s, {"implement": [TEMP_429]}),
                      resume=True)
        self.assertEqual(capacity.paused(self.jobs, "claude", self.now)["until"], self.now + 600)
        self.now += 601
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "coder", 3, s.deps(), resume=True), "READY #7")
        self.assertFalse(json.loads((self.jobs / capacity.STATE).read_text()))

    def test_one_limit_holds_every_card_of_that_provider_only(self):
        other = self.jobs / "90"
        other.mkdir()
        (other / "issue.md").write_text("# Issue #90\n")
        loop.run_loop(self.card, "coder", 3, self.with_api(Script(), {"implement": [REAL_75]}))
        # #90's worker hasn't started: it is paused before it spends anything.
        s90 = Script(implement=["DONE"])
        self.assertTrue(loop.run_loop(other, "coder", 3, s90.deps()).startswith("WAITING"))
        self.assertEqual(s90.kinds(), [])
        gh = FakeGitHub([issue_card(75, status="In progress"), issue_card(90, status="In progress"),
                         issue_card(91), issue_card(59, labels=["implementer:compositor"])])
        with mock.patch.object(config, "JOBS", self.jobs), \
                mock.patch.object(board, "card_dir", side_effect=lambda n: self.jobs / str(n)), \
                mock.patch.object(board.art_intake, "card_hold", return_value=""):
            actions = {int(line.split("  ")[1]): line.split("  ")[0] for line in board.queue(gh, CFG)}
        self.assertEqual(actions, {75: "hold", 90: "hold", 91: "hold", 59: "start"})

    def test_genuine_failures_still_escalate(self):
        cases = [
            # No verdict twice, without a limit: the old failure, unchanged.
            ({"implement": [result(result="Reached max turns"), result(result="Reached max turns")]},
             Script(), "NEEDS-HUMAN: coder gave no verdict"),
            # A login problem goes to the owner at once, without a second try.
            ({"implement": [AUTH]}, Script(),
             "NEEDS-HUMAN: coder: Claude API error 401 authentication_error: "
             "Invalid API key · Please run /login"),
            ({}, Script(implement=["BLOCKED: needs a decision on the hit box"]),
             "NEEDS-HUMAN: needs a decision on the hit box"),
            ({}, Script(implement=["DONE"], gate=[PASS], review=["PASS"],
                        verify=["NEEDS-HUMAN: which knockback?"]),
             "NEEDS-HUMAN: coder-verify: which knockback?"),
        ]
        for answers, script, expected in cases:
            with self.subTest(expected):
                for p in list(self.card.iterdir()):
                    if p.name != "issue.md":
                        if p.is_dir():
                            import shutil
                            shutil.rmtree(p)
                        else:
                            p.unlink()
                deps = self.with_api(script, {k: list(v) for k, v in answers.items()})
                self.assertEqual(loop.run_loop(self.card, "coder", 3, deps), expected)
                self.assertEqual(self.state()["result"], expected)
                self.assertFalse((self.jobs / capacity.STATE).exists())

    def test_verify_fail_rounds_still_run_out(self):
        s = Script(implement=["DONE"] * 2, gate=[PASS] * 2, review=["PASS"] * 2,
                   verify=["FAIL: off by one"] * 2)
        self.assertEqual(loop.run_loop(self.card, "coder", 2, s.deps()),
                         "NEEDS-HUMAN: round-2/verify.md: FAIL: off by one")


class SummaryTest(unittest.TestCase):
    def test_summary_shows_the_pause_and_each_waiting_card(self):
        with tempfile.TemporaryDirectory() as tmp:
            jobs = Path(tmp)
            for n in (75, 90):
                (jobs / str(n)).mkdir()
                (jobs / str(n) / "loop.json").write_text(json.dumps(
                    {"result": None, "waiting": {"provider": "claude", "round": 1}}))
                capacity.record(jobs, capacity.Limit("claude", "usage", "You've hit your 5-hour limit",
                                                     RESET_75), n, HIT_75)
            gh = FakeGitHub([issue_card(75, status="In progress"),
                             issue_card(90, status="In progress")])
            with mock.patch.object(config, "JOBS", jobs), \
                    mock.patch.object(board, "card_dir", side_effect=lambda n: jobs / str(n)), \
                    mock.patch("time.time", return_value=HIT_75 + 60):
                lines = board.summary(gh, [])
        until = capacity.clock(RESET_75 + capacity.BUFFER)
        self.assertEqual(lines[0], f"Claude usage limit until {until} (2h 51m left): waiting "
                                   "#75, #90. You've hit your 5-hour limit")
        self.assertTrue(lines[1].startswith("#75  In progress"), lines[1])
        self.assertTrue(lines[1].endswith(f"waiting: Claude usage limit until {until} (2h 51m left)"))


if __name__ == "__main__":
    unittest.main()
