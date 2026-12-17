"""GitHub access as the factory account: issues, the project board, and pull requests."""
import json
import os
import subprocess
from dataclasses import dataclass, field
from pathlib import Path

from . import config, gitx

HELPER_KEY = "credential.https://github.com.helper"

ISSUE_QUERY = """
query($owner: String!, $name: String!, $number: Int!) {
  repository(owner: $owner, name: $name) {
    issue(number: $number) {
      number title state body lastEditedAt
      labels(first: 50) { totalCount nodes { name } }
      blockedBy(first: 50) { totalCount nodes { number state } }
      timelineItems(itemTypes: [PROJECT_V2_ITEM_STATUS_CHANGED_EVENT], last: 50) {
        nodes { ... on ProjectV2ItemStatusChangedEvent {
          actor { login } status createdAt wasAutomated
          project { number owner { ... on User { login } ... on Organization { login } } }
        } }
      }
      projectItems(first: 10) {
        nodes {
          id
          project { number owner { ... on User { login } ... on Organization { login } } }
          status: fieldValueByName(name: "Status") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
          step: fieldValueByName(name: "Step") { ... on ProjectV2ItemFieldSingleSelectValue { name } }
          round: fieldValueByName(name: "Round") { ... on ProjectV2ItemFieldNumberValue { number } }
        }
      }
    }
  }
}
"""

PR_QUERY = """
query($owner: String!, $name: String!, $branch: String!) {
  repository(owner: $owner, name: $name) {
    pullRequests(headRefName: $branch, first: 1, orderBy: {field: CREATED_AT, direction: DESC}) {
      nodes {
        number url state headRefOid
        commits(last: 1) {
          nodes { commit { statusCheckRollup { contexts(first: 100) { nodes {
            __typename
            ... on CheckRun { status conclusion }
            ... on StatusContext { state }
          } } } } }
        }
      }
    }
  }
}
"""

FIELDS_QUERY = """
query($owner: String!, $number: Int!) {
  user(login: $owner) {
    projectV2(number: $number) {
      id
      fields(first: 50) { nodes {
        ... on ProjectV2SingleSelectField { id name options { id name } }
        ... on ProjectV2Field { id name dataType }
      } }
    }
  }
}
"""

ITEMS_QUERY = """
query($owner: String!, $number: Int!, $after: String) {
  user(login: $owner) {
    projectV2(number: $number) {
      items(first: 100, after: $after) {
        pageInfo { hasNextPage endCursor }
        nodes { content { ... on Issue { number repository { nameWithOwner } } } }
      }
    }
  }
}
"""

PENDING_STATES = {"PENDING", "EXPECTED", "QUEUED", "IN_PROGRESS", "WAITING", "REQUESTED"}
FAIL_STATES = {"FAILURE", "ERROR", "CANCELLED", "TIMED_OUT", "ACTION_REQUIRED",
               "STARTUP_FAILURE", "STALE"}


class GitHubError(Exception):
    """A gh or git call failed, or GitHub returned an error. The message has the command and stderr."""


@dataclass
class StatusMove:
    actor: str
    status: str
    at: str


@dataclass
class IssueCard:
    number: int
    title: str
    state: str
    body: str
    labels: list[str]
    last_edited_at: str | None
    item_id: str | None
    status: str | None
    step: str | None
    round: int | None
    moves: list[StatusMove] = field(default_factory=list)
    blocked_by_open: list[int] = field(default_factory=list)
    truncated: bool = False


@dataclass
class PullRequest:
    number: int
    url: str
    state: str
    head: str  # the head commit sha, which merge_pr matches
    checks: str  # none, pending, pass, or fail


def _on_project(node: dict, number: int, owner: str) -> bool:
    """True when the node's project is the board: the same number and owner login."""
    project = node.get("project") or {}
    return project.get("number") == number and (project.get("owner") or {}).get("login") == owner


def parse_issue(data: dict, project_number: int, project_owner: str) -> IssueCard:
    """Build an IssueCard from the issue query's response. Raises GitHubError for a missing issue.

    The item and the status moves are the board's only: other projects' and automated
    status changes are dropped.
    """
    issue = ((data.get("data") or {}).get("repository") or {}).get("issue")
    if not issue:
        raise GitHubError("issue not found")
    item = next((n for n in issue["projectItems"]["nodes"]
                 if n and _on_project(n, project_number, project_owner)), None)
    moves = [
        StatusMove((n.get("actor") or {}).get("login", ""), n["status"], n["createdAt"])
        for n in issue["timelineItems"]["nodes"]
        if n and _on_project(n, project_number, project_owner) and n.get("wasAutomated") is False
    ]
    rnd = ((item or {}).get("round") or {}).get("number")
    return IssueCard(
        number=issue["number"],
        title=issue["title"],
        state=issue["state"],
        body=issue["body"] or "",
        labels=[n["name"] for n in issue["labels"]["nodes"]],
        last_edited_at=issue.get("lastEditedAt"),
        item_id=item["id"] if item else None,
        status=((item or {}).get("status") or {}).get("name"),
        step=((item or {}).get("step") or {}).get("name"),
        round=int(rnd) if rnd is not None else None,
        moves=moves,
        truncated=any(group.get("totalCount", len(group["nodes"])) != len(group["nodes"])
                      for group in (issue["labels"], issue["blockedBy"])),
        blocked_by_open=[n["number"] for n in issue["blockedBy"]["nodes"] if n["state"] == "OPEN"],
    )


