from PIL import Image

from artkit.lint import lint_all
from tests.helpers import DOT, TempRepoCase, make_repo, rules, run_cli


class StudyTest(TempRepoCase):
    def setUp(self):
        super().setUp()
        self.ctx = make_repo(self.tmp)
        self.source = self.tmp / "docs/art/studies/sweep/impact.lua"
        self.source.parent.mkdir(parents=True)
        self.png = self.source.with_suffix(".png")

    def render(self, lua=DOT):
        self.source.write_text(lua)
        result = run_cli(self.ctx, "study", str(self.source))
        self.assertEqual(result.returncode, 0, result.stderr)

    def test_full_lint_even_without_registered_assets(self):
        self.render()
        before = self.png.read_bytes()
        result = run_cli(self.ctx, "lint")
        self.assertEqual(result.returncode, 0, result.stdout)
        self.assertEqual(self.png.read_bytes(), before)
        self.source.unlink()
        result = run_cli(self.ctx, "lint")
        self.assertEqual(result.returncode, 1)
        self.assertIn("script-missing", result.stdout)
        self.assertIn("impact.lua", result.stdout)

    def test_frame_order_and_alpha(self):
        self.render('''local s = px.sprite{ w=8, h=8, palette=require("palette") }
s:cel("x", 1):px(1, 1, "brass")
s:cel("x", 2):px(2, 1, "rune")
return s''')
        with Image.open(self.png) as img:
            self.assertEqual(img.size, (16, 8))
            self.assertEqual(img.getpixel((1, 1)), (184, 138, 58, 255))
            self.assertEqual(img.getpixel((10, 1)), (63, 193, 201, 255))
            altered = img.copy()
        altered.putpixel((10, 1), (63, 193, 201, 254))
        altered.save(self.png)
        self.assertEqual(rules(lint_all(self.ctx)), ["render-stale"])

    def test_missing_corrupt_and_stale(self):
        self.source.write_text(DOT)
        self.assertEqual(rules(lint_all(self.ctx)), ["render-missing"])
        self.png.write_bytes(b"bad")
        self.assertEqual(rules(lint_all(self.ctx)), ["render-invalid"])
        self.render()
        self.source.write_text(DOT.replace("brass", "rune"))
        self.assertEqual(rules(lint_all(self.ctx)), ["render-stale"])
        self.source.write_text("invalid Lua!")
        self.assertEqual(rules(lint_all(self.ctx)), ["lua-error"])

    def test_seed_dependent_pixels_fail_even_if_committed_render_matches_first_seed(self):
        self.render(DOT.replace('s:layer("x"):px(1, 1, "brass")',
                                'for y=0,7 do s:cel("x",1):px(math.random(0,7),y,"brass") end'))
        self.assertIn("deterministic", rules(lint_all(self.ctx)))

    def test_study_cannot_use_the_clock_or_read_its_committed_png(self):
        for expression in ("os.time()", 'require("os").time()', 'io.open("impact.png")'):
            with self.subTest(expression=expression):
                self.source.write_text(f"local input = {expression}\n" + DOT)
                self.assertEqual(rules(lint_all(self.ctx)), ["lua-error"])

    def test_unregistered_production_png_fails(self):
        for group in ("sprites", "gear"):
            folder = self.ctx.assets / group / "band"
            folder.mkdir(parents=True)
            (folder / "render.png").write_bytes(b"orphan")
        self.assertEqual(rules(lint_all(self.ctx)), ["asset-json", "asset-json"])

    def test_render_command_cannot_write_into_art_lock(self):
        source = self.ctx.assets / "palette.lua"
        self.assertNotEqual(run_cli(self.ctx, "study", str(source)).returncode, 0)
        self.assertFalse(source.with_suffix(".png").exists())

    def test_pixel_concepts_are_checked_but_watercolours_are_separate(self):
        self.render()
        folder = self.ctx.assets / "concept" / "yard"
        folder.mkdir(parents=True)
        self.png.rename(folder / "render.png")
        self.source.rename(folder / "sprite.lua")
        self.assertEqual(lint_all(self.ctx), [])
        (folder / "sprite.lua").unlink()
        self.assertEqual(rules(lint_all(self.ctx)), ["script-missing"])
        (folder / "paint.js").write_text("// watercolor")
        self.assertEqual(lint_all(self.ctx), [])
