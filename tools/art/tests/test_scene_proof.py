import json
from pathlib import Path
import shutil
import tempfile
import unittest
from unittest.mock import patch

from PIL import Image

import scene_packets
import scene_proof as proof
import scene_reference as reference
from scene_motion import PROFILES, schedule


class SceneProofTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.ref = self.root / "ref"
        self.ref.mkdir()
        self.gallery = self.root / "candidate"
        self.layout = self.root / "scene.json"
        self.layer = dict(id="lamp", x=8, y=2, animation=dict(speed=200, offsetMs=5))
        self.scene = dict(width=16, height=8, layers=[self.layer, dict(id="other", x=0, y=0)])
        self.layout.write_text(json.dumps(self.scene))
        self.bundle = dict(scene=self.scene, clips={"lamp": dict(ms=[15, 20], start=3, width=8)})
        self.profile = {"hud": "none"}
        for ctx in (patch.dict(PROFILES, {"demo": self.profile}),
                    patch.object(proof, "renderer", return_value={"test": "1"})):
            ctx.start()
            self.addCleanup(ctx.stop)
        self.files = {}
        for name in ("lamp.lua", "lamp.png"):
            (self.root / name).write_bytes(b"approved")
            self.files[name] = proof.sha(b"approved")
        self.record = dict(version=1, revision="studio", renderer={"test": "1"}, slug="demo",
                           layout=self.scene, clips=self.bundle["clips"],
                           files=self.files, profile=self.profile)
        self.frames = []
        for i, (_, x, t) in enumerate(schedule(self.bundle)):
            name = f"scene-demo-x{x}-t{t}.png"
            self.frames.append(name)
            Image.new("RGBA", (16, 8), (i, 1, 2, 255)).save(self.ref / name)
        self.index(self.ref)
        rows = proof.inventory(self.ref, self.record, proof.sha(self.layout.read_bytes()))
        self.record["images"] = {name: [digest, proof.pixels(self.ref / name, size)]
                                 for name, (digest, size) in rows.items()}
        raw = json.dumps(self.record).encode()
        (self.ref / "reference.json").write_bytes(raw)
        self.pin = proof.sha(raw)
        shutil.copytree(self.ref, self.gallery)

    def index(self, folder):
        index = folder / "scene-demo-motion.md"
        rows = [proof.sha(self.layout.read_bytes())]
        for name in self.frames:
            rows.append(proof.sha((folder / name).read_bytes()) + " " + name)
        index.write_text("\n".join(rows) + "\n")
        scene_packets.build(folder, "demo", self.bundle, index)

    def verify(self):
        return proof.verify(self.ref, self.pin, self.root, self.layout, self.gallery,
                            self.root / "diff")

    def test_offsets_wrap_and_odd_camera_rounding(self):
        self.layer["parallax"] = 50
        clip = self.bundle["clips"]["lamp"]
        self.assertEqual(reference.pose(self.layer, clip, 3, 4, 16), [6, 2, 3])
        self.assertEqual(reference.pose(self.layer, clip, 3, 5, 16), [6, 2, 4])
        self.assertEqual(reference.pose(self.layer, clip, 3, 15, 16), [6, 2, 3])
        self.assertEqual(reference.probes(self.bundle), [0, 4, 5, 6, 14, 15, 16])
        self.layer["animation"]["travelMs"] = 100
        self.assertEqual(reference.pose(self.layer, clip, 3, 100, 16)[0], 6)

    def test_incorrect_player_wrap_stops_reference_creation(self):
        class BrokenPlayer:
            def evaluate(self, script, chunk):
                return [[[5, 2, 4], [-3, 0, 0]]]
        with self.assertRaisesRegex(ValueError, "lamp X3 t15"):
            reference.check_poses(BrokenPlayer(), self.bundle, [(3, 15)])

    def test_layout_order_and_position(self):
        for change in (lambda layers: layers.reverse(),
                       lambda layers: layers[0].update(x=9)):
            layout = json.loads(json.dumps(self.scene))
            change(layout["layers"])
            self.layout.write_text(json.dumps(layout))
            with self.assertRaises(proof.Difference):
                self.verify()

    def test_pin_and_lua_only_or_png_drift(self):
        for name in self.files:
            path = self.root / name
            path.write_bytes(b"changed")
            with self.assertRaises(proof.Hold):
                self.verify()
            path.write_bytes(b"approved")
        self.pin = "0"*64
        with self.assertRaises(proof.Hold):
            self.verify()

    def test_changed_pixel_with_valid_index(self):
        path = self.gallery / self.frames[1]
        with Image.open(path) as im:
            im.putpixel((8, 4), (255, 0, 0, 255))
            im.save(path)
        self.index(self.gallery)
        with self.assertRaisesRegex(proof.Difference, "8, 4, 9, 5"):
            self.verify()
        self.assertTrue((self.root / "diff/changed.png").is_file())
        context = json.loads((self.root / "diff/context.json").read_bytes())
        self.assertEqual(context["sequence"], self.frames[:3])

    def test_missing_frame_corrupt_sheet_recovery_and_equal_reencoding(self):
        self.assertEqual(self.verify()["decoded"], 0)
        path = self.gallery / self.frames[-1]
        path.unlink()
        with self.assertRaisesRegex(ValueError, "missing"):
            self.verify()
        with Image.open(self.ref / path.name) as im:
            im.save(path, compress_level=0)
        self.index(self.gallery)
        self.assertEqual(self.verify()["decoded"], 1)
        sheet = next(self.gallery.glob("sheet-*.png"))
        sheet.write_bytes(b"broken")
        with self.assertRaisesRegex(ValueError, "corrupt evidence"):
            self.verify()
        shutil.copyfile(self.ref / sheet.name, sheet)
        self.assertEqual(self.verify()["raw"], len(self.frames))

    def test_bad_timing_and_missing_variant(self):
        path = self.gallery / "scene-demo-sheets.md"
        manifest = json.loads(path.read_bytes())
        manifest["clips"]["lamp"]["ms"][0] += 1
        path.write_text(json.dumps(manifest))
        with self.assertRaisesRegex(proof.Difference, "timeline"):
            self.verify()
        manifest["clips"] = self.bundle["clips"]
        manifest["sheets"][0]["images"].clear()
        path.write_text(json.dumps(manifest))
        with self.assertRaisesRegex(ValueError, "variants"):
            self.verify()

    def test_interruption_restages_only_comparison_and_ignores_job_reference(self):
        (self.gallery / "reference.json").write_bytes(b"candidate replacement")
        with patch.object(proof, "inventory", side_effect=InterruptedError):
            with self.assertRaises(InterruptedError):
                self.verify()
        self.assertEqual(self.verify()["decoded"], 0)
        with patch.object(proof, "renderer", return_value={"test": "2"}):
            with self.assertRaises(proof.Hold):
                self.verify()

    def test_rejects_reordered_capture_even_with_updated_index_digest(self):
        path = self.gallery / "scene-demo-motion.md"
        rows = path.read_text().splitlines()
        rows[1], rows[2] = rows[2], rows[1]
        path.write_text("\n".join(rows) + "\n")
        sheets = self.gallery / "scene-demo-sheets.md"
        manifest = json.loads(sheets.read_bytes())
        manifest["index"] = proof.sha(path.read_bytes())
        sheets.write_text(json.dumps(manifest))
        with self.assertRaisesRegex(ValueError, "out-of-order"):
            self.verify()
