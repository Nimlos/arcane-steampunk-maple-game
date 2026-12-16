import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config, ground


class GroundTest(unittest.TestCase):
    def setUp(self):
        self.plan = json.loads((config.REPO / "docs/production/example.json").read_text())

    def briefs(self):
        return ground.preview(self.plan).split("## Coder previews for owner review")[1]

    def test_preview_keeps_existing_tasks_and_questions_out_of_batch(self):
        text = self.briefs()
        self.assertEqual(text.count("implementer:coder"), 1)
        self.assertIn("Build the canal route", text)
        self.assertNotIn("Draw the steps", text)
        self.assertNotIn("Which landing", text)
        self.assertNotIn("Show the approved", text)
        self.plan["decisions"]["scene"] = "Owner accepted v2"
        self.assertIn("Blocked by route, #9003", self.briefs())
        self.plan["work"][2]["issue"] = 9004
        self.assertIn("Blocked by #9004, #9003", self.briefs())
        self.assertNotIn("Build the canal route", self.briefs())

    def test_missing_layout_and_held_prerequisites(self):
        self.plan["decisions"]["scene"] = "Approved"
        self.plan["decisions"]["layout"] = None
        self.assertNotIn("implementer:", self.briefs())
        self.plan["decisions"]["layout"] = "Approved"
        self.plan["work"][-1]["after"] = ["encounter"]
        self.assertNotIn("Show the approved", self.briefs())

    def test_invalid_assignments(self):
        for delta in [dict(checks=[]), dict(issue=9001), dict(issue=9003),
                      dict(key="layers"), dict(after=["render"]), dict(kind="review")]:
            with self.subTest(delta=delta), self.assertRaises(ValueError):
                ground.preview({**self.plan, "work": self.plan["work"][:2] +
                                [{**self.plan["work"][2], **delta}]})
