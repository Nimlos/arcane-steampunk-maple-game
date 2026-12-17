import copy
import hashlib
import json
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from PIL import Image

import scene_packets
from scene_motion import PROFILES, schedule, validate_profile


class PacketTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.out = Path(tmp.name)
        self.profile = {"hud": "expedition", "camera_y": 62,
                        "details": [(700, 153, 40, 5, 100)]}
        context = patch.dict(PROFILES, {"yard": self.profile})
        context.start()
        self.addCleanup(context.stop)
        self.bundle = dict(scene=dict(width=640, height=360, layers=[
            dict(id="water", animation={})]), clips={"water": dict(ms=[125, 125])})
        self.index = self.out / "index.md"
        entries = ["layout"]
        self.frames = []
        for i, (_, x, t) in enumerate(schedule(self.bundle)):
            png = self.out / f"scene-yard-x{x}-t{t}.png"
            image = Image.new("RGBA", (640, 360), (i, 40, 220, 255))
            image.putpixel((15, 20), (10, 30, 50, 5))
            image.save(png)
            entries.append(hashlib.sha256(png.read_bytes()).hexdigest()+" "+png.name)
            self.frames.append(image)
        self.index.write_text("\n".join(entries))

    def test_cells_match_raw_and_hud_at_native_scale(self):
        sha = scene_packets.build(self.out, "yard", self.bundle, self.index)
        path = self.out / "scene-yard-sheets.md"
        self.assertEqual(hashlib.sha256(path.read_bytes()).hexdigest(), sha)
        sheet = json.loads(path.read_text())["sheets"][0]
        self.assertEqual(sheet["count"], len(self.frames))
        for mode, digest in sheet["images"].items():
            png = self.out / f"sheet-yard-x0-0000-{mode}.png"
            self.assertEqual(hashlib.sha256(png.read_bytes()).hexdigest(), digest)
            with Image.open(png) as image:
                for i, expected in enumerate(self.frames):
                    x, y = i%2*640, i//2*360
                    if mode == "raw":
                        self.assertEqual(image.crop((x, y, x+640, y+360)).tobytes(), expected.tobytes())
                    elif mode == "hud":
                        self.assertEqual(image.getpixel((x+268, y+201))[:3], (8, 8, 8))
                        self.assertEqual(image.getpixel((x+10, y+306))[:3], (150, 150, 150))
                    else:
                        self.assertEqual(image.size, (40, len(self.frames)*5))

    def test_reject_interior_frame_substitution_and_unknown_fixture(self):
        rows = self.index.read_text().splitlines()
        rows[2] = rows[1]
        self.index.write_text("\n".join(rows))
        with self.assertRaisesRegex(ValueError, "reordered"):
            scene_packets.build(self.out, "yard", self.bundle, self.index)
        self.profile["hud"] = "unrelated"
        with self.assertRaisesRegex(ValueError, "fixture"):
            scene_packets.build(self.out, "yard", self.bundle, self.index)

    def test_glasswater_geometry_and_wrap(self):
        p = copy.deepcopy(PROFILES["glasswater-station"])
        layers = [dict(id=k, x=x, y=y, parallax=scroll) for k,(x,y,scroll) in p["layers"].items()]
        bundle = dict(scene=dict(cameraStops=p["stops"], layers=layers),
                      clips={name: dict(ms=[125]*16) for name in p["periods"]})
        validate_profile(p, bundle)
        with patch.dict(layers[2], x=801), self.assertRaisesRegex(ValueError, "anchor"):
            validate_profile(p, bundle)
        with patch.dict(bundle["clips"]["Water"], ms=[125]*15), self.assertRaisesRegex(ValueError, "period"):
            validate_profile(p, bundle)
        p["contacts"][0] = ("Spring willow", 95, 114)
        with self.assertRaisesRegex(ValueError, "contact"):
            validate_profile(p, bundle)
