"""Verify the assembled SVG, fit, downloads and scene controls in Chromium."""
import argparse
from pathlib import Path

from playwright.sync_api import sync_playwright

from assemble import PARTS, compose


def check(dest, url):
    svg, parts = compose()
    assert svg == (dest / "traveller.svg").read_text()
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        page = browser.new_page(viewport={"width": 1220, "height": 850})
        errors = []
        page.on("pageerror", lambda e: errors.append(str(e)))
        page.on("console", lambda m: errors.append(m.text) if m.type == "error" else None)
        page.goto(url or (dest / "index.html").as_uri())
        page.wait_for_selector("body[data-ready]")
        page.screenshot(path=dest / "sheet.png", full_page=True)
        for part in [*PARTS, "all"]:
            page.locator("#" + part).click()
            src = svg if part == "all" else parts[part]
            with page.expect_download() as dl:
                page.locator("#save").click()
            assert dl.value.path().read_bytes() == src.encode()
            page.locator("#stage").screenshot(path=dest / f"card-{part}.png")

        # Measure actual alpha coverage in the SVG at master and game scale.
        bounds = page.evaluate("""async () => {
          const image = new Image();
          image.src = source('all');
          await image.decode();
          return [640,64].map(side => {
            const c = document.createElement('canvas');
            c.width=c.height=side;
            const ctx=c.getContext('2d');
            ctx.imageSmoothingQuality='high';
            ctx.drawImage(image, 0, 0, side, side);
            const bytes=ctx.getImageData(0,0,side,side).data;
            let top=side, bottom=0;
            for(let i=3;i<bytes.length;i+=4){
              // Include antialias fringe in the master. At 1x check half coverage.
              if(bytes[i] >= (side===640 ? 1 : 128)) {
                const y = Math.floor(i/(4*side));
                top=Math.min(y,top);
                bottom=Math.max(y+1,bottom);
              }
            }
            return [top,bottom];
          });
        }""")
        print("Crown and sole bounds", bounds)
        assert bounds[0][1] == 560 and bounds[1][1] == 56
        page.locator("#tone").click()
        page.locator("#stage").screenshot(path=dest / "night.png")
        for place in ("orchard", "sluice"):
            page.locator("#ground").select_option(place)
            for version in ("old", "new"):
                page.locator("#" + version).click()
                page.evaluate("Promise.all([el('field').decode(),el('scene').decode()])")
                player = page.locator("#field").bounding_box()
                scene = page.locator("#scene").bounding_box()
                assert player["width"] == player["height"] == 64
                assert abs(player["y"] - scene["y"] - 200) < 0.1
                page.locator("#location").screenshot(path=dest / f"{place}-{version}.png")
        page.set_viewport_size({"width": 390, "height": 844})
        page.screenshot(path=dest / "phone.png", full_page=True)
        assert page.evaluate("document.documentElement.scrollWidth") == 390
        assert not errors, errors
        browser.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path)
    parser.add_argument("--url")
    args = parser.parse_args()
    check(args.out.resolve(), args.url)
    print("Traveller checks passed")
