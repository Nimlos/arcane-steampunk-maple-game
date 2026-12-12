import json

from PIL import Image

from artkit.lua import ArtError
from gallery import export
from tests.helpers import GEAR, TempRepoCase, make_repo


class GalleryTest(TempRepoCase):
    def setUp(self):
        super().setUp()
        self.ctx = make_repo(self.tmp)
        self.folder = self.tmp / "docs/art/studies/test"
        self.folder.mkdir(parents=True)
        self.png = self.folder / "attack.png"

    def test_timing_tags_and_standalone_page(self):
        self.png.with_suffix(".lua").write_text(GEAR.replace("return s", """
s:duration(1, 200)
s:duration(2, 75)
s:tag("hit", 1, 2)
return s"""))
        Image.new("RGBA", (16, 8)).save(self.png)
        ignored = self.tmp / "factory/jobs/private.png"
        ignored.parent.mkdir(parents=True)
        ignored.write_bytes(b"not an image")
        page = export(self.ctx)
        self.assertEqual(export(self.ctx), page)
        items = json.loads(page.split("const items=")[1].split(";\n")[0])
        self.assertEqual(len(items), 1)
        self.assertEqual(items[0]["ms"], [200, 75])
        self.assertEqual([tag["name"] for tag in items[0]["tags"]], ["idle", "hit"])
        self.assertEqual(items[0]["w"], 8)
        self.assertNotIn(str(self.tmp), page)

    def test_dimension_mismatch_leaves_image_alone(self):
        self.png.with_suffix(".lua").write_text(GEAR)
        Image.new("RGBA", (8, 8)).save(self.png)
        original = self.png.read_bytes()
        with self.assertRaisesRegex(ArtError, "strip dimensions"):
            export(self.ctx)
        self.assertEqual(original, self.png.read_bytes())

    def test_still_concept_and_link_rejection(self):
        folder = self.ctx.assets / "concept" / "test"
        folder.mkdir(parents=True)
        Image.new("RGBA", (30, 40)).save(folder / "render.png")
        self.assertIn("assets/concept/test/render.png", export(self.ctx))
        self.png.symlink_to(folder / "render.png")
        with self.assertRaisesRegex(ArtError, "linked image"):
            export(self.ctx)
