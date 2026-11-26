import os
import subprocess
import unittest

from PIL import Image

from tests.helpers import TempRepoCase, make_repo, run_cli

TINY_PAINT = """// Brief: test wash
export const meta = { w: 64, h: 64, seed: 1, paper: "#f4efe2" }

export default function draw(brush, W, H) {
  brush.noStroke()
  brush.fill("#7fa7c9", 90)
  brush.rect(0, 0, W, H * 0.6)
}
"""


@unittest.skipUnless(os.environ.get("ART_CONCEPT_TESTS") == "1", "needs Chromium: set ART_CONCEPT_TESTS=1")
class ConceptTest(TempRepoCase):
    def test_concept_renders_and_leaves_pixelaite_clean(self):
        ctx = make_repo(self.tmp)
        d = ctx.assets / "concept/test"
        d.mkdir(parents=True)
        (d / "paint.js").write_text(TINY_PAINT)
        p = run_cli(ctx, "concept", str(d))
        self.assertEqual(p.returncode, 0, p.stdout + p.stderr)
        self.assertEqual(Image.open(d / "render.png").size, (64, 64))
        self.assertTrue((d / "preview.png").exists())
        status = subprocess.run(["git", "-C", str(ctx.pixelaite), "status", "--porcelain"],
                                capture_output=True, text=True).stdout
        self.assertEqual(status, "")

    def test_concept_without_paint_js_fails_cleanly(self):
        ctx = make_repo(self.tmp)
        d = ctx.assets / "concept/empty"
        d.mkdir(parents=True)
        p = run_cli(ctx, "concept", str(d))
        self.assertEqual(p.returncode, 1)
        self.assertIn("paint.js", p.stderr)
        self.assertNotIn("Traceback", p.stderr)


if __name__ == "__main__":
    unittest.main()
