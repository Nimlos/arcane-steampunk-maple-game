"""Build the private world art index from the continent and registered scene layouts."""
import base64
import hashlib
import json
import re
from html.parser import HTMLParser
from pathlib import Path

import hunts
import landmarks
import scene
import trails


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


def atlas(root, *, proposals=True):
    data = json.loads((root / "data/world/continent.json").read_text())
    regions = data["regions"]
    for r in regions:
        r["outline"] = outline(r["id"], data["edges"])
    places = json.loads((root / "docs/production/world-map/art.json").read_text())
    places.extend(hunts.locations(root, proposals=proposals))
    for place in places:
        if place["id"] == "landing" and "landing" in data:
            place.update(point=data["landing"], code="GL")
    ids = {r["id"] for r in regions}
    seen = set()
    fields = {"id", "region", "title", "kind", "code", "point", "scene", "review", "final", "walkthrough",
              "production", "roster", "target", "playtest", "study", "gates"}
    for p in places:
        if set(p) - fields or not {"id", "region", "title", "kind"} <= set(p):
            raise ValueError(f"Invalid location fields: {p}")
        if not isinstance(p.get("final", False), bool):
            raise ValueError(f"Expected a boolean final flag for {p['id']}")
        if (p["region"] not in ids or not re.fullmatch("[a-z0-9-]+", p["id"])
                or p["id"] in seen or p["id"].upper() in ids):
            raise ValueError(f"Invalid region or location ID for {p['id']}")
        seen.add(p["id"])
        if not isinstance(p.get("production", False), bool):
            raise ValueError(f"Expected a boolean production flag for {p['id']}")
        roster = p.get("roster", [])
        if not isinstance(roster, list) or not all(isinstance(n, str) and n.strip() for n in roster):
            raise ValueError(f"Invalid roster for {p['id']}")
        if p.get("final") and not p.get("scene"):
            raise ValueError(f"Missing art source for {p['id']}")
        if "target" in p and not re.fullmatch("[a-z0-9-]+", p["target"]):
            raise ValueError(f"Invalid visual target for {p['id']}")
        if "point" in p and not p.get("code"):
            raise ValueError(f"Map pin needs a code for {p['id']}")
        if "gates" in p:
            gates = p["gates"]
            if (not p["id"].startswith(("city-", "town-")) or p.get("scene") != p["id"]
                    or not isinstance(gates, dict) or not gates
                    or any(type(x) is not int or x <= 0 for x in gates.values())
                    or len(set(gates.values())) != len(gates)):
                raise ValueError(f"Invalid settlement gates for {p['id']}")
    return regions, places


def study_network(root, browser):
    """Read the same plan B data as the two studio studies, without a second trail list."""
    folder = root / "docs/production/world-map"
    scripts = ["caelbridge-sites.js", "city-sites.js", "town-sites.js", "journeys.js", "forest.js"]
    source = "\n".join((folder / name).read_text() for name in scripts)
    tab = browser.new_page(offline=True)
    try:
        return tab.evaluate("() => {\n" + source + """
            return {
              wilderness: wildernessByLink,
              world: links('b').map(e => ({...e, paths:edgePaths[e.key] || [curves[e.key]]})),
              forest: Object.fromEntries(Object.entries(forestSites).filter(([,p])=>p.plan<='b')),
              trails: [...approaches.fork, ...forestSpurs], bends
            };
        }""")
    finally:
        tab.close()


