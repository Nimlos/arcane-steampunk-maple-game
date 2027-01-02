"""Review-only itineraries. The game exporter reads the connected atlas before this pass."""
import json
import re
from collections import Counter

KINDS = ("Hunting ground", "Danger", "Hidden place", "Field boss")
# Reserve the ten approved studies until the game registry includes Set 8.
RESERVED = {"blue-post", "night-skate", "sky-anchor", "last-grain", "still-launch",
            "honey-lock", "satin-sleep", "wind-score", "pearl-gate", "foam-crown"}


def attach(root, places, routes, graph):
    folder = root / "docs/production/world-map"
    plans = json.loads((folder / "trails.json").read_text())
    layouts = json.loads((folder / "trail-layouts.json").read_text())
    if set(layouts) != set(plans):
        raise ValueError(f"Check route diagrams {set(layouts) ^ set(plans)}")
    dock = next(r for r in graph["rooms"] if r["id"] == "basalt-dock")
    links = {frozenset(pair) for pair in graph["links"]}
    approach = ["town-16", dock["id"], "ferry-n14-n15", "outer-reef"]
    if not all(frozenset(pair) in links for pair in zip(approach, approach[1:])):
        raise ValueError("Check the Basalt Dock approach and ferry before listing them as connected")
    places.append(dict(dock, stage="Playable"))
    routes.append(dict(a="town-16", b=dock["id"], kind="Exit", connected=True))
    routes.append(dict(a=dock["id"], b="outer-reef", key="N14-N15", kind="Ferry",
                       via="Ferry", paths=["Q1360 780"]))
    by_id = {p["id"]: p for p in places}
    for route in routes:
        if route["kind"] == "Ferry" and "key" not in route:
            route["key"] = "-".join(by_id[route[end]]["code"] for end in ("a", "b"))
    expected = {r["key"] for r in routes if "key" in r}
    if set(plans) != expected:
        raise ValueError(f"Check route plans {set(plans) ^ expected}")
    assigned = {}
    edges = set()
    for route in routes:
        if "key" not in route:
            continue
        key = route["key"]
        ends = {"A": route["a"], "B": route["b"]}
        counts = Counter()
        seen = set()
        paths = []
        route_edges = set()
        for line in plans[key]:
            path = [ends.get(s, s) for s in line.split()]
            if len(set(path)) != len(path) or len(path) < 2:
                raise ValueError(f"Invalid trail in {key}: {line}")
            if not paths:
                if path[0] != ends["A"] or ends["B"] not in path:
                    raise ValueError(f"Missing endpoint in {key}")
            elif path[0] not in seen:
                raise ValueError(f"Unconnected branch in {key}: {line}")
            for pair in zip(path, path[1:]):
                edge = frozenset(pair)
                if edge in route_edges:
                    raise ValueError(f"Repeated link in {key}: {pair}")
                route_edges.add(edge)
            for stop in path:
                if stop in seen:
                    continue
                seen.add(stop)
                if re.fullmatch("[HDSF][1-9][0-9]*", stop):
                    counts[KINDS["HDSF".index(stop[0])]] += 1
                    continue
                if stop not in by_id and stop not in RESERVED:
                    raise ValueError(f"Unknown location {stop} in {key}")
                place = by_id.get(stop, {"kind": "Hunting ground"})
                if place["kind"] not in KINDS:
                    continue
                if stop in assigned:
                    raise ValueError(f"{stop} assigned to both {key} and {assigned[stop]}")
                if "region" in place and place["region"] not in {by_id[e]["region"] for e in ends.values()}:
                    raise ValueError(f"Check region of {stop} on {key}")
                assigned[stop] = key
                counts[place["kind"]] += 1
            paths.append(path)
        if "wilderness" in route and [counts[k] for k in KINDS] != route["wilderness"]:
            raise ValueError(f"Check allocation on {key}: {counts}")
        edges.update(route_edges)
        # Schematic cells stay separate from the geographical map pins.
        cells = {ends.get(stop, stop): xy for stop, xy in layouts[key].items()}
        if set(cells) != seen or any(len(xy) != 2 or any(type(n) is not int or n < 0 for n in xy)
                                      for xy in cells.values()):
            raise ValueError(f"Check stops on route diagram {key}")
        if len(set(map(tuple, cells.values()))) != len(cells):
            raise ValueError(f"Overlapping stops on route diagram {key}")
        route["grid"] = cells
        route["trails"] = paths
    # Only the assembled atlas is annotated. Uncommissioned concept pins
    # may still be under review without a permanent place on a route.
    rooms = {r["id"] for r in graph["rooms"]}
    required = {p["id"] for p in places if p["kind"] in KINDS
                and (p.get("room") or p["id"] in rooms)}
    missing = required - assigned.keys()
    if missing:
        raise ValueError(f"Assign wilderness locations to a route: {sorted(missing)}")
    for route in routes:
        pair = frozenset((route["a"], route["b"]))
        if (route.get("connected") or route["kind"] == "Exit" or route.get("via") == "Ferry"):
            if pair & required and pair not in edges:
                raise ValueError(f"Missing game link in route plan: {sorted(pair)}")
