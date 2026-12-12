import unittest

from lupa import lua54

from artkit.assets import AssetError, find_assets
from artkit.lua import ArtError, load_palette, load_skeleton, run_sprite

from tests.helpers import DOT, TempRepoCase, make_asset, make_repo


class LuaTest(TempRepoCase):
    def test_require_palette_from_assets(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/dot", "prop", "good", DOT)
        data = run_sprite(ctx, a.script)
        self.assertEqual((data["w"], data["h"]), (8, 8))

    def test_lua_error_names_script(self):
        ctx = make_repo(self.tmp)
        a = make_asset(ctx, "sprites/bad", "prop", "good", "error('boom')")
        with self.assertRaises(ArtError) as e:
            run_sprite(ctx, a.script)
        self.assertIn("sprites/bad/sprite.lua", str(e.exception))

    def test_no_native_code_or_bytecode(self):
        ctx = make_repo(self.tmp)
        script = self.tmp / "probe.lua"
        for body, error in (('package.loadlib("x", "*")', "loadlib"),
                            ('assert(load(string.dump(function() end)))', "binary chunk"),
                            ('require("no_such_c_module")', "no_such_c_module")):
            with self.subTest(body=body):
                script.write_text(body + "\n" + DOT)
                with self.assertRaisesRegex(ArtError, error):
                    run_sprite(ctx, script)
        dump = lua54.LuaRuntime(encoding=None).eval("string.dump(function() return 1 end)")
        (ctx.assets / "evil.lua").write_bytes(dump)  # a module that is really bytecode
        script.write_text('require("evil")\n' + DOT)
        with self.assertRaisesRegex(ArtError, "binary chunk"):
            run_sprite(ctx, script)
        script.write_text('assert(load("return math.pi")() > 3)\n'
                          'assert(load("return x", "c", "t", {x = 2})() == 2)\n' + DOT)
        run_sprite(ctx, script)  # source chunks still load, with and without an env

    def test_find_assets_skips_concept_and_reports_bad_json(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "golden/body", "body", "both", "return nil")
        (ctx.assets / "concept/good").mkdir(parents=True)
        (ctx.assets / "concept/good/asset.json").write_text('{"kind":"concept","pole":"good"}')
        (ctx.assets / "sprites/broken").mkdir(parents=True)
        (ctx.assets / "sprites/broken/asset.json").write_text("{not json")
        found = find_assets(ctx.assets)
        self.assertEqual([f.path.name for f in found], ["body", "broken"])
        self.assertIsInstance(found[1], AssetError)

    def test_bad_pole_is_an_error(self):
        ctx = make_repo(self.tmp)
        make_asset(ctx, "sprites/odd", "prop", "neutral", DOT)
        self.assertIsInstance(find_assets(ctx.assets)[0], AssetError)

    def test_skeleton_missing_is_none(self):
        ctx = make_repo(self.tmp)
        (ctx.assets / "skeleton.lua").unlink()
        self.assertIsNone(load_skeleton(ctx))

    def test_skeleton_fields(self):
        ctx = make_repo(self.tmp)
        sk = load_skeleton(ctx)
        self.assertEqual((sk["w"], sk["h"], sk["order"], len(sk["frames"])), (8, 8, ["base", "hat"], 2))

    def test_palette_hex_lowercase(self):
        ctx = make_repo(self.tmp)
        pal = load_palette(ctx)
        self.assertEqual(pal["brass"], "#b88a3a")
        self.assertTrue(all(v == v.lower() for v in pal.values()))


if __name__ == "__main__":
    unittest.main()
