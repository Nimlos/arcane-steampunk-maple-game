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
    for region, row in areas.items():
        for key in ("wide", "narrow", "beyond"):
            low, high = row[key]
            assert low >= 0 and (high is None or low <= high), (region, row)
        assert row["beyond"][1] < row["threat"], region
        for level in range(131):
            if fits(row["narrow"], level):
                assert fits(row["wide"], level)
    mainland = set(page.evaluate("[...mainland]"))
    assert mainland == set(areas) - {"N01", "N15"}
    for pattern in ("narrow", "wide"):
        results = page.evaluate("""p=>Array.from({length:131},(_,level)=>
            ids.map(id=>[id, opportunities(id,p,level)]))""", pattern)
        counts, walking = [], []
        for level, answer in enumerate(results):
            expected = {key: {"ordinary": fits(row[pattern], level) or ("revisit" in row and fits(row["revisit"], level)), "sheltered": fits(row["beyond"], level)}
                        for key, row in areas.items()}
            assert dict(answer) == expected
            count = sum(item["ordinary"] for item in expected.values())
            assert count > 0
            counts.append(count)
            walking.append(sum(expected[key]["ordinary"] for key in mainland))
            if level in (0, 6, 10, 30, 70, 120):
                print(pattern, level, [key for key, v in expected.items() if v["ordinary"]])
        print(pattern, "regions per level", sorted(Counter(counts).items()))
        print(pattern, "mainland", sorted(Counter(walking).items()))
        assert min(walking) >= 1
        if pattern == "wide":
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
    assert page.evaluate('state.level===10 && state.pattern==="wide"')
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
        assert page.locator(".episode").count() == (4 if key == "N04" else 3)
        assert page.locator("#content h2").inner_text() == page.evaluate("key=>regions[key].label", key)
    page.locator("#choose").select_option("all")
    page.locator('[data-level="6"]').click()
    page.locator('.tag.shelter[data-id="N08"]').wait_for()
    assert page.locator('.tag.shelter[data-id="N08"] b').inner_text() == "6–12"
    page.locator('[data-level="10"]').click()
    page.locator('.tag.match[data-id="N08"]').wait_for()
    page.locator("#narrow").click()
    page.locator('.tag.shelter[data-id="N08"]').click()
    page.locator("#barsView").click()
    page.locator("#graph").wait_for()
    page.locator("#level").press("ArrowRight")
    page.reload()
    assert page.evaluate('state.id==="N08" && state.level===11 && state.pattern==="narrow" && state.chart && state.roads')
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
