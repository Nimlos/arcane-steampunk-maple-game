import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import artist, config, gitx, workers  # noqa: E402
from test_gitx import make_repo  # noqa: E402


class ArtistTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.tree = make_repo(self.root)
        self.card = self.root / "card"
        self.card.mkdir()
        self.main = self.root / "main"
        artist.write(self.main, {".claude/skills/sprite/SKILL.md": b"sprite",
                                 "tools/pixelaite/CLAUDE.md": b"px"})
        artist.write(self.tree, {"docs/art/style-guide.md": b"guide", "docs/vision.md": b"vision",
                                 "assets/palette.lua": b"palette"})
        gitx.git(self.tree, "add", ".")
        gitx.git(self.tree, "commit", "-m", "fixture")
        self.head = gitx.head(self.tree)
        self.issue = self.card / "issue.md"
        self.issue.write_text("Make a hat")

    def launch(self, name, draw, verdict, code=0):
        role = config.role(config.load(), name)
        self.assertEqual(role.runtime, "codex")
        kind = artist.ROLES[name]

        def execute(argv, prompt, root, env, timeout):
            self.assertIn("Make a hat", prompt)
            self.assertIn("--ignore-user-config", argv)
            self.assertIn("permissions.factory_artist.network.enabled=false", argv)
            self.assertIn('default_permissions="factory_artist"', argv)
            self.assertNotIn("GH_TOKEN", env)
            self.assertNotIn(str(self.tree), " ".join(argv))
            self.assertFalse((root / ".git").exists())
            draw(root)
            Path(argv[argv.index("--output-last-message") + 1]).write_text(verdict)
            return code, "", ""

        with mock.patch.object(config, "REPO", self.main), \
                mock.patch.object(artist.shutil, "which", return_value=sys.executable), \
                mock.patch.object(workers, "_run", side_effect=execute), \
                mock.patch.dict(os.environ, {"GH_TOKEN": "private"}):
            return workers.run_worker(role, kind, self.tree, self.card, {"Base": "origin/main"},
                                      [self.issue], self.card / f"{kind}.md")

    def test_only_accepted_files_commit_and_reviewers_are_isolated(self):
        path = "assets/gear/hat/sprite.lua"
        study = "docs/art/studies/wave/frame-1.png"

        def draw(root):
            artist.write(root, {path: b"hat", study: b"frame",
                                "assets/gear/hat/preview.png": b"local", "misc": b"scratch"})

        self.assertEqual(self.launch("artist", draw, "DONE").verdict, "DONE")
        head = gitx.head(self.tree)
        self.assertEqual(set(gitx.changed_paths(self.tree, self.head, head)), {path, study})
        for name in ("artist-review", "artist-verify"):
            self.assertEqual(self.launch(name, lambda d: (d / path).write_bytes(b"edit"),
                                         "PASS").verdict, "PASS")
            self.assertEqual((self.tree / path).read_bytes(), b"hat")
            self.assertTrue(gitx.is_clean(self.tree))
            self.assertEqual(gitx.head(self.tree), head)

    def test_drops_new_files_it_does_not_import_and_says_so(self):
        study = "docs/art/studies/wave/frame-1.png"
        notes = "docs/art/studies/wave/review.md"
        extra = "assets/gear/hat/notes.txt"

        def draw(root):
            artist.write(root, {study: b"frame", notes: b"notes", extra: b"x"})

        r = self.launch("artist", draw, "DONE\n\nreport")
        self.assertEqual(r.verdict, "DONE")
        self.assertEqual(set(gitx.changed_paths(self.tree, self.head, gitx.head(self.tree))),
                         {study})
        self.assertTrue(gitx.is_clean(self.tree))
        report = (self.card / "implement.md").read_text()
        self.assertIn("## Dropped by the launcher", report)
        self.assertIn(f"- {extra}\n- {notes}\n", report)

    def test_rejects_art_lock_and_symlink_before_import(self):
        for change in (lambda d: (d / "assets/palette.lua").write_text("edit"),
                       lambda d: (d / "assets/gear").symlink_to(self.main),
                       lambda d: (d / "assets/palette.lua").unlink()):
            self.assertEqual(self.launch("artist", change, "DONE").verdict, "BLOCKED")
            self.assertTrue(gitx.is_clean(self.tree))
            self.assertEqual(gitx.head(self.tree), self.head)

    def test_failed_or_blocked_worker_cannot_deliver(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"partial"})

        self.assertIsNone(self.launch("artist", draw, "DONE", code=1).verdict)
        self.assertEqual(self.launch("artist", draw, "BLOCKED: decision").verdict, "BLOCKED")
        self.assertTrue(gitx.is_clean(self.tree))
        self.assertEqual(gitx.head(self.tree), self.head)

    def test_patch_available_without_inlining_it(self):
        path = "docs/art/studies/test/pose"
        lua = b"unique line in a long script"
        header = b"\x89PNG\r\n\x1a\n" + bytes(8) + bytes.fromhex("0000028000000168")
        artist.write(self.tree, {path + ".lua": lua, path + ".png": header})
        gitx.git(self.tree, "add", "docs")
        gitx.git(self.tree, "commit", "-m", "study")
        text = artist.manifest(self.tree, self.head, self.root, artist.files(self.tree))
        self.assertIn(path + ".png (640x360 px)", text)
        self.assertNotIn(lua.decode(), text)
        self.assertIn(lua.decode(), (self.root / "changes.diff").read_text())

    def test_gate_summary_keeps_lint_and_full_failure(self):
        path = self.card / "checks.md"
        path.write_text("GATE: PASS\nHEAD: abc\nverbose build\nart lint passed (4 assets)")
        self.assertEqual(artist.card_input(path), "GATE: PASS\nHEAD: abc\nart lint passed (4 assets)")
        path.write_text("GATE: FAIL\nfull diagnostics")
        self.assertEqual(artist.card_input(path), path.read_text())
