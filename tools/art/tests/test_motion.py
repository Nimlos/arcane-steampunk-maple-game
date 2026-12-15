"""Motion diagnostics and the approved First Crossing movement contract."""
import unittest
from unittest.mock import patch

from PIL import Image

from artkit.context import ArtContext
from artkit.lua import ArtError, run_sprite
from artkit.motion import clip, contacts, sheet
from tests.helpers import REPO


class MotionTest(unittest.TestCase):
    def test_floor_allows_flight_and_rejects_penetration(self):
        f = Image.new("RGBA", (4, 5))
        f.putpixel((3, 3), (255, 0, 0, 255))
        self.assertEqual(contacts([f, f], 4, -2), ["3", "1"])
        self.assertEqual(contacts([f], 5, 0), ["air"])
        with self.assertRaisesRegex(ArtError, "pose 1 crosses"):
            contacts([f], 3, 0)

    def test_overlay_negative_offset_scale_and_start_pose(self):
        actor = Image.new("RGBA", (2, 2), "red")
        fx = Image.new("RGBA", (2, 2), "blue")
        args = ([actor, actor], [10, 20], ([fx], [20]))
        out = sheet(*args, start=2, offset=(-1, -1), scale=2)
        self.assertEqual(out.getpixel((2, 2)), (255, 0, 0))
        self.assertEqual(out.getpixel((76, 0)), (0, 0, 255))
        self.assertEqual(out.getpixel((79, 3)), (0, 0, 255))
        self.assertEqual(out.getpixel((80, 4)), (255, 0, 0))
        with self.assertRaisesRegex(ArtError, "durations"):
            sheet(*args)
        with self.assertRaisesRegex(ArtError, "outside"):
            sheet(*args, start=3)


class TravellerTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.ctx = ArtContext.from_env(REPO)
        cls.folder = REPO / "docs/art/studies/first-crossing-motion"
        cls.actor = cls.folder / "traveller.lua"
        cls.data = run_sprite(cls.ctx, cls.actor, seed=1)

    def poses(self, name):
        with patch("artkit.motion.run_sprite", return_value=self.data.copy()):
            return clip(self.ctx, self.actor, name)

    def test_grounded_steps_and_run_flight(self):
        walk, ms = self.poses("Walk")
        self.assertEqual(ms, [70] * 12)
        rows = contacts(walk, 56, 3)
        for i in (0, 6):
            self.assertIn(str(38 + i * 3), rows[i].split(","))
            for row in rows[i+1:i+6]:
                self.assertIn(str(44 + i * 3), row.split(","))
        run, ms = self.poses("Run")
        self.assertEqual(ms, [50] * 12)
        rows = contacts(run, 56, 6)
        for i in (0, 6):
            for row in rows[i:i+4]:
                self.assertIn(str(44 + i * 6), row.split(","))
            self.assertEqual(rows[i+4:i+6], ["air", "air"])

    def test_recovery_and_near_arm_order(self):
        layers = self.data["layers"]
        self.assertLess(layers.index("bag and vial"), layers.index("near arm"))
        idle = self.poses("Idle")[0][0]
        for tag in ("Land", "BasicAttack", "HeavyStrike", "PalmWave"):
            with self.subTest(tag=tag):
                self.assertEqual(self.poses(tag)[0][-1], idle)

    def test_effect_contact_windows(self):
        actor, ms = self.poses("BasicAttack")
        self.assertEqual(sum(ms[:4]), 150)
        sheet(actor, ms, self.poses("Impact"), start=5)
        wave = clip(self.ctx, self.folder / "palm-wave.lua", "PalmWave")
        sheet(*self.poses("PalmWave"), wave, offset=(-24, -16))
        with self.assertRaisesRegex(ArtError, "expected one tag"):
            self.poses("Missing")
