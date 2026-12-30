import base64
import tempfile
import unittest
import wave
from io import BytesIO
from pathlib import Path
from unittest.mock import patch

import monsters
import review
import review_server
from artkit.context import ArtContext
from tests.helpers import REPO
from tests.test_gallery_check import _chromium


class MonsterLibraryTest(unittest.TestCase):
    def setUp(self):
        self.ctx = ArtContext.from_env(REPO)

    def test_selected_guide(self):
        names = {"pome-glintfin", "glintfin"}
        forms = monsters.package(self.ctx, only=names)["forms"]
        self.assertEqual({f["id"] for f in forms}, names)
        self.assertEqual({f["speciesId"] for f in forms}, {"glintfin"})
        with self.assertRaisesRegex(ValueError, "missing-glintfin"):
            monsters.package(self.ctx, only={"missing-glintfin"})

    def test_existing_clips_and_audio(self):
        forms = {f["id"]: f for f in monsters.package(self.ctx)["forms"]}
        ordinary = forms["dewclaw-ordinary"]
        self.assertEqual(0, ordinary["clips"]["patrol"]["left"]["sheet"])
        self.assertEqual(1, ordinary["clips"]["pursuit"]["right"]["sheet"])
        self.assertEqual(1, forms["dewclaw-tough"]["clips"]["patrol"]["left"]["sheet"])
        self.assertEqual({"hurt", "defeat", "patrol"}, set(ordinary["effects"]))
        self.assertEqual({"hover", "recoil"}, set(forms["lantern-moth"]["clips"]))
        self.assertFalse(forms["river-ram"]["effects"])

    def test_boughkeeper_motion_study(self):
        forms = monsters.package(self.ctx, only={"boughkeeper"})["forms"]
        keeper = next(f for f in forms if f["id"] == "boughkeeper")
        for action in ("idle", "patrol", "turn", "pursuit", "hurt", "defeat"):
            faces = keeper["clips"][action]
            self.assertEqual({"left", "right"}, set(faces))
            self.assertEqual(faces["left"]["ms"], faces["right"]["ms"])
        for gait, ms in (("patrol", 100), ("pursuit", 50)):
            self.assertEqual([ms] * 16, keeper["clips"][gait]["right"]["ms"])

    def test_crossing_attacks_and_cues(self):
        batch = monsters.package(self.ctx, only={"boughkeeper", "veilwing"})
        forms = {f["id"]: f for f in batch["forms"]}
        for name, attack, start, end in [("boughkeeper", "pruning_strike", 750, 1500),
                                         ("veilwing", "dive", 700, 1200)]:
            form = forms[name]
            self.assertTrue({"patrol", "pursuit", "hurt", "defeat", attack} <= form["effects"].keys())
            for action in ("idle", "patrol", "turn", "pursuit", "hurt", "defeat", attack):
                faces = form["clips"][action]
                self.assertEqual(faces["left"]["ms"], faces["right"]["ms"])
            attack_ms = form["clips"][attack]["right"]["ms"]
            self.assertEqual(start, sum(attack_ms[:9 if name == "boughkeeper" else 7]))
            self.assertEqual(end, sum(attack_ms))

    def test_crossing_library_sound_timing(self):
        batch = monsters.package(self.ctx, only={"boughkeeper", "veilwing"})
        forms = {f["id"]: f for f in batch["forms"]}

        def pcm(raw):
            with wave.open(BytesIO(raw)) as audio:
                self.assertEqual(audio.getparams()[:3], (1, 2, 44100))
                return audio.readframes(audio.getnframes())

        for name, cue, file in [("boughkeeper", "pruning_strike", "strike"),
                                ("veilwing", "dive", "dive")]:
            folder = REPO / "docs/production" / name / "weight"
            for action, take in [(cue, file), ("hurt", "hurt"), ("defeat", "defeat")]:
                raw = base64.b64decode(forms[name]["effects"][action])
                self.assertEqual(raw, (folder / f"{take}-1.wav").read_bytes())
                duration = sum(forms[name]["clips"][action]["right"]["ms"])
                self.assertLessEqual(len(pcm(raw)), 2 * round(44.1 * duration))

        folder = REPO / "docs/production/boughkeeper/weight"
        first, second = [pcm((folder / f"hook-{n}.wav").read_bytes()) for n in (1, 2)]
        for gait, ms in [("patrol", 800), ("pursuit", 400)]:
            gap = 2 * (44100 * ms // 1000) - len(first)
            actual = pcm(base64.b64decode(forms["boughkeeper"]["effects"][gait]))
            self.assertEqual(first + bytes(gap) + second, actual)

    def test_failed_build_preserves_export(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "library.html"
            path.write_text("last revision")
            records = monsters.monster_records.load(REPO)
            sounds = next(row["sounds"] for row in records if row["sounds"])
            sounds["missing"] = next(iter(sounds.values()))
            with patch.object(monsters.monster_records, "load", return_value=records), \
                    patch("sys.argv", ["review", "monsters", "--out", str(path)]):
                with self.assertRaisesRegex(ValueError, "unknown clip"):
                    review.main()
            self.assertEqual("last revision", path.read_text())

    def test_bad_portrait_adds_no_files(self):
        with tempfile.TemporaryDirectory() as temp:
            path = Path(temp) / "portrait.png"
            path.write_bytes(b"broken")
            files = {}
            with self.assertRaisesRegex(ValueError, "portrait.png: invalid PNG"):
                monsters.png(path, files)
            self.assertEqual({}, files)

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_desk_loads_original_portrait_on_demand(self):
        from playwright.sync_api import sync_playwright

        original = (REPO / "docs/art/targets/dewclaw-tough-v1.png").read_bytes()
        name = review.digest(original) + ".png"
        forms = [f for f in monsters.monster_records.load(REPO)
                 if f["id"] in {"dewclaw-ordinary", "dewclaw-tough"}]
        with patch.object(monsters.monster_records, "load", return_value=forms):
            row, files = review.monster_preview(self.ctx, "test")
        self.assertEqual(original, files[name])
        self.assertNotIn(base64.b64encode(original), files[row["file"]])
        with tempfile.TemporaryDirectory() as temp, sync_playwright() as pw:
            site = Path(temp)
            review.publish(site, [(row, files)])
            browser = pw.chromium.launch()
            tab = browser.new_page()
            tab.set_default_timeout(4000)
            requests = []
            tab.on("request", lambda request: requests.append(request.url))
            tab.route("**/*", lambda route: route.fulfill(
                path=review_server.resource(site, route.request.url.split(".test")[1])))
            base = "https://studio.test/files/"
            tab.goto(base + row["file"])
            tab.wait_for_selector(".card")
            self.assertNotIn(base + name, requests)
            tab.click("a[href='#profile/dewclaw-tough'].card")
            tab.wait_for_function("document.querySelector('#reference img')?.naturalWidth >= 1024")
            tab.select_option("#revision", "playtest")
            tab.wait_for_function("document.querySelector('#reference img')?.naturalWidth > 0")
            self.assertIn(base + name, requests)
            self.assertEqual(base + name, tab.get_attribute("#reference a", "href"))
            self.assertEqual("/#monster-library/dewclaw-tough", tab.get_attribute("#permanent", "href"))
            browser.close()

    @unittest.skipUnless(_chromium(), "needs Chromium")
    def test_studio(self):
        from playwright.sync_api import sync_playwright
        html = monsters.page(self.ctx)
        self.assertEqual(html, monsters.page(self.ctx))
        # Load the standalone export from disk. Passing every full-size painting
        # through a Playwright route serializes the whole library a second time.
        with tempfile.TemporaryDirectory() as temp, sync_playwright() as pw:
            library = Path(temp) / "library.html"
            library.write_text(html, encoding="utf-8")
            browser = pw.chromium.launch()
            p = browser.new_page(viewport={"width": 390, "height": 800}, offline=True)
            errors = []
            p.on("pageerror", lambda e: errors.append(str(e)))
            p.set_default_timeout(4000)
            p.goto(library.as_uri())
            p.wait_for_selector(".card")
            self.assertEqual(len(monsters.monster_records.load(REPO)), p.locator(".card").count())
            p.fill("#search", "dewclaw")
            p.click("#toggle")
            p.select_option("#rank", "Tough")
            p.fill("#low", "1")
            self.assertIn("No matches", p.inner_text("#cards"))
            p.click("#reset")
            p.select_option("#species", "Dewclaw")
            p.click("a[href='#profile/dewclaw-tough'].card")
            p.wait_for_selector("#facts")
            p.wait_for_function("document.querySelector('#reference img')?.naturalWidth > 0")
            self.assertTrue(p.get_attribute("#reference img", "src").startswith("data:image/png;base64,"))
            self.assertIn("Pipe", p.inner_text("#facts"))
            p.click("#inspect")
            p.select_option("#face", "right")
            p.click("#next")
            self.assertIn("2 / 8", p.inner_text("#frame"))
            p.select_option("#clip", "hurt")
            p.check("#sync")
            p.click("#play")
            p.wait_for_function("voice && voice.buffer.duration > 0 && !running")
            p.locator("#soundlist button").first.click()
            p.wait_for_function("buffers.size === 2")
            p.select_option("#choose", "lantern-moth")
            p.wait_for_function("document.querySelector('#clip').value === 'hover'")
            self.assertTrue(p.is_disabled("#face"))
            self.assertEqual(p.locator("#soundlist button").count(), 0)
            self.assertTrue(p.evaluate("document.querySelector('#arena canvas').getBoundingClientRect().right <= innerWidth"))
            p.select_option("#choose", "leaf-tailed-dormouse")
            p.wait_for_function("document.querySelector('#clip option[value=attack]')")
            p.select_option("#clip", "attack")
            self.assertEqual(p.locator("#strip button").count(), 12)
            p.select_option("#revision", "playtest")
            self.assertEqual(p.locator("#clip option[value=attack]").count(), 0)
            self.assertEqual(p.locator("#soundlist button").count(), 0)
            p.select_option("#revision", "study")
            self.assertEqual(p.locator("#clip option[value=attack]").count(), 1)
            p.click("a[href='#compare']")
            p.click("#all")
            p.get_by_label("River Ram", exact=True).check()
            p.get_by_label("Zoom", exact=True).select_option("1")
            p.get_by_text("Contact areas", exact=True).click()
            self.assertIn("River Ram", p.inner_text("#legend"))
            self.assertTrue(p.evaluate("document.body.scrollWidth <= innerWidth"))
            self.assertEqual("", p.inner_text("#error"))
            self.assertEqual([], errors)
            browser.close()
