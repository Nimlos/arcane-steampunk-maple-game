"""Export the reviewed studio walk as native scene layers and expedition terrain."""
import argparse
import json
from pathlib import Path

from playwright.sync_api import sync_playwright
import study


def export():
    payload = study.build()
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page(offline=True)
        page = (study.HERE / "study.html").read_text()
        tab.set_content(page.replace("/*DATA*/", json.dumps(payload).replace("<", "\\u003c")))
        tab.wait_for_selector("#stops button")
        placements = tab.evaluate("layers")
        browser.close()

    # Each landing, its brace and its collision share a single snap to the 16 px grid.
    snap = lambda x: (x + 8) // 16 * 16
    floor = snap(payload["floor"])
    dy = floor - payload["floor"]
    branches = payload["branches"]
    stops = payload["stops"]
    room = dict(version=1, id="fern-pools", name="Pools in the ferns", width=payload["width"],
                floor=floor, cameraStops=[s["camera"] for s in stops], spawn=[payload["start"], floor],
                exits=[dict(x=48, to="landing", at=384, via="Test passage")],
                landmarks=[dict(name=s["name"], x=s["camera"]+320, y=floor) for s in stops],
                shelves=[[snap(a), snap(b), y+dy] for a, b, y in branches],
                patrols=[], safe=[[16, payload["width"]-16]])

    scene = json.loads((study.ROOT / "docs/art/scenes/fern-pools/scene.json").read_text())
    images = {Path(s["image"]).stem: s["image"] for s in scene["layers"]}
    for path in (study.ROOT / "docs/art/studies/fern-route").glob("*.png"):
        images[path.stem] = str(path.relative_to(study.ROOT))
    layers = []
    counts = {}
    for p in placements:
        key = p["key"]
        i = counts.get(key, 0)
        counts[key] = i+1
        x, y = p["x"], p["y"]
        if key in ("brace", "ledge"):
            start = branches[i][0]
            x += snap(start)-start
        if p["rate"] == 1 and y < 310:
            y += dy
        layer = dict(id=f"{key}-{i+1}", image=images[key], x=x, y=y)
        for k in ("scale", "opacity"):
            if p[k] != 100:
                layer[k] = p[k]
        if p["rate"] != 1:
            layer["parallax"] = round(p["rate"]*100)
        if p["flip"]:
            layer["flipX"] = True
        if "cut" in p:
            # Leave water visible under the deck, including in the atlas inset.
            layer["gap"] = [v-x for v in p["cut"]]
        if key in payload["clips"]:
            clip = payload["clips"][key]
            ms = 100 if key == "cascade" else 200
            if clip["start"] or clip["ms"] != [ms]*12:
                raise ValueError(f"Check native animation timing for {key}")
            layer["animation"] = dict(tag="FernCascade" if ms == 100 else "FernCycle", offsetMs=p["offset"])
        layers.append(json.dumps(layer, separators=(",", ":")))
    return {
        "docs/art/scenes/fern-pools/game.json":
            '{"title":"Pools in the ferns","width":640,"height":360,"layers":[\n  ' +
            ',\n  '.join(layers) + '\n]}\n',
        "data/routes/fern-pools.json": json.dumps(room, indent=2, ensure_ascii=False)+"\n",
    }


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    for name, text in export().items():
        target = study.ROOT / name
        if args.check:
            if target.read_text() != text:
                raise SystemExit(f"Out of date: {name}")
        else:
            target.write_text(text)
        print(name)
