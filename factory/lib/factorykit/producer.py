"""Read the project in pages. Only an explicit owner release can write Ready."""
import argparse
import hashlib
import json
import os
import subprocess
import sys
from collections import Counter
from pathlib import Path

from . import art_intake, board, config
from .github import GitHub, GitHubError

PROJECT = """
query($owner: String!, $number: Int!, $after: String) {
  user(login: $owner) {
    projectV2(number: $number) {
      items(first: 50, after: $after) {
        pageInfo { hasNextPage endCursor }
        nodes {
          id
          status: fieldValueByName(name: "Status") {
            ... on ProjectV2ItemFieldSingleSelectValue { name }
          }
          content { ... on Issue {
            number title state body lastEditedAt url repository { nameWithOwner }
            labels(first: 50) { totalCount nodes { name } }
            blockedBy(first: 50) { totalCount nodes { number state repository { nameWithOwner } } }
          } }
        }
      }
    }
  }
}
"""


class Owner(GitHub):
    """Use the interactive gh login only for the owner's explicit release."""

    def env(self):
        return os.environ.copy()


def snapshot(gh):
    cards = {}
    after = None
    while True:
        data = gh.graphql(PROJECT, owner=gh.project_owner, number=gh.project_number, after=after)
        items = data["data"]["user"]["projectV2"]["items"]
        for item in items["nodes"]:
            issue = item.get("content") or {}
            if issue.get("repository", {}).get("nameWithOwner") != gh.repo:
                continue
            n = issue["number"]
            status = (item.get("status") or {}).get("name")
            if status == "Done":
                continue
            labels, deps = issue["labels"], issue["blockedBy"]
            cards[n] = dict(
                number=n, item=item["id"], status=status, title=issue["title"],
                body=issue["body"], edited=issue["lastEditedAt"], state=issue["state"],
                url=issue["url"], labels=sorted(x["name"] for x in labels["nodes"]),
                blockers=sorted((x["repository"]["nameWithOwner"], x["number"])
                                for x in deps["nodes"] if x["state"] == "OPEN"),
                truncated=any(x["totalCount"] != len(x["nodes"]) for x in (labels, deps)),
            )
        if not items["pageInfo"]["hasNextPage"]:
            return cards
        after = items["pageInfo"]["endCursor"]


def problem(cfg, card):
    if card["state"] != "OPEN":
        return "closed"
    if card["truncated"]:
        return "incomplete labels or dependencies"
    if cfg["labels"]["queue"] in card["labels"]:
        return "legacy factory label"
    if not board._implementer(cfg, card["labels"]):
        return "needs one supported implementer"
    if not (card["body"] or "").strip():
        return "missing brief"
    return art_intake.check(cfg, card["number"], card["title"], card["body"], card["labels"])


def jobs_dir():
    # Linked worktrees don't have the coordinator's ignored job folders.
    common = subprocess.check_output(
        ["git", "rev-parse", "--path-format=absolute", "--git-common-dir"],
        cwd=config.REPO, text=True).strip()
    return Path(common).parent / "factory/jobs"


def briefing(cfg, cards, jobs):
    repo = cfg["github"]["repo"]
    counts = Counter(c["status"] for c in cards.values())
    print(f"In progress {counts['In progress']}/{cfg['concurrency']} | "
          f"Ready {counts['Ready']} | Needs human {counts['Needs human']} | "
          f"Backlog {counts['Backlog']}")
    unlocks = Counter(n for c in cards.values() if c["state"] == "OPEN"
                      for r, n in c["blockers"] if r == repo)
    order = ["Needs human", "In progress", "Merging", "Ready", "Backlog"]

    def priority(c):
        status = c["status"]
        return (order.index(status) if status in order else len(order),
                bool(problem(cfg, c)), bool(c["blockers"]), -unlocks[c["number"]], c["number"])

    for c in sorted(cards.values(), key=priority):
        n = c["number"]
        details = []
        if c["status"] == "Needs human":
            folder = jobs / str(n)
            loop = board._read_json(folder / "loop.json") or {}
            note = board._newest(folder, "needs-human")
            if board._pending_feedback(folder, loop):
                details.append("feedback pending")
            elif note:
                details.append(note.read_text().partition("\n")[0])
            else:
                details.append("check PM, no local note")
        if c["status"] in ("Backlog", "Ready") and problem(cfg, c):
            details.append(problem(cfg, c))
        if c["blockers"]:
            details.append("blocked by " + ", ".join(
                f"{'' if r == repo else r}#{i}" for r, i in c["blockers"]))
        if unlocks[n]:
            details.append(f"blocks {unlocks[n]}")
        print(" | ".join([f"{c['status']} #{n} {c['title']}", *details]))


