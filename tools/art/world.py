"""Build the private world art index from the continent and registered scene layouts."""
import base64
import hashlib
import json
import re
from html.parser import HTMLParser
from pathlib import Path

import scene


def outline(region, edges):
    """Stitch the shared atlas edges into a clickable region."""
    parts = [e["points"] for e in edges if region in e["regions"]]
    points = list(parts.pop()) if parts else []
    while parts:
        for i, part in enumerate(parts):
            if points[-1] in (part[0], part[-1]):
                parts.pop(i)
                points.extend(part[1:] if points[-1] == part[0] else part[-2::-1])
                break
        else:
            raise ValueError(f"Disconnected edges for {region}")
    if not points or points[0] != points[-1]:
        raise ValueError(f"Open boundary for {region}")
    return points


def atlas(root):
    data = json.loads((root / "data/world/continent.json").read_text())
    regions = data["regions"]
    for r in regions:
        r["outline"] = outline(r["id"], data["edges"])
    places = json.loads((root / "docs/production/world-map/art.json").read_text())
    ids = {r["id"] for r in regions}
    seen = set()
    fields = {"id", "region", "title", "kind", "code", "point", "scene", "review", "final", "walkthrough"}
    for p in places:
        if set(p) - fields or not {"id", "region", "title", "kind"} <= set(p):
            raise ValueError(f"Invalid location fields: {p}")
        if not isinstance(p.get("final", False), bool):
            raise ValueError(f"Expected a boolean final flag for {p['id']}")
        if (p["region"] not in ids or not re.fullmatch("[a-z0-9-]+", p["id"])
                or p["id"] in seen or p["id"].upper() in ids):
            raise ValueError(f"Invalid region or location ID for {p['id']}")
        seen.add(p["id"])
        if not (p.get("review") or p.get("scene")) or (p.get("final") and not p.get("scene")):
            raise ValueError(f"Missing art source for {p['id']}")
        if "point" in p and not p.get("code"):
            raise ValueError(f"Map pin needs a code for {p['id']}")
    return regions, places


class ConceptImage(HTMLParser):
    """Read an embedded inventory still without running the private preview's scripts."""
    png = None

    def handle_starttag(self, tag, attrs):
        if tag == "img":
            fields = dict(attrs)
            src = fields.get("src") or ""
            if fields.get("id") == "scene" and src.startswith("data:image/png;base64,"):
                self.png = base64.b64decode(src.split(",", 1)[1], validate=True)


def add_review(place, reviews, site, store):
    """Pin only the named private preview. A fresh desk may not have it yet."""
    row = next((r for r in reversed(reviews) if r["slug"] == place["review"]), None)
    if row:
        if not (re.fullmatch(r"[a-f0-9]{64}\.png", row["cover"]) and
                re.fullmatch(r"[a-f0-9]{64}\.(html|png)", row["file"])):
            raise ValueError("Invalid review file")
        place["preview"] = row["file"]
        place["thumbnail"] = row["cover"]
        place["concept"] = row["file"]
        if row["file"].endswith(".html"):
            parser = ConceptImage()
            preview = scene.local(site, site / "files" / row["file"])
            parser.feed(preview.read_text())
            place["concept"] = store(parser.png) if parser.png else row["cover"]


def add_walkthrough(place, reviews, site):
    """Keep the original scene and pin its companion route to this atlas revision."""
    row = next((r for r in reversed(reviews) if r["slug"] == place["walkthrough"]), None)
    if row:
        if not re.fullmatch(r"[a-f0-9]{64}\.html", row["file"]):
            raise ValueError("Invalid walkthrough file")
        place["tour"] = scene.local(site, site / "files" / row["file"]).name


def add_scene(root, browser, place, store):
    key = place["scene"]
    if not re.fullmatch("[a-z0-9-]+", key):
        raise ValueError(f"Invalid scene {key}")
    bundle = scene.pack(root, root / "docs/art/scenes" / key / "scene.json")
    html = scene.page(bundle)
    place["viewer"] = store(html.encode(), ".html")
    if bundle["reference"]:
        place["concept"] = store(base64.b64decode(bundle["reference"].split(",")[1]))
        place["target"] = bundle["scene"]["target"]
    # Use the compositor's PNG export, including its parallax and animation at t=0.
    tab = browser.new_page(offline=True)
    tab.set_content(html)
    tab.wait_for_selector("#png[href]", state="attached")
    frames = []
    for x in bundle["scene"].get("cameraStops", [0]):
        tab.locator("#camera").evaluate("""(slider, x) => {
            slider.value = x;
            slider.dispatchEvent(new Event('input'));
        }""", x)
        url = tab.locator("#png").get_attribute("href")
        frames.append(dict(x=x, file=store(base64.b64decode(url.split(",")[1]))))
    tab.close()
    place.update(frames=frames, thumbnail=frames[0]["file"])


def page(data):
    payload = json.dumps(data, sort_keys=True).replace("<", "\\u003c")
    return Path(__file__).with_name("world.html").read_text().replace("/*WORLD*/", payload)


def build(root, site):
    from playwright.sync_api import sync_playwright

    files = {}

    def store(blob, suffix=".png"):
        name = hashlib.sha256(blob).hexdigest() + suffix
        files[name] = blob
        return name

    regions, places = atlas(root)
    manifest = site / "reviews.json"
    reviews = json.loads(manifest.read_text()) if manifest.exists() else []
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        for place in places:
            if "review" in place:
                add_review(place, reviews, site.resolve(), store)
            if "walkthrough" in place:
                add_walkthrough(place, reviews, site.resolve())
            if "scene" in place:
                add_scene(root, browser, place, store)
        browser.close()
    cover = (root / "docs/production/world-map/continent-01.png").read_bytes()
    pixel = (root / "docs/art/studies/map-continent/continent.png").read_bytes()
    data = dict(regions=regions, places=places, painted=store(cover), pixel=store(pixel))
    return page(data).encode(), cover, files
