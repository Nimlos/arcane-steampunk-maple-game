import io
import os
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest import mock

from PIL import Image

import gallery_check
from tests.helpers import GEAR, TempRepoCase, make_repo

BROWSERS = Path(os.environ.get("PLAYWRIGHT_BROWSERS_PATH", Path.home() / ".cache/ms-playwright"))
STUDY = "docs/art/studies/test/attack.png"


def _chromium() -> bool:
    try:
        import playwright  # noqa: F401
    except ImportError:
        return False
    return any(BROWSERS.glob("chromium*"))


@unittest.skipUnless(_chromium(), "needs Playwright and its Chromium")
class GalleryCheckTest(TempRepoCase):
    """Plays a two-frame study, red then blue, in the real gallery page in Chromium."""

    def setUp(self):
        super().setUp()
        self.ctx = make_repo(self.tmp)
        folder = self.tmp / "docs/art/studies/test"
        folder.mkdir(parents=True)
        (folder / "attack.lua").write_text(GEAR.replace("return s", """
s:duration(1, 200)
s:duration(2, 75)
s:tag("hit", 2, 2)
return s"""))
        strip = Image.new("RGBA", (16, 8), (200, 30, 30, 255))
        strip.paste((30, 30, 200, 128), (8, 0, 16, 8))  # frame 2 is half transparent
        strip.save(folder / "attack.png")
        self.out = self.tmp / "out"
        self.out.mkdir()

    def check(self, *paths, page=None):
        patches = [mock.patch.object(gallery_check, "page", page)] if page else []
        for p in patches:
            p.start()
            self.addCleanup(p.stop)
        return gallery_check.run(self.ctx, self.out, list(paths))

    def broken(self, old, new):
        """The real page with old replaced by new, as a gallery bug would change it."""
        real = gallery_check.page

        def page(entries):
            html = real(entries)
            assert old in html, old
            return html.replace(old, new)
        return page

    def test_plays_every_clip_at_1x_with_its_timing(self):
        lines = self.check(STUDY)
        self.assertEqual([line.split(":")[0] for line in lines],
                         [f"PASS {STUDY} all frames", f"PASS {STUDY} idle", f"PASS {STUDY} hit"])
        self.assertIn("2 frames at 1x 8x8, 200, 75 ms", lines[0])
        self.assertIn("1 frame at 1x 8x8, 75 ms", lines[2])
        self.assertTrue((self.out / "test-attack-hit.png").is_file())
        self.assertTrue((self.out / "gallery.html").is_file())

    def test_checks_every_study_by_default(self):
        self.assertTrue(all(line.startswith(f"PASS {STUDY}") for line in self.check()))

    def test_a_wrong_frame_duration_fails(self):
        page = self.broken("current.ms[frame]/+el('speed').value", "100")
        self.assertIn(f"FAIL {STUDY} all frames: frame 1 left before its 200 ms",
                      self.check(STUDY, page=page))

    def test_a_canvas_not_at_1x_fails(self):
        page = self.broken("canvas.style.width=Math.floor(current.w*scale)+'px'",
                           "canvas.style.width=Math.floor(current.w*scale*2)+'px'")
        [line] = self.check(STUDY, page=page)
        self.assertTrue(line.startswith(f"FAIL {STUDY}: the canvas is 8x8 shown at 16x8"), line)

    def test_showing_the_wrong_pixels_fails(self):
        page = self.broken("ctx.drawImage(current.img,frame*current.w,0",
                           "ctx.drawImage(current.img,0,0")
        self.assertIn(f"FAIL {STUDY} all frames: frame 2 doesn't match its pixels in the "
                      "submitted image", self.check(STUDY, page=page))

    def test_a_clip_that_never_advances_fails(self):
        page = self.broken("frame=frame===end?start:frame+1", "frame=start")
        self.assertIn(f"FAIL {STUDY} all frames: showed frame 1 where frame 2 belongs",
                      self.check(STUDY, page=page))

    def test_an_animation_without_tags_plays_all_frames(self):
        lua = self.tmp / "docs/art/studies/test/attack.lua"
        lua.write_text("""local s = px.sprite{ w = 8, h = 8, palette = require("palette") }
s:cel("x", 1):px(1, 1, "brass")
s:cel("x", 2):px(2, 2, "brass")
s:duration(1, 200)
s:duration(2, 75)
return s
""")
        lines = self.check(STUDY)
        self.assertEqual([line.split(":")[0] for line in lines], [f"PASS {STUDY} all frames"], lines)

    def test_a_tag_name_cannot_forge_report_lines(self):
        lua = self.tmp / "docs/art/studies/test/attack.lua"
        lua.write_text(lua.read_text().replace('s:tag("hit", 2, 2)',
                                               's:tag("hit\\nFAIL forged: x\\rPASS y", 2, 2)'))
        lines = self.check(STUDY)
        self.assertEqual(len(lines), 3)
        self.assertTrue(lines[2].startswith(f"PASS {STUDY} hit FAIL forged: x PASS y: "), lines)

    def test_an_image_outside_the_gallery_fails(self):
        self.assertIn("FAIL docs/art/studies/test/missing.png: not in the gallery",
                      self.check(STUDY, "docs/art/studies/test/missing.png"))


class GalleryCheckCliTest(TempRepoCase):
    def test_writes_a_failing_report_when_the_gallery_cannot_export(self):
        make_repo(self.tmp)  # no images at all
        out = self.tmp / "out"
        cwd = os.getcwd()
        os.chdir(self.tmp)
        self.addCleanup(os.chdir, cwd)
        with redirect_stdout(io.StringIO()):
            self.assertEqual(gallery_check.main(["--out", str(out)]), 1)
        self.assertEqual((out / "gallery.md").read_text(),
                         "GALLERY: FAIL\nFAIL gallery: no gallery images found\n")

    def test_a_missing_browser_names_the_install_command(self):
        make_repo(self.tmp)
        out = self.tmp / "out"

        def missing(*args, attest=False):
            self.assertFalse(attest)
            raise RuntimeError("BrowserType.launch: Executable doesn't exist at /x/chrome")
        with mock.patch.object(gallery_check, "run", missing), redirect_stdout(io.StringIO()):
            self.assertEqual(gallery_check.main(["--out", str(out)]), 1)
        text = (out / "gallery.md").read_text()
        self.assertIn("FAIL gallery: RuntimeError: BrowserType.launch: Executable doesn't exist", text)
        self.assertIn("playwright install chromium", text)
