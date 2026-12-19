import importlib.util
import io
import json
from pathlib import Path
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
                               ("Fix #1142", False), ("Add a platform", False)]:
            issue.write_text(text)
            self.assertEqual(ui_refs.requested(issue), expected)

    @unittest.skipUnless(importlib.util.find_spec("playwright"), "run with the art venv")
    def test_real_native_and_integer_references(self):
        from PIL import Image
        ui_refs.render(config.REPO, self.root)
        index = (self.root / "references.md").read_text()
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

    def test_snapshot_and_file_limits(self):
        self.scenario(17)
        self.assertIn("found 17", next(scenario_check.check(self.root, None)))
        path = self.scenario(16)
        self.assertEqual(list(scenario_check.check(self.root, None)), [])
        for i in range(17):
            path.with_name(f"other-{i}.json").write_text(path.read_text())
        self.assertEqual(list(scenario_check.check(self.root, None)), [])
        path.with_name("overflow.json").write_text(path.read_text())
        self.assertIn("19 scenarios", next(scenario_check.check(self.root, None)))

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
