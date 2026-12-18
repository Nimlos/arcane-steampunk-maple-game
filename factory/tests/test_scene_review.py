import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))
from factorykit import config, scene_review as review  # noqa: E402


class ReviewTest(unittest.TestCase):
    def test_packet_coverage_binds_turnaround_and_capture_bytes(self):
        captures = self.root / "captures"
        captures.mkdir()
        sheets, lines, rows = [], [], ["layout"]
        for i, group in enumerate(("out", "back")):
            name = f"scene-test-{group}-x1-t{i}.png"
            blob = group.encode()
            (captures / name).write_bytes(blob)
            rows.append(f"{review.sha(blob)} {name}")
            files = {f"{group}-{mode}": group for mode in ("raw", "hud", "detail")}
            sheet = dict(group=group, cells=[name], files=files, start=i)
            sheets.append(sheet)
            lines.append(f"INSPECTED\n{review.citation(sheet)} | Motion: smooth pan "
                         "| Contact: feet planted | HUD: bar visible")
        index = "\n".join(rows).encode()
        findings = "\n".join(lines)

        def audit(text=findings):
            return review.coverage(self.root, self.root, {"sheets": sheets}, index, text)

        review.atomic(self.root / "delivery-0001.json",
                      dict(key="0000-0001", images=sheets[0]["files"]))
        second = self.root / "delivery-0002.json"
        with self.assertRaisesRegex(ValueError, "incomplete packet"):
            audit(lines[0])
        with self.assertRaisesRegex(ValueError, "invalid findings"):
            audit("\n".join(reversed(lines)))
        for missing in ("out-hud", "back-raw", "back-detail", None):
            images = sheets[0]["files"] | sheets[1]["files"]
            images.pop(missing, None)
            review.atomic(second, dict(key="0001-0002", images=images))
            if missing:
                with self.assertRaisesRegex(ValueError, "delivery or context"):
                    audit()
        self.assertIn("1 cross-packet", audit())
        self.assertIn("out-x1-t0.png -> scene-test-back-x1-t1.png", audit())
        (captures / name).write_bytes(b"changed")
        with self.assertRaisesRegex(ValueError, "differs from index"):
            audit()

    def test_junction_distinguishes_crop_entry_and_root_entry(self):
        def sheet(group, xs):
            return dict(group=group, cells=[f"scene-glasswater-station-{group}-x{x}-t0.png"
                                           for x in xs])
        data = dict(sheets=[sheet("out", [448, 484, 485, 640]),
                            sheet("back", [639, 571, 567, 485, 484]), sheet("x640", [640])])
        views = review.junction_views(data)
        self.assertEqual(list(views.values()), [
            "X448 edge 658 outside right", "X484 edge 640 outside right",
            "X485 edge 639 in view", "X640 edge 562 in view", "X639 edge 562 in view",
            "X571 edge 596 in view", "X567 edge 598 in view", "X485 edge 639 in view",
            "X484 edge 640 outside right"])
        self.assertIn("X640 edge 562 in view", data["sheets"][-1]["junction"])
        data["sheets"][1]["cells"].pop()
        with self.assertRaisesRegex(ValueError, "missing Glasswater"):
            review.junction_views(data)

    def test_glasswater_edge_requires_complete_matching_sequence(self):
        with patch.object(review.subprocess, "run") as run:
            result = run.return_value
            result.returncode, result.stderr = 0, ""
            result.stdout = review.EDGE_REFERENCE + "\n"
            self.assertIn("408 in-view", review.glasswater_edge(self.root))
            for result.stdout in ("", "407 " + review.EDGE_REFERENCE[4:], "408 " + "0"*64):
                with self.assertRaises(ValueError):
                    review.glasswater_edge(self.root)
            result.stdout, result.returncode = review.EDGE_REFERENCE, 1
            with self.assertRaises(ValueError):
                review.glasswater_edge(self.root)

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
                self.assertIn("CONTEXT ONLY", prompt)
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

    def test_glasswater_uses_pinned_reference_and_checks_parsed_scene(self):
        blob = (config.REPO / review.GLASSWATER_REFERENCE).read_bytes()
        scene = json.loads(blob)
        message = review.stage_glasswater(self.root, scene)
        self.assertIn(review.sha(blob), message)
        self.assertIn("behind the opaque willow", message)
        self.assertIn("(561,114) and (562,114)", message)
        self.assertIn("Report any separation", message)
        self.assertEqual((self.root / review.GLASSWATER_REFERENCE).read_bytes(), blob)
        scene["layers"][0]["x"] += 1
        with self.assertRaisesRegex(ValueError, "layout mismatch"):
            review.stage_glasswater(self.root, scene)
        with patch.object(review, "read", return_value=json.dumps(scene).encode()):
            with self.assertRaisesRegex(ValueError, "reference hash"):
                review.stage_glasswater(self.root, scene)

    def test_glasswater_wraps_follow_visible_reeds(self):
        scene = json.loads((config.REPO / review.GLASSWATER_REFERENCE).read_bytes())
        reeds = [layer for layer in scene["layers"] if layer["id"].startswith("Bank vegetation")]
        clips = {layer["id"]: dict(ms=[125]*32, width=48) for layer in reeds}
        scene["layers"] = reeds
        sheets = [dict(group=f"x{x}", cells=[f"scene-yard-x{x}-t{t}.png"
                                             for t in range(0, 4001, 125)])
                  for x in scene["cameraStops"]]
        data = dict(sheets=sheets, clips=clips)
        pairs = review.review_pairs(scene, data, "glasswater-station")
        self.assertEqual(len(pairs), 9)
        for i, layer in enumerate(reeds):
            x = [0, 0, 0, 0, 0, 304, 640, 640, 640][i]
            end = 4000 - i*375
            pair = tuple(f"scene-yard-x{x}-t{t}.png" for t in (end-125, end))
            self.assertEqual(pairs[pair], [layer["id"]])
        scene["cameraStops"] = [0]
        with self.assertRaisesRegex(ValueError, "no visible wrap"):
            review.review_pairs(scene, data, "glasswater-station")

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
            self.assertEqual(Path(env["TMPDIR"]), root.parent)
            if root != studio:
                self.assertEqual(root.parent.parent, studio.parent)
                self.assertFalse(root.is_relative_to(studio))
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


