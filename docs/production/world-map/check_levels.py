"""Check the hunting study offline against the approved atlas and regional loops."""
from collections import Counter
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
    first = None
    for pattern in ("wide", "outer"):
        ranges = page.evaluate("""p=>Object.fromEntries(ids.map(id=>
            [id,grounds(id,p).map(g=>g.range)]))""", pattern)
        for key, bands in ranges.items():
            previous = -1
            for low, high in bands:
                assert previous < low <= high <= cap, (key, bands)
                previous = high
        results = page.evaluate("""p=>Array.from({length:cap+1},(_,level)=>
            ids.map(id=>[id, opportunities(id,p,level)]))""", pattern)
        if first is None:
            first = results[:121]
        assert first == results[:121]
        counts, walking = [], []
        for level, answer in enumerate(results):
            expected = {key: {"ordinary": any(fits(band, level) for band in ranges[key]),
                              "sheltered": fits(row["beyond"], level)}
                        for key, row in areas.items()}
            assert dict(answer) == expected
            matches = {key for key, value in expected.items() if value["ordinary"]}
            counts.append(len(matches))
            walking.append(len(matches & mainland))
            if level in (0, 10, 70, 120, 150, 180, 200):
                print(pattern, level, sorted(matches))
        assert matches == ({"N08", "N10", "N11"} if pattern == "wide" else {"N04", "N05", "N15"})
        print(pattern, "mainland", sorted(Counter(walking).items()))
        print(pattern, "mainland 121–200", sorted(Counter(walking[121:]).items()))
        assert min(walking) >= 1
        assert min(walking[8:]) >= 2
        assert min(counts[5:]) >= 2
    assert page.evaluate('opportunities("N08","wide",6)') == {"ordinary": False, "sheltered": True}
    assert page.evaluate('opportunities("N02","wide",0)') == {"ordinary": True, "sheltered": True}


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
    assert page.locator("#roads .trail").count() == 35  # Two independent paths between 09 and 10
    assert page.locator("#roads .boat").count() == 2
    for key in page.evaluate("ids"):
        page.locator(f'.tag[data-id="{key}"]').click()
        page.wait_for_function("key=>state.id===key", arg=key)
        assert page.locator(".episode").count() == 2 + page.evaluate("k=>grounds(k,state.pattern).length", key)
        assert page.locator("#content h2").inner_text() == page.evaluate("key=>regions[key].label", key)
    page.locator("#choose").select_option("all")
    page.locator('[data-level="6"]').click()
    page.locator('.tag.shelter[data-id="N08"]').wait_for()
    assert page.locator('.tag.shelter[data-id="N08"] b').inner_text() == "6–12"
    page.locator('[data-level="10"]').click()
    page.locator('.tag.match[data-id="N08"]').wait_for()
    page.locator('[data-level="200"]').click()
    page.locator('.tag.match[data-id="N08"]').click()
    page.get_by_text("The river overhead", exact=True).wait_for()
    page.locator("#outer").click()
    page.locator('.tag.match[data-id="N04"]').click()
    page.get_by_text("The glacier crown", exact=True).wait_for()
    page.locator("#barsView").click()
    page.locator("#graph").wait_for()
    page.locator("#level").press("ArrowLeft")
    page.reload()
    assert page.evaluate('state.id==="N04" && state.level===199 && state.pattern==="outer" && state.chart && state.roads')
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
