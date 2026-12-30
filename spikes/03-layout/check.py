"""Cross-check every route against Go, then exercise the study in Chromium."""

import argparse
import json
from pathlib import Path
import subprocess
import tempfile

from playwright.sync_api import sync_playwright


HERE = Path(__file__).resolve().parent


def wait_until(page, condition):
    # The private desk disallows the deferred eval in wait_for_function.
    # Run a single frame callback through Playwright for each observation.
    assert page.evaluate("""() => new Promise(resolve => {
        const deadline = performance.now() + 3000
        function observe() {
            if (""" + condition + """) resolve(true)
            else if (performance.now() > deadline) resolve(false)
            else requestAnimationFrame(observe)
        }
        observe()
    })"""), condition


def check(page, url, expected, captures):
    errors = []
    page.on("pageerror", lambda exc: errors.append(str(exc)))
    page.goto(url)
    page.wait_for_selector("#grounds button")
    actual = page.evaluate("""() => Object.fromEntries(rooms.map(r=>[
        r.id, r.runs.map(route=>replay(r,route).map(p=>[
            p.x*256,p.y*256,p.vy*256,Number(p.on),p.hits,p.safe,p.shove,
            ...p.mobs.flatMap(m=>[m.x*256,m.dir,m.pause]), Number(p.found)
        ]))
    ]))""")
    assert actual.keys() == expected.keys()
    total = 0
    for name, routes in expected.items():
        assert len(actual[name]) == len(routes)
        for i, trace in enumerate(routes):
            got = actual[name][i]
            assert len(got) == len(trace)
            for n, row in enumerate(trace):
                assert row == got[n], (name, i, n, row, got[n])
            total += len(trace)
    print(f"Matched {total} frames on {sum(map(len, expected.values()))} routes")
    for i, name in enumerate(("reedbank", "splitwater", "stillbend")):
        page.locator("#grounds button").nth(i).click()
        assert page.url.endswith("#"+name)
        if captures:
            page.screenshot(path=captures / (name+".png"), full_page=True)
        for index in range(len(expected[name])):
            page.select_option("#run", str(index))
            page.locator("#marks button").first.click()
            assert page.evaluate("demo && !running && tick>0 && tick<frames.length")
            page.click("#reset")
            page.click("#step")
            assert page.evaluate("tick===1 && demo && !running")
            page.locator("#scrubber").press("End")
            assert page.evaluate("tick===frames.length-1 && !running")
            if name == "reedbank":
                assert page.evaluate("player.hits") == expected[name][index][-1][4]
                page.locator("#compare button").last.click()
                assert page.evaluate("tick===frames.length-1")
                assert page.evaluate("player.hits") == expected["early"][index][-1][4]
                page.locator("#compare button").first.click()
        page.click("#reset")
        page.click("#watch")
        wait_until(page, "tick>=3 && running")
        page.keyboard.press("p")
        assert page.evaluate("demo && !running")
        page.click("#takeover")
        assert page.evaluate("!demo && running")
        page.keyboard.press("r")
        assert page.evaluate("!demo && !running && player.t===0")
    page.click("#showMap")
    assert page.locator("#overview").is_hidden()
    page.click("#showLanes")
    assert page.evaluate("lanes")
    page.click("#showMap")
    page.click("#blind")
    assert page.url.endswith("#stillbend-blind")
    page.reload()
    for control in ("#overview", "#replays", "#showMap", "#showLanes", "#guide"):
        assert page.locator(control).is_hidden(), control
    assert page.evaluate("room.id==='stillbend' && !running && !lanes")
    page.click("#blind")
    assert page.locator("#guide").is_visible()
    page.select_option("#start", "0")
    page.locator("#field").focus()
    page.keyboard.down("ArrowLeft")
    wait_until(page, "player.x<=76")
    page.keyboard.up("ArrowLeft")
    page.keyboard.press("ArrowUp")
    assert page.evaluate("ended && !running")
    page.keyboard.press("r")
    page.keyboard.press("Space")
    wait_until(page, "player.y<270")
    page.keyboard.press("r")
    page.set_viewport_size({"width": 1280, "height": 720})
    for i in range(3):
        page.locator("#grounds button").nth(i).click()
        assert page.evaluate("document.querySelector('.status').getBoundingClientRect().bottom<=innerHeight")
    page.set_viewport_size({"width": 375, "height": 812})
    for i in range(3):
        page.locator("#grounds button").nth(i).click()
        assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")
    button = page.locator('[data-key="right"]')
    button.scroll_into_view_if_needed()
    rect = button.bounding_box()
    press = {"x": rect["x"] + rect["width"]/2, "y": rect["y"] + rect["height"]/2}
    client = page.context.new_cdp_session(page)
    client.send("Input.dispatchTouchEvent", {"type": "touchStart", "touchPoints": [press]})
    wait_until(page, "player.x>120")
    client.send("Input.dispatchTouchEvent", {"type": "touchEnd", "touchPoints": []})
    wait_until(page, "!down('right')")
    page.locator('[data-key="jump"]').tap()
    wait_until(page, "player.y<270")
    page.keyboard.press("r")
    if captures:
        page.screenshot(path=captures / "mobile.png", full_page=True)
    assert not errors, errors
    print("Controls and narrow view passed")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--url", default=(HERE / "walk.html").as_uri())
    parser.add_argument("--captures", type=Path)
    args = parser.parse_args()
    if args.captures:
        args.captures.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as work:
        trace = Path(work) / "trace.json"
        subprocess.run(
            ["go", "test", "-count=1", "-run", "^TestWalks$", ".", "-layout-trace", str(trace)],
            cwd=HERE, check=True,
        )
        expected = json.loads(trace.read_text())
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(viewport={"width": 1440, "height": 930}, has_touch=True)
        check(page, args.url, expected, args.captures)
        browser.close()


if __name__ == "__main__":
    main()
