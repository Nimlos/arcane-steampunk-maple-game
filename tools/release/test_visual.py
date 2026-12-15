"""Offline screenshot checks. Pillow is installed with the game's art tools."""
from pathlib import Path
import tempfile
import unittest

try:
    from PIL import Image
except ImportError:
    raise unittest.SkipTest("requires the art virtual environment")

from visual import FRAMES, compare


class VisualTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.actual = Path(tmp.name) / "actual"
        self.ref = Path(tmp.name) / "reference"
        for folder in (self.actual, self.ref):
            folder.mkdir()
            for index, name in enumerate(FRAMES):
                Image.new("RGB", (640, 360), (10 * index, 10, 10)).save(folder / name)

    def test_pixel_diff_and_native_rounding(self):
        compare(self.actual, self.ref)
        path = self.actual / "menu.png"
        frame = Image.open(path)
        frame.putpixel((1, 1), (12, 10, 10))
        frame.save(path)
        compare(self.actual, self.ref, tolerance=2)
        with self.assertRaisesRegex(ValueError, "menu.png"):
            compare(self.actual, self.ref)
        self.assertTrue((self.actual / "diff-menu.png").exists())
        frame.putpixel((1, 1), (13, 10, 10))
        frame.save(path)
        with self.assertRaises(ValueError):
            compare(self.actual, self.ref, tolerance=2)

    def test_unchanged_tabs_or_wrong_size_fail_without_a_reference(self):
        path = self.actual / "next-tab.png"
        path.write_bytes((self.actual / "menu.png").read_bytes())
        with self.assertRaisesRegex(ValueError, "distinct"):
            compare(self.actual)
        Image.new("RGB", (320, 180)).save(path)
        with self.assertRaisesRegex(ValueError, "resolution"):
            compare(self.actual)
