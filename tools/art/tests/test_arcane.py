"""Exercise the shared Lua helpers inside the same restricted runtime as studies."""
import shutil

from artkit.lua import ArtError
from artkit.studies import render_study
from tests.helpers import REPO, TempRepoCase, make_repo


class ArcaneTest(TempRepoCase):
    def setUp(self):
        super().setUp()
        self.ctx = make_repo(self.tmp)
        shutil.copytree(REPO / "assets/arcane", self.ctx.assets / "arcane")
        self.script = self.tmp / "sample.lua"

    def render(self, body, seed=1):
        self.script.write_text("""
local curves = require("arcane.curves")
local lighting = require("arcane.lighting")
local s = px.sprite{w=12,h=10,palette={
  {"outer","#8438fe20"}, {"inner","#ce89fa80"}, {"solid","#ffdd99"}}}
local c = s:cel("light", 1)
""" + body + "\nreturn s")
        return render_study(self.ctx, self.script, seed)

    def test_curves_include_both_ends_and_round_half_up(self):
        self.render("""
local a = {{-2,0},{1,4},{2,4},{5,0}}
local b = {{5,0},{7,0},{8,1},{9,2}}
local p = curves.contour({a,b}, 2)
assert(#p == 6 and p[1][1] == -2 and p[6][2] == 2)
assert(p[2][1] == 2 and p[2][2] == 3)
assert(p[3][1] == 5 and p[4][1] == 5)
assert(#curves.cubic(table.unpack(a)) == 49)
c:path(p, "solid", false)
""")

    def test_glow_preserves_core_transparency_and_layer_order(self):
        script = """
local p = curves.cubic({2,4},{4,4},{6,4},{8,4})
lighting.glow(c,p,{{3,"outer"},{1.6,"inner"}})
s:cel("metal",1):px(5,4,"solid")
"""
        image = self.render(script)
        self.assertEqual(image.tobytes(), self.render(script, 9187).tobytes())
        self.assertEqual(image.getpixel((5, 4)), (255, 221, 153, 255))
        self.assertEqual(image.getpixel((4, 4)), (206, 137, 250, 128))
        self.assertEqual(image.getpixel((5, 7)), (132, 56, 254, 32))
        self.assertEqual(image.getpixel((5, 8))[3], 0)

    def test_invalid_sampling_or_band_order(self):
        with self.assertRaisesRegex(ArtError, "positive integer"):
            self.render("curves.cubic({},{},{},{},0)")
        with self.assertRaisesRegex(ArtError, "radii"):
            self.render('lighting.glow(c,{{1,1}},{{1,"inner"},{3,"outer"}})')
