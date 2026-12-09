import copy
import json
import os
import subprocess
import sys
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config, github, gitx  # noqa: E402

FIXTURES = Path(__file__).parent / "fixtures"
CFG = config.load()


def load_fixture(name: str) -> dict:
    return json.loads((FIXTURES / name).read_text())


def pr_with_contexts(contexts):
    data = load_fixture("card_pr.json")
    node = data["data"]["repository"]["pullRequests"]["nodes"][0]
    node["commits"]["nodes"][0]["commit"]["statusCheckRollup"] = {"contexts": {"nodes": contexts}}
    return data


def run(status, conclusion=None):
    return {"__typename": "CheckRun", "status": status, "conclusion": conclusion}


class EnvTest(unittest.TestCase):
    def test_env_drops_tokens_and_uses_factory_config(self):
        with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "x", "GH_TOKEN": "y"}):
            env = github.GitHub(CFG).env()
            git_env = github.GitHub(CFG).git_env()
        for e in (env, git_env):
            self.assertNotIn("GITHUB_TOKEN", e)
            self.assertNotIn("GH_TOKEN", e)
            self.assertEqual(e["GH_CONFIG_DIR"], str(Path("~/.config/gh-factory").expanduser()))
        self.assertEqual(git_env["GIT_NO_REPLACE_OBJECTS"], "1")


def event(actor, status, at, number=1, owner="Nimlos", automated=False):
    return {"actor": {"login": actor}, "status": status, "createdAt": at,
            "wasAutomated": automated, "project": {"number": number, "owner": {"login": owner}}}


def with_events(*events):
    data = load_fixture("card_issue.json")
    data["data"]["repository"]["issue"]["timelineItems"]["nodes"] = list(events)
    return data


class ParseIssueTest(unittest.TestCase):
    def test_reads_card_fields(self):
        card = github.parse_issue(load_fixture("card_issue.json"), 1, "Nimlos")
        self.assertEqual((card.number, card.state, card.status), (3, "OPEN", "Ready"))
        self.assertEqual(card.labels, ["enhancement", "gamelint"])
        self.assertTrue(card.item_id.startswith("PVTI_"))
        self.assertIsNone(card.step)
        self.assertIsNone(card.round)

    def test_reads_moves_oldest_first(self):
        card = github.parse_issue(load_fixture("card_issue.json"), 1, "Nimlos")
        self.assertEqual([m.actor for m in card.moves if m.status == "Ready"], ["Nimlos", "nimlos-factory"])
        self.assertEqual(card.moves[0].status, "Backlog")

    def test_off_board_has_no_item(self):
        data = load_fixture("card_issue.json")
        data["data"]["repository"]["issue"]["projectItems"]["nodes"] = []
        card = github.parse_issue(data, 1, "Nimlos")
        self.assertIsNone(card.item_id)
        self.assertIsNone(card.status)

    def test_other_project_is_off_board(self):
        self.assertIsNone(github.parse_issue(load_fixture("card_issue.json"), 2, "Nimlos").item_id)

    def test_same_number_under_another_owner_is_off_board(self):
        data = load_fixture("card_issue.json")
        item = data["data"]["repository"]["issue"]["projectItems"]["nodes"][0]
        item["project"]["owner"]["login"] = "someone-else"
        self.assertIsNone(github.parse_issue(data, 1, "Nimlos").item_id)

    def test_drops_status_changes_on_other_projects(self):
        data = with_events(
            event("nimlos-factory", "Ready", "2026-11-27T09:00:00Z"),
            event("Nimlos", "Ready", "2026-11-27T09:10:00Z", number=2),
            event("Nimlos", "Ready", "2026-11-27T09:20:00Z", owner="someone-else"),
            {"actor": {"login": "Nimlos"}, "status": "Ready", "createdAt": "2026-11-27T09:30:00Z",
             "wasAutomated": False, "project": None},
        )
        moves = github.parse_issue(data, 1, "Nimlos").moves
        self.assertEqual([(m.actor, m.status) for m in moves], [("nimlos-factory", "Ready")])

    def test_drops_automated_status_changes(self):
        data = with_events(
            event("Nimlos", "Backlog", "2026-11-27T09:00:00Z"),
            event("Nimlos", "Ready", "2026-11-27T09:10:00Z", automated=True),
        )
        moves = github.parse_issue(data, 1, "Nimlos").moves
        self.assertEqual([(m.actor, m.status) for m in moves], [("Nimlos", "Backlog")])

    def test_query_selects_each_events_project_and_automation(self):
        events = github.ISSUE_QUERY.split("timelineItems", 1)[1].split("projectItems", 1)[0]
        for text in ("wasAutomated", "project { number owner", "login"):
            self.assertIn(text, events)
        self.assertIn("project { number owner", github.ISSUE_QUERY.split("projectItems", 1)[1])

    def test_lists_only_open_blockers(self):
        data = load_fixture("card_issue.json")
        data["data"]["repository"]["issue"]["blockedBy"]["nodes"] = [
            {"number": 2, "state": "OPEN"}, {"number": 1, "state": "CLOSED"}]
        self.assertEqual(github.parse_issue(data, 1, "Nimlos").blocked_by_open, [2])

    def test_reads_step_and_round(self):
        data = load_fixture("card_issue.json")
        item = data["data"]["repository"]["issue"]["projectItems"]["nodes"][0]
        item["step"] = {"name": "Reviewing"}
        item["round"] = {"number": 2.0}
        card = github.parse_issue(data, 1, "Nimlos")
        self.assertEqual((card.step, card.round), ("Reviewing", 2))

    def test_missing_issue_raises(self):
        with self.assertRaises(github.GitHubError):
            github.parse_issue({"data": {"repository": {"issue": None}}}, 1, "Nimlos")


