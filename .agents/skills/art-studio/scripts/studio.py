"""Small owner-side Art Studio report and scoped stage transitions."""
import argparse
import json
import subprocess
import sys

REPO = "Nimlos/arcane-steampunk-maple-game"
STUDIO = "PVT_kwHOAMOIOc4BwNWt"
FACTORY = "PVT_kwHOAMOIOc4BtTr_"
STAGES = ["Ideas", "Concept", "Art Direction", "In Production",
          "Director Review", "Owner Review", "Approved", "Delivered"]
NEXT = {"Art Direction": {"In Production"}, "In Production": {"Director Review"},
        "Director Review": {"In Production", "Owner Review"},
        "Owner Review": {"Director Review"}}

QUERY = """
query($number:Int!, $cursor:String){
 viewer{login}
 user(login:"Nimlos"){projectV2(number:$number){
  id field(name:"Status"){... on ProjectV2SingleSelectField{id options{id name}}}
  items(first:50, after:$cursor){pageInfo{hasNextPage endCursor}
   nodes{id status:fieldValueByName(name:"Status"){...on ProjectV2ItemFieldSingleSelectValue{name}}
    content{... on Issue{number title state url repository{nameWithOwner}
      labels(first:50){totalCount nodes{name}}
      blockedBy(first:50){totalCount nodes{number state repository{nameWithOwner}}}
    }}
   }
  }
 }}
}
"""


def api(query, **variables):
    data = json.dumps(dict(query=query, variables=variables))
    result = subprocess.run(["gh", "api", "graphql", "--input", "-"], input=data,
                            capture_output=True, text=True)
    if result.returncode:
        raise ValueError(result.stderr.strip() or "GitHub API unavailable")
    parsed = json.loads(result.stdout)
    if parsed.get("errors"):
        raise ValueError(parsed["errors"])
    return parsed["data"]


def read(number):
    cards, cursor = {}, None
    while True:
        response = api(QUERY, number=number, cursor=cursor)
        project = response["user"]["projectV2"]
        if not project or project["id"] != {1: FACTORY, 2: STUDIO}[number]:
            raise ValueError("Unexpected or inaccessible project")
        page = project["items"]
        for item in page["nodes"]:
            c = item["content"]
            if c is None:
                raise ValueError("Inaccessible project item")
            if c.get("repository", {}).get("nameWithOwner") != REPO:
                continue
            for key in ("labels", "blockedBy"):
                if len(c[key]["nodes"]) != c[key]["totalCount"]:
                    raise ValueError(f"Incomplete {key} for #{c['number']}")
            c["status"] = (item["status"] or {}).get("name", "Unassigned")
            c["item"] = item["id"]
            cards[c["number"]] = c
        if not page["pageInfo"]["hasNextPage"]:
            return cards, response["viewer"]["login"], project["field"]
        cursor = page["pageInfo"]["endCursor"]


def move(cards, login, field, args):
    c = cards[args.issue]
    before = c["status"]
    names = {x["name"] for x in c["labels"]["nodes"]}
    if (login != "Nimlos" or c["state"] != "OPEN" or "studio:art" not in names
            or any(s.startswith("implementer:") for s in names)):
        raise ValueError("Requires the owner and an open studio issue without an implementer")
    if before == args.stage:
        print(f"#{args.issue} already in {before}")
        return
    if args.stage not in NEXT.get(before, set()):
        raise ValueError(f"Stage transition requires separate review from {before}")
    option = next(x["id"] for x in field["options"] if x["name"] == args.stage)
    print(f"#{args.issue} {c['title']} · {before} → {args.stage}")
    if not args.apply:
        print("Preview only")
        return
    # Resolve numeric REST identifiers from the same project and item.
    # GitHub's GraphQL status mutation can fail even on a valid option.
    url = "users/Nimlos/projectsV2/2"

    def rows(endpoint):
        data = subprocess.check_output(
            ["gh", "api", url + endpoint, "--paginate", "--slurp"], text=True)
        return [row for page in json.loads(data) for row in page]

    status = next(f for f in rows("/fields") if f["node_id"] == field["id"])
    row = next(r for r in rows("/items") if r["node_id"] == c["item"])
    if row["content"]["number"] != args.issue:
        raise ValueError("Unexpected issue on studio board")
    data = {"fields": [{"id": status["id"], "value": option}]}
    subprocess.run(["gh", "api", f"{url}/items/{row['id']}", "-X", "PATCH",
                    "--input", "-", "--silent"], input=json.dumps(data),
                   text=True, check=True)
    if read(2)[0][args.issue]["status"] != args.stage:
        raise ValueError("Stage changed during update. Check the live issue.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="action", required=True)
    for name in ("all", "review", "backlog", "waiting"):
        commands.add_parser(name)
    command = commands.add_parser("move")
    command.add_argument("issue", type=int)
    command.add_argument("stage", choices=STAGES[2:6])
    command.add_argument("--apply", action="store_true")
    args = parser.parse_args()
    cards, login, field = read(2)
    if args.action == "move":
        return move(cards, login, field, args)
    if args.action == "waiting":
        for n, c in sorted(read(1)[0].items()):
            if c["state"] != "OPEN":
                continue
            for dep in c["blockedBy"]["nodes"]:
                d = dep["number"]
                if d in cards and dep["repository"]["nameWithOwner"] == REPO and dep["state"] == "OPEN":
                    print(f"#{n} {c['title']} ← #{d} {cards[d]['status']} {cards[d]['url']}")
        return
    for status in STAGES + ["Unassigned"]:
        for n, c in sorted(cards.items()):
            if c["status"] != status or (args.action == "review" and status != "Owner Review"):
                continue
            if args.action == "all" or c["state"] == "OPEN":
                print(f"{status} · #{n} {c['title']} {c['url']}")


if __name__ == "__main__":
    try:
        main()
    except (KeyError, OSError, ValueError, TypeError, StopIteration, subprocess.CalledProcessError) as e:
        sys.exit(f"Studio report stopped ({e}). Check the live project and owner login.")
