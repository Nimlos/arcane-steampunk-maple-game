"""Check an offline copy of the eight-city review at game and phone sizes."""
import hashlib
from pathlib import Path
import sys

from playwright.sync_api import expect, sync_playwright

from cities import records


def verify_download(button, record):
    with button.page.expect_download() as save:
        button.click()
    revision = record["review"]
    assert save.value.suggested_filename == revision + ".png"
    assert hashlib.sha256(save.value.path().read_bytes()).hexdigest() == record["sha256"]


def fits(page):
    assert page.evaluate("document.documentElement.scrollWidth <= innerWidth")


def check_print(page, cities):
    """Printing from a single painting should still include the complete set."""
    page.set_viewport_size({"width": 1123, "height": 794})
    page.locator(".card").first.click()
    expect(page.locator("#detail")).to_be_visible()
    page.emulate_media(media="print")
    expect(page.locator("#detail")).to_be_hidden()
    for i, city in enumerate(cities):
        card = page.locator(".card").nth(i)
        expect(card).to_be_visible()
        expect(card.locator(".plate strong")).to_have_text(city["name"])
        expect(card.locator(".ending span")).to_have_text(city["corner"])
        assert card.evaluate("e => e.scrollHeight <= e.clientHeight")
    page.emulate_media(media="screen")


def check(page, source):
    cities = records()
    paintings = [p for c in cities for p in ([c, c["first"]] if "first" in c else [c])]
    assert len({c["id"] for c in cities}) == len({c["feeling"] for c in cities}) == 8
    assert len({p["sha256"] for p in paintings}) == len(paintings)
    errors = []
    page.on("pageerror", lambda error: errors.append(str(error)))
    page.goto(source)
    find = page.locator
    expect(find(".card")).to_have_count(8)
    page.evaluate("Promise.all(Array.from(document.images).filter(i=>i.src).map(i=>i.decode()))")
    for width, height in [(1440, 930), (390, 844), (320, 620)]:
        page.set_viewport_size({"width": width, "height": height})
        find("#notes").click()
        expect(find(".card p").first).to_be_hidden()
        find(".card").first.click()
        expect(find("#detail")).to_be_visible()
        expect(find("#name")).to_have_text(cities[0]["name"])
        expect(find("aside")).to_be_hidden()
        page.keyboard.press("ArrowRight")
        expect(find("#name")).to_have_text(cities[1]["name"])
        expect(find("aside")).to_be_hidden()
        find("#notes").click()
        page.keyboard.press("ArrowLeft")
        for i, city in enumerate(cities):
            expect(find("#name")).to_have_text(city["name"])
            find("#scene").evaluate("img=>img.decode()")
            expect(find("#scene")).to_have_attribute("alt", city["alt"])
            for key in ["feeling", "life", "aim", "note", "ask", "corner", "sound"]:
                expect(find("#" + key)).to_have_text(city[key])
            fits(page)
            if width == 1440:
                verify_download(find("#save"), city)
            find("#native").click()
            box = find("#scene").bounding_box()
            assert box["width"] <= 640 and abs(box["height"] - box["width"] * 9 / 16) < 1
            if width == 1440:
                assert box["width"] == 640
            assert find("#pair").is_visible() == ("first" in city)
            if "first" in city:
                find("#pair").click()
                find("#first img").evaluate("img=>img.decode()")
                expect(find("#first")).to_be_visible()
                expect(find("#first img")).to_have_attribute("alt", city["first"]["alt"])
                if width == 1440:
                    verify_download(find("#saveFirst"), city["first"])
                fits(page)
            find("#compare").click()
            find("#plaza img").evaluate("img=>img.decode()")
            expect(find("#plaza")).to_be_visible()
            expect(find("#first")).to_be_hidden()
            fits(page)
            find("#compare").click()
            if i + 1 < len(cities):
                find("#next").click()
        page.keyboard.press("ArrowRight")
        expect(find("#name")).to_have_text(cities[0]["name"])
        page.keyboard.press("ArrowLeft")
        expect(find("#name")).to_have_text(cities[-1]["name"])
        page.keyboard.press("Escape")
        find("#grid").wait_for()
        fits(page)
    check_print(page, cities)
    assert not errors, errors
    print(f"Checked eight cities, {len(paintings)} downloads, hidden notes, comparisons and print.")


if __name__ == "__main__":
    with sync_playwright() as pw:
        with pw.chromium.launch() as browser:
            check(browser.new_page(offline=True), Path(sys.argv[1]).resolve().as_uri())