def batch(gh, cards, numbers):
    if len(set(numbers)) != len(numbers):
        raise ValueError("duplicate issue in batch")
    selected = []
    for n in numbers:
        c = cards.get(n)
        if not c or c["status"] != "Backlog":
            raise ValueError(f"#{n} is not in Backlog")
        reason = problem(gh.cfg, c)
        if reason:
            raise ValueError(f"#{n} {reason}")
        for repo, dep in c["blockers"]:
            if repo != gh.repo or (dep not in numbers[:len(selected)] and
                                   cards.get(dep, {}).get("status") not in
                                   ("Ready", "In progress", "Merging")):
                raise ValueError(f"#{n} needs {repo}#{dep} released first")
        selected.append(c)
    payload = [gh.repo, gh.project_owner, gh.project_number, selected]
    token = hashlib.sha256(json.dumps(payload, sort_keys=True).encode()).hexdigest()[:16]
    return token, selected


def release(gh, numbers, token):
    if gh.whoami() != gh.cfg["github"]["owner_login"]:
        raise ValueError("release requires the configured owner's gh login")
    expected, selected = batch(gh, snapshot(gh), numbers)
    if token != expected:
        raise ValueError("batch changed or wrong review code, review again")
    for c in selected:
        # A previous move can start the coordinator. Stop on any intervening edit.
        n = c["number"]
        if snapshot(gh).get(n) != c or problem(gh.cfg, c):
            raise ValueError(f"#{n} changed during release, review remaining cards")
        gh.set_status(c["item"], "Ready")
        print(f"Released #{n}", flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__, allow_abbrev=False)
    commands = parser.add_subparsers(dest="action", required=True)
    commands.add_parser("briefing")
    commands.add_parser("art-audit")
    commands.add_parser("show").add_argument("numbers", type=int, nargs="+")
    commands.add_parser("review").add_argument("numbers", type=int, nargs="+")
    approve = commands.add_parser("approve", allow_abbrev=False)
    approve.add_argument("code")
    approve.add_argument("numbers", type=int, nargs="+")
    approve.add_argument("--apply", action="store_true", help="move reviewed cards to Ready")
    args = parser.parse_args()
    try:
        cfg = config.load()
        if args.action == "approve" and args.apply:
            release(Owner(cfg), args.numbers, args.code)
            return 0
        gh = GitHub(cfg)
        cards = snapshot(gh)
        if args.action == "art-audit":
            for n, card in sorted(cards.items()):
                reason = problem(cfg, card)
                digest = art_intake.fingerprint(card["title"], card["body"])
                print(f"#{n} {card['status']} | {reason or 'art check passed'} | {card['title']} | {digest}")
        elif args.action == "briefing":
            briefing(cfg, cards, jobs_dir())
        elif args.action == "show":
            for n in args.numbers:
                print(json.dumps(cards[n], indent=2, ensure_ascii=False))
                if cards[n]["status"] == "Needs human":
                    note = board._newest(jobs_dir() / str(n), "needs-human")
                    if note:
                        print(note.read_text())
        else:
            code, selected = batch(gh, cards, args.numbers)
            if args.action == "approve" and code != args.code:
                raise ValueError("batch changed or wrong review code, review again")
            print(json.dumps(selected, indent=2, ensure_ascii=False))
            print("Preview only. Review code", code, "for", *args.numbers)
        return 0
    except (GitHubError, config.ConfigError, ValueError, KeyError, TypeError,
            OSError, subprocess.CalledProcessError) as error:
        print(f"producer stopped ({error})", file=sys.stderr)
        if args.action == "approve" and args.apply:
            print("Check the live board before retrying. Earlier moves may have succeeded.",
                  file=sys.stderr)
        return 1
