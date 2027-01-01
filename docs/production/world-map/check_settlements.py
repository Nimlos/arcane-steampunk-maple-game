"""Check the settlement review against the connected game and exercise its controls."""
import json
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright

folder = Path(__file__).resolve().parent


def check(page, source):
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto(source)
    world = json.loads((folder.parents[2] / "data/world/routes.json").read_text())
    places = {r["code"]: r for r in world["rooms"] if r["kind"] in ("City", "Town")}
    assert len(places) == 24
    assert page.locator(".entry").count() == len(places)
    assert page.locator("img").evaluate("img => img.naturalWidth") == 1536
    records = page.evaluate("Object.fromEntries(settlements)")
    assert records.keys() == places.keys()
    for key, room in places.items():
        assert records[key]["point"] == room["point"]
        assert records[key]["region"] == room["region"]

    # Collapse the road and ferry rooms. The two forest trails share endpoints.
    codes = {room["id"]: key for key, room in places.items()}
    adj = {}
    for a, b in world["links"]:
        adj.setdefault(a, set()).add(b)
        adj.setdefault(b, set()).add(a)
    links = set()
    for room in world["rooms"]:
        if room["kind"] in ("Road", "Ferry") and adj[room["id"]] <= codes.keys():
            links.add(frozenset(codes[k] for k in adj[room["id"]]))
    for trail in (["n08-h1", "n08-d1", "n08-h2"], ["n08-h4", "n08-d2", "fern-pools"]):
        steps = ["town-09", *trail, "town-10"]
        assert all(b in adj[a] for a, b in zip(steps, steps[1:]))
    links.add(frozenset(("09", "10")))
    assert links == {frozenset(pair) for pair in page.evaluate("edges.map(e=>[e.a,e.b])")}

    homes = {
        "Vanguard": "N03", "Machinist": "N07", "Marksman": "08",
        "Shadowblade": "N13", "Aethermancer": "11",
    }
    for width, height in [(1440, 930), (390, 844), (320, 620)]:
        page.set_viewport_size({"width": width, "height": height})
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
        for key in places:
            page.locator(f'.pin[href="#{key}"]').click(timeout=2500)
            page.wait_for_function("key=>panel.querySelector('h2').textContent===names[key]", arg=key)
            assert "undefined" not in page.locator("aside").inner_text()
            path = page.locator(".route a").evaluate_all("aa=>aa.map(a=>a.hash.slice(1))")
            if key != "N02":
                assert path[0] == "N02" and path[-1] == key
                assert all(frozenset(pair) in links for pair in zip(path, path[1:]))
        paths = set()
        for job, home in homes.items():
            page.get_by_role("link", name=job, exact=True).click()
            page.wait_for_function(
                "job=>panel.querySelector('.inset small')?.textContent.includes(job)", arg=job
            )
            assert page.url.endswith("#" + home)
            assert page.evaluate("opportunities(settlements.get(location.hash.slice(1)).region,30).ordinary")
            training = page.locator(".inset").first.inner_text()
            assert "Advance here at 30 and again at 70" in training
            assert "At 120, take your next trial in the frontier" in training
            page.locator(".inset summary").click()
            names = page.locator(".inset details b").all_text_contents()
            assert len(names) == 3
            paths.update(names)
        assert len(paths) == 15
        page.locator("#zoom").click()
        assert page.evaluate("map.clientWidth > map.parentElement.clientWidth")
        page.locator("#zoom").click()
        page.locator(".back").click()
        page.locator(".entry").first.wait_for()
    assert not errors, errors


if __name__ == "__main__":
    path = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else folder / "settlements.html"
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(), path.as_uri())
    print("All 24 sites, settlement links and five job journeys passed.")