class ParsePrTest(unittest.TestCase):
    def test_no_checks_is_none(self):
        pr = github.parse_pr(load_fixture("card_pr.json"))
        self.assertEqual((pr.number, pr.state, pr.head, pr.checks), (12, "OPEN", "abc123def456", "none"))

    def test_no_pr_is_none(self):
        self.assertIsNone(github.parse_pr({"data": {"repository": {"pullRequests": {"nodes": []}}}}))

    def test_check_mapping(self):
        ok = run("COMPLETED", "SUCCESS")
        cases = [
            ([], "none"),
            ([ok, run("COMPLETED", "NEUTRAL"), run("COMPLETED", "SKIPPED")], "pass"),
            ([ok, run("IN_PROGRESS")], "pending"),
            ([ok, run("COMPLETED", "FAILURE")], "fail"),
            ([ok, run("COMPLETED", "TIMED_OUT")], "fail"),
            ([ok, run("COMPLETED", "CANCELLED")], "fail"),
            ([ok, {"__typename": "StatusContext", "state": "PENDING"}], "pending"),
            ([ok, {"__typename": "StatusContext", "state": "EXPECTED"}], "pending"),
            ([ok, {"__typename": "StatusContext", "state": "ERROR"}], "fail"),
            ([{"__typename": "StatusContext", "state": "SUCCESS"}], "pass"),
        ]
        for contexts, want in cases:
            with self.subTest(contexts=contexts):
                self.assertEqual(github.parse_pr(pr_with_contexts(contexts)).checks, want)


class PushTest(unittest.TestCase):
    def test_push_overrides_the_repo_credential_helper(self):
        done = subprocess.CompletedProcess([], 0, "", "")
        with mock.patch.dict(os.environ, {"GH_TOKEN": "y"}), \
                mock.patch("subprocess.run", return_value=done) as m:
            github.GitHub(CFG).push(Path("/wt"), "factory/3-x", "abc123")
        argv = m.call_args.args[0]
        self.assertEqual(argv[:9], ["git", *gitx.SAFE, "-c", "credential.https://github.com.helper=",
                                    "-c", "credential.https://github.com.helper=!gh auth git-credential"])
        # The checked sha, never the branch ref: a worker can move the local ref.
        self.assertEqual(argv[-3:], ["push", "origin", "abc123:refs/heads/factory/3-x"])
        self.assertEqual(m.call_args.kwargs["cwd"], Path("/wt"))
        env = m.call_args.kwargs["env"]
        self.assertEqual(env["GH_CONFIG_DIR"], str(config.factory_gh_dir(CFG)))
        self.assertNotIn("GH_TOKEN", env)

    def test_fetch_overrides_the_repo_credential_helper(self):
        done = subprocess.CompletedProcess([], 0, "", "")
        with mock.patch.dict(os.environ, {"GH_TOKEN": "y"}), \
                mock.patch("subprocess.run", return_value=done) as m:
            github.GitHub(CFG).fetch(Path("/wt"))
        argv = m.call_args.args[0]
        self.assertEqual(argv, ["git", *gitx.SAFE, "-c", "credential.https://github.com.helper=",
                                "-c", "credential.https://github.com.helper=!gh auth git-credential",
                                "fetch", "origin"])
        self.assertEqual(m.call_args.kwargs["cwd"], Path("/wt"))
        env = m.call_args.kwargs["env"]
        self.assertEqual(env["GH_CONFIG_DIR"], str(config.factory_gh_dir(CFG)))
        self.assertNotIn("GH_TOKEN", env)

    def test_git_in_a_pinned_worktree_uses_the_pinned_git_dir(self):
        done = subprocess.CompletedProcess([], 0, "", "")
        gitx.pin(Path("/wt"), Path("/repo/.git/worktrees/wt"))
        self.addCleanup(gitx._PINNED.clear)
        with mock.patch("subprocess.run", return_value=done) as m:
            github.GitHub(CFG).fetch(Path("/wt"))
        env = m.call_args.kwargs["env"]
        self.assertEqual(env["GIT_DIR"], "/repo/.git/worktrees/wt")
        self.assertEqual(env["GIT_WORK_TREE"], str(Path("/wt").resolve()))
        self.assertEqual(env["GIT_NO_REPLACE_OBJECTS"], "1")

    def test_failed_push_raises_with_stderr(self):
        bad = subprocess.CompletedProcess([], 1, "", "denied")
        with mock.patch("subprocess.run", return_value=bad):
            with self.assertRaisesRegex(github.GitHubError, "denied"):
                github.GitHub(CFG).push(Path("/wt"), "b", "abc123")