class RoundSixTest(unittest.TestCase):
    def setUp(self):
        # Actual final messages from the four Codex turns, including both one-sheet retries.
        fixture = Path(__file__).parent / "fixtures/compositor-round6.txt"
        self.responses = fixture.read_text().strip().split("\n\n")
        times = [0, 50, 100, 125, 150, 200, 250, 300, 350, 375, 400, 450,
                 500, 550, 600, 625, 650, 700, 750, 800, 850, 875, 900, 950]
        self.sheets = []
        for i in range(0, 24, 4):
            names = [f"scene-glasswater-station-x0-t{t}.png" for t in times[i:i+4]]
            self.sheets.append(dict(start=i, group="x0", cells=names, files={}))

    def test_exact_round_six_replies_have_wrong_citation(self):
        self.assertEqual(len(self.responses), 4)
        for response, size in zip(self.responses, [6, 3, 1, 1]):
            batch = self.sheets[:size]
            self.assertEqual(len(response.splitlines()), size+1)
            self.assertFalse(review.valid(response, batch))
            error = review.rejection(response, batch)
            self.assertIn("expected source citation 0000 scene-glasswater-station-x0-t0.png", error)
            self.assertIn("sheet-glasswater-station-x0-0000-raw.png", error)

    def test_rejection_is_actionable_without_awarding_credit(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp).resolve()
            target = root / "target.png"
            target.write_bytes(b"test")
            role = config.role(config.load(), "compositor-review")
            prompts = []

            def launch(studio, images, prompt, key):
                self.assertTrue((studio / ".tmp").is_dir())
                prompts.append(prompt)
                return 0, self.responses[-2 if len(prompts) == 1 else -1]

            data = dict(sheets=self.sheets[:1], grid=[2, 2], size=[640, 360],
                        profile=review.MOTION["PROFILES"]["glasswater-station"])
            with self.assertRaisesRegex(ValueError, "expected source citation"):
                review.inspect(role, root, root, data, "fixture", target, "", launch)
            self.assertEqual(len(prompts), 2)
            self.assertIn("offscreen / offscreen", prompts[0])
            self.assertIn("0000 scene-glasswater-station-x0-t0.png |", prompts[0])
            self.assertIn("Prior response rejected", prompts[1])
            work = root / role.name / "fixture"
            self.assertFalse((work / "0000-0001.json").exists())
            for i in range(2):
                record = json.loads((work / f"0000-0001.rejected-{i}.json").read_text())
                self.assertEqual(record["response"], self.responses[2+i])

    def test_exact_row_order_and_evidence_fields(self):
        batch = self.sheets[:2]
        fields = " | Motion: rotating wheel | Contact: boots on stone | HUD: strip below feet"
        lines = [review.citation(s)+fields for s in batch]
        text = "INSPECTED\n"+"\n".join(lines)
        self.assertTrue(review.valid(text, batch))
        for bad in (text.replace("t0.png", "t150.png"), text.replace("0004", "0000"),
                    text.replace("t0.png", "t0.png.fake"), text.replace("Contact:", "Motion:"),
                    text.replace("strip below feet", "not inspected"), text.replace("rotating wheel", "        "),
                    text+" invented.png", text+"\n"+lines[-1], text.splitlines()[0]):
            self.assertFalse(review.valid(bad, batch), bad)

    def test_detail_crop_visibility_at_camera_edges(self):
        data = dict(size=[640, 360], profile=review.MOTION["PROFILES"]["glasswater-station"])
        sheet = dict(cells=[f"scene-yard-out-x{x}-t0.png" for x in (0, 304, 640)])
        self.assertIn("rows 3 / rows 2,3", review.detail_coverage(sheet, data))
