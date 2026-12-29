"""Check the hunting study offline against the approved atlas and regional loops."""
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright

folder = Path(__file__).resolve().parent


def fits(bounds, level):
    low, high = bounds
    return low <= level and (high is None or level <= high)


def check_bands(page):
    areas = page.evaluate("hunts")
    assert set(areas) == {f"N{i:02}" for i in range(1, 16)}
    cap = page.evaluate("cap")
    assert cap == 200 and page.locator("#level").get_attribute("max") == "200"
    mainland = set(page.evaluate("[...mainland]"))
    assert mainland == set(areas) - {"N01", "N15"}
    for row in areas.values():
        assert 0 <= row["beyond"][0] <= row["beyond"][1] < row["threat"]
    results = page.evaluate("""Array.from({length:cap+1},(_,level)=>
        ids.map(id=>[id, opportunities(id,level)]))""")
    for level, answer in enumerate(results):
        expected = {key: {"ordinary": fits(row["base"], level),
                          "sheltered": fits(row["beyond"], level)}
                    for key, row in areas.items()}
        assert dict(answer) == expected
        matches = {key for key, value in expected.items() if value["ordinary"]}
        assert len(matches & mainland) >= (2 if level >= 8 else 1), level
        assert len(matches) >= (2 if level >= 5 else 1), level
        if level in (0, 10, 70, 120, 150, 180, 200):
            print(level, sorted(matches))
    assert matches == {"N05", "N11", "N15"}
    assert page.evaluate('opportunities("N08",6)') == {"ordinary": False, "sheltered": True}
    assert page.evaluate('opportunities("N02",0)') == {"ordinary": True, "sheltered": True}

    # Trace the actual links. A count of suitable regions alone can hide a detour.
    places = page.evaluate("Object.fromEntries([...settlements].map(([k,v])=>[k,v.region]))")
    links = {frozenset((edge["a"], edge["b"])) for edge in page.evaluate("footLinks")}
    routes = page.evaluate("huntRoutes")
    assert set(routes) == {"north", "east", "south"}
    for name, route in routes.items():
        via = route["via"]
        assert via[0] == "N02" and len(set(via)) == len(via)
        path = [places[via[0]]]
        for a, b in zip(via, via[1:]):
            assert frozenset((a, b)) in links, (name, a, b)
            if path[-1] != places[b]:
                path.append(places[b])
        if name == "south":
            assert route["ferry"] == {"from": "N14", "to": "N15"}
            assert path[-1] == route["ferry"]["from"]
            path.append(route["ferry"]["to"])
        else:
            assert "ferry" not in route
        assert path == page.evaluate("name=>itinerary(huntRoutes[name])", name)
        assert len(set(path)) == len(path), path
        bands = [areas[key]["base"] for key in path]
        assert bands[0][0] == 0 and bands[-1][1] == cap
        for (lo, hi), (start, end) in zip(bands, bands[1:]):
            assert lo < start <= hi < end, (name, path, bands)
        print(name, path)
    for key, steps in page.evaluate("stages").items():
        assert [steps[0][0], steps[-1][1]] == areas[key]["base"]
        for (lo, hi, _), (start, end, _) in zip(steps, steps[1:]):
            assert lo < start <= hi < end <= cap, key


def check(page, source):
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.set_default_timeout(5000)
    page.goto(source.as_uri())
    assert page.evaluate('document.querySelector("#sheet img").naturalWidth') == 1536
    assert page.evaluate('state.level===180 && state.pattern==="wide"')
    check_bands(page)
    for width, height in [(1440, 930), (1280, 720), (981, 592), (390, 844), (320, 620)]:
        page.set_viewport_size({"width": width, "height": height})
        page.evaluate("window.scrollTo(0,0); resize()")
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), width
        hits = page.evaluate("""()=>ids.filter(id=>{
            const tag=tags.get(id), box=tag.getBoundingClientRect();
            const sheet=$("sheet").getBoundingClientRect();
            const x=box.x+box.width/2, y=box.y+box.height/2;
            const [px,py]=regions[id].anchor;
            return ![...tags.values()].every(el=>{
                const b=el.getBoundingClientRect();
                return el===tag||b.left>=box.right||b.right<=box.left||b.top>=box.bottom||b.bottom<=box.top;
            }) || Math.abs((x-sheet.x)*1536/sheet.width-px)>.2 ||
               Math.abs((y-sheet.y)*1024/sheet.height-py)>.2 ||
               document.elementFromPoint(x,y)?.closest(".tag")!==tag;
        })""")
        assert not hits, (width, height, hits)
        page.locator("#barsView").click()
        page.locator("#graph button").first.wait_for()
        assert page.locator(".track").count() == 15
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        page.locator("#mapView").click()
        page.locator("#stage").wait_for()
    page.set_viewport_size({"width": 1440, "height": 930})
    page.locator("#loops").check()
    page.locator("#roads").wait_for()
    assert page.locator("#roads circle").count() == 24
    assert page.locator("#roads .trail").count() == 36  # Includes two trails between 09 and 10
    assert page.locator("#roads .boat").count() == 3
    for key in page.evaluate("ids"):
        page.locator(f'.tag[data-id="{key}"]').click()
        page.wait_for_function("key=>state.id===key", arg=key)
        assert page.locator(".episode").count() == 3
        assert page.locator("#content h2").inner_text() == page.evaluate("key=>regions[key].label", key)
    page.locator("#choose").select_option("all")
    page.locator('[data-level="6"]').click()
    page.locator('.tag.shelter[data-id="N08"]').wait_for()
    assert page.locator('.tag.shelter[data-id="N08"] b').inner_text() == "6–12"
    page.locator('[data-level="10"]').click()
    page.locator('.tag.match[data-id="N08"]').wait_for()
    page.locator('[data-level="200"]').click()
    for name, key in [("north", "N05"), ("south", "N15"), ("east", "N11")]:
        page.locator("#" + name).click()
        page.wait_for_function("name=>state.pattern===name", arg=name)
        assert page.locator(".tag[data-step]").count() == page.locator(".pick").count()
        if name == "south":
            assert "scheduled ferry" in page.locator("#content").inner_text().lower()
        page.locator(f'.tag.match[data-step][data-id="{key}"]').click()
        page.locator("#content .pick.active").last.click()
        page.wait_for_function("state.level<200")
        page.locator('.stops [data-level="200"]').click()
        page.wait_for_function("state.level===200")
    page.locator("#barsView").click()
    page.locator("#graph").wait_for()
    page.locator("#level").press("ArrowLeft")
    page.reload()
    assert page.evaluate('state.id==="N11" && state.level===199 && state.pattern==="east" && state.chart && state.roads')
    borders = page.evaluate('Object.fromEntries(borders)')
    page.goto((folder / "regions.html").as_uri())
    assert borders == page.evaluate('Object.fromEntries([...shapes].map(([key,v])=>[key,v.d]))')
    assert not errors, errors


if __name__ == "__main__":
    path = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else folder / "levels.html"
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(), path)
    print("All regions, sample levels, links and layout checks passed")
