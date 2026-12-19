import importlib.machinery
import importlib.util
import io
import json
import os
import signal
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import board, config, gitx, loop  # noqa: E402
from factorykit.github import GitHubError, PullRequest  # noqa: E402
from factorykit.workers import WorkerResult  # noqa: E402
from test_board import CFG, FakeGitHub, issue_card  # noqa: E402
from test_gitx import make_repo  # noqa: E402

RUN = Path(__file__).resolve().parents[1] / "bin" / "run"
_loader = importlib.machinery.SourceFileLoader("factory_run", str(RUN))
run = importlib.util.module_from_spec(importlib.util.spec_from_loader("factory_run", _loader))
_loader.exec_module(run)

GateResult = loop.gate_module().GateResult
PASS = GateResult("PASS", "h1", "b1", "p1", [])
FAIL = GateResult("FAIL", "h1", "b1", "p1", [])


class Script:
    """Fake Deps: queued worker lines per kind, queued gate results, recorded calls."""

    def __init__(self, implement=(), gate=(), review=(), verify=(), heads=None, pr=7,
                 cleans=None, guards=(), captures=(), pr_head=None):
        self.lines = {"implement": list(implement), "review": list(review),
                      "verify": list(verify)}
        self.gates = list(gate)
        self.heads = list(heads) if heads is not None else None
        self.cleans = list(cleans) if cleans is not None else []
        self.guards = list(guards)
        self.captures = list(captures)
        self.pr = pr
        self.pr_head = pr_head  # None: the PR shows the pushed head
        self.pushed: list[str] = []
        self.calls: list[tuple[str, str, int, list[str]]] = []
        self.steps: list[tuple[str, int]] = []
        self.published = 0
        self.last_gate: GateResult | None = None

    def work(self, role, kind, rnd, inputs, out):
        self.calls.append((role, kind, rnd, [str(p) for p in inputs]))
        line = self.lines[kind].pop(0)
        out.parent.mkdir(parents=True, exist_ok=True)
        out.unlink(missing_ok=True)
        if line is not None:
            out.write_text(line + "\n\ndetails\n")
        verdict = line.split()[0].rstrip(":") if line else None
        return WorkerResult(verdict, line or "", None, 0)

    def gate(self, out):
        g = self.gates.pop(0)
        self.last_gate = g
        # Like the real gate, it makes no folder: the loop must have made round-<n>.
        out.write_text(f"GATE: {g.verdict}\nHEAD: {g.head}\nBASE: {g.base}\n"
                       f"PATCH-ID: {g.patch_id or 'none'}\nFORBIDDEN: none\n")
        return g

    def step(self, name, rnd):
        self.steps.append((name, rnd))

    def head(self):
        if self.heads:
            return self.heads.pop(0)
        return self.last_gate.head

    def clean(self):
        return self.cleans.pop(0) if self.cleans else True

    def publish(self, head):
        self.published += 1
        self.pushed.append(head)
        return PullRequest(self.pr, f"https://example.com/pr/{self.pr}", "OPEN",
                           self.pr_head or head, "none")

    def guard(self):
        return self.guards.pop(0) if self.guards else []

    def capture(self, out_dir):
        verdict = self.captures.pop(0) if self.captures else "PASS"
        if isinstance(verdict, Exception):
            raise verdict
        out_dir.mkdir(parents=True, exist_ok=True)
        (out_dir / "capture.md").write_text(f"CAPTURE: {verdict}\n")
        return mock.Mock(verdict=verdict)

    def deps(self):
        return loop.Deps(work=self.work, gate=self.gate, step=self.step, head=self.head,
                         clean=self.clean, publish=self.publish, guard=self.guard,
                         capture=self.capture)

    def kinds(self):
        return [kind for _, kind, _, _ in self.calls]

    def inputs(self, kind, nth=0):
        return [i for _, k, _, i in self.calls if k == kind][nth]


class LoopTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.card = Path(tmp.name) / "12"
        self.card.mkdir()
        (self.card / "issue.md").write_text("# Issue #12\n")

    def loop(self, s, start="implement", resume=False, rounds=3):
        return loop.run_loop(self.card, "coder", rounds, s.deps(), start=start, resume=resume)

    def state(self):
        return json.loads((self.card / "loop.json").read_text())

    def test_artist_revises_then_passes_independent_review_and_verify(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS],
                   review=["CHANGES", "PASS"], verify=["PASS"])
        self.assertEqual(loop.run_loop(self.card, "artist", 3, s.deps()), "READY #7")
        self.assertEqual([role for role, *_ in s.calls],
                         ["artist", "artist-review", "artist", "artist-review", "artist-verify"])
        self.assertIn(str(self.card / "round-1/review.md"), s.calls[2][3])
        self.assertNotIn(str(self.card / "round-1/review.md"), s.calls[-1][3])
        self.assertEqual(s.published, 1)

    def test_compositor_retries_capture_before_independent_review(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], review=["PASS"],
                   verify=["PASS"], captures=["FAIL", "PASS"])
        self.assertEqual(loop.run_loop(self.card, "compositor", 3, s.deps()), "READY #7")
        self.assertEqual([role for role, *_ in s.calls],
                         ["compositor", "compositor", "compositor-review", "compositor-verify"])
        self.assertIn(str(self.card / "round-1/frames/capture.md"), s.calls[1][3])
        self.assertEqual(s.published, 1)

    def test_explicit_compositor_recovery_preserves_job_and_never_implements(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["NEEDS-HUMAN: incomplete"])
        self.assertIn("NEEDS-HUMAN", loop.run_loop(self.card, "compositor", 3, first.deps()))
        old = self.card / "round-1"
        motion = "PASS gallery scene 1 frames, scene-motion.md sha256 digest\n"
        (old / "frames/capture.md").write_text("CAPTURE: PASS\n" + motion)
        feedback = self.card / "feedback-1.md"
        feedback.write_text("#12: retry compositor review only")
        start = loop.pick_start(self.card)
        self.assertEqual(start, "compositor-review-only")
        retry = Script(gate=[PASS], review=["CHANGES: bridge gap"])
        deps = retry.deps()
        def capture(folder):
            retry.capture(folder)
            (folder / "capture.md").write_text("CAPTURE: PASS\n" + motion)
        deps.capture = capture
        result = loop.run_loop(self.card, "compositor", 3, deps, start=start)
        self.assertIn("bridge gap", result)
        self.assertEqual(retry.kinds(), ["review"])
        self.assertIn(str(self.card / "round-2/implement.md"), retry.inputs("review"))
        self.assertEqual((self.card / "round-2/implement.md").read_bytes(), (old / "implement.md").read_bytes())
        self.assertTrue((self.card / "round-2/prior-loop.json").is_file())
        self.assertEqual(retry.published, 0)
        self.assertTrue((old / "review.md").read_text().startswith("NEEDS-HUMAN"))

    def test_compositor_review_only_blocks_capture_drift(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["NEEDS-HUMAN: incomplete"])
        loop.run_loop(self.card, "compositor", 3, first.deps())
        retry = Script(gate=[PASS])
        result = loop.run_loop(self.card, "compositor", 3, retry.deps(), start="compositor-review-only")
        self.assertIn("motion evidence changed", result)
        self.assertEqual(retry.kinds(), [])

    def test_pass_first_round_publishes_and_writes_evidence(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        line = self.loop(s)
        self.assertEqual(line, "READY #7")
        self.assertEqual(s.published, 1)
        evidence = json.loads((self.card / "evidence.json").read_text())
        self.assertEqual(evidence, {
            "head": "h1", "base": "b1", "patch_id": "p1", "pr": 7, "round": 1,
            "files": {"checks": "round-1/checks.md", "review": "round-1/review.md",
                      "verify": "round-1/verify.md", "capture": "round-1/frames/capture.md"},
        })
        state = self.state()
        self.assertEqual((state["first_round"], state["result"]), (1, "READY #7"))
        self.assertTrue(state["started"])

    def test_publish_pushes_the_gated_head(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertEqual(s.pushed, ["h1"])

    def test_a_pr_at_another_head_needs_human_and_writes_no_evidence(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"],
                   pr_head="h9")
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: the PR head isn't the gated commit")
        self.assertFalse((self.card / "evidence.json").exists())
        self.assertEqual(self.state()["result"], line)

    def test_capture_failure_fails_the_round_and_feeds_the_implementer(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], captures=["FAIL", "PASS"],
                   review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertEqual(s.kinds(), ["implement", "implement", "review", "verify"])
        self.assertTrue(s.inputs("implement", 1)[-1].endswith("round-1/frames/capture.md"))
        self.assertFalse(any(p.endswith("capture.md") for p in s.inputs("review")))
        self.assertEqual(s.steps[0], ("Implementing", 1))

    def test_verifier_gets_capture_md_and_reviewer_does_not(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertTrue(any(p.endswith("frames/capture.md") for p in s.inputs("verify")))
        self.assertFalse(any(p.endswith("capture.md") for p in s.inputs("review")))

    def test_capture_failure_on_the_last_round_names_capture_md(self):
        s = Script(implement=["DONE"], gate=[PASS], captures=["FAIL"])
        line = self.loop(s, rounds=1)
        self.assertEqual(line, "NEEDS-HUMAN: round-1/frames/capture.md: CAPTURE: FAIL")
        self.assertEqual(self.state()["report"], "round-1/frames/capture.md")

    def test_a_reviewer_that_needs_the_owner_is_the_report(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["NEEDS-HUMAN: a new dependency"])
        self.loop(s)
        self.assertEqual(self.state()["report"], "round-1/review.md")

    def test_a_ready_card_has_no_report(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertIsNone(self.state()["report"])

    def test_a_capture_that_raises_fails_the_round(self):
        s = Script(implement=["DONE"], gate=[PASS], captures=[RuntimeError("no host")])
        line = self.loop(s, rounds=1)
        self.assertEqual(line, "NEEDS-HUMAN: round-1/frames/capture.md: CAPTURE: FAIL")
        text = (self.card / "round-1" / "frames" / "capture.md").read_text()
        self.assertIn("RuntimeError: no host", text)
        self.assertEqual(s.kinds(), ["implement"])

    def test_capture_runs_again_on_a_replay(self):
        s = Script(implement=["DONE"], gate=[PASS], captures=["FAIL"])
        self.loop(s, rounds=1)
        state = self.state()
        state["result"] = None  # as if the run was interrupted
        (self.card / "loop.json").write_text(json.dumps(state))
        s2 = Script(gate=[PASS], captures=["PASS"], review=["PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s2, resume=True, rounds=1), "READY #7")

    def test_guard_change_after_a_worker_stops_the_loop(self):
        s = Script(implement=["DONE"], guards=[["/repo/.git/hooks/pre-push"]])
        line = self.loop(s)
        self.assertEqual(
            line, "NEEDS-HUMAN: coder changed git config or hooks: /repo/.git/hooks/pre-push")
        self.assertEqual(s.kinds(), ["implement"])  # no gate ran

    def test_guard_change_after_the_gate_stops_the_loop(self):
        s = Script(implement=["DONE"], gate=[PASS], captures=["PASS"], guards=[[], ["/x"]])
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: gate changed git config or hooks: /x")
        self.assertEqual(s.kinds(), ["implement"])
        self.assertEqual(s.captures, ["PASS"])  # capture never ran
        self.assertEqual(s.published, 0)

    def test_guard_change_after_a_failed_gate_still_stops_the_loop(self):
        s = Script(implement=["DONE", "DONE"], gate=[FAIL, PASS], guards=[[], ["/x"]])
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: gate changed git config or hooks: /x")
        self.assertEqual(s.kinds(), ["implement"])

    def test_guard_change_after_capture_stops_the_loop(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], guards=[[], [], ["/y"]])
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: capture changed git config or hooks: /y")
        self.assertEqual(s.kinds(), ["implement"])
        self.assertEqual(s.published, 0)

    def test_a_recheck_checks_the_guard_after_its_gate(self):
        s = Script(gate=[PASS], review=["PASS"], guards=[["/z"]])
        line = self.loop(s, start="review")
        self.assertEqual(line, "NEEDS-HUMAN: gate changed git config or hooks: /z")
        self.assertEqual(s.kinds(), [])

    def test_guard_change_after_a_reviewer_stops_the_loop(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"],
                   guards=[[], [], [], ["/a", "/b"]])
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: coder-review changed git config or hooks: /a, /b")
        self.assertEqual(s.published, 0)

    def test_roles_follow_the_implementer(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertEqual([role for role, _, _, _ in s.calls],
                         ["coder", "coder-review", "coder-verify"])

    def test_steps_are_reported_in_order(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertEqual(s.steps, [("Implementing", 1), ("Reviewing", 1), ("Verifying", 1)])

    def test_verify_failure_goes_back_through_review(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], review=["PASS", "PASS"],
                   verify=["FAIL: the lever doesn't move", "PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "review", "verify"] * 2)
        second = s.inputs("implement", 1)
        self.assertIn(str(self.card / "round-1" / "verify.md"), second)
        self.assertNotIn(str(self.card / "round-1" / "review.md"), second)
        evidence = json.loads((self.card / "evidence.json").read_text())
        self.assertEqual((evidence["round"], evidence["files"]["verify"]), (2, "round-2/verify.md"))

    def test_review_changes_go_to_the_next_implement(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS],
                   review=["CHANGES: add a test", "PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "review", "implement", "review", "verify"])
        self.assertIn(str(self.card / "round-1" / "review.md"), s.inputs("implement", 1))

    def test_gate_failure_skips_review(self):
        s = Script(implement=["DONE", "DONE"], gate=[FAIL, PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "implement", "review", "verify"])
        self.assertIn(str(self.card / "round-1" / "checks.md"), s.inputs("implement", 1))

    def test_reviewer_and_verifier_read_the_round_but_not_each_other(self):
        s = Script(implement=["DONE"] * 3, gate=[PASS] * 3,
                   review=["PASS", "CHANGES: rename it", "PASS"], verify=["FAIL: crashes", "PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        for _, kind, rnd, inputs in s.calls:
            names = [Path(i).name for i in inputs]
            self.assertEqual(names[0], "issue.md")
            if kind == "review":
                self.assertNotIn("verify.md", names)  # never the verifier's findings
                self.assertIn(str(self.card / f"round-{rnd}" / "checks.md"), inputs)
                self.assertIn(str(self.card / f"round-{rnd}" / "implement.md"), inputs)
            if kind == "verify":
                self.assertNotIn("review.md", names)
                self.assertIn(str(self.card / f"round-{rnd}" / "checks.md"), inputs)

    def test_a_failed_gate_reaches_the_implementer_but_not_the_next_reviews(self):
        s = Script(implement=["DONE", "DONE"], gate=[FAIL, PASS], review=["PASS"],
                   verify=["PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        stale = str(self.card / "round-1" / "checks.md")
        self.assertIn(stale, s.inputs("implement", 1))
        self.assertNotIn(stale, s.inputs("review"))
        self.assertNotIn(stale, s.inputs("verify"))
        self.assertIn(str(self.card / "round-2" / "checks.md"), s.inputs("verify"))

    def test_a_failed_capture_reaches_the_implementer_but_not_the_next_reviews(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], captures=["FAIL", "PASS"],
                   review=["PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        stale = str(self.card / "round-1" / "frames" / "capture.md")
        self.assertIn(stale, s.inputs("implement", 1))
        self.assertNotIn(stale, s.inputs("review"))
        self.assertNotIn(stale, s.inputs("verify"))
        self.assertIn(str(self.card / "round-2" / "frames" / "capture.md"), s.inputs("verify"))

    def test_rounds_run_out(self):
        s = Script(implement=["DONE"] * 3, gate=[PASS] * 3, review=["CHANGES: still wrong"] * 3)
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: round-3/review.md: CHANGES: still wrong")
        self.assertEqual(self.state()["result"], line)
        self.assertEqual(s.published, 0)
        self.assertFalse((self.card / "evidence.json").exists())

    def test_rounds_run_out_on_the_gate(self):
        s = Script(implement=["DONE"] * 2, gate=[FAIL] * 2)
        self.assertEqual(self.loop(s, rounds=2), "NEEDS-HUMAN: round-2/checks.md: GATE: FAIL")

    def test_blocked_implementer_needs_human(self):
        s = Script(implement=["BLOCKED: the issue asks for two things"])
        self.assertEqual(self.loop(s), "NEEDS-HUMAN: the issue asks for two things")
        self.assertEqual(s.kinds(), ["implement"])
        self.assertEqual(self.state()["result"], "NEEDS-HUMAN: the issue asks for two things")
        self.assertEqual(self.state()["report"], "round-1/implement.md")

    def test_reviewer_can_pull_in_the_owner(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["NEEDS-HUMAN: changes the save format"])
        line = self.loop(s)
        self.assertEqual(line, "NEEDS-HUMAN: coder-review: changes the save format")
        self.assertEqual(s.kinds(), ["implement", "review"])
        self.assertEqual(s.published, 0)

    def test_verifier_can_pull_in_the_owner(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"],
                   verify=["NEEDS-HUMAN: needs a gamepad"])
        self.assertEqual(self.loop(s), "NEEDS-HUMAN: coder-verify: needs a gamepad")
        self.assertEqual(s.published, 0)

    def test_missing_verdict_is_retried_once(self):
        s = Script(implement=["DONE"], gate=[PASS], review=[None, "PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "review", "review", "verify"])
        self.assertEqual(s.steps.count(("Reviewing", 1)), 1)

    def test_missing_verdict_twice_needs_human(self):
        s = Script(implement=["DONE"], gate=[PASS], review=[None, None])
        self.assertEqual(self.loop(s), "NEEDS-HUMAN: coder-review gave no verdict")

    def test_a_verdict_of_the_wrong_kind_counts_as_missing(self):
        s = Script(implement=["PASS", "LGTM"])
        self.assertEqual(self.loop(s), "NEEDS-HUMAN: coder gave no verdict")

    def test_reviewer_that_commits_fails_the_round(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, GateResult("PASS", "h3", "b1", "p3", [])],
                   review=["PASS", "PASS"], verify=["PASS"], heads=["h2"])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "review", "implement", "review", "verify"])
        review = (self.card / "round-1" / "review.md").read_text()
        self.assertTrue(review.startswith("CHANGES: coder-review changed the branch"))
        self.assertIn("PASS", review)  # the worker's own text stays below the note
        self.assertIn(str(self.card / "round-1" / "review.md"), s.inputs("implement", 1))
        self.assertEqual(json.loads((self.card / "evidence.json").read_text())["head"], "h3")

    def test_verifier_that_commits_fails_the_round(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"],
                   heads=["h1", "h2"])
        line = self.loop(s, rounds=1)
        self.assertTrue(line.startswith("NEEDS-HUMAN: round-1/verify.md: FAIL: coder-verify "
                                        "changed the branch"), line)
        self.assertEqual(s.published, 0)

    def test_reviewer_that_leaves_uncommitted_edits_fails_the_round(self):
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], review=["PASS", "PASS"],
                   verify=["PASS"], cleans=[False])
        self.assertEqual(self.loop(s), "READY #7")
        self.assertEqual(s.kinds(), ["implement", "review", "implement", "review", "verify"])
        review = (self.card / "round-1" / "review.md").read_text()
        self.assertTrue(review.startswith("CHANGES: coder-review left uncommitted changes "
                                          "in the worktree"), review)
        self.assertIn(str(self.card / "round-1" / "review.md"), s.inputs("implement", 1))

    def test_verifier_that_leaves_uncommitted_edits_fails_the_round(self):
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"],
                   cleans=[True, False])
        line = self.loop(s, rounds=1)
        self.assertTrue(line.startswith("NEEDS-HUMAN: round-1/verify.md: FAIL: coder-verify "
                                        "left uncommitted changes"), line)
        self.assertEqual(s.published, 0)
        self.assertFalse((self.card / "evidence.json").exists())

    def test_recheck_starts_with_review(self):
        s = Script(gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s, start="review"), "READY #7")
        self.assertEqual(s.kinds(), ["review", "verify"])
        self.assertEqual(s.steps, [("Reviewing", 1), ("Verifying", 1)])

    def test_recheck_implements_after_a_failed_review(self):
        s = Script(implement=["DONE"], gate=[PASS, PASS], review=["CHANGES: x", "PASS"],
                   verify=["PASS"])
        self.assertEqual(self.loop(s, start="review"), "READY #7")
        self.assertEqual(s.kinds(), ["review", "implement", "review", "verify"])

    def test_new_attempt_numbers_after_existing_rounds(self):
        for n in (1, 2, 3):
            (self.card / f"round-{n}").mkdir()
        (self.card / "loop.json").write_text(json.dumps(
            {"started": "2026-11-01T00:00:00+00:00", "first_round": 1, "result": "NEEDS-HUMAN: x"}))
        (self.card / "evidence.json").write_text("{}")
        s = Script(implement=["DONE"], gate=[PASS], review=["CHANGES: y"])
        line = self.loop(s, rounds=1)
        self.assertEqual(line, "NEEDS-HUMAN: round-4/review.md: CHANGES: y")
        self.assertEqual(self.state()["first_round"], 4)
        self.assertEqual(s.steps[0], ("Implementing", 4))
        self.assertFalse((self.card / "evidence.json").exists())  # it was for an older attempt

    def test_feedback_is_an_input_to_the_first_implement(self):
        (self.card / "loop.json").write_text(json.dumps(
            {"started": "2026-11-01T00:00:00+00:00", "first_round": 1, "result": "NEEDS-HUMAN: x"}))
        (self.card / "round-1").mkdir()
        old = self.card / "feedback-1.md"
        old.write_text("old")
        past = time.mktime((2026, 10, 1, 0, 0, 0, 0, 0, 0))
        os.utime(old, (past, past))
        (self.card / "feedback-2.md").write_text("new")
        (self.card / "feedback-3.md").write_text("newest")
        s = Script(implement=["DONE", "DONE"], gate=[PASS, PASS], review=["CHANGES: z", "PASS"],
                   verify=["PASS"])
        self.loop(s)
        first = s.inputs("implement", 0)
        self.assertEqual(first, [str(self.card / "issue.md"), str(self.card / "feedback-3.md")])
        self.assertNotIn(str(self.card / "feedback-3.md"), s.inputs("implement", 1))

    def test_feedback_older_than_the_previous_attempt_is_ignored(self):
        (self.card / "feedback-1.md").write_text("old")
        past = time.mktime((2026, 10, 1, 0, 0, 0, 0, 0, 0))
        os.utime(self.card / "feedback-1.md", (past, past))
        (self.card / "loop.json").write_text(json.dumps(
            {"started": "2026-11-01T00:00:00+00:00", "first_round": 1, "result": "READY #7"}))
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertEqual(s.inputs("implement"), [str(self.card / "issue.md")])

    def test_devops_notes_are_an_input_to_the_first_round(self):
        (self.card / "devops-1.md").write_text("FIX-ROUND: the build fails on main\n")
        s = Script(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"])
        self.loop(s)
        self.assertIn(str(self.card / "devops-1.md"), s.inputs("implement"))

    def test_resume_restarts_the_round_at_its_first_missing_file(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["PASS"])
        first.lines["verify"] = []
        with self.assertRaises(IndexError):  # the run dies during verify
            self.loop(first)
        self.assertIsNone(self.state()["result"])
        s = Script(gate=[PASS], verify=["PASS"], heads=["h1", "h1"])
        self.assertEqual(self.loop(s, resume=True), "READY #7")
        self.assertEqual(s.kinds(), ["verify"])
        self.assertEqual(s.steps, [("Verifying", 1)])
        self.assertEqual(json.loads((self.card / "evidence.json").read_text())["patch_id"], "p1")

    def test_resume_continues_into_the_next_round(self):
        first = Script(implement=["DONE"], gate=[PASS], review=["CHANGES: x"])
        first.lines["implement"].append("DONE")
        with self.assertRaises(IndexError):  # the run dies during round 2's gate
            self.loop(first)
        s = Script(gate=[PASS], review=["PASS"], verify=["PASS"])
        self.assertEqual(self.loop(s, resume=True), "READY #7")
        self.assertEqual(s.kinds(), ["review", "verify"])
        self.assertEqual(s.steps, [("Reviewing", 2), ("Verifying", 2)])

    def test_resume_keeps_a_recheck_attempt_from_implementing(self):
        first = Script(gate=[PASS])
        with self.assertRaises(IndexError):  # the run dies during review
            self.loop(first, start="review")
        s = Script(gate=[PASS], review=["PASS"], verify=["PASS"], heads=["h1", "h1"])
        self.assertEqual(self.loop(s, resume=True), "READY #7")
        self.assertEqual(s.kinds(), ["review", "verify"])

    def plant_round_one(self, review="PASS"):
        """An interrupted attempt: round 1 has implement, checks (PASS, head h1) and review."""
        first = Script(implement=["DONE"], gate=[PASS], review=[review])
        with self.assertRaises(IndexError):  # the run dies during verify
            self.loop(first)

    def test_resume_reruns_a_gate_that_passed_on_disk(self):
        self.plant_round_one()
        s = Script(gate=[GateResult("FAIL", "h1", "b1", "p1", [])], implement=["DONE"],
                   review=[])
        s.lines["implement"] = ["BLOCKED: stop"]
        line = self.loop(s, resume=True, rounds=1)
        self.assertEqual(len(s.gates), 0)  # the gate ran
        self.assertEqual(s.kinds(), [])  # it failed, so nothing after it ran
        self.assertTrue(line.startswith("NEEDS-HUMAN: round-1/checks.md"))

    def test_resume_reruns_reviews_when_the_head_moved(self):
        self.plant_round_one()
        s = Script(gate=[GateResult("PASS", "h2", "b1", "p2", [])], review=["PASS"],
                   verify=["PASS"])
        self.assertEqual(self.loop(s, resume=True), "READY #7")
        self.assertEqual(s.kinds(), ["review", "verify"])

    def test_resume_keeps_reviews_when_the_head_is_unchanged(self):
        self.plant_round_one()
        s = Script(gate=[PASS], verify=["PASS"], heads=["h1", "h1"])
        self.assertEqual(self.loop(s, resume=True), "READY #7")
        self.assertEqual(s.kinds(), ["verify"])

    def test_resume_of_a_finished_attempt_returns_its_result(self):
        self.loop(Script(implement=["BLOCKED: no"]))
        s = Script()
        self.assertEqual(self.loop(s, resume=True), "NEEDS-HUMAN: no")
        self.assertEqual(s.calls, [])


class FactoryGitHub(FakeGitHub):
    """FakeGitHub with the writes run implement makes."""

    def __init__(self, cards=()):
        super().__init__(cards)
        self.pushes: list[tuple[Path, str, str]] = []
        self.created: list[tuple[str, str, str]] = []
        self.steps: list[tuple[str, str, int]] = []

    def git_env(self):
        return {}

    def push(self, worktree, branch, head):
        self.pushes.append((worktree, branch, head))
        pr = self.prs.get(branch)
        if pr is not None and pr.state == "OPEN":
            pr.head = head

    def create_pr(self, branch, title, body):
        self.created.append((branch, title, body))
        pr = PullRequest(30, "https://example.com/pr/30", "OPEN", "h1", "none")
        self.prs[branch] = pr
        return pr

    def set_step(self, item_id, step, rnd):
        self.steps.append((item_id, step, rnd))


class RunTest(unittest.TestCase):
    """JOBS and REPO point at a temp folder; REPO is a git repo with origin/main."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.repo = make_repo(self.tmp)
        for name, value in (("JOBS", self.tmp / "jobs"), ("REPO", self.repo)):
            p = mock.patch.object(config, name, value)
            p.start()
            self.addCleanup(p.stop)
        self.gh = FactoryGitHub([issue_card(status="In progress")])
        self.folder = board.card_dir(12)

    def pick_up(self, title="Add the Step field"):
        return board.pickup(self.gh, CFG, issue_card(title=title))

    def run_main(self, *argv):
        out, err = io.StringIO(), io.StringIO()
        code = run.main(list(argv), self.gh, stdout=out, stderr=err)
        return code, out.getvalue(), err.getvalue()

    def test_second_run_refuses_a_live_lock(self):   # Review focus
        card = self.pick_up()
        (self.folder / "run.lock").write_text(str(os.getpid()))
        with mock.patch.object(loop, "run_loop") as run_loop:
            code, out, err = self.run_main("implement", "12")
        self.assertEqual(code, 1)
        self.assertEqual(err, f"run: #12 is already running (pid {os.getpid()})\n")
        run_loop.assert_not_called()
        self.assertEqual(self.gh.fetches, [])
        self.assertFalse(card.worktree.exists())
        self.assertEqual((self.folder / "run.lock").read_text(), str(os.getpid()))

    def test_refuses_a_card_that_is_not_in_progress(self):
        card = self.pick_up()
        self.gh.issues[12].status = "Backlog"
        with mock.patch.object(loop, "run_loop") as run_loop:
            code, out, err = self.run_main("implement", "12")
        self.assertEqual((code, out, err), (1, "", "run: #12 is Backlog, not In progress\n"))
        run_loop.assert_not_called()
        self.assertEqual((self.gh.fetches, self.gh.pushes), ([], []))
        self.assertFalse(card.worktree.exists())
        self.assertFalse((self.folder / "run.lock").exists())

    def test_publish_refuses_a_card_moved_out_of_in_progress(self):
        card = self.pick_up()
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        self.gh.issues[12].status = "Needs human"
        with self.assertRaisesRegex(loop.Refused, "^#12 is Needs human, not In progress$"):
            deps.publish("h1")
        self.assertEqual((self.gh.pushes, self.gh.created), ([], []))

    def test_refuses_a_card_that_was_never_picked_up(self):
        code, out, err = self.run_main("implement", "12")
        self.assertEqual((code, err), (1, "run: #12 was never picked up\n"))
        self.assertFalse((self.folder / "run.lock").exists())

    def test_a_dead_lock_is_taken_over_and_removed(self):
        self.pick_up()
        (self.folder / "run.lock").write_text("999999999")
        seen = []

        def fake_loop(card_dir, implementer, max_rounds, deps, start, resume):
            seen.append(((card_dir / "run.lock").read_text(), implementer, max_rounds, start,
                         resume))
            return "READY #30"

        with mock.patch.object(loop, "run_loop", fake_loop):
            code, out, err = self.run_main("implement", "12", "--resume")
        self.assertEqual((code, out, err), (0, "READY #30\n", ""))
        self.assertEqual(seen, [(str(os.getpid()), "coder", CFG["max_rounds"], "implement", True)])
        self.assertFalse((self.folder / "run.lock").exists())

    def test_lock_is_removed_when_the_run_fails(self):
        self.pick_up()
        with mock.patch.object(loop, "run_loop", side_effect=GitHubError("gh pr create failed")):
            code, out, err = self.run_main("implement", "12")
        self.assertEqual((code, err), (1, "run: gh pr create failed\n"))
        self.assertFalse((self.folder / "run.lock").exists())

    def test_unexpected_error_is_one_line_after_the_lock_is_removed(self):
        self.pick_up()
        lock_seen = []

        def boom(*args, **kwargs):
            raise KeyError("x")

        def print_line(*args, **kwargs):
            lock_seen.append((self.folder / "run.lock").exists())
            return print(*args, **kwargs)

        with mock.patch.object(loop, "run_loop", boom), mock.patch.object(run, "print", print_line,
                                                                          create=True):
            code, out, err = self.run_main("implement", "12")
        self.assertEqual((code, out, err), (1, "", "run: KeyError: 'x'\n"))
        self.assertEqual(lock_seen, [False])

    def test_sigterm_exits_through_finally_blocks(self):
        with self.assertRaises(SystemExit) as stop:
            run._on_sigterm(signal.SIGTERM, None)
        self.assertEqual(stop.exception.code, 143)

    def test_refuses_without_one_implementer_label(self):
        self.pick_up()
        self.gh.issues[12].labels = []
        code, out, err = self.run_main("implement", "12")
        self.assertEqual(code, 1)
        self.assertIn("implementer", err)
        self.assertFalse((self.folder / "run.lock").exists())

    def start_seen(self):
        seen = []
        with mock.patch.object(loop, "run_loop",
                               lambda *a, start, resume: seen.append(start) or "READY #30"):
            self.run_main("implement", "12")
        return seen[0]

    def test_a_recheck_newer_than_the_loop_starts_with_review(self):
        self.pick_up()
        (self.folder / "loop.json").write_text("{}")
        past = time.time() - 60
        os.utime(self.folder / "loop.json", (past, past))
        (self.folder / "devops-1.md").write_text("RECHECK: the sync changed the PR's diff\n")
        self.assertEqual(self.start_seen(), "review")

    def test_an_old_recheck_or_a_fix_round_starts_with_implement(self):
        self.pick_up()
        (self.folder / "devops-1.md").write_text("RECHECK: the sync changed the PR's diff\n")
        past = time.time() - 60
        os.utime(self.folder / "devops-1.md", (past, past))
        (self.folder / "loop.json").write_text("{}")
        self.assertEqual(self.start_seen(), "implement")
        (self.folder / "devops-2.md").write_text("FIX-ROUND: tests fail on main\n")
        self.assertEqual(self.start_seen(), "implement")

    def test_worktree_comes_from_card_json_after_a_title_edit(self):   # Review focus
        card = self.pick_up(title="Old title")
        self.gh.issues[12].title = "New title"
        worktree = loop.ensure_worktree(self.gh, CFG, board.read_card(12))
        self.assertEqual(worktree, card.worktree)
        self.assertEqual(gitx.git(worktree, "branch", "--show-current"), "factory/12-old-title")
        self.assertEqual(gitx.head(worktree), gitx.git(self.repo, "rev-parse", "origin/main"))
        self.assertEqual(self.gh.fetches, [self.repo])

    def test_ensure_worktree_reuses_an_existing_worktree(self):
        card = self.pick_up()
        first = loop.ensure_worktree(self.gh, CFG, card)
        (first / "work.txt").write_text("in progress")
        again = loop.ensure_worktree(self.gh, CFG, card)
        self.assertEqual(again, first)
        self.assertEqual((again / "work.txt").read_text(), "in progress")

    def test_ensure_worktree_reuses_a_branch_whose_worktree_is_gone(self):
        card = self.pick_up()
        worktree = loop.ensure_worktree(self.gh, CFG, card)
        (worktree / "a.txt").write_text("a")
        gitx.git(worktree, "add", "a.txt")
        gitx.git(worktree, "commit", "-q", "-m", "a")
        head = gitx.head(worktree)
        gitx.git(self.repo, "worktree", "remove", str(worktree))
        self.assertEqual(gitx.head(loop.ensure_worktree(self.gh, CFG, card)), head)

    def test_publish_reuses_an_open_pr(self):
        card = self.pick_up()
        self.gh.prs[card.branch] = PullRequest(21, "u", "OPEN", "h1", "none")
        pr = loop.publish(self.gh, card, card.worktree, "h1")
        self.assertEqual(pr.number, 21)
        self.assertEqual(self.gh.pushes, [(card.worktree, card.branch, "h1")])
        self.assertEqual(self.gh.created, [])

    def test_publish_opens_a_pr_when_none_is_open(self):
        card = self.pick_up(title="Old title")
        self.gh.prs[card.branch] = PullRequest(21, "u", "CLOSED", "h0", "none")
        pr = loop.publish(self.gh, card, card.worktree, "h1")
        self.assertEqual(pr.number, 30)
        self.assertEqual(self.gh.created, [(card.branch, "Old title",
                                            "Closes #12\n\nBuilt by the factory.")])

    def test_publish_waits_for_the_pr_to_show_the_pushed_head(self):
        card = self.pick_up()
        stale = PullRequest(21, "u", "OPEN", "h0", "none")
        fresh = PullRequest(21, "u", "OPEN", "h1", "none")
        answers = [stale, stale, fresh]
        self.gh.push = lambda worktree, branch, head: None
        self.gh.pr_for_branch = lambda branch: answers.pop(0)
        with mock.patch.object(loop.time, "sleep") as sleep:
            pr = loop.publish(self.gh, card, card.worktree, "h1")
        self.assertEqual(pr.head, "h1")
        self.assertEqual(sleep.call_count, 2)

    def test_publish_gives_up_waiting_and_returns_the_pr_as_github_shows_it(self):
        card = self.pick_up()
        self.gh.push = lambda worktree, branch, head: None
        self.gh.prs[card.branch] = PullRequest(21, "u", "OPEN", "h0", "none")
        with mock.patch.object(loop.time, "sleep"):
            pr = loop.publish(self.gh, card, card.worktree, "h1")
        self.assertEqual(pr.head, "h0")

    def test_ui_references_are_shared_with_verification_and_refreshed_per_round(self):
        card = self.pick_up("UI — Apply the shared UI artwork")
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        issue = self.folder / "issue.md"
        with mock.patch.object(loop.ui_refs, "prepare", side_effect=["ref1", "ref2"]) as prepare, \
                mock.patch.object(loop.workers, "run_worker") as worker:
            for n, role, kind, expected in [(1, "coder", "implement", ["ref1"]),
                                             (1, "coder-review", "review", []),
                                             (1, "coder-verify", "verify", ["ref1"]),
                                             (2, "coder", "implement", ["ref2"])]:
                out = self.folder / f"round-{n}" / f"{kind}.md"
                deps.work(role, kind, n, [issue], out)
                self.assertEqual(worker.call_args.args[5], [issue, *expected])
            self.assertEqual(prepare.call_count, 2)
            prepare.assert_called_with(config.REPO, self.folder / "round-2")

    def test_missing_ui_archive_stops_before_a_paid_call(self):
        card = self.pick_up("Compare the panel with #114")
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        deps.step = lambda *_: None
        with mock.patch.object(loop.ui_refs, "prepare", side_effect=OSError()), \
                mock.patch.object(loop.workers, "run_worker") as worker:
            result = loop.run_loop(self.folder, "coder", 3, deps)
            self.assertIn("NEEDS-HUMAN: factory could not render", result)
            self.assertFalse((self.folder / "round-2").exists())
            worker.assert_not_called()

    def test_budget_and_escalation_across_rounds(self):
        card = self.pick_up()
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        (self.folder / "loop.json").write_text('{"first_round": 4}')
        runs = self.folder / "runs.jsonl"
        runs.write_text('{"runtime":"claude","cost_usd":2}')
        with mock.patch.object(loop.workers, "run_worker") as worker:
            for n, tier in [(4, "medium"), (5, "medium"), (6, "high")]:
                deps.work("coder", "implement", n, [], self.folder / "implement.md")
                self.assertEqual(worker.call_args.args[0].model, CFG["tiers"]["claude"][tier])
                self.assertEqual(worker.call_args.kwargs["remaining_usd"], 6)
            limit = CFG["claude_card_budget"]["output_tokens"]
            for tokens, cost in [(250000, 6.29), (limit - 1, 7)]:
                runs.write_text(json.dumps({"runtime": "claude", "cost_usd": cost,
                                            "usage": {"output_tokens": tokens}}))
                deps.work("coder-review", "review", 6, [], self.folder / "review.md")
                self.assertAlmostEqual(worker.call_args.kwargs["remaining_usd"], 8 - cost)
            for tokens, cost in [(limit, 0), (0, 8)]:
                runs.write_text(json.dumps({"runtime": "claude", "cost_usd": cost,
                                            "usage": {"output_tokens": tokens}}))
                with self.assertRaises(loop.BudgetReached):
                    deps.work("coder-review", "review", 6, [], self.folder / "review.md")
            self.assertEqual(worker.call_count, 5)

    def test_preflight_allows_partial_work_but_refuses_protected_edits(self):
        card = self.pick_up()
        tree = loop.ensure_worktree(self.gh, CFG, card)
        (tree / "unfinished.go").write_text("package game")
        loop.preflight(tree, card.branch, CFG)
        with self.assertRaisesRegex(loop.Refused, "wrong worktree branch"):
            loop.preflight(tree, "another", CFG)
        (tree / "AGENTS.md").write_text("changed")
        with self.assertRaisesRegex(loop.Refused, "protected files"):
            loop.preflight(tree, card.branch, CFG)

    def test_deps_run_workers_with_the_card_header_and_timeout(self):
        card = self.pick_up()
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        out = self.folder / "round-1" / "implement.md"
        with mock.patch.object(loop.workers, "run_worker",
                               return_value=WorkerResult("DONE", "DONE", None, 0)) as rw:
            deps.work("coder", "implement", 1, [self.folder / "issue.md"], out)
        role, kind, worktree, card_dir, header, inputs, got_out = rw.call_args.args
        self.assertEqual((role.name, kind, worktree, card_dir, got_out),
                         ("coder", "implement", card.worktree, self.folder, out))
        self.assertEqual(header["Card"], "#12 Add the Step field")
        self.assertEqual(header["Branch"], card.branch)
        self.assertEqual(header["Round"], "1")
        self.assertEqual(header["Port"], str(config.port(CFG, 12)))
        self.assertEqual(rw.call_args.kwargs["timeout"], CFG["worker_timeout_minutes"] * 60)
        deps.step("Reviewing", 2)
        self.assertEqual(self.gh.steps, [("PVTI_12", "Reviewing", 2)])

    def test_registered_compositor_gets_trusted_layout_only_for_implementation(self):
        card = self.pick_up()
        with mock.patch.object(loop.scene_delivery, "for_card") as registered:
            deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        with mock.patch.object(loop.workers, "run_worker") as worker:
            for kind in ("implement", "review", "verify"):
                role = "compositor" if kind == "implement" else f"compositor-{kind}"
                deps.work(role, kind, 1, [self.folder / "issue.md"], self.folder / f"{kind}.md")
                delivery = worker.call_args.kwargs["delivery"]
                if kind == "implement":
                    self.assertIs(delivery, registered.return_value)
                else:
                    self.assertIsNone(delivery)
                    self.assertIs(worker.call_args.args[4]["SceneProof"], registered.return_value.pin)

    def test_gate_dep_fetches_before_judging(self):
        card = self.pick_up()
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        calls = []
        self.gh.fetch = lambda worktree, ref="origin": calls.append(("fetch", worktree))
        result = GateResult("PASS", "h", "b", "p", [])
        fake = mock.Mock(gate_worktree=lambda *a: calls.append(("gate", a[0])) or result)
        with mock.patch.object(loop, "gate_module", return_value=fake):
            got = deps.gate(self.folder / "round-1" / "gate.md")
        self.assertEqual(calls, [("fetch", card.worktree), ("gate", card.worktree)])
        self.assertIs(got, result)

    def test_each_round_judges_in_a_fresh_folder_shared_with_its_capture(self):
        card = self.pick_up()
        deps = loop.make_deps(self.gh, CFG, card, card.worktree, "PVTI_12")
        self.gh.fetch = lambda worktree, ref="origin": None
        judges = []
        fake = mock.Mock(gate_worktree=lambda wt, out, judge: judges.append(judge))
        old = board.judge_dir(12) / "round-1"
        old.mkdir(parents=True)
        (old / "planted").write_text("x")
        with mock.patch.object(loop, "gate_module", return_value=fake), \
                mock.patch.object(loop.capture_mod, "capture",
                                  side_effect=lambda wt, out, judge: judges.append(judge)):
            deps.gate(self.folder / "round-2" / "checks.md")
            deps.capture(self.folder / "round-2" / "frames")
        self.assertEqual(judges, [board.judge_dir(12) / "round-2"] * 2)
        self.assertFalse(old.exists())  # an older round's caches are gone

    def test_gate_dep_fails_the_gate_when_fetch_fails(self):
        card = self.pick_up()
        worktree = loop.ensure_worktree(self.gh, CFG, card)
        deps = loop.make_deps(self.gh, CFG, card, worktree, "PVTI_12")

        def broken(worktree, ref="origin"):
            raise GitHubError("network")

        self.gh.fetch = broken
        out = self.folder / "round-1" / "gate.md"
        out.parent.mkdir(parents=True, exist_ok=True)
        with mock.patch.object(loop.gate_module(), "gate_worktree") as judge:
            got = deps.gate(out)
        judge.assert_not_called()
        self.assertEqual(got.verdict, "FAIL")
        self.assertEqual(got.head, gitx.head(worktree))
        self.assertEqual(out.read_text().splitlines()[0], "GATE: FAIL")
        self.assertIn("network", out.read_text())
        self.assertEqual(loop.gate_module().read_gate(out), got)

    def test_deps_clean_sees_uncommitted_edits(self):
        card = self.pick_up()
        worktree = loop.ensure_worktree(self.gh, CFG, card)
        deps = loop.make_deps(self.gh, CFG, card, worktree, "PVTI_12")
        self.assertTrue(deps.clean())
        (worktree / "edit.txt").write_text("left behind")
        self.assertFalse(deps.clean())

class GuardImplementTest(unittest.TestCase):
    """loop.implement and the sticky baseline."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.tmp = Path(tmp.name)
        self.repo = make_repo(self.tmp)
        for name, value in (("JOBS", self.tmp / "jobs"), ("REPO", self.repo)):
            p = mock.patch.object(config, name, value)
            p.start()
            self.addCleanup(p.stop)
        self.gh = FakeGitHub([issue_card(status="In progress")])
        self.card = board.pickup(self.gh, CFG, issue_card())
        self.folder = board.card_dir(12)

    def implement(self, resume=False):
        with mock.patch.object(loop, "run_loop", return_value="READY #30"):
            return loop.implement(self.gh, CFG, 12, resume=resume)

    def plant(self):
        _, common = gitx.git_dirs(self.card.worktree)
        (common / "hooks" / "pre-push").write_text("#!/bin/sh\n")
        return str(common / "hooks" / "pre-push")

    def test_the_first_run_writes_the_baseline_after_the_worktree_exists(self):
        self.assertFalse((self.folder / "git-guard.json").exists())
        self.implement()
        self.assertTrue((self.folder / "git-guard.json").exists())

    def test_a_rerun_after_a_trip_is_refused_and_keeps_the_baseline(self):
        self.implement()
        planted = self.plant()
        baseline = (self.folder / "git-guard.json").read_text()
        for resume in (False, True):
            with self.assertRaisesRegex(loop.Refused, "git-guard.json") as cm:
                self.implement(resume=resume)
            self.assertIn(planted, str(cm.exception))
            self.assertEqual((self.folder / "git-guard.json").read_text(), baseline)

    def test_the_precheck_runs_before_any_git_command(self):
        self.implement()
        fetched = list(self.gh.fetches)
        self.plant()
        with mock.patch.object(loop, "ensure_worktree") as ensure:
            with self.assertRaises(loop.Refused):
                self.implement()
        ensure.assert_not_called()
        self.assertEqual(self.gh.fetches, fetched)

    def test_implement_pins_the_worktree_git_dir_from_the_baseline(self):
        self.addCleanup(gitx._PINNED.clear)
        self.implement()
        baseline = json.loads((self.folder / "git-guard.json").read_text())
        self.assertEqual(gitx.pinned_env(self.card.worktree)["GIT_DIR"], baseline["git_dir"])

    def test_a_clean_rerun_keeps_the_baseline_file(self):
        self.implement()
        baseline = (self.folder / "git-guard.json").read_text()
        self.implement()
        self.assertEqual((self.folder / "git-guard.json").read_text(), baseline)


class GuardFilesTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = make_repo(Path(tmp.name))
        self.card = Path(tmp.name) / "12"
        self.card.mkdir()

    def test_sandbox_placeholders_for_missing_config_worktree_are_no_change(self):
        # Claude Code's Linux sandbox mounts over each denied path. For a missing one it
        # leaves an empty file behind, which must not trip the guard.
        wt = self.repo.parent / "wt"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "card", str(wt))
        git_dir, common = gitx.git_dirs(wt)
        for d in (common, git_dir):
            (d / "config.worktree").unlink(missing_ok=True)
        loop.guard_baseline(self.card, wt)
        for d in (common, git_dir):
            path = d / "config.worktree"
            self.assertEqual(path.read_text(), "", path)   # made empty, before the snapshot
            path.write_text("")                            # the sandbox's placeholder
        self.assertEqual(loop.guard_changes(self.card), [])
        (git_dir / "config.worktree").write_text("[core]\n\tfsmonitor = evil\n")
        self.assertEqual(loop.guard_changes(self.card), [str(git_dir / "config.worktree")])

    def test_no_change_since_the_baseline_is_an_empty_list(self):
        loop.guard_baseline(self.card, self.repo)
        state = json.loads((self.card / "git-guard.json").read_text())
        self.assertEqual(set(state), {"git_dir", "common_dir", "worktree", "files"})
        gitx.git(self.repo, "commit", "-q", "--allow-empty", "-m", "x")
        self.assertEqual(loop.guard_changes(self.card), [])

    def test_added_changed_and_removed_paths_are_listed_sorted(self):
        hooks = (self.repo / ".git" / "hooks").resolve()
        (hooks / "pre-commit").write_text("old")
        loop.guard_baseline(self.card, self.repo)
        (hooks / "pre-commit").unlink()
        (hooks / "pre-push").write_text("#!/bin/sh\n")
        (self.repo / ".git" / "config").write_text("[core]\n")
        changed = loop.guard_changes(self.card)
        self.assertEqual(changed, sorted([str(hooks / "pre-commit"), str(hooks / "pre-push"),
                                          str((self.repo / ".git" / "config").resolve())]))

    def test_guard_changes_runs_no_git(self):
        loop.guard_baseline(self.card, self.repo)
        with mock.patch.object(gitx, "git", side_effect=AssertionError("ran git")):
            self.assertEqual(loop.guard_changes(self.card), [])


if __name__ == "__main__":
    unittest.main()
