import importlib.util
import io
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from contextlib import redirect_stderr
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config, scenario_check, ui_refs  # noqa: E402


class EvidenceTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)

    def test_only_ui_cards_request_the_archive(self):
        issue = self.root / "issue.md"
        for text, expected in [("Compare against #114", True), ("docs/ui/style-guide.md", True),
                               ("Use #224", True), ("See #219", True), ("#2240", False),
                               ("docs/production/art-studio-seven/README.md", True),
                               ("Fix #1142", False), ("Add a platform", False)]:
            issue.write_text(text)
            self.assertEqual(ui_refs.requested(issue), expected)

    def test_assembly_fails_closed_on_missing_or_changed_reference(self):
        studio = self.root / "docs/production/art-studio-seven"
        studio.mkdir(parents=True)
        shutil.copy(config.REPO / studio.relative_to(self.root) / "inputs.sha256", studio)
        refs = self.root / "factory/references"
        shutil.copytree(config.REPO / "factory/references", refs)
        self.assertEqual(len(list(ui_refs.assembly_images(self.root))), 7)
        hud = refs / "hud-06.png"
        hud.write_bytes(b"old preview")
        with self.assertRaisesRegex(ValueError, "hud-06"):
            list(ui_refs.assembly_images(self.root))
        hud.unlink()
        with self.assertRaises(FileNotFoundError):
            list(ui_refs.assembly_images(self.root))

    @unittest.skipUnless(importlib.util.find_spec("playwright"), "run with the art venv")
    def test_real_native_and_integer_references(self):
        from PIL import Image
        ui_refs.render(config.REPO, self.root)
        index = (self.root / "references.md").read_text()
        for name in ui_refs.ASSEMBLIES:
            self.assertIn(f"#224 assembly factory/references/{name}.png", index)
            self.assertNotIn(f"previews/{name}.html", index)
            source = config.REPO / "factory/references" / f"{name}.png"
            self.assertEqual((self.root / f"{name}-1x.png").read_bytes(), source.read_bytes())
            with Image.open(source) as native:
                for scale in (2, 3):
                    with Image.open(self.root / f"{name}-{scale}x.png") as scaled:
                        expected = native.resize(scaled.size, Image.Resampling.NEAREST)
                        self.assertEqual(expected.tobytes(), scaled.tobytes())
        for study in ui_refs.STUDIES:
            for scale in (1, 2, 3):
                path = self.root / f"{study}-{scale}x.png"
                self.assertIn(str(path), index)
                with Image.open(path) as image:
                    self.assertEqual(image.size, (640 * scale, 360 * scale))
                    self.assertIsNone(image.getcolors(maxcolors=16), path)

    def scenario(self, count):
        folder = self.root / "scenarios"
        folder.mkdir(exist_ok=True)
        path = folder / "test.json"
        path.write_text(json.dumps({"criterion": "first", "steps": [
            {"snapshot": f"frame-{n}"} for n in range(count)]}))
        return path

    def test_scenario_routes(self):
        path = self.scenario(1)
        data = json.loads(path.read_text())
        for route in ("pump", "caelbridge", "", "other", None, True, []):
            path.write_text(json.dumps(dict(data, route=route)))
            errors = list(scenario_check.check(self.root, None))
            if route in ("pump", "caelbridge"):
                self.assertEqual(errors, [])
            else:
                self.assertIn("route must be pump or caelbridge", errors[0])

    def test_snapshot_and_file_limits(self):
        self.scenario(25)
        self.assertIn("found 25", next(scenario_check.check(self.root, None)))
        path = self.scenario(24)
        self.assertEqual(list(scenario_check.check(self.root, None)), [])
        for i in range(20):
            path.with_name(f"other-{i}.json").write_text(path.read_text())
        self.assertEqual(list(scenario_check.check(self.root, None)), [])
        path.with_name("overflow.json").write_text(path.read_text())
        self.assertIn("22 scenarios", next(scenario_check.check(self.root, None)))

    def test_unchanged_criterion_warning_only_when_new_snapshots_are_added(self):
        old = self.scenario(1).read_text()
        path = self.scenario(2)
        with patch.object(scenario_check.subprocess, "run") as git:
            git.return_value.returncode = 0
            git.return_value.stdout = old
            for expected in (True, False):
                log = io.StringIO()
                with redirect_stderr(log):
                    self.assertEqual(list(scenario_check.check(self.root, "base")), [])
                self.assertEqual("frame-1" in log.getvalue(), expected)
                path.write_text(path.read_text().replace("first", "first and second"))
