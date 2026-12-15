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

    def test_pose_checks_knee_direction_and_delays_cloth_across_loop(self):
        self.render("""
local pose = require("arcane.pose")
assert(pose.bend(3,0,{5,8,5,4}) > 0)
assert(pose.bend(3,0,{5,8,3,4}) < 0)
assert(pose.bend(3,0,{5,8,4,4}) == 0)
local a,b,c = pose.folds({1,2,3,4},1)
assert(a == 4 and b == 3 and c == 2)
""")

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

    def test_brass_trim_stops_at_width_and_rivet_has_a_glint(self):
        image = self.render("""
local m = require("arcane.materials")
local ramp = {"outer","outer","inner","inner","inner","solid"}
m.molding(c,1,1,8,ramp)
m.rivet(c,2,7,ramp,true)
""")
        self.assertEqual(image.getpixel((4, 1))[3], 255)
        self.assertEqual(image.getpixel((8, 6))[3], 32)
        self.assertEqual(image.getpixel((2, 7))[3], 255)
        self.assertEqual(image.getpixel((3, 8))[3], 32)
        self.assertIsNone(image.crop((9, 0, 12, 10)).getbbox())

    def test_enamel_uses_offset_lower_marks(self):
        image = self.render("""
local m = require("arcane.materials")
m.scuff(c,1,0,4,"solid","inner")
m.enamel_patch(c,4,4,3,"solid","outer")
""")
        self.assertEqual(image.getpixel((2, 2))[3], 0)
        self.assertEqual(image.getpixel((3, 2))[3], 128)
        self.assertEqual(image.getpixel((5, 5))[3], 255)
        self.assertEqual(image.getpixel((6, 6))[3], 32)
        with self.assertRaisesRegex(ArtError, "at least three"):
            self.render('require("arcane.materials").enamel_patch(c,0,0,2,"solid","outer")')

    def test_motion_copies_the_starting_pose_and_wraps(self):
        image = self.render("""
local m = require("arcane.motion")
assert(m.ease(-1)==0 and m.ease(1.1)==1 and m.ease(.5)==.5)
assert(m.phase(1,4)==0 and m.phase(5,4)==0 and m.phase(2,4,-.5)==.75)
assert(m.bob(.25,2)==2 and m.bob(.75,2)==-2 and m.bob(1,2)==0)
local x,y,alpha = m.particle(.5,0,10,8,-10,2)
assert(x==4 and y==5 and alpha==1)
local _,_,endAlpha = m.particle(1,0,10,8,-10,2)
assert(endAlpha==0)
c:px(2,4,"solid")
m.loop(s,"Hover",4,80,function(i,t)
  s:cel("light",i):shift(0,m.bob(t,2))
end)
""")
        self.assertEqual(image.size, (48, 10))
        for i, y in enumerate((4, 6, 4, 2)):
            self.assertEqual(image.getpixel((12*i+2, y))[3], 255)
