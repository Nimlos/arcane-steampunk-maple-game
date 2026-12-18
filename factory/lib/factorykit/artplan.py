"""Compile one art director's inventory into a single, offline owner review."""
import argparse
import base64
import hashlib
import html
import json
import os
import re
import tempfile
from pathlib import Path

from . import art_intake, artist, config
from .github import GitHub, GitHubError


def require(ok, why):
    if not ok:
        raise ValueError(why)


def line(value):
    require(isinstance(value, str) and value.strip() and len(value.splitlines()) == 1,
            "expected one nonempty line")
    return value.strip()


def issue(n):
    require(type(n) is int and n > 0, "expected a positive issue number")
    return f"#{n}"


def image(root, path):
    require(re.fullmatch(r"(?:docs/art/(?:studies|scenes)|assets/(?:gear|sprites|golden))/"
                         r"[A-Za-z0-9_-]+/[A-Za-z0-9_-]+\.png", path), f"bad image path {path}")
    file = root / path
    require(file.is_file() and file.resolve() == file, f"missing or linked image {path}")
    return hashlib.sha256(file.read_bytes()).hexdigest()


def target_digest(root, slug):
    with tempfile.TemporaryDirectory() as tmp:
        folder = Path(tmp)
        card = folder / "issue.md"
        card.write_text(f"> Visual target: {line(slug)}")
        return hashlib.sha256(artist.visual_target(root, [card], folder).read_bytes()).hexdigest()


def compile_plan(data, root):
    root = root.resolve()
    epic = issue(data["epic"])
    scene = line(data["scene"])
    require(re.fullmatch("[a-z0-9][a-z0-9-]{0,63}", scene), "invalid scene slug")
    view = line(data["view"])
    target = data["target"]
    refs = {target: target_digest(root, target)}
    inventory, cards, holds, paths, ids, waits = [], [], [], set(), {epic}, []
    folders = set()
    require(data["assets"], "empty inventory")
    for a in data["assets"]:
        mode, name, brief = a["mode"], line(a["name"]), line(a["brief"])
        require(mode in ("reuse", "adapt", "create", "existing", "hold"), "unknown mode")
        key = issue(a["issue"]) if "issue" in a else name
        require(key not in ids, f"duplicate assignment {key}")
        ids.add(key)
        inventory.append(dict(name=name, mode=mode, key=key, brief=brief))
        if mode == "hold":
            holds.append(f"{key} — {brief}")
            continue
        png = line(a["png"])
        require(png not in paths, f"duplicate layer {png}")
        paths.add(png)
        inventory[-1]["png"] = png
        if mode == "reuse":
            inventory[-1]["sha256"] = image(root, png)
            continue
        require(artist.STUDY.fullmatch(png) and png.endswith(".png"), "invalid study path")
        require(Path(png).parent not in folders, "artists cannot share a study folder")
        folders.add(Path(png).parent)
        waits.append(key)
        if mode == "existing":
            require("issue" in a, "existing work needs a card number")
            continue
        require(not key.startswith("#") or "issue" in a, "reserved key")
        slug = a.get("target", target)
        if slug not in refs:
            refs[slug] = target_digest(root, slug)
        checks = a["checks"]
        require(isinstance(checks, list) and len(checks) >= 2, f"{name} needs concrete checks")
        if mode == "adapt":
            source = line(a["source"])
            require(source != png, "adapt into a separate study")
            inventory[-1].update(source=source, sha256=image(root, source))
            brief += f" Adapt {source} in the new study. Preserve its source."
        blockers = [issue(n) for n in a.get("blockers", [])]
        require(key not in blockers and epic not in blockers, "circular dependency")
        body = (f"## Summary\n{brief}\n\nVisual target: {slug}\n\n## Design\n"
                f"Part of {epic}. {view}\n\n## Acceptance criteria\n"
                + "".join(f"- [ ] {line(c)}\n" for c in checks)
                + f"- [ ] Deliver `{png[:-4]}.lua`, its rendered PNG and a sibling README.md. "
                  "Record native dimensions, anchor, motion tags or static timing and parallax. "
                  "Check at 1× against the original. Rerender twice, compare bytes and lint.\n\n"
                  "## Out of scope\nOther assets, scene assembly and game code.")
        cards.append(dict(key=key, title=line(a["title"]), label="studio:art",
                          blockers=blockers, body=body))
    require(len(paths) <= 128, "scene exceeds the layer limit")
    for c in cards:
        require(not ids.intersection(c["blockers"]), "only external approvals may block artists")
    if not holds:
        require(paths, "no layers")
        composition = "Compose " + line(data["name"])
        layout = "".join(f"- {line(note)}\n" for note in data.get("assembly", []))
        body = (f"## Summary\nAssemble the approved layers for {epic}. {view}\n\n"
                f"Scene: {scene}\nVisual target: {target}\n"
                + "".join(f"Scene input: {p}\n" for p in sorted(paths))
                + (f"\n## Placement\n{layout}" if layout else "")
                + f"\n## Acceptance criteria\n- [ ] Deliver only docs/art/scenes/{scene}/scene.json.\n"
                  "- [ ] Inspect each camera stop at 1× for seams, parallax, anchors, occlusion and HUD clearance.\n"
                  "- [ ] Record timing and any input defects for owner review.\n\n"
                  "## Out of scope\nDrawing, engine integration and final visual approval.")
        cards.append(dict(key=composition, title=composition, label="implementer:compositor",
                          blockers=waits, body=body))
        if "review" in data:
            # Keep existing human issues and their approved plan digests intact.
            review = issue(data["review"])
            require(review not in ids and composition not in ids, "review and composition must be separate")
            require(all(review not in c["blockers"] for c in cards), "review cannot block its own inputs")
            retained = [issue(n) for n in data.get("review_blockers", [])]
            require(set(retained) <= set(waits), "review blockers must be input cards")
            cards.append(dict(key=review, title="Review " + data["name"], label="for human",
                              blockers=[composition, *retained], body=f"## Summary\nOwner review for {epic}. {view}\n\n"
                              "## Acceptance criteria\n- [ ] Compare the assembled scene to the approved "
                              "concept at 1× during camera pans and animation. Record corrections or approval "
                              "before game integration.\n"
                              + "".join(f"- [ ] {line(c)}\n" for c in data.get("review_checks", []))
                              + "\n## Out of scope\nFactory implementation."))
        else:
            require(not data.get("review_blockers"), "review_blockers needs an existing review")
    require(len({c["key"] for c in cards}) == len(cards), "duplicate card key")
    plan = dict(epic=epic, name=line(data["name"]), view=view, targets=refs,
                inventory=inventory, holds=holds, cards=cards)
    if "review" not in data:
        plan["epic_checks"] = [
            "Review the assembled scene at 1× during camera pans and animation.",
            *(line(c) for c in data.get("review_checks", [])),
            "Record owner approval of this scene revision before filing integration.",
        ]
    return plan


