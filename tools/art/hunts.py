"""Pack independent environment studies for the private desk. No game data is written."""
import argparse
import json
from pathlib import Path
import re

import scene
from artkit.context import ArtContext


def studies(root, *, proposals=True):
    path = root / "docs/production/world-map/hunts.json"
    if not path.exists():
        return []
    records = json.loads(path.read_text())
    # New pins and links stay on the desk until the owner settles the route.
    pending = path.with_name("hunt-proposals.json")
    if proposals and pending.exists():
        records.extend(json.loads(pending.read_text()))
    for item in records:
        slug = item["slug"]
        if not re.fullmatch("[a-z0-9-]+", slug):
            raise ValueError(f"Invalid study slug {slug}")
        if not isinstance(item.get("previewOnly", False), bool) or (item.get("previewOnly") and "scene" not in item):
            raise ValueError(f"Check previewOnly for {slug}")
        if "scene" in item or "walkthrough" in item:
            if not all(re.fullmatch("[a-z0-9-]+", item.get(k, "")) for k in ("scene", "walkthrough")):
                raise ValueError(f"Check scene and walkthrough slugs for {slug}")
        width = 640 * len(item["stops"])
        floor = item.get("floor", 256)
        banks = item.get("banks", [])

        def valid(span):
            a, b, y = span
            return (0 <= a < b <= width and 128 <= y < floor
                    and all(v % 16 == 0 for v in span))

        if not width or floor % 16 or not all(map(valid, banks + item["ledges"])):
            raise ValueError(f"Check the route geometry for {slug}")
        if any(a[1] > b[0] for a, b in zip(banks, banks[1:])):
            raise ValueError(f"Check the order and extent of banks for {slug}")
        for a, b, y in banks:
            if any(l < b and r > a and top >= y for l, r, top in item["ledges"]):
                raise ValueError(f"Buried ledge in {slug}")
        if len(set(item["to"])) != len(item["to"]):
            raise ValueError(f"Repeated connection for {slug}")
    return records


def locations(root, *, proposals=True):
    for item in studies(root, proposals=proposals):
        fields = {k: item[k] for k in ("id", "code", "region", "title", "point", "scene", "walkthrough") if k in item}
        focus = 1
        if "scene" in item:
            plan = json.loads((root / "docs/production" / item["slug"] / "walk.json").read_text())
            focus = plan.get("focus", 1)
            scene.number(focus, 1, len(item["stops"]), "motion focus")
        if "scene" in item and not item.get("previewOnly"):
            fields["playtest"] = "world-game"
        yield dict(**fields, kind="Hunting ground", review=item["slug"]+"-concept",
                   study=dict(focus=focus, label=item.get("label", item["title"]), batch=item.get("batch", 1), levels=item["levels"],
                              stops=item["stops"], to=item["to"],
                              question=brief(root, item["slug"])["Review"],
                              artReview=item.get("artReview"),
                              count=item["count"], platforms=len(item["ledges"]), pitch=item["pitch"]))


def brief(root, slug):
    source = (root / "docs/production" / slug / "brief.md").read_text()
    sections = {}
    for part in source.split("\n## ")[1:]:
        name, body = part.split("\n", 1)
        if name.strip() == "Environment commission":
            continue
        sections[name.strip()] = body.strip()
    if list(sections) != ["Experience", "Route", "Landmarks", "Audio", "Art inventory", "Review"]:
        raise ValueError(f"Check the brief headings for {slug}")
    return sections


def traveller(root):
    actor = "docs/art/studies/first-crossing-motion/traveller.png"
    ctx = ArtContext.from_env(root)
    cache = {}
    return dict(sprite=scene.data_url(scene.png(root, actor)),
                poses={tag: scene.clip(ctx, actor, {"tag": tag}, cache)
                       for tag in ("Idle", "Run", "Jump", "Fall", "Land")},
                body=json.loads((root / "data/tuning.json").read_text())["player"])


def walk(root, item, timelines=None):
    """Use the exact compositor layers and current route geometry for a playable review."""
    bundle = scene.pack(root, root / "docs/art/scenes" / item["scene"] / "scene.json", timelines=timelines)
    layout = bundle["scene"]
    stops = [640*i for i in range(len(item["stops"]))]
    if (layout["width"], layout["height"], layout["cameraStops"]) != (640, 360, stops):
        raise ValueError("Check the walk against its camera stops")
    for layer in layout["layers"]:
        if layer.get("shadows") or layer.get("animation", {}).get("travelMs"):
            raise ValueError("Walk preview requires static layer origins without contact rectangles")
    plan = json.loads((root / "docs/production" / item["slug"] / "walk.json").read_text())
    if not 0 <= plan["start"] < 640:
        raise ValueError("Check entrance position")
    if "focus" in plan:
        scene.number(plan["focus"], 1, len(stops), "motion focus")
    if "candidate" in plan:
        candidate = plan["candidate"]
        if not all(0 <= a < b <= stops[-1]+640 for a, b in candidate["patrols"]):
            raise ValueError("Check proposed patrol limits")
        source = candidate["image"]
        cache = {}
        ctx = ArtContext.from_env(root)
        candidate["clips"] = {tag: scene.clip(ctx, source, {"tag": tag}, cache)
                              for tag in ("patrol_left", "patrol_right", "turn_left", "turn_right")}
        candidate["image"] = scene.data_url(scene.png(root, source))
    return dict(plan, layers=layout["layers"], images=bundle["images"], clips=bundle["clips"])


def page(root, item, actor, *, playable=False, timelines=None):
    content = brief(root, item["slug"])
    payload = dict(**item, **actor, sections=content)
    if playable:
        payload["walk"] = walk(root, item, timelines)
    data = json.dumps(payload, ensure_ascii=False,
                      separators=(",", ":")).replace("<", "\\u003c")
    image = scene.data_url(scene.png(root, f"docs/production/{item['slug']}/concept-01.png"))
    template = Path(__file__).with_name("hunts.html").read_text()
    return scene.with_motion(template).replace("/*DATA*/", data).replace("CONCEPT_PNG", image)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--walk", action="store_true", help="Build a walk from a commissioned scene")
    parser.add_argument("out", type=Path)
    parser.add_argument("slugs", nargs="*")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    items = {item["slug"]: item for item in studies(root)}
    actor = traveller(root)
    args.out.mkdir(parents=True, exist_ok=True)
    timelines = {}
    for slug in args.slugs or items:
        if args.walk and "scene" not in items[slug]:
            if args.slugs:
                parser.error(f"No commissioned scene for {slug}")
            continue
        name = items[slug]["walkthrough"] if args.walk else slug
        (args.out / (name+".html")).write_text(page(root, items[slug], actor, playable=args.walk, timelines=timelines))


if __name__ == "__main__":
    main()
