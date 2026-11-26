import unittest

from PIL import Image

from artkit.images import asset_frames, same_pixels, strip
from artkit.lua import run_sprite

from tests.helpers import (DOT, GEAR_HAT_THEN_BASE, HAT_RGB, TempRepoCase,
                           make_asset, make_repo, run_cli)


class RenderTest(TempRepoCase):
    def test_strip_is_frames_side_by_side(self):
        frames = [Image.new("RGBA", (8, 8)) for _ in range(3)]
        self.assertEqual(strip(frames).size, (24, 8))

    def test_gear_frames_follow_skeleton_order(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "gear/cap", "gear", "good", GEAR_HAT_THEN_BASE)
        frames = asset_frames(ctx, a, run_sprite(ctx, a.script))
        self.assertEqual(len(frames), 2)
        self.assertEqual(frames[0].getpixel((1, 1))[:3], HAT_RGB)

    def test_render_writes_render_png(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        p = run_cli(ctx, "render", str(a.path))
        self.assertEqual(p.returncode, 0, p.stderr)
        img = Image.open(a.path / "render.png")
        self.assertEqual(img.size, (8, 8))
        self.assertEqual(img.getpixel((1, 1))[:3], (0xB8, 0x8A, 0x3A))

    def test_render_twice_same_pixels(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        run_cli(ctx, "render", str(a.path))
        first = Image.open(a.path / "render.png").copy()
        run_cli(ctx, "render", str(a.path))
        self.assertTrue(same_pixels(first, Image.open(a.path / "render.png")))

    def test_render_lua_error_exits_1_without_traceback(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/bad", "prop", "good", "error('boom')")
        p = run_cli(ctx, "render", str(a.path))
        self.assertEqual(p.returncode, 1)
        self.assertIn("sprites/bad/sprite.lua", p.stderr)
        self.assertNotIn("Traceback", p.stderr)


if __name__ == "__main__":
    unittest.main()