def fingerprint(plan):
    return hashlib.sha256(json.dumps(plan, sort_keys=True, indent=2,
                                     ensure_ascii=False).encode()).hexdigest()


def release(plan, stamp, bindings, gh):
    """Owner-only batch release of filed, unchanged cards. Never touch human sign-off."""
    require(not plan["holds"], "resolve the outstanding views before release")
    require(stamp == fingerprint(plan), "plan changed since review")
    require(gh.whoami() == gh.cfg["github"]["owner_login"], "requires the owner account")
    require(isinstance(bindings, dict), "expected a card number map")

    def resolve(key):
        if key.startswith("#"):
            return int(key[1:])
        number = bindings.get(key)
        issue(number)
        return number

    numbers = [resolve(c["key"]) for c in plan["cards"]]
    require(len(numbers) == len(set(numbers)), "two assignments share an issue")
    require(int(plan["epic"][1:]) not in numbers, "cannot release the epic")
    external = {resolve(i["key"]) for i in plan["inventory"] if i["mode"] == "existing"}
    require(not external.intersection(numbers), "cannot reassign existing work")
    require(not any(c["label"] in ("studio:art", "implementer:artist") for c in plan["cards"]),
            "Art Studio owns artwork. Publish the inventory there and release code separately.")
    pending = []
    for c, number in zip(plan["cards"], numbers):
        actual = gh.issue(number)
        require(actual.title == c["title"] and actual.body.strip() == c["body"].strip(),
                f"#{number} differs from the plan")
        roles = {l for l in actual.labels if l.startswith("implementer:") or l in
                 ("for human", gh.cfg["labels"]["queue"])}
        require(roles == {c["label"]}, f"#{number} wrong role")
        require(actual.state == "OPEN" and actual.item_id and actual.status == "Backlog",
                f"#{number} must be open in Backlog")
        needs = {resolve(b) for b in c["blockers"]}
        require(number not in needs, "self dependency")
        require(gh.blockers(number) == needs, f"#{number} dependency mismatch")
        if c["label"] != "for human":
            reason = art_intake.card_hold(gh.cfg, actual)
            require(not reason, f"#{number} {reason}")
            pending.append(actual)
    # Validate the whole graph before moving anything. The coordinator checks
    # actual owner attribution, edits and open blockers again at dispatch.
    for saved in pending:
        require(saved == gh.issue(saved.number), f"#{saved.number} changed during release")
        gh.set_status(saved.item_id, "Ready")
        print(f"Released #{saved.number}", flush=True)


