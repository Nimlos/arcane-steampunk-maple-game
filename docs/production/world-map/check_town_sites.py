"""Check town placements against the live shapes in the local region guide."""
from pathlib import Path
import math
import sys

from playwright.sync_api import sync_playwright

folder = Path(__file__).resolve().parent


def check(page, source):
    page.goto(source.as_uri())
    page.mouse.move(0, 0)
    sites = page.evaluate("Object.fromEntries(places)")
    towns = [key for key in sites if key.startswith("town-")]
    assert towns == [f"town-{n:02}" for n in range(1, 17)], towns
    assert len(sites) == 24 and sites["city-N02"]["point"] == [396, 470]
    assert page.locator("#status").text_content() == "Approved settlement spacing"
    assert page.evaluate("sites.B.pier") == [411, 485]
    assert page.evaluate("[painting.naturalWidth, painting.naturalHeight]") == [1536, 1024]
    for w, h in [(1440, 930), (1280, 720), (390, 844), (320, 620)]:
        page.set_viewport_size({"width": w, "height": h})
        page.evaluate("draw()")
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth"), w
        sheet = page.locator("#sheet").bounding_box()
        hits = page.locator(".pin:visible").evaluate_all("""pins => pins.map(pin => {
            const b = pin.getBoundingClientRect();
            const x = b.x + b.width / 2, y = b.y + b.height / 2;
            const hit = document.elementFromPoint(x, y)?.closest('.pin');
            return [pin.dataset.site, x, y, b.width / 2, hit?.dataset.site];
        })""")
        assert len(hits) == len(sites), w
        previous = {}
        for key, x, y, radius, hit in hits:
            assert hit == key, (w, key, hit)
            px, py = sites[key]["point"]
            assert abs((x - sheet["x"]) * 1536 / sheet["width"] - px) < .2, key
            assert abs((y - sheet["y"]) * 1024 / sheet["height"] - py) < .2, key
            for other, (ox, oy, size) in previous.items():
                assert math.hypot(x - ox, y - oy) >= radius + size, (w, key, other)
            previous[key] = x, y, radius

    # Check the copied source reference, then the actual curved SVG boundary.
    for key, site in sites.items():
        brief = page.evaluate("id => agentBrief(id)", key)
        assert "approved settlement spacing of 8 major cities and 16 smaller towns" in brief, key
        assert f"town-sites.html#{key}-near" in brief and site["region"] in brief
        assert str(tuple(site["point"])) in brief and site["test"] in brief, key
        if key in towns:
            assert site["sound"] in brief and "$audio-director" in brief, key
    page.goto((folder / "regions.html").as_uri())
    for key, site in sites.items():
        matches = page.evaluate("""p => [...shapes].filter(([id, shape]) =>
            shape.area.isPointInFill(new DOMPoint(...p))).map(([id]) => id)""", site["point"])
        assert matches == [site["region"]], (key, site["region"], matches)


if __name__ == "__main__":
    path = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else folder / "town-sites.html"
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(), path)
    print("All 24 markers, hit targets, region boundaries and brief references passed.")
