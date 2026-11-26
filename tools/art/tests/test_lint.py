import os
import unittest

from artkit.lint import lint_all

from tests.helpers import (BODY, DOT, GEAR, TempRepoCase, make_asset, make_repo,
                           render, rules, run_cli)


def gear(body: str) -> str:
    return 'local sk = require("skeleton")\nlocal s = sk.sprite()\n' + body + "\nreturn s\n"


class LintTest(TempRepoCase):
    def test_no_assets_passes(self):
        ctx = make_repo(self.tmp)
        p = run_cli(ctx, "lint")
        self.assertEqual(p.returncode, 0, p.stdout + p.stderr)
        self.assertIn("no art assets", p.stdout)

    def test_clean_assets_pass(self):
        ctx = make_repo(self.tmp)
        for a in (make_asset(ctx, "sprites/dot", "prop", "good", DOT),
                  make_asset(ctx, "golden/body", "body", "both", BODY),
                  make_asset(ctx, "gear/cap", "gear", "good", GEAR)):
            render(ctx, a)
        p = run_cli(ctx, "lint")
        self.assertEqual(p.returncode, 0, p.stdout)
        self.assertIn("art lint passed (3 assets)", p.stdout)

    def test_redefined_palette_name_fails(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/fake", "prop", "good",
            'local s = px.sprite{w=8,h=8,palette={{"brass","#ff00ff"}}}\n'
            's:layer("x"):px(0,0,"brass")\nreturn s')
        render(ctx, a)
        self.assertEqual(rules(lint_all(ctx)), ["palette"])

    def test_transparent_pixels_ignored(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/unused", "prop", "good",
            'local s = px.sprite{w=8,h=8,palette={{"brass","#b88a3a"},{"pink","#ff00ff"}}}\n'
            's:layer("x"):px(0,0,"brass")\nreturn s')
        render(ctx, a)
        self.assertEqual(lint_all(ctx), [])

    def test_broken_assets_all_reported(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "sprites/a", "prop", "good", "error('boom')")
        (ctx.assets / "sprites/b").mkdir(parents=True)
        (ctx.assets / "sprites/b/asset.json").write_text("{not json")
        p = run_cli(ctx, "lint")
        self.assertEqual(p.returncode, 1)
        self.assertIn("assets/sprites/a: lua-error", p.stdout)
        self.assertIn("assets/sprites/b: asset-json", p.stdout)
        self.assertNotIn("Traceback", p.stdout + p.stderr)

    def test_script_missing(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/none", "prop", "good", DOT)
        a.script.unlink()
        self.assertEqual(rules(lint_all(ctx)), ["script-missing"])

    def test_kind_unknown(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "sprites/t", "tile", "good", DOT))
        self.assertEqual(rules(lint_all(ctx)), ["kind-unknown"])

    def test_kind_size(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "sprites/big", "prop", "good",
            'local s = px.sprite{w=16,h=8,palette=require("palette")}\n'
            's:layer("x"):px(0,0,"brass")\nreturn s'))
        self.assertEqual(rules(lint_all(ctx)), ["kind-size"])

    def test_deterministic(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/noise", "prop", "good",
            'local s = px.sprite{w=8,h=8,palette=require("palette")}\nlocal c = s:layer("x")\n'
            'for y = 0, 7 do c:px(math.random(0, 7), y, "brass") end\nreturn s')
        render(ctx, a)
        self.assertIn("deterministic", rules(lint_all(ctx)))

    def test_render_missing(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        self.assertEqual(rules(lint_all(ctx)), ["render-missing"])

    def test_stale_render(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        render(ctx, a)
        a.script.write_text(DOT.replace("px(1, 1", "px(2, 2"))
        self.assertEqual(rules(lint_all(ctx)), ["render-stale"])

    def test_gear_without_skeleton(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "gear/cap", "gear", "good", GEAR)
        render(ctx, a)
        (ctx.assets / "skeleton.lua").unlink()
        self.assertIn("skeleton-missing", rules(lint_all(ctx)))

    def test_skeleton_frames(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "gear/one", "gear", "good",
            'local s = px.sprite{w=8,h=8,palette=require("palette")}\n'
            's:layer("hat"):px(0,0,"brass")\nreturn s'))
        self.assertEqual(rules(lint_all(ctx)), ["skeleton-frames"])

    def test_skeleton_canvas(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "gear/wide", "gear", "good",
            'local s = px.sprite{w=16,h=8,palette=require("palette")}\n'
            'for f = 1, 2 do s:cel("hat", f):px(0,0,"brass") end\nreturn s'))
        self.assertIn("skeleton-canvas", rules(lint_all(ctx)))

    def test_skeleton_layer(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "gear/cape", "gear", "good",
            gear('sk.each(s, "cape", function(c) c:px(0, 0, "brass") end)')))
        self.assertEqual(rules(lint_all(ctx)), ["skeleton-layer"])

    def test_skeleton_empty(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "gear/blink", "gear", "good",
            gear('s:cel("hat", 1):px(0, 0, "brass")')))
        self.assertEqual(rules(lint_all(ctx)), ["skeleton-empty"])

    def test_lint_path_that_is_not_an_asset_fails(self):
        ctx = make_repo(self.tmp)
        (ctx.assets / "sprites/empty").mkdir(parents=True)
        for path in (ctx.assets / "sprites/empty", ctx.assets / "sprites/nowhere"):
            p = run_cli(ctx, "lint", str(path))
            self.assertEqual(p.returncode, 1, p.stdout)
            self.assertIn("not-an-asset", p.stdout)

    def test_lint_counts_only_linted_assets(self):
        ctx = make_repo(self.tmp)
        render(ctx, make_asset(ctx, "sprites/dot", "prop", "good", DOT))
        render(ctx, make_asset(ctx, "sprites/dot2", "prop", "good", DOT))
        p = run_cli(ctx, "lint", str(ctx.assets / "sprites/dot"))
        self.assertEqual(p.returncode, 0, p.stdout)
        self.assertIn("art lint passed (1 assets)", p.stdout)

    def test_sprite_without_asset_json_is_reported(self):
        ctx = make_repo(self.tmp)
        (ctx.assets / "sprites/rat").mkdir(parents=True)
        (ctx.assets / "sprites/rat/sprite.lua").write_text(DOT)
        p = run_cli(ctx, "lint")
        self.assertEqual(p.returncode, 1, p.stdout)
        self.assertIn("assets/sprites/rat: asset-json", p.stdout)

    def test_lint_writes_nothing(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        render(ctx, a)
        before = {p: (p.stat().st_mtime_ns, p.stat().st_size) for p in ctx.root.rglob("*")}
        run_cli(ctx, "lint")
        after = {p: (p.stat().st_mtime_ns, p.stat().st_size) for p in ctx.root.rglob("*")}
        self.assertEqual(before, after)


if __name__ == "__main__":
    unittest.main()