def connect(root, regions, places, study):
    """Join the location registry, proposed travel network and playable rooms by stable ID."""
    routes = []
    registered = {p["id"]: p for p in places}
    settlements = {}
    forest = {}
    for region in regions:
        for site in region["sites"]:
            town = site["id"].startswith("town-")
            key = site["id"][-2:] if town else region["id"]
            slug = site["id"].lower()
            p = registered.get(slug)
            if p is None:
                p = dict(id=slug, region=region["id"], title=site["label"], kind="Town" if town else "City")
                places.append(p)
            if p["region"] != region["id"]:
                raise ValueError(f"Settlement {slug} is in the wrong region")
            p.update(code=key, settlement=True, view=site["detail"], point=site["point"])
            settlements[key] = slug
            if region["id"] == "N08":
                forest["T"+key] = slug
    plan = study["wilderness"]
    if set(plan) != {e["key"] for e in study["world"] if not e["boat"]}:
        raise ValueError("Provide one wilderness allocation per land link, excluding ferries")
    for e in study["world"]:
        route = dict(a=settlements[e["a"]], b=settlements[e["b"]], paths=e["paths"],
                     kind="Ferry" if e["boat"] else "Land")
        if not e["boat"]:
            counts = plan[e["key"]]
            if (not isinstance(counts, list) or len(counts) != 4
                    or any(type(n) is not int or n < 0 for n in counts) or not sum(counts)):
                raise ValueError(f"Invalid wilderness allocation for {e['key']}")
            route.update(key=e["key"], wilderness=counts)
        routes.append(route)

    kinds = {"H": "Hunting ground", "D": "Danger", "F": "Field boss", "S": "Hidden place"}
    by_code = {p["code"]: p for p in places if p["region"] == "N08" and "code" in p}
    for code, site in sorted(study["forest"].items()):
        p = by_code.get(code)
        if p is None:
            p = dict(id="n08-"+code.lower(), region="N08", kind=kinds[code[0]], code=code)
            places.append(p)
        forest[code] = p["id"]
        for field in ("title", "point", "view", "play", "test", "sound"):
            p[field] = site[field]
    for index, chain in enumerate(study["trails"]):
        kind = "Mist" if index == 0 else "Cliff" if index == 1 else "Optional"
        for a, b in zip(chain, chain[1:]):
            routes.append(dict(a=forest[a], b=forest[b], kind=kind,
                               paths=[study["bends"].get(a+"-"+b, "L")]))

    index = {p["id"]: p for p in places}
    if len(index) != len(places):
        raise ValueError("Duplicate world location")
    for place in places:
        for other in place.get("study", {}).get("to", []):
            if (other not in index or index[other]["region"] != place["region"]
                    or other == place["id"] or "point" not in index[other]
                    or "point" not in place or place["region"] == "N08"):
                raise ValueError(f"Invalid proposed trail from {place['id']} to {other}")
            routes.append(dict(a=place["id"], b=other, kind="Trail", paths=["L"]))
    directory = root / "data/routes/caelbridge"
    rooms = json.loads((directory / "route.json").read_text())["rooms"]
    for room in rooms:
        record = json.loads((directory / (room+".json")).read_text())
        p = index[room]
        p["room"] = True
        p["roster"] = [patrol["name"] for patrol in record.get("patrols", [])]
        for door in record["exits"]:
            other = door["to"]
            if other not in index:
                raise ValueError(f"Unknown room {other}")
            if room < other:
                routes.append(dict(a=room, b=other, kind="Exit"))
    return routes


def mark_connections(routes, graph):
    """Keep the plan's path and colour, and show how the game connects the two places."""
    adjacent = {}
    for a, b in graph["links"]:
        adjacent.setdefault(a, set()).add(b)
        adjacent.setdefault(b, set()).add(a)
    # A road occupies a room in the game and a single line on the atlas.
    # Only mark a crossing if both ends use the same passage.
    spans = {frozenset(adjacent.get(room["id"], ())): room["kind"]
             for room in graph["rooms"] if room["kind"] in ("Road", "Ferry")}
    for route in routes:
        a, b = route["a"], route["b"]
        if b in adjacent.get(a, ()):
            route["connected"] = True
        elif route["kind"] in ("Land", "Ferry") and (via := spans.get(frozenset((a, b)))):
            route["via"] = via


