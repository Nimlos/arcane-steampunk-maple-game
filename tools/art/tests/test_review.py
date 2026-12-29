import json
import tempfile
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

import review
import review_server
from tests.helpers import GEAR, make_repo
from tests.test_gallery_check import _chromium


class ReviewTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.site = self.root / "public"
        self.png = self.root / "test.png"
        Image.new("RGB", (16, 8), "blue").save(self.png)

    def entry(self, slug="pier", title="East pier", issue=163):
        data = review.read_file(self.png)
        return review.prepare(slug, title, "Mira", "Check the edge", "Scene", issue,
                              "a" * 40, data, ".png", data)

    def rows(self):
        return json.loads((self.site / "reviews.json").read_text())

    def test_revision_and_decision_are_pinned(self):
        entry = self.entry()
        first, = review.publish(self.site, [entry], "owner")
        review.publish(self.site, change=(first["id"], "approved"))
        repeated, = review.publish(self.site, [entry], "owner")
        self.assertEqual(repeated["stage"], "approved")
        Image.new("RGB", (16, 8), "red").save(self.png)
        second, = review.publish(self.site, [self.entry()], "director")
        self.assertEqual(second["id"], "pier.2")
        self.assertNotEqual(first["file"], second["file"])
        self.assertEqual((self.site / "files" / first["file"]).read_bytes(), entry[1][first["file"]])
        with self.assertRaisesRegex(ValueError, "superseded"):
            review.publish(self.site, change=(first["id"], "changes"))
        self.assertEqual([r["stage"] for r in self.rows()], ["approved", "director"])

    def test_concurrent_publications_do_not_drop_entries(self):
        with ThreadPoolExecutor(4) as pool:
            list(pool.map(lambda i: review.publish(self.site, [self.entry(f"x-{i}")]), range(8)))
        self.assertEqual(len(self.rows()), 8)

    def test_invalid_inputs_leave_index_intact(self):
        review.publish(self.site, [self.entry()])
        before = self.rows()
        with self.assertRaisesRegex(ValueError, "same issue"):
            review.publish(self.site, [self.entry(issue=11)])
        linked = self.root / "linked.png"
        linked.symlink_to(self.png)
        with self.assertRaisesRegex(ValueError, "unlinked"):
            review.read_file(linked)
        for slug in ("../leak", "bad/#tab", "UPPER"):
            with self.assertRaisesRegex(ValueError, "slug"):
                self.entry(slug)
        self.png.write_bytes(b"bad")
        with self.assertRaises(OSError):
            self.entry()
        self.assertEqual(before, self.rows())

    def test_server_only_exposes_named_exports(self):
        row, = review.publish(self.site, [self.entry()])
        for name in ("/", "/reviews.json?refresh", "/files/" + row["file"]):
            self.assertTrue(review_server.resource(self.site, name).is_file())
        linked = self.site / "files" / ("a" * 64 + ".png")
        linked.symlink_to(self.png)
        for name in ("/.lock", "/../test.png", "/files/", "/files/../reviews.json",
                     "/files/" + linked.name, "/files/%2e%2e/test.png", "/.git/config"):
            self.assertIsNone(review_server.resource(self.site, name))

    def test_library_keeps_timing_and_first_frame(self):
        ctx = make_repo(self.root)
        folder = self.root / "docs/art/studies/test"
        folder.mkdir(parents=True)
        (folder / "test.png").write_bytes(self.png.read_bytes())
        (folder / "test.lua").write_text(GEAR)
        entry, = review.library(ctx, "b" * 40)
        row, = review.publish(self.site, [entry])
        self.assertIn('"ms": [', (self.site / "files" / row["file"]).read_text())
        with Image.open(self.site / "files" / row["cover"]) as thumb:
            self.assertEqual(thumb.size, (8, 8))

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_monster_library_permalinks(self):
        from playwright.sync_api import sync_playwright

        def publish(title, slug="monster-library"):
            entry = review.prepare(slug, title, "Studio", "Inspect", "Catalogue",
                                   None, "a" * 40, f"<html>{title}</html>".encode(), ".html",
                                   self.png.read_bytes())
            return review.publish(self.site, [entry])[0]

        first = publish("First")
        latest = publish("Latest")
        publish("Study only", "glasswater-monster-library")
        desk = "https://studio.test/"
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            page = browser.new_page()
            page.set_default_timeout(4000)
            page.route("**/*", lambda route: route.fulfill(
                path=review_server.resource(self.site, route.request.url.split(".test")[1])))
            page.goto(desk + "#monster-library.1")
            page.wait_for_selector("#detail")
            self.assertEqual(page.get_attribute("#launch", "href"), "files/" + first["file"])
            for slug, fragment in [("", ""), ("/dewclaw-tough", "#profile/dewclaw-tough")]:
                page.goto(desk + "#monster-library" + slug)
                page.wait_for_url(desk + "files/" + latest["file"] + fragment)
            page.goto(desk + "#monster-library/../bad")
            page.wait_for_selector("#failure")
            self.assertIn("unavailable", page.inner_text("#failure"))
            rows = self.rows()
            for row in rows:
                if row["slug"] == "monster-library":
                    row["file"] = "../invalid.html"
            (self.site / "reviews.json").write_text(json.dumps(rows))
            page.goto(desk + "?reload#monster-library")
            page.wait_for_selector("#failure")
            self.assertIn("unavailable", page.inner_text("#failure"))
            browser.close()

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_review_desk(self):
        from playwright.sync_api import sync_playwright
        review.publish(self.site, [self.entry()], "director")
        review.publish(self.site, [self.entry(title="Pier <test>")], "owner")
        review.publish(self.site, [self.entry("arch", "Arch", 171)])
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            page = browser.new_page()
            page.set_default_timeout(4000)
            page.route("**/*", lambda route: route.fulfill(
                path=review_server.resource(self.site, route.request.url.split(".test")[1])))
            page.goto("https://studio.test/")
            page.click("a[href='#pier.2']")
            page.wait_for_selector("#detail")
            self.assertEqual(page.inner_text("#title"), "Pier <test>")
            page.fill("#notes", "Frame 7")
            page.click("#versions a[href='#pier.1']")
            page.wait_for_selector("#versions a[href='#pier.1'][aria-current=true]")
            self.assertIn("Previous revision", page.text_content("#status"))
            page.click("#versions a[href='#pier.2']")
            page.wait_for_selector("#versions a[href='#pier.2'][aria-current=true]")
            self.assertEqual(page.input_value("#notes"), "Frame 7")
            page.click("#back")
            page.wait_for_selector("#detail", state="hidden")
            page.fill("#search", "#171 Mira")
            self.assertEqual(page.locator(".card h3").all_text_contents(), ["Arch"])
            page.select_option("#stage", "owner")
            self.assertEqual(page.locator(".card").count(), 0)
            page.click("#clear")
            page.click("#nav button:last-child")
            self.assertEqual(page.locator(".card h3").all_text_contents(), ["East pier"])
            browser.close()
