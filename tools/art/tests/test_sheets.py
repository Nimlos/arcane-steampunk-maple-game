import unittest

from PIL import Image

from artkit.sheets import references

from tests.helpers import BODY, DOT, GEAR, TempRepoCase, make_asset, make_repo, run_cli

BODY_RGB = (0x1B, 0x14, 0x20)


def colours(path):
    with Image.open(path) as img:
        return {c[:3] for _, c in img.convert("RGBA").getcolors(1 << 20)}


class SheetTest(TempRepoCase):
    def test_references_match_pole(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "golden/golem", "prop", "good", DOT)
        make_asset(ctx, "golden/rat", "prop", "evil", DOT)
        make_asset(ctx, "golden/body", "body", "both", BODY)
        new = make_asset(ctx, "sprites/lamp", "prop", "good", DOT)
        self.assertEqual(sorted(n for n, _ in references(ctx, new)), ["body", "golem"])

    def test_references_skip_broken_and_self(self):
        ctx = make_repo(self.tmp)
        me = make_asset(ctx, "golden/golem", "prop", "good", DOT)
        make_asset(ctx, "golden/broken", "prop", "good", "error('boom')")
        self.assertEqual(references(ctx, me), [])

    def test_gear_sheet_without_body_still_renders(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "gear/cap", "gear", "good", GEAR)
        p = run_cli(ctx, "render", str(a.path))
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertTrue((a.path / "preview.png").exists())
        self.assertNotIn(BODY_RGB, colours(a.path / "preview.png"))

    def test_gear_sheet_shows_body_pixels(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "golden/body", "body", "both", BODY)
        a = make_asset(ctx, "gear/cap", "gear", "good", GEAR)
        run_cli(ctx, "render", str(a.path))
        self.assertIn(BODY_RGB, colours(a.path / "preview.png"))

    def test_gear_on_a_body_layer_keeps_the_body(self):
        # Boots drawn on the body's own layer must stack on it, not replace it.
        ctx = make_repo(self.tmp)
        make_asset(ctx, "golden/body", "body", "both", BODY)
        a = make_asset(ctx, "gear/boots", "gear", "good",
            'local sk = require("skeleton")\nlocal s = sk.sprite()\n'
            'sk.each(s, "base", function(c) c:px(0, 0, "brass") end)\nreturn s')
        run_cli(ctx, "render", str(a.path))
        self.assertIn(BODY_RGB, colours(a.path / "preview.png"))

    def test_prop_sheet_shows_references(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "golden/body", "body", "both", BODY)
        a = make_asset(ctx, "sprites/lamp", "prop", "good", DOT)
        run_cli(ctx, "render", str(a.path))
        self.assertIn(BODY_RGB, colours(a.path / "preview.png"))

    def test_preview_writes_only_out_file(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/lamp", "prop", "good", DOT)
        before = sorted(p.name for p in a.path.iterdir())
        out = self.tmp / "out" / "lamp.png"
        p = run_cli(ctx, "preview", str(a.path), "--out", str(out))
        self.assertEqual(p.returncode, 0, p.stderr)
        self.assertTrue(out.exists())
        self.assertEqual(sorted(p.name for p in a.path.iterdir()), before)


if __name__ == "__main__":
    unittest.main()
