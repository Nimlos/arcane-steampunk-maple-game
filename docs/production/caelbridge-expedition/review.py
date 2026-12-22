"""Compile pre-commission proposals to one private offline review. No board writes."""
import base64
import hashlib
import html
import json
from pathlib import Path
import subprocess
import sys
import tempfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ART = ROOT / "docs/art/targets"


def read(path):
    return json.loads((HERE / path).read_text())


def check(condition, message):
    if not condition:
        raise ValueError(message)


def command(tool, data, tmp, *args):
    source = tmp / f"{tool}.json"
    source.write_text(json.dumps(data, ensure_ascii=False))
    return subprocess.check_output(
        [ROOT / "factory/bin" / tool, source, *args], cwd=ROOT, text=True
    )


def compile_drafts(plan, scenes, work):
    # Both CLI parsers require a positive issue. Borrow the repository's
    # offline fixture only for temporary validation. Never persist bindings.
    check(plan["epic"] is None, "Use individual ground plans after commissioning")
    fixture = read("../example.json")["epic"]
    with tempfile.TemporaryDirectory() as folder:
        tmp = Path(folder)
        route = command("ground-plan", {**plan, "epic": fixture, "work": work}, tmp)
        check("implementer:coder" not in route, "Unexpected ready work in draft")
        previews = {}
        for key, scene in scenes.items():
            dest = tmp / key
            command("art-plan", {**scene, "epic": fixture}, tmp, "--out", dest)
            result = json.loads((dest / "plan.json").read_text())
            result.pop("epic")
            for card in result["cards"]:
                card["body"] = card["body"].replace(f"#{fixture}", "[tracking epic pending]")
            check(f"#{fixture}" not in str(result), "Leaked fixture ID")
            previews[key] = result
    return previews, route.replace(f"#{fixture}", "[tracking epic pending]")


def coder_preview(item):
    blocked = [*item.get("after", []), "owner acceptance of gameplay and layout"]
    if item["kind"] == "integration":
        blocked.append("approved, merged scene inputs for this scope")
    parts = ["implementer:coder", "Waits for " + ", ".join(blocked)]
    if item.get("question"):
        return "\n".join(parts + ["Open decision", item["question"]])
    for key in ("summary", "design", "exclude"):
        check(item[key].strip(), f"Missing {key} in {item['key']}")
    check(len(item["checks"]) >= 2, item["key"])
    parts.extend(["", "## Summary", item["summary"] + " Part of [tracking epic pending].",
                  "", "## Design", item["design"]])
    if item.get("decisions"):
        parts.extend(["", "## Decisions this card makes", *item["decisions"]])
    parts.extend(["", "## Acceptance criteria", *("- [ ] " + c for c in item["checks"]),
                  "", "## Out of scope", item["exclude"]])
    return "\n".join(parts)


def data_url(target):
    blob = (ART / f"{target}.png").read_bytes()
    check(hashlib.sha256(blob).hexdigest() == read(ART / "approved.json")[target], target)
    return "data:image/png;base64," + base64.b64encode(blob).decode()


def validate(layout, scenes, work):
    maps = {m["id"]: m for m in layout["maps"]}
    check(len(maps) == len(layout["maps"]) == 8 and maps.keys() == scenes.keys(), "Maps")
    check(layout["viewport"] == [640, 306] and layout["grid"] == 16, "Camera or grid")
    outputs = [a["png"] for s in scenes.values() for a in s["assets"]
               if a["mode"] in ("create", "adapt")]
    check(len(outputs) == len(set(outputs)), "Duplicate art assignment")
    for key, m in maps.items():
        check(any(t["key"] == key + "-art" for t in work), f"{key} integration")
        width, floor = m["width"], m["floor"]
        stops = m["cameraStops"]
        check(sorted(set(stops)) == stops and stops[0] == 0 and stops[-1] == width-640, key)
        check(m["spawn"][1] == floor and floor % 16 == 0 and 48 <= floor < 306, key)
        for left, right, y in m["shelves"]:
            check(0 <= left < right <= width and 48 <= y < floor, key)
            check(all(n % 16 == 0 for n in (left, right, y)), key)
        for left, right in m["safe"]:
            check(12 <= left <= right <= width-12, key)
            for actor in m["patrols"]:
                check(actor["min"] <= actor["x"] <= actor["max"], key)
                gap = 10 + {"ordinary": 10, "tough": 20}[actor["kind"]]
                check(right+gap <= actor["min"] or left-gap >= actor["max"], key)
        for e in m["exits"]:
            dest = maps[e["to"]]
            check(any(x["to"] == key for x in dest["exits"]), f"Return from {dest['id']}")
            check(all(abs(x["x"]-e["at"]) > layout["exitHalfWidth"]
                      for x in dest["exits"]), f"Arrival inside exit from {key}")
            check(any(a <= e["at"] <= b for a, b in dest["safe"]), f"Unsafe from {key}")
            check(any(a <= e["x"] <= b for a, b in m["safe"]), f"Unsafe exit {key}")
    check({(x["from"], x["to"]) for x in maps["cabin"]["exits"]} ==
          {("landing", "terminal"), ("terminal", "landing")}, "Voyage direction")


def notes(name):
    source = (HERE / (name + ".md")).read_text()
    try:
        from markdown_it import MarkdownIt
    except ImportError:
        return "<pre>" + html.escape(source) + "</pre>"
    md = MarkdownIt("commonmark", {"html": False}).enable("table")
    # The desk contains no repository files to link to.
    md.renderer.rules["link_open"] = md.renderer.rules["link_close"] = lambda *args: ""
    return md.render(source)


def main():
    plan, layout = read("plan.json"), read("layout.json")
    scenes, work = read(plan["inventory_file"]), read(plan["work_file"])
    validate(layout, scenes, work)
    art, route = compile_drafts(plan, scenes, work)
    for key, scene in scenes.items():
        art[key]["image"] = data_url(scene["target"])
        art[key]["assembly"] = scene["assembly"]
    drafts = [dict(key=item["key"], title=item["title"], kind=item["kind"],
                   body=coder_preview(item)) for item in work]
    bundle = dict(maps=layout["maps"], art=art, work=drafts, route=route,
                  notes={n: notes(n) for n in ["production", "gameplay", "layout", "engineering"]})
    template = (HERE / "production.html").read_text()
    data = json.dumps(bundle, ensure_ascii=False).replace("<", "\\u003c")
    sys.stdout.write(template.replace("/*DATA*/", data))


if __name__ == "__main__":
    main()
