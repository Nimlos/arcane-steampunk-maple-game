import json
import unittest
from unittest.mock import patch

from PIL import Image

import scene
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
