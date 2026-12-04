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

from factorykit import board, config, devops, gitx, loop  # noqa: E402
from factorykit.github import GitHubError, PullRequest  # noqa: E402
from test_board import CFG, issue_card  # noqa: E402
from test_gitx import commit, make_repo  # noqa: E402
from test_loop import FactoryGitHub, run  # noqa: E402

GateResult = loop.gate_module().GateResult
EVIDENCE = {"head": "h1", "base": "b1", "patch_id": "p1", "pr": 7, "round": 2,
            "files": {"checks": "round-2/checks.md", "review": "round-2/review.md",
                      "verify": "round-2/verify.md"}}


class Fake:
    """Fake DevopsDeps: a PR, a sync result, the head after the sync; records every call.

    A push is rejected, as git would, unless the PR head is the local head or its ancestor.
    """

    def __init__(self, state="OPEN", pr_head="h1", checks="none", sync="up-to-date",
                 head="h1", patch=None, gate="PASS", push_lands=True, ancestors=None,
                 guards=()):
        self.state, self.pr_head, self.checks = state, pr_head, checks
        self.sync_result, self.local = sync, head
        self.patches = {"h1": "p1", **(patch or {})}
        self.gate_verdict, self.push_lands = gate, push_lands
        self.ancestors = {"h2": {"h1"}, **(ancestors or {})}
        self.guards = list(guards)
        self.calls: list[str] = []
        self.gated: list[tuple[str, Path]] = []
        self.pushed: list[str] = []
        self.merged: list[str] = []

    def pr(self):
        self.calls.append("pr")
        return PullRequest(7, "https://example.com/pr/7", self.state, self.pr_head, self.checks)

    def sync(self):
        self.calls.append("sync")
        return self.sync_result

    def head(self):
        return self.local

    def patch_id(self, commit):
        return self.patches[commit]

    def gate(self, out):
        self.gated.append((self.local, out))
        out.write_text(f"GATE: {self.gate_verdict}\nHEAD: {self.local}\n")
        return GateResult(self.gate_verdict, self.local, "b2", self.patches[self.local], [])

    def push(self, head):
        if self.pr_head != head and self.pr_head not in self.ancestors.get(head, ()):
            return False
        self.pushed.append(head)
        if self.push_lands:
            self.pr_head = head
        return True

    def merge(self, head):
        self.merged.append(head)

    def guard(self):
        return self.guards.pop(0) if self.guards else []

    def deps(self):
        return devops.DevopsDeps(pr=self.pr, sync=self.sync, head=self.head,
                                 patch_id=self.patch_id, gate=self.gate, guard=self.guard,
                                 push=self.push, merge=self.merge)


class BabysitTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.card = Path(tmp.name) / "12"
        self.card.mkdir()
        (self.card / "evidence.json").write_text(json.dumps(EVIDENCE))

    def babysit(self, fake):
        return devops.babysit(self.card, fake.deps(), base="main")

    def evidence(self):
        return json.loads((self.card / "evidence.json").read_text())

    def note(self, k=1):
        return (self.card / f"devops-{k}.md").read_text().splitlines()[0]

    def notes(self):
        return sorted(p.name for p in self.card.glob("devops-*.md") if ".checks" not in p.name)

    def test_clean_sync_keeps_evidence_and_merges(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"})
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual(fake.merged, ["h2"])
        self.assertEqual(fake.gated, [("h2", self.card / "devops-1.checks.md")])
        self.assertEqual(fake.pushed, ["h2"])
        self.assertEqual(self.evidence(), {**EVIDENCE, "head": "h2", "base": "b2",
                                           "synced_from": "h1"})
        self.assertEqual(self.notes(), [])

    def test_up_to_date_merges_the_verified_head_without_gating_or_pushing(self):
        fake = Fake()
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual(fake.merged, ["h1"])
        self.assertEqual((fake.gated, fake.pushed), ([], []))
        self.assertEqual(self.evidence(), EVIDENCE)

    def test_changed_diff_after_sync_rechecks(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p2"})
        line = self.babysit(fake)
        self.assertEqual(line, "RECHECK: the sync changed the PR's diff")
        self.assertEqual(self.note(), line)
        self.assertEqual((fake.gated, fake.pushed, fake.merged), ([], [], []))
        self.assertEqual(self.evidence(), EVIDENCE)

    def test_pr_changed_outside_the_factory_needs_human(self):
        # The loop reviews the worktree's head, so it would never review these commits.
        fake = Fake(pr_head="h5", patch={"h5": "p5"})
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: the PR has commits from outside the factory")
        self.assertEqual(self.note(), line)
        self.assertEqual(fake.calls, ["pr"])
        self.assertEqual((fake.pushed, fake.merged), ([], []))

    def test_conflict_needs_human(self):
        fake = Fake(sync="conflict")
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: merge conflict with main")
        self.assertEqual(self.note(), line)
        self.assertEqual((fake.gated, fake.pushed, fake.merged), ([], [], []))

    def test_gate_failure_after_sync_needs_human_and_keeps_the_evidence(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"}, gate="FAIL")
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: gate failed after syncing, see devops-1.checks.md")
        self.assertEqual(self.note(), line)
        self.assertTrue((self.card / "devops-1.checks.md").exists())
        self.assertEqual((fake.pushed, fake.merged), ([], []))
        self.assertEqual(self.evidence(), EVIDENCE)

    def test_guard_change_after_the_gate_needs_human_before_any_push(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"}, guards=[["/repo/.git/config"]])
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: gate changed git config or hooks: /repo/.git/config")
        self.assertEqual(self.note(), line)
        self.assertEqual((fake.pushed, fake.merged), ([], []))
        self.assertEqual(self.evidence(), EVIDENCE)

    def test_pending_ci_waits_without_merging(self):
        fake = Fake(checks="pending")
        self.assertEqual(self.babysit(fake), "WAITING: CI running")
        self.assertEqual(fake.merged, [])
        self.assertEqual(self.notes(), [])

    def test_failed_ci_needs_human(self):
        fake = Fake(checks="fail")
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: CI failed")
        self.assertEqual(self.note(), line)
        self.assertEqual(fake.merged, [])

    def test_ci_is_read_from_the_pr_after_the_push(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"})

        def push(head):
            fake.checks = "pending"
            return Fake.push(fake, head)

        fake.push = push
        self.assertEqual(self.babysit(fake), "WAITING: CI running")
        self.assertEqual(fake.merged, [])

    def test_merge_uses_the_checked_head(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"})
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual([h for h, _ in fake.gated], ["h2"])
        self.assertEqual(fake.merged, ["h2"])

    def test_rejected_push_needs_human(self):
        # GitHub's PR head is a sync of the verified head made elsewhere ("Update branch"):
        # the same patch id, but a commit the worktree lacks, so git rejects the push.
        fake = Fake(pr_head="h5", sync="clean", head="h2", patch={"h5": "p1", "h2": "p1"})
        line = self.babysit(fake)
        self.assertEqual(line,
                         "NEEDS-HUMAN: push rejected; the PR branch has commits the worktree lacks")
        self.assertEqual(self.note(), line)
        self.assertEqual((fake.pushed, fake.merged), ([], []))

    def test_never_merges_while_the_pr_shows_another_head(self):
        fake = Fake(sync="clean", head="h2", patch={"h2": "p1"}, push_lands=False)
        self.assertEqual(self.babysit(fake), "WAITING: the PR doesn't show the pushed head yet")
        self.assertEqual(fake.merged, [])

    def test_a_synced_head_whose_push_failed_is_pushed_without_regating(self):
        # The previous pass gated h2 and recorded it, then the push failed.
        (self.card / "evidence.json").write_text(json.dumps(
            {**EVIDENCE, "head": "h2", "base": "b2", "synced_from": "h1"}))
        fake = Fake(head="h2", patch={"h2": "p1"})
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual((fake.gated, fake.pushed, fake.merged), ([], ["h2"], ["h2"]))

    def test_a_synced_head_that_failed_the_gate_is_gated_again(self):
        fake = Fake(head="h2", patch={"h2": "p1"})
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual([h for h, _ in fake.gated], ["h2"])

    def test_merged_pr_is_merged(self):
        fake = Fake(state="MERGED", pr_head="h9")
        self.assertEqual(self.babysit(fake), "MERGED")
        self.assertEqual(fake.calls, ["pr"])
        self.assertEqual(self.notes(), [])

    def test_closed_pr_needs_human(self):
        fake = Fake(state="CLOSED")
        line = self.babysit(fake)
        self.assertEqual(line, "NEEDS-HUMAN: PR closed without merging")
        self.assertEqual(self.note(), line)
        self.assertEqual(fake.calls, ["pr"])
        self.assertEqual(fake.merged, [])

    def test_missing_pr_needs_human(self):
        fake = Fake()
        fake.pr = lambda: None
        self.assertEqual(self.babysit(fake), "NEEDS-HUMAN: the branch has no PR")

    def test_malformed_evidence_needs_human(self):
        for evidence in ({}, {**EVIDENCE, "patch_id": None}, {**EVIDENCE, "head": ""}, [EVIDENCE]):
            with self.subTest(evidence=evidence):
                for note in self.card.glob("devops-*.md"):
                    note.unlink()
                (self.card / "evidence.json").write_text(json.dumps(evidence))
                fake = Fake()
                line = self.babysit(fake)
                self.assertEqual(line, "NEEDS-HUMAN: evidence.json is malformed")
                self.assertEqual(self.note(), line)
                self.assertEqual((fake.calls, fake.merged), ([], []))

    def test_notes_are_numbered_after_existing_files(self):
        (self.card / "devops-1.md").write_text("RECHECK: older\n")
        (self.card / "devops-2.checks.md").write_text("GATE: PASS\n")
        line = self.babysit(Fake(checks="fail"))
        self.assertEqual(self.note(3), line)


def _contains(worktree, commit):
    """True when the commit is HEAD or one of its ancestors."""
    try:
        gitx.git(worktree, "merge-base", "--is-ancestor", commit, "HEAD")
    except subprocess.CalledProcessError:
        return False
    return True


class DevopsGitHub(FactoryGitHub):
    """FactoryGitHub with the merge run devops makes."""

    def __init__(self, cards=()):
        super().__init__(cards)
        self.merges: list[tuple[int, str]] = []

    def push(self, worktree, branch, head):
        """Push as git would: rejected unless the PR head is in the worktree's history.

        A push that lands shows its head on the branch's PR, as GitHub would.
        """
        pr = self.prs.get(branch)
        if pr is not None and not _contains(worktree, pr.head):
            raise GitHubError(f"git push origin {head}:refs/heads/{branch} failed: ! [rejected] "
                              f"{head} -> {branch} (non-fast-forward)")
        super().push(worktree, branch, head)

    def merge_pr(self, number, head):
        self.merges.append((number, head))


class RunDevopsTest(unittest.TestCase):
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
        self.gh = DevopsGitHub([issue_card(status="Merging")])
        self.folder = board.card_dir(12)

    def run_main(self, *argv):
        out, err = io.StringIO(), io.StringIO()
        code = run.main(list(argv), self.gh, stdout=out, stderr=err)
        return code, out.getvalue(), err.getvalue()

    def built_card(self):
        """A picked-up card whose branch has one verified commit and an open PR #30."""
        card = board.pickup(self.gh, CFG, issue_card())
        worktree = loop.ensure_worktree(self.gh, CFG, card)
        head = commit(worktree, "feature.txt", "feature\n")
        base = gitx.git(worktree, "rev-parse", "origin/main")
        pid = gitx.patch_id(worktree, "origin/main", head)
        (self.folder / "evidence.json").write_text(json.dumps(
            {**EVIDENCE, "head": head, "base": base, "patch_id": pid, "pr": 30}))
        self.gh.prs[card.branch] = PullRequest(30, "u", "OPEN", head, "none")
        self.gh.fetches.clear()
        return card, worktree, head

    def advance_main(self, name, text):
        """Commit on main and move origin/main to it."""
        gitx.git(self.repo, "checkout", "-q", "main")
        sha = commit(self.repo, name, text)
        gitx.git(self.repo, "update-ref", "refs/remotes/origin/main", sha)
        return sha

    def test_refuses_a_card_that_was_never_picked_up(self):
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, err), (1, "run: #12 was never picked up\n"))
        self.assertFalse((self.folder / "run.lock").exists())

    def test_refuses_a_card_that_is_not_merging(self):
        card, worktree, head = self.built_card()
        self.gh.issues[12].status = "Backlog"
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, out, err), (1, "", "run: #12 is Backlog, not Merging\n"))
        self.assertEqual((self.gh.fetches, self.gh.pushes, self.gh.merges), ([], [], []))
        self.assertEqual(list(self.folder.glob("devops-*")), [])
        self.assertFalse((self.folder / "run.lock").exists())

    def test_refuses_a_card_whose_git_guard_tripped_before_any_git_command(self):
        card, worktree, head = self.built_card()
        loop.guard_baseline(self.folder, worktree)
        git_dir, common = gitx.git_dirs(worktree)
        planted = common / "hooks" / "pre-push"
        planted.write_text("#!/bin/sh\n")
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, out), (1, ""))
        self.assertIn(str(planted), err)
        self.assertIn("git-guard.json", err)
        self.assertEqual((self.gh.fetches, self.gh.pushes, self.gh.merges), ([], [], []))
        self.assertFalse((self.folder / "run.lock").exists())

    def test_a_pass_writes_the_guard_baseline_and_pins_the_worktree(self):
        self.addCleanup(gitx._PINNED.clear)
        card, worktree, head = self.built_card()
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, out), (0, "MERGED\n"), err)
        baseline = json.loads((self.folder / "git-guard.json").read_text())
        self.assertEqual(gitx.pinned_env(worktree)["GIT_DIR"], baseline["git_dir"])

    def test_refuses_a_live_lock(self):
        board.pickup(self.gh, CFG, issue_card())
        (self.folder / "run.lock").write_text(str(os.getpid()))
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, err), (1, f"run: #12 is already running (pid {os.getpid()})\n"))
        self.assertEqual(self.gh.fetches, [])
        self.assertEqual(self.gh.merges, [])

    def test_no_evidence_needs_human(self):
        board.pickup(self.gh, CFG, issue_card())
        code, out, err = self.run_main("devops", "12")
        line = "NEEDS-HUMAN: no evidence for #12; run implement first"
        self.assertEqual((code, out, err), (0, line + "\n", ""))
        self.assertEqual((self.folder / "devops-1.md").read_text().splitlines()[0], line)
        self.assertFalse((self.folder / "run.lock").exists())

    def test_up_to_date_branch_is_merged_at_its_verified_head(self):
        card, worktree, head = self.built_card()
        code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, out, err), (0, "MERGED\n", ""))
        self.assertEqual(self.gh.fetches, [worktree])
        self.assertEqual(self.gh.merges, [(30, head)])
        self.assertEqual(self.gh.pushes, [])
        self.assertFalse((self.folder / "run.lock").exists())

    def test_clean_sync_is_gated_pushed_and_merged(self):
        card, worktree, head = self.built_card()
        self.advance_main("other.txt", "other\n")
        gates, judges = [], []

        def fake_gate(wt, out, judge):
            gates.append((wt, out))
            judges.append(judge)
            g = gitx.head(wt)
            return GateResult("PASS", g, gitx.git(wt, "rev-parse", "origin/main"),
                              gitx.patch_id(wt, "origin/main", g), [])

        with mock.patch.object(loop.gate_module(), "gate_worktree", fake_gate):
            code, out, err = self.run_main("devops", "12")
        self.assertEqual((code, out, err), (0, "MERGED\n", ""))
        synced = gitx.head(worktree)
        self.assertNotEqual(synced, head)
        self.assertEqual(gates, [(worktree, self.folder / "devops-1.checks.md")])
        self.assertEqual(judges, [self.folder / "judge" / "devops-1"])
        self.assertEqual(self.gh.pushes, [(worktree, card.branch, synced)])
        self.assertEqual(self.gh.merges, [(30, synced)])
        evidence = json.loads((self.folder / "evidence.json").read_text())
        self.assertEqual((evidence["head"], evidence["synced_from"]), (synced, head))

    def test_push_rejected_by_a_pr_synced_elsewhere_needs_human(self):
        card, worktree, head = self.built_card()
        self.advance_main("other.txt", "other\n")
        # GitHub's "Update branch": the PR gets its own sync of the verified head.
        gitx.git(self.repo, "checkout", "-q", "-b", "github-sync", head)
        gitx.git(self.repo, "merge", "-q", "--no-edit", "origin/main")
        self.gh.prs[card.branch].head = gitx.head(self.repo)

        def fake_gate(wt, out, judge):
            g = gitx.head(wt)
            return GateResult("PASS", g, gitx.git(wt, "rev-parse", "origin/main"),
                              gitx.patch_id(wt, "origin/main", g), [])

        with mock.patch.object(loop.gate_module(), "gate_worktree", fake_gate):
            code, out, err = self.run_main("devops", "12")
        line = "NEEDS-HUMAN: push rejected; the PR branch has commits the worktree lacks"
        self.assertEqual((code, out, err), (0, line + "\n", ""))
        self.assertEqual((self.folder / "devops-1.md").read_text().splitlines()[0], line)
        self.assertEqual((self.gh.pushes, self.gh.merges), ([], []))
        self.assertFalse((self.folder / "run.lock").exists())

    def test_deps_sync_reports_clean_up_to_date_and_conflict(self):
        card, worktree, head = self.built_card()
        deps = devops.make_deps(self.gh, CFG, card, worktree)
        self.assertEqual(deps.sync(), "up-to-date")
        self.advance_main("other.txt", "other\n")
        self.assertEqual(deps.sync(), "clean")
        synced = deps.head()
        self.assertEqual(deps.patch_id(synced), deps.patch_id(head))
        self.advance_main("feature.txt", "conflicting\n")
        self.assertEqual(deps.sync(), "conflict")
        self.assertEqual(deps.head(), synced)
        self.assertTrue(gitx.is_clean(worktree))

    def test_deps_push_and_merge_use_the_card_branch_and_pr(self):
        card, worktree, head = self.built_card()
        deps = devops.make_deps(self.gh, CFG, card, worktree)
        self.assertEqual(deps.pr().number, 30)
        self.assertTrue(deps.push(head))
        deps.merge(head)
        self.assertEqual(self.gh.pushes, [(worktree, card.branch, head)])
        self.assertEqual(self.gh.merges, [(30, head)])

    def test_deps_push_pushes_the_given_head_not_the_moved_branch(self):
        card, worktree, head = self.built_card()
        commit(worktree, "unreviewed.txt", "x\n")  # a worker moved the branch after the gate
        deps = devops.make_deps(self.gh, CFG, card, worktree)
        deps.pr()
        self.assertTrue(deps.push(head))
        self.assertEqual(self.gh.pushes, [(worktree, card.branch, head)])

    def test_merge_refuses_when_the_card_left_merging(self):
        card, worktree, head = self.built_card()
        deps = devops.make_deps(self.gh, CFG, card, worktree)
        self.assertEqual(deps.pr().number, 30)
        self.gh.issues[12].status = "In progress"  # the owner moved it during the pass
        with self.assertRaises(loop.Refused) as caught:
            deps.merge(head)
        self.assertEqual(str(caught.exception), "#12 is In progress, not Merging")
        self.assertEqual(self.gh.merges, [])


if __name__ == "__main__":
    unittest.main()
