import copy
import hashlib
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import artplan, config, github


class PlanTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        target = self.root / "docs/art/targets"
        target.mkdir(parents=True)
        data = b"\x89PNG\r\n\x1a\nart"
        (target / "sky.png").write_bytes(data)
        (target / "approved.json").write_text(json.dumps({"sky": hashlib.sha256(data).hexdigest()}))
        self.base = "docs/art/studies/port/sun.png"
        (self.root / self.base).parent.mkdir(parents=True)
        (self.root / self.base).write_bytes(data)
        self.plan = dict(epic=88, name="Harbour", target="sky", view="640 wide", scene="port",
                         review=163, assets=[
                             dict(mode="reuse", name="Sun", brief="Fixed sun", png=self.base),
                             dict(mode="create", name="Clouds", title="Draw clouds", brief="Soft",
                                  png="docs/art/studies/clouds/day.png", checks=["Scale", "Opacity"]),
                             dict(mode="existing", name="Crab", issue=143, brief="Already briefed",
                                  png="docs/art/studies/crab/small.png")])

    def build(self):
        return artplan.compile_plan(self.plan, self.root)

    def test_adapt_preserves_source_and_unique_folders(self):
        item = self.plan["assets"][1]
        item.update(mode="adapt", source=self.base)
        self.assertIn(self.base, self.build()["cards"][0]["body"])
        item.update(png="docs/art/studies/crab/another.png")
        with self.assertRaisesRegex(ValueError, "share a study folder"):
            self.build()

    def test_new_ground_reviews_on_epic_without_human_issue(self):
        del self.plan["review"]
        self.plan["review_checks"] = ["Check <bridge> clearance"]
        plan = self.build()
        self.assertEqual([c["label"] for c in plan["cards"]],
                         ["studio:art", "implementer:compositor"])
        self.assertIn("Check <bridge> clearance", plan["epic_checks"])
        stamp = artplan.render(plan, self.root, self.root)
        self.assertIn("Check &lt;bridge&gt;", (self.root / "review.html").read_text())
        self.plan["review_checks"] = ["Check new view"]
        self.assertNotEqual(stamp, artplan.fingerprint(self.build()))
        self.plan["review_blockers"] = [143]
        with self.assertRaisesRegex(ValueError, "existing review"):
            self.build()

    def test_graph_keeps_existing_cards_and_paths(self):
        plan = self.build()
        artist, compositor, review = plan["cards"]
        self.assertEqual(artist["body"].count("Visual target: sky"), 1)
        self.assertEqual(compositor["blockers"], ["Clouds", "#143"])
        self.assertEqual(compositor["body"].count("Scene input:"), 3)
        self.assertEqual(review["blockers"], ["Compose Harbour"])
        self.assertEqual(review["label"], "for human")
        self.assertEqual(review["key"], "#163")

    def test_approval_invalidated_by_source_change(self):
        before = artplan.fingerprint(self.build())
        (self.root / self.base).write_bytes(b"revised")
        self.assertNotEqual(before, artplan.fingerprint(self.build()))
        (self.root / "docs/art/targets/sky.png").write_bytes(b"changed")
        with self.assertRaises(ValueError):
            self.build()

    def test_invalid_assignments(self):
        for delta in [dict(png=self.base), dict(png="../bad.png"), dict(target="missing"),
                      dict(mode="adapt", source="docs/art/studies/lost/file.png"),
                      dict(blockers=[88]), dict(issue=143), dict(brief="Test\nScene: other")]:
            with self.subTest(delta=delta):
                plan = copy.deepcopy(self.plan)
                plan["assets"][1].update(delta)
                with self.assertRaises(ValueError):
                    artplan.compile_plan(plan, self.root)

    def test_held_view_withholds_assembly_and_release(self):
        self.plan["assets"].append(dict(mode="hold", name="Roots", brief="Decide the view"))
        plan = self.build()
        self.assertEqual(len(plan["cards"]), 1)
        with self.assertRaisesRegex(ValueError, "outstanding"):
            artplan.release(plan, artplan.fingerprint(plan), {}, None)

    def test_review_cannot_wait_on_unrelated_cards(self):
        self.plan["review_blockers"] = [88]
        with self.assertRaisesRegex(ValueError, "input cards"):
            self.build()

    def test_glasswater_uses_one_reference_and_retains_existing_links(self):
        source = config.REPO / "docs/art/plans/glasswater.json"
        plan = artplan.compile_plan(json.loads(source.read_text()), config.REPO)
        self.assertFalse(plan["holds"])
        artists = plan["cards"][:-2]
        compositor, review = plan["cards"][-2:]
        self.assertEqual(len(artists), 11)
        for card in artists:
            self.assertEqual(card["blockers"], ["#141"])
            self.assertEqual(card["body"].count("Visual target: glasswater-yard-v1"), 1)
        self.assertEqual(compositor["body"].count("Scene input:"), 14)
        self.assertIn("cameraStops to [0,304,640]", compositor["body"])
        self.assertEqual(len(compositor["blockers"]), 13)
        self.assertEqual(review["key"], "#163")
        self.assertIn("before #146", review["body"])
        self.assertCountEqual(review["blockers"], [compositor["key"], *compositor["blockers"]])
        stamp = artplan.render(plan, self.root)
        self.assertEqual(stamp, artplan.fingerprint(plan))

    def batch(self):
        plan = self.build()
        gh = Mock(cfg=config.load())
        gh.whoami.return_value = gh.cfg["github"]["owner_login"]
        live = {n: github.IssueCard(n, c["title"], "OPEN", c["body"], [c["label"]],
                                    None, f"id{n}", "Backlog", None, None)
                for n, c in zip([20, 21, 163], plan["cards"])}
        gh.issue.side_effect = live.__getitem__
        gh.blockers.side_effect = {20: set(), 21: {20, 143}, 163: {21}}.__getitem__
        return plan, gh, live, {"Clouds": 20, "Compose Harbour": 21}

    def test_legacy_artist_release_stops_before_any_move(self):
        plan, gh, _, ids = self.batch()
        with self.assertRaisesRegex(ValueError, "Art Studio"):
            artplan.release(plan, artplan.fingerprint(plan), ids, gh)
        plan["cards"][0]["label"] = "implementer:artist"
        with self.assertRaisesRegex(ValueError, "Art Studio"):
            artplan.release(plan, artplan.fingerprint(plan), ids, gh)
        gh.set_status.assert_not_called()

    def test_preflight_has_no_partial_writes(self):
        for problem in ("owner", "edited", "wrong label", "wrong dependency", "digest", "started"):
            plan, gh, live, ids = self.batch()
            stamp = artplan.fingerprint(plan)
            if problem == "owner":
                gh.whoami.return_value = "factory"
            elif problem == "edited":
                live[163].body += " edit"
            elif problem == "wrong label":
                live[21].labels.append("implementer:coder")
            elif problem == "wrong dependency":
                gh.blockers.side_effect = lambda n: set()
            elif problem == "started":
                live[21].status = "In progress"
            else:
                stamp = "changed"
            with self.subTest(problem=problem), self.assertRaises(ValueError):
                artplan.release(plan, stamp, ids, gh)
            gh.set_status.assert_not_called()
