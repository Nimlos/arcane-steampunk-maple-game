"""Compile the same regional loops and forest fork used by the private atlas."""
import argparse
import json
from pathlib import Path

from playwright.sync_api import sync_playwright

import hunts
import world

ROOT = Path(__file__).resolve().parents[2]
TARGET = ROOT / "data/world/routes.json"

# Short field labels. The full names and map pins come from the atlas.
SHORT = {
    "town-10": "Nurseries", "town-14": "Orchards",
    "n08-d1": "Mist Crossing", "n08-d2": "Cliff Crossing",
    "n08-s1": "Ridge Hollow", "n08-s2": "Spray Recess", "n08-f1": "Fall Basin",
    "fern-pools": "Fern Pools",
}


def compile_routes(root, browser):
    regions, places = world.atlas(root, proposals=False)
    gates = {p["id"]: p["gates"] for p in places if "gates" in p}
    # Let connect add numbered settlements in continent order. Registering
    # a painting in the studio atlas must not move a stop in the game chart.
    places = [p for p in places if not p["id"].startswith(("city-", "town-"))]
    routes = world.connect(root, regions, places, world.study_network(root, browser))
    registered = {p["id"]: p for p in places}
    studies = {h["id"]: h for h in hunts.studies(root, proposals=False)}
    nodes, links = {}, [["plaza", "caelbridge"]]
    for key, place in registered.items():
        if "point" not in place or place.get("room"):
            continue
        study = studies.get(key, {})
        label = SHORT.get(key, study.get("label", place["title"]))
        nodes[key] = dict(id=key, kind=place["kind"], region=place["region"], point=place["point"],
                          code=place["code"], label=label, title=place["title"])
        if study:
            nodes[key]["screens"] = len(study["stops"])
            # A walkable review can precede approval for the live game.
            if "scene" in study and not study.get("previewOnly"):
                nodes[key]["scene"] = study["scene"]
                if "gates" in study:
                    nodes[key]["gates"] = study["gates"]
        elif key == "fern-pools":
            nodes[key]["scene"] = key

    def passage(a, b, kind, *, code=None):
        left, right = nodes[a], nodes[b]
        if code is None:
            code = left["code"] + "-" + right["code"]
        key = kind.lower() + "-" + code.lower()
        point = [(x+y)//2 for x, y in zip(left["point"], right["point"])]
        # Roads are provisional single rooms between the charted endpoints.
        region = next((r["id"] for r in regions if inside(point, r["outline"])), left["region"])
        title = left["label"] + " / " + right["label"]
        nodes[key] = dict(id=key, kind=kind, region=region, point=point, code=code,
                          label=kind + " " + code, title=title)
        links.extend([[a, key], [key, b]])

    for route in routes:
        a, b = route["a"], route["b"]
        if route["kind"] == "Exit":
            continue  # The eight original rooms retain their authored exits.
        if {a, b} == {"town-09", "town-10"}:
            continue  # The mist and cliff chains already implement this link.
        if route["kind"] in ("Land", "Ferry"):
            passage(a, b, "Road" if route["kind"] == "Land" else "Ferry")
        else:
            links.append([a, b])

    # Outer Reef is both a hunting ground and the wild ferry landing.
    # Preserve the service ID even though the scene has its own local code.
    anchors = {r["id"]: r["anchor"] for r in regions}
    coast, reef = json.loads((root / "data/world/continent.json").read_text())["ferry"]
    if nodes["outer-reef"]["region"] != reef:
        raise ValueError("Outer Reef must be the far shore of the scheduled ferry")
    nodes["basalt-dock"] = dict(id="basalt-dock", kind="Dock", region=coast,
                                point=anchors[coast], code=coast, label="Basalt Dock", title="Basalt Dock")
    links.append(["town-16", "basalt-dock"])
    passage("basalt-dock", "outer-reef", "Ferry", code=coast+"-"+reef)
    # Keep authored doors on the same street corner when a study moves
    # in the registry. The network still owns the set of connections.
    for key, doors in gates.items():
        neighbours = {b if a == key else a for a, b in links if key in (a, b)}
        if set(doors) != neighbours:
            raise ValueError(f"{key} needs one gate per neighbour: {sorted(neighbours)}")
        nodes[key]["gates"] = doors
    return dict(version=1, rooms=list(nodes.values()), links=links)


def inside(point, outline):
    x, y = point
    return sum((ay > y) != (by > y) and x < ax+(y-ay)*(bx-ax)/(by-ay)
               for (ax, ay), (bx, by) in zip(outline, outline[1:])) % 2 == 1


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        data = compile_routes(ROOT, browser)
        browser.close()
    if args.check:
        if data != json.loads(TARGET.read_text()):
            raise SystemExit("World routes have changed. Run tools/art/export_world.py")
    else:
        def rows(items):
            return ",\n".join("    " + json.dumps(item, ensure_ascii=False) for item in items)
        TARGET.write_text('{\n  "version": 1,\n  "rooms": [\n' + rows(data["rooms"]) +
                          '\n  ],\n  "links": [\n' + rows(data["links"]) + '\n  ]\n}\n')
    print(len(data["rooms"]), "world rooms,", len(data["links"]), "two-way connections plus Caelbridge")


if __name__ == "__main__":
    main()