def _check_state(ctx: dict) -> str:
    """One check or status context as pending, fail, or pass."""
    if ctx.get("__typename") == "CheckRun":
        if ctx.get("status") != "COMPLETED":
            return "pending"
        value = ctx.get("conclusion")
    else:
        value = ctx.get("state")
    if value in PENDING_STATES:
        return "pending"
    if value in FAIL_STATES:
        return "fail"
    return "pass"


def parse_pr(data: dict) -> PullRequest | None:
    """Build a PullRequest from the PR query's response, or None when the branch has no PR."""
    nodes = data["data"]["repository"]["pullRequests"]["nodes"]
    if not nodes:
        return None
    pr = nodes[0]
    commits = pr["commits"]["nodes"]
    rollup = commits[0]["commit"]["statusCheckRollup"] if commits else None
    contexts = ((rollup or {}).get("contexts") or {}).get("nodes") or []
    states = {_check_state(c) for c in contexts}
    checks = "none" if not contexts else (
        "pending" if "pending" in states else "fail" if "fail" in states else "pass")
    return PullRequest(pr["number"], pr["url"], pr["state"], pr["headRefOid"], checks)


class GitHub:
    """Every call runs as the factory account."""

    def __init__(self, cfg: dict):
        self.cfg = cfg
        gh = cfg["github"]
        self.repo = gh["repo"]
        self.owner, self.name = self.repo.split("/", 1)
        self.project_owner = gh["project"]["owner"]
        self.project_number = gh["project"]["number"]
        self._project_id: str | None = None

    def env(self) -> dict:
        """The environment for gh: no token variables, the factory account's config directory."""
        env = {k: v for k, v in os.environ.items() if k not in ("GITHUB_TOKEN", "GH_TOKEN")}
        env["GH_CONFIG_DIR"] = str(config.factory_gh_dir(self.cfg))
        return env

    def git_env(self) -> dict:
        """The same environment, for git subprocesses."""
        return {**self.env(), "GIT_NO_REPLACE_OBJECTS": "1"}

    def _run(self, argv: list[str], cwd: Path | None = None, input: str | None = None,
             env: dict | None = None) -> str:
        res = subprocess.run(argv, cwd=cwd, env=env or self.env(), input=input,
                             capture_output=True, text=True)
        if res.returncode != 0:
            raise GitHubError(f"{' '.join(argv)} failed: {res.stderr.strip()}")
        return res.stdout

    def gh(self, *args: str, input: str | None = None) -> str:
        """Run gh and return stdout. Raises GitHubError with the command and stderr."""
        return self._run(["gh", *args], input=input)

    def graphql(self, query: str, **variables) -> dict:
        """Run a GraphQL query or mutation and return the parsed response. Raises on API errors."""
        args = ["api", "graphql", "-f", f"query={query}"]
        for key, value in variables.items():
            if value is None:
                continue
            args += ["-F" if isinstance(value, int) else "-f", f"{key}={value}"]
        data = json.loads(self.gh(*args))
        if data.get("errors"):
            raise GitHubError(f"graphql failed: {data['errors']}")
        return data

    def whoami(self) -> str:
        """The login the factory account runs as."""
        return self.gh("api", "user", "--jq", ".login").strip()

    def can_push(self) -> bool:
        """True when the factory account can push to the repo."""
        try:
            return self.gh("api", f"repos/{self.repo}", "--jq", ".permissions.push").strip() == "true"
        except GitHubError:
            return False

    def issue(self, number: int) -> IssueCard:
        """The card for an issue."""
        data = self.graphql(ISSUE_QUERY, owner=self.owner, name=self.name, number=number)
        return parse_issue(data, self.project_number, self.project_owner)

    def _project(self) -> dict:
        data = self.graphql(FIELDS_QUERY, owner=self.project_owner, number=self.project_number)
        project = data["data"]["user"]["projectV2"]
        self._project_id = project["id"]
        return project

    def board_issues(self) -> list[int]:
        """Numbers of this repo's issues on the board."""
        numbers: list[int] = []
        after = None
        while True:
            data = self.graphql(ITEMS_QUERY, owner=self.project_owner,
                                number=self.project_number, after=after)
            items = data["data"]["user"]["projectV2"]["items"]
            for node in items["nodes"]:
                content = node.get("content") or {}
                if content.get("repository", {}).get("nameWithOwner") == self.repo:
                    numbers.append(content["number"])
            if not items["pageInfo"]["hasNextPage"]:
                return numbers
            after = items["pageInfo"]["endCursor"]

    def project_fields(self) -> dict[str, dict]:
        """The board's fields by name: {"id", "type", "options": {name: id}}."""
        fields = {}
        for f in self._project()["fields"]["nodes"]:
            if not f or "name" not in f:
                continue
            kind = "single_select" if "options" in f else f.get("dataType", "").lower()
            fields[f["name"]] = {
                "id": f["id"], "type": kind,
                "options": {o["name"]: o["id"] for o in f.get("options", [])},
            }
        return fields

    def _update(self, alias: str, field: dict, item_id: str, value: str) -> str:
        return (f'{alias}: updateProjectV2ItemFieldValue(input: {{projectId: "{self._project_id}", '
                f'itemId: "{item_id}", fieldId: "{field["id"]}", value: {value}}}) '
                f'{{ projectV2Item {{ id }} }}')

    def _write(self, item_id: str, parts: list[tuple[dict, str]]) -> None:
        mutations = [self._update(f"m{i}", f, item_id, v) for i, (f, v) in enumerate(parts)]
        self.graphql("mutation { " + " ".join(mutations) + " }")

    def _option(self, fields: dict, name: str, option: str) -> tuple[dict, str]:
        f = fields.get(name)
        if f is None or option not in f["options"]:
            raise GitHubError(f"board has no {name} option '{option}'")
        return f, f'{{singleSelectOptionId: "{f["options"][option]}"}}'

    def set_status(self, item_id: str, status: str) -> None:
        """Move a card to a status."""
        fields = self.project_fields()
        self._write(item_id, [self._option(fields, "Status", status)])

    def set_step(self, item_id: str, step: str, round: int) -> None:
        """Set the Step and Round fields in one request."""
        fields = self.project_fields()
        if "Round" not in fields:
            raise GitHubError("board has no Round field")
        self._write(item_id, [
            self._option(fields, "Step", step),
            (fields["Round"], f"{{number: {int(round)}}}"),
        ])

    def pr_for_branch(self, branch: str) -> PullRequest | None:
        """The newest PR whose head is the branch, or None."""
        data = self.graphql(PR_QUERY, owner=self.owner, name=self.name, branch=branch)
        return parse_pr(data)

    def create_pr(self, branch: str, title: str, body: str) -> PullRequest:
        """Open a PR from the branch into the base branch."""
        self.gh("pr", "create", "--repo", self.repo, "--head", branch,
                "--base", self.cfg["base_branch"], "--title", title, "--body-file", "-", input=body)
        pr = self.pr_for_branch(branch)
        if pr is None:
            raise GitHubError(f"created a PR for {branch} but cannot find it")
        return pr

    def merge_pr(self, number: int, head: str) -> None:
        """Merge the PR, only if its head is still the given sha."""
        self.gh("pr", "merge", str(number), f"--{self.cfg['merge_method']}",
                "--repo", self.repo, "--match-head-commit", head)

    def comment(self, kind: str, number: int, body: str) -> None:
        """Comment on an issue or a PR."""
        if kind not in ("issue", "pr"):
            raise ValueError(f"kind must be issue or pr, not '{kind}'")
        self.gh(kind, "comment", str(number), "--repo", self.repo, "--body-file", "-", input=body)

    def _git(self, worktree: Path, *args: str) -> None:
        """Run git as the factory account, overriding the repo's pinned credential helper.

        Like every trusted git call, it runs no hook or fsmonitor and uses the pinned git dir.
        """
        self._run([
            "git", *gitx.SAFE,
            "-c", f"{HELPER_KEY}=", "-c", f"{HELPER_KEY}=!gh auth git-credential", *args,
        ], cwd=worktree, env={**self.git_env(), **gitx.pinned_env(worktree)})

    def push(self, worktree: Path, branch: str, head: str) -> None:
        """Push the commit head to the remote branch as the factory account.

        It pushes the checked sha, never the local branch ref, which a worker can move.
        """
        self._git(worktree, "push", "origin", f"{head}:refs/heads/{branch}")

    def fetch(self, worktree: Path, ref: str = "origin") -> None:
        """Fetch from the remote as the factory account."""
        self._git(worktree, "fetch", ref)