def stage(place):
    if place.get("room") or (place.get("playtest") == "world-game" and place.get("game")):
        return "Playable"
    if place.get("roster") and place.get("tour"):
        return "Populated"
    if place.get("tour"):
        return "Walkable"
    if place.get("frames") or place.get("production"):
        return "In production"
    if place.get("concept"):
        return "Concept"
    return "Planned"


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


def add_walkthrough(place, reviews, site, field="walkthrough"):
    """Keep the original scene and pin its companion route to this atlas revision."""
    row = next((r for r in reversed(reviews) if r["slug"] == place[field]), None)
    if row:
        if not re.fullmatch(r"[a-f0-9]{64}\.html", row["file"]):
            raise ValueError("Invalid walkthrough file")
        place["game" if field == "playtest" else "tour"] = scene.local(site, site / "files" / row["file"]).name


def add_scene(root, browser, place, store, timelines=None):
    key = place["scene"]
    if not re.fullmatch("[a-z0-9-]+", key):
        raise ValueError(f"Invalid scene {key}")
    bundle = scene.pack(root, root / "docs/art/scenes" / key / "scene.json", timelines=timelines)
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
    view = place.get("study", {}).get("focus", 1)
    if place.get("settlement"):
        # Match the field camera when the player starts here. The city
        # entrance in a neighbouring road still determines its own arrival.
        room = root / "data/world" / (place["id"] + ".room.json")
        if room.is_file():
            layout = json.loads(room.read_text())
            centre = layout["spawn"][0] - bundle["scene"]["width"] // 2
            view = 1 + min(range(len(frames)), key=lambda i: abs(frames[i]["x"] - centre))
            place["arrivalView"] = view
    place.update(frames=frames, thumbnail=frames[view - 1]["file"])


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
    drawings = landmarks.load(root)
    deck = next((r["file"] for r in reversed(reviews) if r["slug"] == "set-2-landmarks"), None)
    if deck:
        if not re.fullmatch(r"[a-f0-9]{64}\.html", deck):
            raise ValueError("Invalid landmark review")
        scene.local(site.resolve(), site.resolve() / "files" / deck)
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        routes = []
        timelines = {}
        if (root / "docs/production/world-map/journeys.js").exists():
            routes = connect(root, regions, places, study_network(root, browser))
            graph = root / "data/world/routes.json"
            if graph.exists():
                network = json.loads(graph.read_text())
                mark_connections(routes, network)
                trails.attach(root, places, routes, network)
                trails.regional_maps(root, regions, places, routes)
        for place in places:
            if "target" in place:
                png = scene.png(root, "docs/art/targets/" + place["target"] + ".png")
                place["thumbnail"] = place["concept"] = store(png)
            if "review" in place:
                add_review(place, reviews, site.resolve(), store)
            if "walkthrough" in place:
                add_walkthrough(place, reviews, site.resolve())
            if "playtest" in place:
                add_walkthrough(place, reviews, site.resolve(), "playtest")
            if "scene" in place:
                add_scene(root, browser, place, store, timelines)
            if study := drawings.get(place["id"]):
                place["target"] = study["target"]
                place["production"] = True
                place["concept"] = store(study["painting"])
                place.setdefault("thumbnail", place["concept"])
                place["landmark"] = dict(name=study["name"], image=store(study["png"]),
                                         size=study["size"], view=study["view"])
                if place.get("frames"):
                    place["thumbnail"] = place["frames"][study["view"] - 1]["file"]
                if deck:
                    place["landmark"]["review"] = deck + "#" + study["slug"]
            place["stage"] = stage(place)
        browser.close()
    cover = (root / "docs/production/world-map/continent-01.png").read_bytes()
    pixel = (root / "docs/art/studies/map-continent/continent.png").read_bytes()
    continent = json.loads((root / "data/world/continent.json").read_text())
    data = dict(regions=regions, places=places, routes=routes, ferry=continent.get("ferry"),
                painted=store(cover), pixel=store(pixel))
    return page(data).encode(), cover, files
