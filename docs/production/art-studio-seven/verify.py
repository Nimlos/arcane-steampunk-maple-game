"""Offline gallery smoke checks. Run after build.py with the project's venv."""
from pathlib import Path
import sys

from playwright.sync_api import sync_playwright


def verify(page):
    errors = []
    page.on("pageerror", lambda e: errors.append(str(e)))
    path = Path(sys.argv[1] if len(sys.argv) > 1 else "/tmp/art-studio-seven.html")
    page.goto(path.resolve().as_uri())
    page.wait_for_function("() => document.querySelector('iframe').contentWindow.ready !== undefined || document.querySelector('iframe').contentDocument.querySelector('canvas')")

    def current(index):
        page.wait_for_function("""n => {
          try {return document.querySelector('iframe').contentWindow.eval('ready && screenIndex===' + n)}
          catch {return false}
        }""", arg=index)
        frame = page.frames[1]
        frame.evaluate("document.fonts.ready.then(()=>true)")
        assert frame.evaluate("c.canvas.width===640 && c.canvas.height===360")
        return frame

    def open_tab(index):
        page.locator("#tabs button").nth(index).click()
        frame = current(index)
        page.click("#compare")
        assert page.locator("img").is_visible()
        page.click("#compare")
        return frame

    f = open_tab(0)
    assert f.evaluate("selected[0]=3;bagKey('y');ring===1")
    assert f.evaluate("change(1);togglePin();sortBag();pins.has(bags[1][0])")
    for t in range(2, 5):
        f.evaluate(f"change({t})")
    f = open_tab(1)
    f.click("#jobs6")
    for i in range(24):
        f.evaluate(f"choose({i})")
    f.evaluate("choose(0)")
    first = f.evaluate("cv.toDataURL()")
    page.wait_for_timeout(240)
    assert first != f.evaluate("cv.toDataURL()")
    f.evaluate("choose(1);bindings()")
    assert f.evaluate("mode==='bind'")
    f = open_tab(2)
    assert f.evaluate("openQuest(0);track();place(1);pins[1]===0")
    assert f.evaluate("ask();mode==='abandon'")
    assert f.evaluate("reset();page(2);scene();mode==='hud'")
    f = open_tab(3)
    f.check("#busy")
    f.uncheck("#effects")
    f.click("#timers")
    page.wait_for_timeout(150)
    assert f.evaluate("time>0")
    f.click("#timers")
    f.locator("canvas").focus()
    f.evaluate("window.focus()")
    page.keyboard.press("q")
    assert current(2).evaluate("tab===0 && sel[0]===1")
    f = open_tab(3)
    f.evaluate("window.focus()")
    page.keyboard.down("z")
    page.keyboard.down("x")
    assert f.evaluate("held===3")
    page.keyboard.up("z")
    page.keyboard.up("x")
    assert f.evaluate("held===0")
    f.locator("canvas").click(position={"x": 32, "y": 214})
    assert current(2).evaluate("tab===0 && sel[0]===3")
    f = open_tab(4)
    assert f.evaluate("zoom(0);zoom(1);pick(2);zoom(2);pick(2);action();area===3")
    assert f.evaluate("action();area===2")
    f = open_tab(5)
    assert f.evaluate("visit();mode==='lesson' && lesson[0]==='Willow Balm'")
    assert f.evaluate("learn();book[1].includes(catalogue[1][4])")
    for j in range(7):
        f.evaluate(f"change({j})")
    f = open_tab(6)
    assert f.evaluate("view();conceal();quiet()")
    assert f.evaluate("swap();!quiet()")
    assert f.evaluate("presence();quiet()")
    for j in range(5):
        f.evaluate(f"view();change({j});view()")
    assert not errors, errors
    print("All seven offline studies passed")


if __name__ == "__main__":
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        verify(browser.new_page(offline=True, viewport={"width": 1420, "height": 1120}))
        browser.close()
