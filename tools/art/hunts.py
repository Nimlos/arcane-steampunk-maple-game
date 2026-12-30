"""Pack independent environment studies for the private desk. No game data is written."""
import argparse
import json
from pathlib import Path
import re

import scene
from artkit.context import ArtContext


def studies(root):
    path = root / "docs/production/world-map/hunts.json"
    if not path.exists():
        return []
    records = json.loads(path.read_text())
    for item in records:
        slug = item["slug"]
        if not re.fullmatch("[a-z0-9-]+", slug):
            raise ValueError(f"Invalid study slug {slug}")
        width = 640 * len(item["stops"])
        if not width or any(not 0 <= a < b <= width or not 112 <= y < item.get("floor", 256)
                            for a, b, y in item["ledges"]):
            raise ValueError(f"Check the route geometry for {slug}")
        if len(set(item["to"])) != len(item["to"]):
            raise ValueError(f"Repeated connection for {slug}")
    return records


def locations(root):
    for item in studies(root):
        fields = {k: item[k] for k in ("id", "code", "region", "title", "point") if k in item}
        yield dict(**fields, kind="Hunting ground", review=item["slug"]+"-concept",
                   study=dict(batch=item.get("batch", 1), levels=item["levels"],
                              stops=item["stops"], to=item["to"],
                              count=item["count"], pitch=item["pitch"]))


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


def page(root, item, actor):
    content = brief(root, item["slug"])
    data = json.dumps(dict(**item, **actor, sections=content), ensure_ascii=False,
                      separators=(",", ":")).replace("<", "\\u003c")
    image = scene.data_url(scene.png(root, f"docs/production/{item['slug']}/concept-01.png"))
    template = Path(__file__).with_name("hunts.html").read_text()
    return template.replace("/*DATA*/", data).replace("CONCEPT_PNG", image)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    parser.add_argument("slugs", nargs="*")
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[2]
    items = {item["slug"]: item for item in studies(root)}
    actor = traveller(root)
    args.out.mkdir(parents=True, exist_ok=True)
    for slug in args.slugs or items:
        (args.out / (slug+".html")).write_text(page(root, items[slug], actor))


if __name__ == "__main__":
    main()
