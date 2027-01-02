"""Check the 24-settlement travel study and print reproducible design comparisons."""
from collections import defaultdict, deque
from itertools import combinations
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright


def distances(graph, start, end):
    """Count the two shortest simple walks independently of the page's algorithm."""
    queue = deque([[start]])
    lengths = []
    while queue and len(lengths) < 2:
        path = queue.popleft()
        if path[-1] == end:
            lengths.append(len(path) - 1)
        else:
            for stop in graph[path[-1]]:
                if stop not in path:
                    queue.append(path + [stop])
    return lengths


def check_network(page, plan, ids):
    edges = page.evaluate("p=>links(p)", plan)
    assert len(edges) == len({frozenset((e["a"], e["b"])) for e in edges})
    assert sum(e["boat"] for e in edges) == 2
    assert len(edges) == (27 if plan == "a" else 34)
    assert "09-10" in [e["key"] for e in edges]
    pairs = list(combinations(ids, 2))
    west = {"N02", "N03", "N07", "09", "10", "02"}
    for foot in (False, True):
        graph = defaultdict(set)
        for e in edges:
            if foot and e["boat"]:
                continue
            a, b = e["a"], e["b"]
            assert a != b and a in ids and b in ids
            graph[a].add(b)
            graph[b].add(a)
        options = page.evaluate("""([plan,foot,pairs])=>{
            const edges = links(plan).filter(e=>!foot||!e.boat);
            return pairs.map(([a,b])=>{
                const paths=routes(edges,a,b);
                const reverse=routes(edges,b,a).map(p=>p.reverse());
                if (JSON.stringify(reverse)!==JSON.stringify(paths))throw Error("Return "+a+" "+b);
                return paths;
            });
        }""", [plan, foot, pairs])
        close = western = connected = 0
        for (start, end), paths in zip(pairs, options):
            expected = distances(graph, start, end)
            assert bool(paths) == (not foot or "01" not in (start, end))
            assert [len(p) - 1 for p in paths] == expected, (start, end, paths, expected)
            assert len({tuple(p) for p in paths}) == len(paths)
            for path in paths:
                assert path[0] == start and path[-1] == end and len(set(path)) == len(path)
                assert all(b in graph[a] for a, b in zip(path, path[1:]))
            connected += bool(paths)
            close += len(paths) == 2 and expected[1] <= expected[0] + 1
            if foot and {start, end} <= west:
                local = distances({k: graph[k] & west for k in west}, start, end)
                western += len(local) == 2 and local[1] <= local[0] + 1
        print(plan, "foot" if foot else "all", "short alternative", close, "/", connected)
        if foot:
            print("  west", sum(len(graph[k] & west) for k in west)//2, "links,", western, "/ 15")
            bypass = {k: graph[k] - {"N07"} for k in ids if k != "N07"}
            print("  gateway to canyon avoiding lifts", distances(bypass, "N02", "N06"))
            print("  pairs still connected without lifts", sum(
                bool(distances(bypass, a, b)) for a, b in combinations(bypass, 2)
                if "01" not in (a, b)), "/ 231")


def check(page, source):
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.set_default_timeout(4500)
    page.goto(source.as_uri())
    ids = page.evaluate("allIds")
    assert len(set(ids)) == 24
    assert page.evaluate('settlements.get("N02").point') == [396, 470]
    assert page.evaluate('document.querySelector("#map img").naturalWidth') == 1536
    for plan in "abc":
        page.locator(f'[data-plan="{plan}"]').click()
        page.wait_for_function("p=>state.plan===p", arg=plan)
        assert page.locator('[data-key="09-10"]').count() == 2
        assert page.evaluate('Array.from(document.querySelectorAll("path")).every(p=>p.getTotalLength()>0)')
        label = page.locator("#content .kicker").first.text_content()
        assert ("Approved pattern" in label) == (plan == "b")
        assert ("Wilderness plan · 320 places" in page.locator("#content").text_content()) == (plan == "b")
        check_network(page, plan, ids)
        assert page.locator("tbody tr").all_text_contents() == [
            "A4 of 15Cut off", "B13 of 157 links", "C4 of 154 links"
        ]
    for w, h in [(1440, 930), (1280, 720), (981, 571), (390, 844), (320, 620)]:
        page.set_viewport_size({"width": w, "height": h})
        page.evaluate("window.scrollTo(0,0); sizeMap()")
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), w
        assert page.evaluate("""()=>{
            const map=$("map").getBoundingClientRect();
            return Array.from(document.querySelectorAll(".pin")).every(pin=>{
                const r=pin.getBoundingClientRect();
                const x=r.x+r.width/2,y=r.y+r.height/2;
                const [u,v]=settlements.get(pin.dataset.id).point;
                return Math.abs(x-map.x-u*map.width/1536)<.2 &&
                    Math.abs(y-map.y-v*map.height/1024)<.2 &&
                    document.elementFromPoint(x,y)?.closest(".pin")===pin;
            });
        }"""), w
        page.locator("#first").click()
        page.wait_for_function('state.view==="first"')
        assert "Wilderness plan" not in page.locator("#content").text_content()
        assert page.locator("path.line").count() == page.locator("path.ferry").count() == 2
        assert not page.locator("#forest").is_visible()
        page.locator("#all").click()
        page.locator("#forest").click()
        page.locator('[data-act="cliff"]').click()
        page.get_by_text("Cliff shelter", exact=True).wait_for()
        page.locator('[data-act="swap"]').click()
        page.wait_for_function('state.from==="10" && state.to==="09" && state.cliff')
        page.locator('[data-act="mist"]').click()
        page.get_by_text("Mist patrol", exact=True).wait_for()
        page.locator("#all").click()
        page.wait_for_function('state.view==="overview"')
    page.set_viewport_size({"width": 1440, "height": 930})
    page.locator('[data-plan="b"]').click()
    page.locator("#forest").click()
    page.get_by_text("Wilderness plan · 10 places", exact=True).wait_for()
    page.locator('[data-act="swap"]').click()
    page.wait_for_function('state.from==="10" && state.to==="09"')
    page.get_by_text("Wilderness plan · 10 places", exact=True).wait_for()
    page.locator("#all").click()
    page.locator('[data-act="bypass"]').click()
    for plan, length in zip("abc", [0, 7, 4]):
        page.locator(f'[data-plan="{plan}"]').click()
        page.wait_for_function("p=>state.plan===p && state.avoid", arg=plan)
        assert page.locator(".line.focus").count() == length
    for key in ids:
        page.locator(f'[data-id="{key}"].pin').click()
        page.wait_for_function('id=>state.view==="site" && state.from===id', arg=key)
        assert page.locator('[data-act="direct"]').count() == page.evaluate(
            'neighbours(links(state.plan),state.from).length')
    page.locator('[data-act="start"]').click()
    page.select_option("#from", "01")
    page.locator("#foot").check()
    page.get_by_text("No connection", exact=True).wait_for()
    page.locator("#foot").uncheck()
    page.locator("path.ferry.focus").wait_for()
    page.locator("#zoom").click()
    assert page.evaluate('$("map").clientWidth > $("stage").clientWidth')
    assert not errors, errors


if __name__ == "__main__":
    path = Path(sys.argv[1]).resolve() if len(sys.argv)>1 else Path(__file__).with_name("journeys.html").resolve()
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(), path)
    print("Journey checks passed")
