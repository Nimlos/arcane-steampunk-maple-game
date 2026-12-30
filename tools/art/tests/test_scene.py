import json
import unittest
from unittest.mock import patch

from PIL import Image

import scene
from scene_motion import schedule
from inspect_scene import hud
from tests.helpers import TempRepoCase
from tests.test_gallery_check import _chromium


class SceneTest(TempRepoCase):
    def setUp(self):
        super().setUp()
        folder = self.tmp / "docs/art/scenes/test"
        folder.mkdir(parents=True)
        self.path = folder / "scene.json"
        self.layers = []
        for name, colour in (("sky", "blue"), ("box", "red")):
            image = folder / (name + ".png")
            Image.new("RGBA", (4, 4), colour).save(image)
            self.layers.append(dict(id=name, image=image.relative_to(self.tmp).as_posix(), x=0, y=0))
        self.definition = dict(version=1, title="Harbour", width=4, height=4, layers=self.layers)

    def pack(self):
        self.path.write_text(json.dumps(self.definition))
        return scene.pack(self.tmp, self.path)

    def test_layer_motion_requires_an_ordered_closed_loop(self):
        motion = dict(periodMs=100, keys=[[0, 0, 0, 100], [50, 2, -2, 0]])
        self.layers[1]["motion"] = motion
        self.assertIn(("stop", 0, 50), schedule(self.pack()))
        for change in (dict(periodMs=0), dict(offsetMs=-1), dict(extra=1),
                       dict(keys=[]), dict(keys=[[0, 0, 0, 100]])):
            self.layers[1]["motion"] = {**motion, **change}
            with self.assertRaises(ValueError):
                self.pack()
        for row in ([0, 1, 0, 100], [100, 1, 0, 100], [40, True, 0, 100],
                    [30, 0, -4097, 40], [20, 1, 2, 101], [10, 0, 1]):
            self.layers[1]["motion"] = dict(periodMs=100, keys=[[0, 0, 0, 100], row])
            with self.assertRaises(ValueError):
                self.pack()

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_motion_on_still_art_interpolates_and_wraps(self):
        from playwright.sync_api import sync_playwright
        self.layers[1].update(opacity=75, motion=dict(periodMs=2000, offsetMs=500,
                              keys=[[0, 0, 0, 100], [1000, -3, 3, 0]]))
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            tab = browser.new_page(offline=True)
            tab.set_content(scene.page(self.pack()))
            tab.wait_for_selector("#png[href]", state="attached")
            self.assertTrue(tab.is_visible("#play"))
            result = tab.evaluate("""() => [0,500,1000,1500,2000].map(t=>{
                seek(t);
                return layerMotion(scene.layers[1],t);
            })""")
            self.assertEqual(result, [[-1, 2, 38], [-3, 3, 0], [-1, 2, 38], [0, 0, 75], [-1, 2, 38]])
            self.assertTrue(tab.evaluate("ctx.getImageData(0,0,1,1).data[2]===255"))
            browser.close()

    def test_motion_loop_offset_speed_and_budget(self):
        layer = dict(id="water", animation=dict(offsetMs=525, speed=200))
        bundle = dict(scene=dict(layers=[layer]), clips={"water": dict(ms=[125, 125])})
        self.assertEqual([ms for _, _, ms in schedule(bundle)], [0, 50, 113, 125, 500])
        bundle["scene"]["cameraStops"] = [0, 65536]
        with self.assertRaisesRegex(ValueError, "budget"):
            list(schedule(bundle))

    def test_spawn_overlay_at_pipe_and_strip(self):
        frame = Image.new("RGBA", (640, 360))
        hud(frame, 304, 62)
        self.assertEqual(frame.getpixel((396, 153)), (8, 8, 8, 255))
        self.assertEqual(frame.getpixel((415, 154)), (220, 110, 100, 255))
        self.assertEqual(frame.getpixel((416, 154)), (60, 60, 60, 255))
        self.assertEqual(frame.getpixel((435, 157)), (8, 8, 8, 255))
        self.assertEqual(frame.getpixel((436, 157))[-1], 0)
        self.assertEqual(frame.getpixel((0, 305))[-1], 0)
        self.assertEqual(frame.getpixel((0, 306)), (150, 150, 150, 255))

    def test_platform_layer_capacity(self):
        self.layers[:] = [dict(self.layers[0], id=f"step-{i}") for i in range(160)]
        self.pack()
        self.layers.append(dict(self.layers[0], id="overflow"))
        with self.assertRaisesRegex(ValueError, "160 layers"):
            self.pack()

    def test_camera_stop_limits(self):
        for stops in ([], [1], [0, 0], [0, -2], [0, True], [0, 70000], list(range(9))):
            self.definition["cameraStops"] = stops
            with self.assertRaises(ValueError):
                self.pack()

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_factory_camera_stops_render_actual_offsets(self):
        import gallery_check
        from artkit.context import ArtContext
        self.definition["cameraStops"] = [0, 304, 640]
        self.layers[0]["parallax"] = 0
        self.layers[1]["x"] = 304
        self.pack()
        lines = gallery_check.run(ArtContext.from_env(self.tmp), self.tmp,
                                  ["docs/art/scenes/test/scene.json"])
        self.assertEqual(len(lines), 5)
        self.assertIn("1284 frames", lines[-1])
        for name in ("out-x304-t5066", "back-x304-t16266"):
            with Image.open(self.tmp / f"scene-test-{name}.png") as frame:
                self.assertEqual(frame.getpixel((0, 0))[:3], (255, 0, 0))
        for x, expected in [(0, (0, 0, 255)), (304, (255, 0, 0)), (640, (0, 0, 255))]:
            with Image.open(self.tmp / f"scene-test-x{x}-t0.png") as frame:
                self.assertEqual(frame.getpixel((0, 0))[:3], expected)

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_gallery_attests_only_on_request(self):
        import gallery_check
        from artkit.context import ArtContext
        from scene_motion import PROFILES
        from scene_proof import sha
        self.pack()
        path = "docs/art/scenes/test/scene.json"
        report = self.tmp / "scene-test-evidence.md"
        with patch.dict(PROFILES, {"test": {"hud": "none"}}):
            lines = gallery_check.run(ArtContext.from_env(self.tmp), self.tmp, [path], attest=True)
        self.assertIn(f"PASS {path} evidence sha256 {sha(report.read_bytes())}", lines)
        proof = json.loads(report.read_bytes())
        self.assertTrue(proof["chromium"])
        self.assertEqual(proof["layout"], self.definition)
        self.assertEqual(len(proof["images"]), 2)
        for name, (digest, rgba) in proof["images"].items():
            self.assertEqual(digest, sha((self.tmp / name).read_bytes()))
            with Image.open(self.tmp / name) as image:
                self.assertEqual(rgba, sha(image.convert("RGBA").tobytes()))

    def test_self_contained_and_repeatable(self):
        self.definition["title"] = "</script><script>unexpected()</script>"
        html = scene.page(self.pack())
        self.assertNotIn(self.definition["title"], html)
        self.assertIn("data:image/png;base64,", html)
        self.assertEqual(html, scene.page(self.pack()))

    def test_reject_invalid_placements(self):
        for field, value in (("id", "sky"), ("opacity", 101), ("scale", 0), ("x", True),
                             ("y", 1.5), ("parallax", -1), ("shadows", [[1, 2]]),
                             ("image", "docs/art/scenes/../../../private.png"),
                             ("image", "docs/art/scenes/test/missing.png")):
            with self.subTest(field=field), patch.dict(self.layers[1], {field: value}):
                with self.assertRaises(ValueError):
                    self.pack()

    def test_reject_linked_image(self):
        link = self.path.parent / "link.png"
        link.symlink_to(self.path.parent / "sky.png")
        self.layers[1]["image"] = link.relative_to(self.tmp).as_posix()
        with self.assertRaisesRegex(ValueError, "regular file"):
            self.pack()

    def test_reject_changed_reference(self):
        folder = self.tmp / "docs/art/targets"
        folder.mkdir()
        (folder / "approved.json").write_text('{"day":"stale"}')
        Image.new("RGB", (4, 4)).save(folder / "day.png")
        self.definition["target"] = "day"
        with self.assertRaisesRegex(ValueError, "Unapproved target"):
            self.pack()

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_scaled_clipped_alpha_over_opaque_layer(self):
        self.layers[1].update(x=-1, y=1, scale=50, opacity=50)
        output = self.tmp / "view.png"
        scene.render(scene.page(self.pack()), output)
        with Image.open(output) as image:
            self.assertEqual(image.size, (4, 4))
            blue = (0, 0, 255, 255)
            self.assertEqual(image.getpixel((1, 1)), blue)
            self.assertEqual(image.getpixel((0, 3)), blue)
            r, g, b, a = image.getpixel((0, 1))
            self.assertLessEqual(abs(r - b), 1)
            self.assertEqual((r + b, g, a), (255, 0, 255))

    def animate(self):
        path = self.path.parent / "box.png"
        strip = Image.new("RGBA", (3, 1))
        strip.putdata([(0, 0, 0, 255), (255, 0, 0, 255), (0, 255, 0, 255)])
        strip.save(path)
        path.with_suffix(".lua").write_text("""
local s=px.sprite{w=1,h=1,palette={{"a","#000000"},{"b","#ff0000"},{"c","#00ff00"}}}
for i,k in ipairs({"a","b","c"}) do s:cel("body",i):px(0,0,k) end
s:duration(2,80)
s:duration(3,120)
s:tag("Blink",2,3)
return s
""")
        self.layers[1]["animation"] = {"tag": "Blink"}

    def test_timeline_validation(self):
        self.animate()
        self.assertEqual(self.pack()["clips"]["box"], dict(start=1, ms=[80, 120], width=1))
        for animation in ({"tag": "absent"}, {"offsetMs": -1}, {"speed": 0}, {"fps": 16}, {"travelMs": -1}):
            self.layers[1]["animation"] = animation
            with self.assertRaises(ValueError):
                self.pack()

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_independent_clocks_scrub_and_export(self):
        from playwright.sync_api import sync_playwright
        from urllib.parse import unquote
        self.animate()
        self.layers.append(dict(self.layers[1], id="second", x=1,
                                animation=dict(tag="Blink", offsetMs=80, speed=50)))
        html = scene.page(self.pack())
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            tab = browser.new_page(offline=True)
            tab.set_content(html)
            tab.wait_for_selector("#png[href]", state="attached")
            def red(ms):
                return tab.evaluate("""ms=>{
                  seek(ms);
                  return [0,1].map(x=>ctx.getImageData(x,0,1,1).data[0]);
                }""", ms)
            self.assertEqual(red(0), [255, 0])
            self.assertEqual(red(79), [255, 0])
            self.assertEqual(red(80), [0, 0])
            self.assertEqual(red(240), [255, 255])
            self.assertEqual(red(400), red(0))
            tab.locator("#play").click()
            tab.wait_for_function("ms>0")
            tab.locator("#rewind").click()
            tab.locator("#play").click()
            tab.locator("#time").fill("80")
            self.assertEqual(tab.locator("#play").text_content(), "Play")
            self.assertEqual(tab.locator("#elapsed").text_content(), "0.080 s")
            tab.locator("#pick").select_option("box")
            tab.locator("#speed").fill("75")
            tab.locator("#offsetMs").fill("32")
            saved = json.loads(unquote(tab.locator("#json").get_attribute("href").split(",", 1)[1]))
            self.assertEqual(saved["layers"][1]["animation"], dict(tag="Blink", speed=75, offsetMs=32))
            browser.close()

    @unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
    def test_crossing_uses_scaled_width_and_independent_scene_time(self):
        from playwright.sync_api import sync_playwright
        self.animate()
        self.layers[1].update(scale=200, x=1, animation=dict(tag="Blink", travelMs=600, speed=50))
        with sync_playwright() as pw:
            browser = pw.chromium.launch()
            tab = browser.new_page(offline=True)
            tab.set_content(scene.page(self.pack()))
            tab.wait_for_selector("#png[href]", state="attached")
            def visible(time):
                return tab.evaluate('''t=>{
                    seek(t);
                    return [0,1,2,3].filter(x=>ctx.getImageData(x,0,1,1).data[2]===0);
                }''', time)
            self.assertEqual(visible(0), [1, 2])
            self.assertEqual(visible(200), [3])
            self.assertEqual(visible(300), [])
            self.assertEqual(visible(400), [0])
            self.assertEqual(visible(600), visible(0))
            tab.locator("#pick").select_option("box")
            tab.locator("#travelMs").fill("0")
            self.assertEqual(visible(300), [1, 2])
            browser.close()
