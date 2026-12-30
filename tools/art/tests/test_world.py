import base64
import json
import unittest

from PIL import Image

import review
import review_server
import world
from tests.helpers import TempRepoCase
from tests.test_gallery_check import _chromium


class WorldTest(TempRepoCase):
    def test_project_locations_and_outlines(self):
        regions, places = world.atlas(review.ROOT)
        for r in regions:
            self.assertEqual(r["outline"][0], r["outline"][-1])
        for p in places:
            if "scene" in p:
                self.assertTrue((review.ROOT / "docs/art/scenes" / p["scene"] / "scene.json").is_file())
        with self.assertRaisesRegex(ValueError, "Open boundary"):
            world.outline("a", [{"regions": ["a"], "points": [[0, 0], [1, 1]]}])

    def test_private_concept(self):
        place = {"review": "grove"}
        world.add_review(place, [], self.tmp, None)
        self.assertNotIn("preview", place)
        bad = dict(slug="grove", file="../reviews.json", cover="a"*64 + ".png")
        with self.assertRaisesRegex(ValueError, "Invalid review"):
            world.add_review(place, [bad], self.tmp, None)

    def test_walkthrough_is_optional_and_local(self):
        place = {"walkthrough": "trail"}
        world.add_walkthrough(place, [], self.tmp)
        self.assertNotIn("tour", place)
        with self.assertRaisesRegex(ValueError, "Invalid walkthrough"):
            world.add_walkthrough(place, [dict(slug="trail", file="../index.html")], self.tmp)

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_world_export_and_desk(self):
        from playwright.sync_api import sync_playwright

        def write(path, data):
            file = self.tmp / path
            file.parent.mkdir(parents=True, exist_ok=True)
            file.write_text(json.dumps(data))

        def png(path, colour):
            file = self.tmp / path
            file.parent.mkdir(parents=True, exist_ok=True)
            Image.new("RGB", (4, 4), colour).save(file)
            return file.read_bytes()

        site = self.tmp / "public"
        cover = png("docs/production/world-map/continent-01.png", "blue")
        concept = png("docs/art/studies/map-continent/continent.png", "red")
        path = "docs/art/scenes/test/box.png"
        png(path, "green")
        write("data/world/continent.json", dict(
            regions=[dict(id="N01", label="Wood", anchor=[200, 200], sites=[], detail="Forest")],
            edges=[dict(regions=["N01"], points=[[0, 0], [500, 0], [500, 500], [0, 0]])]))
        write("docs/production/world-map/art.json", [
            dict(id="grove", title="Grove", region="N01", kind="Hunt", review="grove"),
            dict(id="hut", title="Hut", region="N01", kind="Town", scene="test", walkthrough="hut-tour")])
        write("docs/art/scenes/test/scene.json", dict(
            version=1, title="Hut", width=4, height=4, cameraStops=[0, 2],
            layers=[dict(id="box", image=path, x=0, y=0)]))

        def publish(slug, data, files):
            row, blobs = review.prepare(slug, slug, "Studio", "Inspect", "Art", None,
                                        "a"*40, data, ".html", cover)
            blobs.update(files)
            return review.publish(site, [(row, blobs)])[0]

        publish("grove", b'<img id="scene" src="data:image/png;base64,' +
                base64.b64encode(concept) + b'">', {})
        publish("world-art", b"<html>Old map</html>", {})
        tour = publish("hut-tour", b"<html>Walk</html>", {})
        html, _, files = world.build(self.tmp, site)
        latest = publish("world-art", html, files)
        desk = "https://studio.test/"
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            tab = browser.new_page(viewport={"width": 390, "height": 844})
            tab.set_default_timeout(4000)
            tab.route("**/*", lambda route: route.fulfill(
                path=review_server.resource(site, route.request.url.split(".test")[1])))
            tab.goto(desk + "#world/grove")
            tab.wait_for_url(desk + "files/" + latest["file"] + "#grove")
            self.assertEqual(tab.get_attribute("#concept img", "src"), review.digest(concept)+".png")
            self.assertEqual(tab.inner_text("#status"), "Pending")
            tab.click('a[href="#"]')
            tab.click("#pixel")
            tab.click(".pin")
            tab.wait_for_selector("#description")
            tab.fill("#search", "hut")
            self.assertEqual(tab.locator(".card").count(), 1)
            tab.click('.card[href="#hut"]')
            self.assertEqual(tab.get_attribute("#camera a.button", "href"), tour["file"])
            before = tab.get_attribute("#frame img", "src")
            tab.click('[aria-label="Next view"]')
            self.assertNotEqual(before, tab.get_attribute("#frame img", "src"))
            self.assertTrue(tab.evaluate("document.body.scrollWidth <= innerWidth"))
            browser.close()
