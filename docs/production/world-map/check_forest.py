"""Verify the N08 density study against the original atlas and town records."""
from collections import Counter
import math
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright

folder = Path(__file__).resolve().parent


def check_pins(page, records, keys):
    sheet = page.locator("#painting").bounding_box()
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    pins = page.locator(".pin:visible").evaluate_all("""pins => pins.map(pin => {
        const b = pin.getBoundingClientRect();
        const x = b.x + b.width / 2, y = b.y + b.height / 2;
        const hit = document.elementFromPoint(x, y)?.closest('.pin');
        return [pin.id.slice(4), x, y, b.width / 2, hit?.id];
    })""")
    assert {pin[0] for pin in pins} == keys
    previous = {}
    for key, x, y, radius, hit in pins:
        assert hit == "pin-" + key, (key, hit, page.viewport_size)
        px, py = records[key]["point"]
        assert abs((x - sheet["x"]) * 1536 / sheet["width"] - px) < .2, key
        assert abs((y - sheet["y"]) * 1024 / sheet["height"] - py) < .2, key
        for other, (ox, oy, size) in previous.items():
            assert math.hypot(x - ox, y - oy) >= radius + size, (key, other)
        previous[key] = x, y, radius


def check(page, source):
    page.goto(source.as_uri())
    page.mouse.move(0, 0)
    page.set_default_timeout(4000)
    records = page.evaluate("sites")
    assert page.evaluate("state.plan") == "b"
    assert page.evaluate("[$('continent').naturalWidth,$('continent').naturalHeight]") == [1536, 1024]
    assert records["T09"]["point"] == [527, 300] and records["T10"]["point"] == [547, 504]
    assert len({tuple(site["point"]) for site in records.values()}) == len(records) == 16
    boundary = page.evaluate("regionPath")
    prior = set()
    for i, plan in enumerate("abc"):
        page.locator("#option-" + plan).click()
        page.wait_for_function("plan=>state.plan===plan && !state.id", arg=plan)
        keys = set(page.evaluate("places(state.plan)"))
        assert prior < keys
        assert Counter(k[0] for k in keys) == dict(H=3 + 2*i, D=1+i, S=1+i, F=1, T=2)
        assert page.locator("h2").first.inner_text() == f"{6 + 4*i} wild places"
        prior = keys
        for width, height in [(1440, 930), (1280, 720), (901, 531), (390, 844), (320, 620)]:
            page.set_viewport_size({"width": width, "height": height})
            page.evaluate("window.scrollTo(0,0); fit($('field'))")
            check_pins(page, records, keys)
        page.set_viewport_size({"width": 1440, "height": 930})
        page.evaluate("fit($('field'))")
        for key in sorted(keys):
            page.locator("#pin-" + key).click()
            page.wait_for_function("k=>state.id===k", arg=key)
            site = records[key]
            assert page.locator("#content h2").inner_text() == site["title"]
            text = page.evaluate("brief()")
            assert f"N08/{plan.upper()}/{key}" in text
            assert f"forest.html#{plan}-{key.lower()}" in text
            assert "two independent crossings" in text
            assert "$audio-director" in text and "waterfall-forest/brief.md" in text
            assert all(site[k] in text for k in ("view", "play", "test", "sound"))
        page.locator("#view-first").click()
        page.wait_for_function("state.view==='first'")
        check_pins(page, records, {"T09", "T10"})
        page.locator("#pin-T09").click()
        page.wait_for_function("state.id==='T09'")
        check_pins(page, records, {"T09", "T10"})
        page.locator("#view-terrain").click()
        page.wait_for_function("state.view==='terrain'")
        assert not page.locator(".pin:visible, #painting .border:visible").count()
        page.locator("#view-all").click()
        page.wait_for_function("state.view==='all' && !state.id")

    # The studio can walk either way. No trail belongs on the fresh chart.
    for width, height in [(1440, 930), (390, 844)]:
        page.set_viewport_size({"width": width, "height": height})
        page.goto(source.as_uri() + "#b-fork")
        for crossing in ("fork", "mist"):
            page.locator(f'.choice [href="#b-{crossing}"]').click()
            page.wait_for_function("key=>state.crossing===key", arg=crossing)
            page.evaluate("window.scrollTo(0,0); fit($('field'))")
            check_pins(page, records, set(page.evaluate('places("b")')))
            heading = page.locator("#content .eyebrow").first.inner_text().lower()
            assert ("approved crossings" in heading) == (crossing == "fork")
            paths = page.locator(".trails .thread")
            assert paths.count() == (5 if crossing == "fork" else 6)
            outside = paths.evaluate_all("""paths => {
                const border = document.querySelector('#painting .line');
                return paths.flatMap(path => {
                    const points = [];
                    for(let i=0; i<=path.getTotalLength(); i++){
                        const p = path.getPointAtLength(i);
                        if(!border.isPointInFill(p))points.push([p.x,p.y]);
                    }
                    return points;
                });
            }""")
            assert not outside, (crossing, outside[:3])
            walks = page.locator(".walk strong")
            downhill = [line.split(" · ")[1].split(" → ") for line in walks.all_text_contents()]
            assert downhill[0] == ["09", "H1", "D1", "H2", "10"]
            assert downhill[1] == ["09", "H4", "D2" if crossing == "fork" else "D1", "H3", "10"]
            page.get_by_text("Walk back", exact=True).click()
            page.wait_for_function("state.uphill")
            assert [line.split(" · ")[1].split(" → ") for line in walks.all_text_contents()] == [
                route[::-1] for route in downhill
            ]
            page.get_by_text("Walk back", exact=True).click()
            page.wait_for_function("!state.uphill")
        page.locator("#view-first").click()
        page.wait_for_function("state.view==='first'")
        assert not page.locator(".trails").count()
        page.evaluate("window.scrollTo(0,0); fit($('field'))")
        check_pins(page, records, {"T09", "T10"})

    page.goto((folder / "regions.html").as_uri())
    assert boundary == page.evaluate("outline('N08')")
    for key, site in records.items():
        matches = page.evaluate("""p => [...shapes].filter(([id, shape]) =>
            shape.area.isPointInFill(new DOMPoint(...p))).map(([id]) => id)""", site["point"])
        assert matches == ["N08"], (key, matches)


if __name__ == "__main__":
    path = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else folder / "forest.html"
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(), path)
    print("All three plans, site briefs, first visits, hit targets and region checks passed.")