class OwnerBoard(GitHub):
    """Only instantiated by an explicit owner command outside the coordinator."""

    def env(self):
        return os.environ.copy()

    def blockers(self, number):
        rows = self.gh("api", f"repos/{self.repo}/issues/{number}/dependencies/blocked_by?per_page=100")
        entries = json.loads(rows)
        require(len(entries) < 100 and all(row["repository_url"].endswith("/" + self.repo)
                                          for row in entries), "unknown or excessive dependencies")
        return {row["number"] for row in entries}


def render(plan, output, root=config.REPO):
    raw = json.dumps(plan, sort_keys=True, indent=2, ensure_ascii=False)
    digest = fingerprint(plan)
    output.mkdir(parents=True, exist_ok=True)
    (output / "plan.json").write_text(raw)
    esc = html.escape
    status = "Draft · assembly withheld" if plan["holds"] else "Awaiting production approval"
    page = ['<!doctype html><meta charset=utf-8><meta name="viewport" content="width=device-width">'
            '<title>Production review</title><style>body{font:16px/1.5 system-ui;background:#151725;'
            'color:#f4efe5;max-width:920px;margin:auto;padding:24px}summary{cursor:pointer;color:#ffe1a3}'
            'details,article{padding:14px;background:#23263a;margin:8px 0}pre{white-space:pre-wrap;'
            'font:inherit;overflow-wrap:anywhere}small{color:#cabaff;overflow-wrap:anywhere}</style>',
            f'<small>{esc(plan["epic"])} · {status}</small><h1>{esc(plan["name"])}</h1>',
            f'<p>{esc(plan["view"])}</p>']
    for slug, sha in plan["targets"].items():
        data = (root / "docs/art/targets" / (slug + ".png")).read_bytes()
        require(hashlib.sha256(data).hexdigest() == sha, "target changed during preview")
        src = base64.b64encode(data).decode()
        page.append(f'<figure><img style="max-width:100%" alt="{esc(slug)}" '
                    f'src="data:image/png;base64,{src}"><figcaption>{esc(slug)}</figcaption></figure>')
    page.append("<h2>Inventory</h2>")
    for item in plan["inventory"]:
        page.append(f'<article><small>{esc(item["mode"].upper())} · {esc(item["key"])}</small> '
                    f'<b>{esc(item["name"])}</b><br>{esc(item["brief"])}'
                    f'<br><small>{esc(item.get("png",""))}</small></article>')
    if "epic_checks" in plan:
        page.append("<h2>Owner review on the tracking epic</h2><ul>")
        page.extend(f"<li>{esc(check)}</li>" for check in plan["epic_checks"])
        page.append("</ul>")
    page.append('<h2>Card previews</h2>')
    for c in plan["cards"]:
        key = c["key"] if c["key"].startswith("#") else "New"
        page.append(f'<details><summary>{esc(key)} · {esc(c["title"])}</summary>'
                    f'<small>{esc(c["label"])} · waits for {esc(", ".join(c["blockers"]) or "none")}</small>'
                    f'<pre>{esc(c["body"])}</pre></details>')
    page.append(f'<small>Plan SHA-256 · {digest}</small>')
    (output / "review.html").write_text("\n".join(page))
    return digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("inventory", type=Path)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--release", metavar="APPROVED_SHA256",
                        help="as owner, release the exact filed plan after approval")
    parser.add_argument("--bindings", type=Path, help="JSON mapping new plan keys to issue numbers")
    args = parser.parse_args()
    try:
        plan = compile_plan(json.loads(args.inventory.read_text()), config.REPO)
        if args.release is not None:
            bindings = json.loads(args.bindings.read_text()) if args.bindings else {}
            release(plan, args.release, bindings, OwnerBoard(config.load()))
            return
        stamp = render(plan, args.out)
    except (ValueError, KeyError, TypeError, OSError, GitHubError) as exc:
        parser.error(str(exc))
    print(f"{len(plan['cards'])} cards, {len(plan['holds'])} holds. No GitHub writes.")
    print(args.out / "review.html", stamp)