class GhTest(unittest.TestCase):
    def test_gh_failure_wraps_command_and_stderr(self):
        bad = subprocess.CompletedProcess([], 1, "", "boom")
        with mock.patch("subprocess.run", return_value=bad):
            with self.assertRaisesRegex(github.GitHubError, "gh api user.*boom"):
                github.GitHub(CFG).gh("api", "user")

    def test_merge_uses_configured_method_and_head(self):
        ok = subprocess.CompletedProcess([], 0, "", "")
        with mock.patch("subprocess.run", return_value=ok) as m:
            github.GitHub(CFG).merge_pr(5, "abc")
        argv = m.call_args.args[0]
        self.assertEqual(argv[:5], ["gh", "pr", "merge", "5", f"--{CFG['merge_method']}"])
        self.assertEqual(argv[-2:], ["--match-head-commit", "abc"])


class MutationTest(unittest.TestCase):
    FIELDS = {
        "Status": {"id": "F_status", "type": "single_select",
                   "options": {"Ready": "O_ready", "Merging": "O_merging"}},
        "Step": {"id": "F_step", "type": "single_select",
                 "options": {"Reviewing": "O_reviewing"}},
        "Round": {"id": "F_round", "type": "number", "options": {}},
    }

    def gh_with_fields(self):
        g = github.GitHub(CFG)
        g._project_id = "P_1"
        return g

    def test_set_step_writes_both_fields_in_one_request(self):
        g = self.gh_with_fields()
        with mock.patch.object(g, "project_fields", return_value=self.FIELDS), \
                mock.patch.object(g, "graphql", return_value={}) as gql:
            g.set_step("PVTI_1", "Reviewing", 2)
        self.assertEqual(gql.call_count, 1)
        q = gql.call_args.args[0]
        self.assertEqual(q.count("updateProjectV2ItemFieldValue"), 2)
        self.assertIn('fieldId: "F_step", value: {singleSelectOptionId: "O_reviewing"}', q)
        self.assertIn('fieldId: "F_round", value: {number: 2}', q)
        self.assertEqual(q.count('projectId: "P_1"'), 2)
        self.assertEqual(q.count('itemId: "PVTI_1"'), 2)
        self.assertIn("m0:", q)
        self.assertIn("m1:", q)

    def test_set_status_writes_the_option_id(self):
        g = self.gh_with_fields()
        with mock.patch.object(g, "project_fields", return_value=self.FIELDS), \
                mock.patch.object(g, "graphql", return_value={}) as gql:
            g.set_status("PVTI_1", "Merging")
        q = gql.call_args.args[0]
        self.assertEqual(q.count("updateProjectV2ItemFieldValue"), 1)
        self.assertIn('fieldId: "F_status", value: {singleSelectOptionId: "O_merging"}', q)

    def test_missing_option_raises_without_a_request(self):
        g = self.gh_with_fields()
        with mock.patch.object(g, "project_fields", return_value=self.FIELDS), \
                mock.patch.object(g, "graphql") as gql:
            with self.assertRaisesRegex(github.GitHubError, "Status option 'Needs human'"):
                g.set_status("PVTI_1", "Needs human")
        gql.assert_not_called()


if __name__ == "__main__":
    unittest.main()
