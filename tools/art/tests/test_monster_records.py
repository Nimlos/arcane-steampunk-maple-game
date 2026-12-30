import json
import tempfile
import unittest
from pathlib import Path

from monster_records import LIBRARY, load


ROOT = Path(__file__).resolve().parents[3]


class MonsterRecordsTest(unittest.TestCase):
    def test_existing_forms_and_legacy_placements(self):
        forms = {row["id"]: row for row in load(ROOT)}
        ordinary, tough = forms["dewclaw-ordinary"], forms["dewclaw-tough"]
        self.assertEqual(ordinary["speciesId"], tough["speciesId"])
        self.assertIn("Reedbank Trail", ordinary["appearances"])
        self.assertIn("Pumping station · Yard", ordinary["appearances"])
        self.assertIn("Pumping station · Pipe", tough["appearances"])
        self.assertNotEqual(tough["sounds"], ordinary["sounds"])
        self.assertNotEqual(tough["sounds"], forms["river-ram"]["sounds"])
        self.assertEqual("Corrupted", forms["leaf-tailed-dormouse"]["corruption"])
        self.assertEqual("Healthy", forms["river-ram"]["corruption"])

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.path = self.root / LIBRARY / "dewclaw.json"
        self.path.parent.mkdir(parents=True)
        self.species = json.loads((ROOT / LIBRARY / self.path.name).read_text())
        self.form = self.species["forms"][0]
        self.study = self.form.pop("study")
        self.species["forms"] = [self.form]
        for name in (self.form["source"], self.form["concept"], *self.form["sounds"].values()):
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
        (self.root / self.form["source"]).with_suffix(".png").touch()
        for name in ["data/tuning.json", *(p["map"] for p in self.form["placements"])]:
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes((ROOT / name).read_bytes())

    def read(self):
        self.path.write_text(json.dumps(self.species))
        return load(self.root)

    def test_study_cannot_change_identity_or_tuning(self):
        for key in ("id", "tuning", "placements"):
            self.form["study"] = dict(self.study, **{key: "changed"})
            with self.assertRaisesRegex(ValueError, "study must provide"):
                self.read()

    def test_tuning_is_live_and_independent_of_rank(self):
        self.form["rank"] = "Elite"
        path = self.root / "data/tuning.json"
        data = json.loads(path.read_text())
        data["monsters"]["ordinary"].update(width_px=27, hp=44)
        path.write_text(json.dumps(data))
        row, = self.read()
        self.assertEqual(27, row["contact"][0])
        self.assertEqual(44, row["stats"]["HP"])

    def test_concept_can_omit_art_and_combat(self):
        self.form.update(status="Concept", source=None, concept=None, sounds={}, placements=[])
        for key in ("tuning", "anchor"):
            del self.form[key]
        row, = self.read()
        self.assertIsNone(row["contact"])
        self.assertEqual({}, row["stats"])

    def test_registered_sprite_requires_render_png(self):
        self.form["source"] = "assets/sprites/dewclaw/sprite.lua"
        lua = self.root / self.form["source"]
        lua.parent.mkdir(parents=True)
        lua.touch()
        with self.assertRaisesRegex(ValueError, "render.png"):
            self.read()
        lua.with_name("render.png").touch()
        row, = self.read()
        self.assertEqual(self.form["source"], row["source"])

    def test_invalid_records(self):
        for change, reason in [
            (dict(level=[3, 5]), "fixed level"),
            (dict(level=True), "fixed level"),
            (dict(status="Game-ready", level=None), "requires level"),
            (dict(concept="missing.png"), "reference"),
            (dict(source="../outside.lua"), "reference"),
            (dict(sounds={"patrol": "missing.wav"}), "reference"),
            (dict(anchor=[-1, 0]), "anchor"),
            (dict(tuning="unknown"), "tuning"),
            (dict(placements=[dict(self.form["placements"][0], actor="Dormouse")]), "placement"),
            (dict(placements=[dict(self.form["placements"][0], level=4)]), "placement"),
            (dict(placements=[{"map": "data/routes/caelbridge/reedbank.json"}]), "placement"),
        ]:
            with self.subTest(change=change):
                self.species["forms"] = [dict(self.form, **change)]
                with self.assertRaisesRegex(ValueError, reason):
                    self.read()

    def test_repeated_patrol_cannot_override_level(self):
        path = self.root / self.form["placements"][0]["map"]
        data = json.loads(path.read_text())
        data["patrols"][-1]["level"] = 19
        path.write_text(json.dumps(data))
        with self.assertRaisesRegex(ValueError, "override form level"):
            self.read()

    def test_duplicate_ids(self):
        other = self.path.with_name("copy.json")
        other.write_text(json.dumps(self.species))
        with self.assertRaisesRegex(ValueError, "duplicate species"):
            self.read()
        self.species["id"] = "other"
        with self.assertRaisesRegex(ValueError, "duplicate form"):
            self.read()
