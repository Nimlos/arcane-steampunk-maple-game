import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import config, scene_review as review  # noqa: E402


class ReviewTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.folder = self.root / "frames/gallery.out"
        self.folder.mkdir(parents=True)
        self.target = self.root / "sun.png"
        self.target.write_bytes(b"target")
        self.role = config.role(config.load(), "compositor-review")
        self.scene = dict(width=16, height=16, layers=[], cameraStops=[0, 60])
        self.slug = "meridian-gateway"
        self.layout = "docs/art/scenes/meridian-gateway/scene.json"
        names, sheets = [], []
        for i, (phase, x, t) in enumerate(review.MOTION["schedule"](dict(scene=self.scene, clips={}))):
            group = f"x{x}" if phase == "stop" else phase
            names.append(f"hash scene-{self.slug}-" + ("" if phase == "stop" else phase+"-")
                         + f"x{x}-t{t}.png")
            if not sheets or sheets[-1]["group"] != group or sheets[-1]["count"] == 4:
                path = self.folder / f"sheet-{self.slug}-{group}-{i:04}-raw.png"
                path.write_bytes(str(i).encode())
                sheets.append(dict(start=i, count=0, group=group, images={"raw": review.sha(path.read_bytes())}))
            sheets[-1]["count"] += 1
        self.names = names
        self.sheets = sheets
        self.data, self.identity = self.plan()
        self.calls = []

    def plan(self):
        self.index = ("layout\n"+"\n".join(self.names)).encode()
        manifest = self.folder / f"scene-{self.slug}-sheets.md"
        manifest.write_text(json.dumps(dict(profile={"hud": "none"}, grid=[2, 2], clips={},
                                           index=review.sha(self.index), sheets=self.sheets)))
        (self.folder.parent / "capture.md").write_text(
            f"PASS gallery {self.layout} sheets sha256 {review.sha(manifest.read_bytes())}\n")
        return review.plan(self.folder, self.slug, self.scene, self.layout, self.index)

    def launch(self, studio, images, prompt, key):
        self.calls.append(key)
        self.assertTrue(all(path.parent == studio and path.is_file() for path in images))
        self.assertEqual(images[0].read_bytes(), b"target")
        i, j = map(int, key.split("-"))
        return 0, "INSPECTED\n" + "\n".join(
            f"{s['start']:04} {s['cells'][0]} | Motion: smooth transition | Contact: boots on stone | HUD: no fixture"
            for s in self.data["sheets"][i:j])

    def inspect(self, launch):
        return review.inspect(self.role, self.folder, self.root / "progress", self.data,
                              self.identity, self.target, "review", launch)

    def test_interruption_resume_and_separate_verifier(self):
        def interrupt(*args):
            if len(self.calls) == 2:
                raise review.ProviderPause(1)
            return self.launch(*args)
        with self.assertRaises(review.ProviderPause):
            self.inspect(interrupt)
        stop, evidence = self.inspect(self.launch)
        self.assertIsNone(stop)
        self.assertEqual(evidence.count("Motion:"), len(self.sheets))
        self.assertEqual(len(set(self.calls)), len(self.calls))
        self.assertEqual(self.inspect(lambda *args: self.fail())[1], evidence)
        count = len(self.calls)
        self.role = config.role(config.load(), "compositor-verify")
        self.inspect(self.launch)
        self.assertEqual(len(self.calls), count*2)
        self.identity = "changed"
        self.inspect(self.launch)
        self.assertEqual(len(self.calls), count*3)

    def test_incomplete_packets_split_and_keep_boundaries(self):
        def limit(studio, images, prompt, key):
            i, j = map(int, key.split("-"))
            if j-i > 2:
                return 0, "INCOMPLETE"
            if i >= 3:
                self.assertIn("previous for continuity", prompt)
            return self.launch(studio, images, prompt, key)
        _, evidence = self.inspect(limit)
        self.assertEqual(evidence.count("Motion:"), len(self.sheets))
        self.assertEqual(self.inspect(lambda *args: self.fail())[1], evidence)

    def test_no_progress_cannot_pass(self):
        with self.assertRaisesRegex(ValueError, "no inspection progress"):
            self.inspect(lambda *args: (0, "PASS\n## Motion evidence\nfirst last"))

    def test_original_incomplete_verdict_is_recoverable(self):
        def partial(studio, images, prompt, key):
            i, j = map(int, key.split("-"))
            if j-i > 3:
                return 0, "NEEDS-HUMAN: Motion review is incomplete."
            return self.launch(studio, images, prompt, key)
        self.assertIsNone(self.inspect(partial)[0])
        self.assertFalse(review.incomplete("NEEDS-HUMAN: incomplete. Which target is approved?"))
        self.assertFalse(review.incomplete("NEEDS-HUMAN: owner decision on incomplete artwork"))

    def test_decision_or_defect_propagates(self):
        for verdict in ("CHANGES: bridge gap", "NEEDS-HUMAN: missing asset", "FAIL: contact"):
            self.assertEqual(self.inspect(lambda *args: (0, verdict)), (verdict, None))

    def test_reordered_or_missing_interior(self):
        self.names[9], self.names[10] = self.names[10], self.names[9]
        with self.assertRaisesRegex(ValueError, "schedule"):
            self.plan()
        self.names.pop(9)
        with self.assertRaisesRegex(ValueError, "schedule"):
            self.plan()

    def test_corrupt_sheet_or_incomplete_coverage(self):
        next(self.folder.glob("sheet-*.png")).write_bytes(b"substituted")
        with self.assertRaisesRegex(ValueError, "changed inspection"):
            self.inspect(self.launch)
        self.sheets.pop(3)
        with self.assertRaisesRegex(ValueError, "cells"):
            self.plan()

    def test_wrap_edges_use_offset_speed_and_adjacent_capture(self):
        names = [f"scene-yard-x0-t{t}.png" for t in (0, 50, 100, 150, 200)]
        scene = dict(layers=[dict(id="water", animation=dict(offsetMs=50, speed=200, travelMs=190))])
        pairs = review.wrap_pairs(scene, {"water": dict(ms=[125, 125])}, names)
        self.assertEqual(list(pairs), [(names[1], names[2]), (names[3], names[4])])

    def test_budget_survives_restart(self):
        path = self.root / "budget.json"
        with patch.object(review, "MAX_CALLS", 1):
            review.Budget(path, 60).call("one", lambda seconds: (0, "", ""))
            with self.assertRaisesRegex(ValueError, "budget"):
                review.Budget(path, 60).call("two", self.fail)

    def test_role_end_to_end_and_provider_resume(self):
        studio = self.root / "studio"
        layout = studio / self.layout
        layout.parent.mkdir(parents=True)
        layout.write_text(json.dumps(self.scene))
        (studio / "captures").mkdir()
        for entry in self.names:
            (studio / "captures" / entry.split()[1]).write_bytes(b"fixture")
        for name in ("internal/hud/hud.go", "data/maps/box-expedition.tmj", "changes.diff"):
            path = studio / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text("fixture")
        checks = self.root / "checks.md"
        checks.write_text("HEAD: new\nBASE: base\nPATCH-ID: patch")
        paused = False
        seen = []

        def execute(argv, prompt, root, env, timeout):
            nonlocal paused
            output = root.parent / "report"
            if root == studio:
                findings = (root / "inspection.md").read_text()
                self.assertEqual(findings.count("Motion:"), len(self.sheets))
                self.assertIn(findings, prompt)
                output.write_text("PASS")
                return 0, "", ""
            if len(seen) == 1 and not paused:
                paused = True
                return 1, '{"type":"error","message":"rate limit reached"}', ""
            self.assertTrue(all(Path(n).is_file() for n in argv[3::2]))
            ids = [line[:4] for line in prompt.splitlines() if line[:4].isdigit()]
            seen.extend([ids])
            output.write_text("INSPECTED\n" + "\n".join(
                f"{n} {self.names[int(n)].split()[1]} | Motion: smooth transition | Contact: boots on stone | HUD: no fixture"
                for n in ids))
            return 0, "", ""

        def run():
            return review.run(self.role, self.folder, self.root / "archive", studio, self.layout,
                              self.index, self.target, "synthesis", [checks], 60,
                              lambda root, output: ["codex", "exec"], execute, {}, self.root / "report")
        self.assertEqual(run()[0], 1)
        self.assertEqual(run()[0], 0)
        self.assertEqual((self.root / "report").read_text(), "PASS")
        self.assertEqual(len(seen), len(list(review.batches(self.sheets))))
        checks.write_text("HEAD: newer")
        self.assertEqual(run()[0], 0)
        self.assertEqual(len(seen), 2*len(list(review.batches(self.sheets))))
