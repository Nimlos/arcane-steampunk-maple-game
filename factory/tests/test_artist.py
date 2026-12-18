import errno
import hashlib
import json
import os
import subprocess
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

    def launch(self, name, draw, verdict, code=0, extra=(), *, delivery=None):
        role = config.role(config.load(), name)
        self.assertEqual(role.runtime, "codex")
        kind = artist.ROLES[name]

        def execute(argv, prompt, root, env, timeout):
            self.assertIn("Make a hat", prompt)
            self.prompt = prompt
            self.assertIn("--ignore-user-config", argv)
            self.assertIn("permissions.factory_artist.network.enabled=false", argv)
            self.assertIn('default_permissions="factory_artist"', argv)
            self.assertNotIn("GH_TOKEN", env)
            self.assertEqual(Path(env["TMPDIR"]), root.parent)
            self.assertEqual(root.parent.parent, workers.worker_dir(self.card) / "out")
            self.assertNotIn("ms-playwright", " ".join(argv))
            self.assertNotIn(str(self.tree), " ".join(argv))
            self.assertFalse((root / ".git").exists())
            if "--image" in argv:
                image = Path(argv[argv.index("--image") + 1])
                self.assertEqual(image.parent, root)
                self.assertIn(f"Attached visual target: {image.name}", prompt)
            else:
                self.assertNotIn("Attached visual target:", prompt)
            draw(root)
            Path(argv[argv.index("--output-last-message") + 1]).write_text(verdict)
            return code, "", ""

        with mock.patch.object(config, "REPO", self.main), \
                mock.patch.object(artist.shutil, "which", return_value=sys.executable), \
                mock.patch.object(workers, "_run", side_effect=execute), \
                mock.patch.dict(os.environ, {"GH_TOKEN": "private"}):
            return workers.run_worker(role, kind, self.tree, self.card, {"Base": "origin/main"},
                                      [self.issue, *extra], self.card / f"{kind}.md", delivery=delivery)

    def scene_fixture(self):
        blob = b"\x89PNG\r\n\x1a\nfixture"
        artist.write(self.main, {"internal/hud/hud.go": b"approved HUD",
                                 "data/maps/box-expedition.tmj": b"approved map",
                                 "docs/art/targets/sun.png": blob,
                                 "docs/art/targets/approved.json": json.dumps(
                                     {"sun": hashlib.sha256(blob).hexdigest()}).encode()})
        self.image = "docs/art/studies/hat/hat.png"
        self.issue.write_text(f"Make a hat\n> Scene: port\n> Visual target: sun\n> Scene input: {self.image}")
        self.layout = "docs/art/scenes/port/scene.json"
        artist.write(self.tree, {self.image: blob, "docs/art/scenes/README.md": b"schema"})
        gitx.git(self.tree, "add", "docs")
        gitx.git(self.tree, "commit", "-m", "approved inputs")
        self.definition = dict(version=1, title="Port", width=640, height=360, target="sun",
                               layers=[dict(id="hat", x=1, y=2, image=self.image)])

    def assemble(self, root):
        artist.write(root, {self.layout: json.dumps(self.definition).encode()})

    def test_pinned_layout_is_staged_without_inline_json_and_delivered_unchanged(self):
        self.scene_fixture()
        raw = json.dumps(self.definition, indent=2).encode() + b"\n"
        delivery = artist.Delivery("port", "a" * 64, {"layout": self.definition}, "approved", raw)
        def inspect(root):
            self.assertIn("Validate it unchanged", self.prompt)
            self.assertNotIn('"layers"', self.prompt)
            self.assertEqual((root / self.layout).read_bytes(), raw)
        def change(root):
            inspect(root)
            self.assemble(root)  # even reformatting the approved file is unnecessary
        self.assertEqual(self.launch("compositor", change, "DONE", delivery=delivery).verdict, "BLOCKED")
        self.assertFalse((self.tree / self.layout).exists())
        self.assertEqual(self.launch("compositor", inspect, "DONE", delivery=delivery).verdict, "DONE")
        self.assertEqual((self.tree / self.layout).read_bytes(), raw)
        self.issue.write_text(self.issue.read_text().replace("Scene: port", "Scene: other"))
        result = self.launch("compositor", lambda _: self.fail(), "DONE", delivery=delivery)
        self.assertEqual(result.verdict, "BLOCKED")

    def test_matched_scene_technical_roles_only_receive_their_own_text_prompt(self):
        self.scene_fixture()
        base = gitx.head(self.tree)
        self.assertEqual(self.launch("compositor", self.assemble, "DONE").verdict, "DONE")
        checks = self.card / "checks.md"
        checks.write_text("GATE: PASS")
        sha = lambda blob: hashlib.sha256(blob).hexdigest()
        pin = sha(b"studio")
        layout = sha((self.tree / self.layout).read_bytes())
        shot = "scene-port-x0-t0.png"
        index = f"{layout}\n{sha(b'frame')} {shot}\n".encode()
        evidence = json.dumps(dict(clips={}, profile=dict(hud="none"))).encode()
        artist.write(self.card, {"frames/gallery.out/" + shot: b"frame",
                                 "frames/gallery.out/scene-port-motion.md": index,
                                 "frames/gallery.out/scene-port-evidence.md": evidence,
                                 "frames/capture.md": (f"CAPTURE: PASS\nPASS gallery {self.layout} "
                                     f"1 frames, scene-port-motion.md sha256 {sha(index)}\n").encode()})
        proof = self.card / "scene-proof.json"
        proof.write_text(json.dumps(dict(pin=pin, slug="port", frames=1, layout=layout,
                                         evidence=sha(evidence))))

        def run(kind, verdict, digest=pin):
            def execute(argv, prompt, root, env, timeout):
                self.assertNotIn("--image", argv)
                self.assertIn(f"Role: compositor-{kind}", prompt)
                self.assertTrue((root / "timeline.json").is_file())
                self.assertFalse((root / "review.md").exists())
                Path(argv[argv.index("--output-last-message") + 1]).write_text(verdict)
                return 0, "", ""

            with mock.patch.object(config, "REPO", self.main), \
                    mock.patch.object(artist.shutil, "which", return_value=sys.executable), \
                    mock.patch.object(workers, "_run", side_effect=execute):
                role = config.role(config.load(), "compositor-" + kind)
                result = workers.run_worker(role, kind, self.tree, self.card,
                    {"Base": base, "SceneProof": digest}, [self.issue, checks, proof],
                    self.card / f"{kind}.md")
                return result.verdict
        for kind in ("review", "verify"):
            valid = f"PASS\nManifest SHA-256: {pin}\nFrame count: 1\nFindings: Hat at x=1."
            self.assertEqual(run(kind, valid), "PASS")
            for bad in ("PASS", "  PASS", "  PASS\nwrong pin", "  " + valid,
                        valid.replace("PASS", "PASS:"), valid.replace(pin, "0" * 64),
                        valid.replace("count: 1", "count: 99"), valid + "\nFrame count: 2",
                        valid + "\nManifest SHA-256: " + pin, valid.split("Hat")[0],
                        f"PASS\n{pin}, 99 frames, 1 layer"):
                with self.subTest(role=kind, report=bad):
                    self.assertEqual(run(kind, bad), "NEEDS-HUMAN")
            self.assertEqual(run(kind, "PASS", "other"), "NEEDS-HUMAN")

    def test_compositor_handoff_and_independent_capture_review(self):
        self.scene_fixture()
        base = gitx.head(self.tree)
        self.assertEqual(self.launch("compositor", self.assemble, "DONE").verdict, "DONE")
        self.assertEqual(gitx.changed_paths(self.tree, base, "HEAD"), [self.layout])
        checks = self.card / "checks.md"
        checks.write_text("GATE: PASS")
        self.assertEqual(self.launch("compositor-review", self.fail, "PASS",
                                     extra=[checks]).verdict, "NEEDS-HUMAN")
        shot = "scene-port-x0-t0.png"
        layout_hash = hashlib.sha256((self.tree / self.layout).read_bytes()).hexdigest()
        index = f"{layout_hash}\n{hashlib.sha256(b'frame').hexdigest()} {shot}\n".encode()
        digest = hashlib.sha256(index).hexdigest()
        artist.write(self.card, {"frames/gallery.out/" + shot: b"frame",
                                 "frames/gallery.out/scene-port-motion.md": index,
                                 "frames/capture.md": (f"CAPTURE: PASS\nPASS gallery {self.layout} "
                                     f"1 frames, scene-port-motion.md sha256 {digest}\n").encode()})
        motion = "\n## Motion evidence\n" + shot

        def inspect(root):
            self.assertEqual((root / "captures" / shot).read_bytes(), b"frame")
            self.assertEqual((root / "internal/hud/hud.go").read_bytes(), b"approved HUD")
            self.assertTrue((root / self.layout).exists())
            (root / self.layout).unlink()
        for role, verdict, expected in [
            ("compositor-review", "PASS", "NEEDS-HUMAN"),
            ("compositor-review", "PASS\n## Visual comparison\nsun.png has a clear rim." + motion, "PASS"),
            ("compositor-verify", "PASS", "NEEDS-HUMAN"),
            ("compositor-verify", "PASS" + motion, "PASS"),
        ]:
            self.assertEqual(self.launch(role, inspect, verdict, extra=[checks]).verdict, expected)
        self.assertTrue((self.tree / self.layout).exists())

        (self.card / "frames/gallery.out" / shot).write_bytes(b"tampered")
        self.assertEqual(self.launch("compositor-verify", self.fail, "PASS" + motion,
                                     extra=[checks]).verdict, "NEEDS-HUMAN")

    def test_compositor_reference_is_narrow_and_cannot_be_substituted(self):
        self.scene_fixture()
        artist.write(self.tree, {"internal/hud/hud.go": b"substituted"})
        gitx.git(self.tree, "add", "internal")
        gitx.git(self.tree, "commit", "-m", "untrusted HUD")
        artist.write(self.main, {"internal/hud/private": b"private"})

        def inspect(root):
            self.assertEqual((root / "internal/hud/hud.go").read_bytes(), b"approved HUD")
            self.assertFalse((root / "internal/hud/private").exists())
            self.assertNotIn("--png", self.prompt)
            self.assemble(root)

        self.assertEqual(self.launch("compositor", inspect, "DONE").verdict, "DONE")
        hud = self.main / "internal/hud/hud.go"
        hud.unlink()
        hud.symlink_to("private")
        self.assertEqual(self.launch("compositor", self.fail, "DONE").verdict, "BLOCKED")

    def test_motion_requires_both_directions_and_stop_boundaries(self):
        names = ["x0-t0", "x0-t125", "out-x0-t0", "out-x1-t16", "back-x0-t33"]
        shots = ["scene-port-" + n + ".png" for n in names]
        index = ("layout\n" + "".join("hash " + s + "\n" for s in shots)).encode()
        for missing in shots + [None]:
            report = ("## Motion evidence\nContinuity: smooth return pan\nContact: roots stay together"
                      "\nHUD: clear of bars at both ends\n" + " ".join(s for s in shots if s != missing))
            self.assertEqual(artist.motion_report(report, "port/scene.json", index), missing is None)

    def test_compositor_cannot_redraw_switch_targets_or_publish_partial_work(self):
        self.scene_fixture()
        original = gitx.head(self.tree)
        for path in (self.image, "docs/art/scenes/else/scene.json", "assets/gear/hat/sprite.lua"):
            def change(root):
                self.assemble(root)
                artist.write(root, {path: b"changed"})
            self.assertEqual(self.launch("compositor", change, "DONE").verdict, "BLOCKED")
        self.assertEqual(self.launch("compositor", self.assemble, "BLOCKED: input").verdict, "BLOCKED")
        self.definition["target"] = "else"
        self.assertEqual(self.launch("compositor", self.assemble, "DONE").verdict, "BLOCKED")
        self.definition["target"] = "sun"
        self.definition["layers"][0]["image"] = "assets/gear/unknown/render.png"
        self.assertEqual(self.launch("compositor", self.assemble, "DONE").verdict, "BLOCKED")
        for text in ("Scene: port\nVisual target: sun",
                     "Scene: port\nVisual target: sun\nScene input: missing.png", "Scene: port", "Visual target: sun", "Scene: ../port\nVisual target: sun"):
            self.issue.write_text("Make a hat\n" + text)
            self.assertEqual(self.launch("compositor", self.fail, "DONE").verdict, "BLOCKED")
        self.assertEqual(gitx.head(self.tree), original)
        self.assertTrue(gitx.is_clean(self.tree))

    def test_animation_references_reach_all_artist_roles(self):
        refs = {"assets/arcane/animation.md": b"guide", "assets/arcane/pose.lua": b"pose",
                "docs/art/studies/first-crossing-motion/traveller.lua": b"reference"}
        artist.write(self.tree, refs)

        def inspect(root):
            self.assertIn("assets/arcane/animation.md", self.prompt)
            for path, data in refs.items():
                self.assertEqual((root / path).read_bytes(), data)

        for name in ("artist", "artist-review", "artist-verify"):
            with self.subTest(role=name):
                verdict = "DONE" if name == "artist" else "PASS"
                self.assertEqual(self.launch(name, inspect, verdict).verdict, verdict)

    def test_ui_references_reach_all_artist_roles_without_becoming_outputs(self):
        refs = {name: name.encode() for name in artist.UI_REQUIRED}
        refs["docs/ui/previews/settings-01.html"] = b"layout"
        refs["docs/ui/previews/images/reedbank.png"] = b"scene"
        artist.write(self.tree, {**refs, "docs/ui/private.md": b"unrelated"})
        gitx.git(self.tree, "add", "docs/ui")
        gitx.git(self.tree, "commit", "-m", "Approved interface")
        artist.write(self.tree, {"docs/ui/previews/images/local.png": b"untracked"})

        def inspect(root):
            self.assertIn("docs/ui/style-guide.md", self.prompt)
            self.assertIn("hud-tracked.png", self.prompt)
            for path, data in refs.items():
                self.assertEqual((root / path).read_bytes(), data)
            self.assertFalse((root / "docs/ui/private.md").exists())
            self.assertFalse((root / "docs/ui/previews/images/local.png").exists())
            (root / "docs/ui/style-guide.md").write_bytes(b"discard")

        cues = ("[Guide](https://example.org/docs/ui/style-guide.md)", "Compare against #114",
                "UI art — Panels")
        for name, cue in zip(("artist", "artist-review", "artist-verify"), cues):
            with self.subTest(role=name):
                self.issue.write_text("Make a hat\n> " + cue)
                verdict = "DONE" if name == "artist" else "PASS"
                self.assertEqual(self.launch(name, inspect, verdict).verdict, verdict)
        self.assertEqual((self.tree / "docs/ui/style-guide.md").read_bytes(),
                         refs["docs/ui/style-guide.md"])

        self.issue.write_text("Make a hat for #1140")
        self.launch("artist", lambda root: self.assertFalse((root / "docs/ui").exists()), "DONE")

    def test_missing_or_unsafe_ui_reference_stops_before_execution(self):
        self.issue.write_text("Make a hat\n> See docs/ui/README.md")

        def blocked():
            result = self.launch("artist", lambda _: self.fail("unexpected launch"), "DONE")
            self.assertEqual(result.verdict, "BLOCKED")
            self.assertIn("UI reference", (self.card / "implement.md").read_text())

        blocked()
        artist.write(self.tree, {name: b"reference" for name in artist.UI_REQUIRED})
        source = self.tree / "docs/ui/previews/images/extra.png"
        source.symlink_to(self.issue)
        gitx.git(self.tree, "add", "docs/ui")
        blocked()
        source.unlink()
        with source.open("wb") as stream:
            stream.truncate(8 * 1024**2 + 1)
        blocked()

    def test_visual_target_reaches_all_roles_and_review_requires_evidence(self):
        library = self.main / "docs/art/targets"
        library.mkdir(parents=True)
        data = b"\x89PNG\r\n\x1a\nfixture"
        (library / "station.png").write_bytes(data)
        (library / "approved.json").write_text(json.dumps({"station": hashlib.sha256(data).hexdigest()}))
        self.issue.write_text("Make a hat\n> Visual target: station")

        def inspect(root):
            self.assertEqual((root / "station.png").read_bytes(), data)
            (root / "station.png").write_bytes(b"discard")

        self.assertEqual(self.launch("artist", inspect, "DONE").verdict, "DONE")
        self.assertEqual(self.launch("artist-review", inspect, "PASS").verdict, "NEEDS-HUMAN")
        evidence = "PASS\n## Visual comparison\nstation.png retains the blue rim on the hat."
        self.assertEqual(self.launch("artist-review", inspect, evidence).verdict, "PASS")
        self.assertEqual(self.launch("artist-verify", inspect, "PASS").verdict, "PASS")
        self.assertEqual((library / "station.png").read_bytes(), data)
        self.assertEqual(gitx.head(self.tree), self.head)

    def test_invalid_visual_target_stops_before_execution(self):
        library = self.main / "docs/art/targets"
        library.mkdir(parents=True)
        (library / "approved.json").write_text('{"changed":"old","linked":"old"}')
        (library / "changed.png").write_bytes(b"changed")
        (library / "linked.png").symlink_to(self.issue)
        for slug in ("../escape", "", "draft", "changed", "linked", "a\n> Visual target: b"):
            with self.subTest(slug=slug):
                self.issue.write_text(f"Make a hat\n> Visual target: {slug}")
                result = self.launch("artist", lambda _: self.fail("unexpected launch"), "DONE")
                self.assertEqual(result.verdict, "BLOCKED")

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

    def test_failed_worker_cannot_deliver(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"partial"})

        self.assertIsNone(self.launch("artist", draw, "DONE", code=1).verdict)
        self.assertIsNone(self.launch("artist", draw, "", code=0).verdict)  # no verdict
        self.assertTrue(gitx.is_clean(self.tree))
        self.assertEqual(gitx.head(self.tree), self.head)

    def test_blocked_run_keeps_its_valid_art_unverified(self):
        """#59: the artist finished the art, then a later check blocked it, and the art was lost."""
        study = "docs/art/studies/rendering/comparison"

        def draw(root):
            artist.write(root, {study + ".lua": b"lua", study + ".png": b"png",
                                "docs/art/studies/rendering/README.md": b"notes",
                                "docs/art/studies/rendering/review.md": b"scratch"})

        r = self.launch("artist", draw, "BLOCKED: playback unverified\n\n## Questions for the owner\n\nq")
        self.assertEqual(r.verdict, "BLOCKED")
        head = gitx.head(self.tree)
        self.assertNotEqual(head, self.head)
        self.assertEqual(set(gitx.changed_paths(self.tree, self.head, head)),
                         {study + ".lua", study + ".png", "docs/art/studies/rendering/README.md"})
        self.assertIn("unverified", gitx.git(self.tree, "log", "-1", "--format=%s"))
        self.assertTrue(gitx.is_clean(self.tree))
        report = (self.card / "implement.md").read_text()
        self.assertTrue(report.startswith("BLOCKED: playback unverified"))
        self.assertIn("## Questions for the owner", report)
        self.assertIn("## Kept by the launcher", report)
        self.assertIn(f"- {study}.png\n", report)
        self.assertIn("- docs/art/studies/rendering/review.md\n", report)  # dropped, listed

        def resume(root):  # the next round's copy starts from the kept art
            self.assertEqual((root / (study + ".png")).read_bytes(), b"png")
            artist.write(root, {study + ".png": b"png2"})

        self.assertEqual(self.launch("artist", resume, "DONE").verdict, "DONE")
        self.assertEqual((self.tree / (study + ".png")).read_bytes(), b"png2")

    def test_blocked_run_that_touched_the_art_lock_keeps_nothing(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"hat"})
            (root / "assets/palette.lua").write_text("edit")

        r = self.launch("artist", draw, "BLOCKED: decision")
        self.assertEqual(r.verdict, "BLOCKED")
        self.assertEqual(gitx.head(self.tree), self.head)
        self.assertTrue(gitx.is_clean(self.tree))
        report = (self.card / "implement.md").read_text()
        self.assertTrue(report.startswith("BLOCKED: decision"))
        self.assertIn("Nothing: outside artist scope: assets/palette.lua", report)

    def test_a_failed_commit_leaves_the_worktree_as_it_was(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"hat"})

        real = gitx.git

        def git(cwd, *args, **kw):
            if args[:1] == ("commit",):
                raise subprocess.CalledProcessError(1, ["git", *args])
            return real(cwd, *args, **kw)
        with mock.patch.object(artist.gitx, "git", git):
            r = self.launch("artist", draw, "BLOCKED: decision")
        self.assertEqual(r.verdict, "BLOCKED")
        self.assertIn("## Kept by the launcher\n\nNothing:", (self.card / "implement.md").read_text())
        self.assertEqual(gitx.head(self.tree), self.head)
        self.assertTrue(gitx.is_clean(self.tree))

    def test_a_failed_write_leaves_the_worktree_as_it_was(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"hat",
                                "assets/gear/hat/render.png": b"png"})

        real = artist.write

        def write(root, data):
            if root == self.tree:  # the import into the card worktree: half of it, then a full disk
                name, blob = sorted(data.items())[0]
                real(root, {name: blob})
                raise OSError(28, "No space left on device")
            return real(root, data)
        with mock.patch.object(artist, "write", write):
            r = self.launch("artist", draw, "BLOCKED: decision")
        self.assertEqual(r.verdict, "BLOCKED")
        self.assertIn("Nothing: [Errno 28]", (self.card / "implement.md").read_text())
        self.assertEqual(gitx.head(self.tree), self.head)
        self.assertTrue(gitx.is_clean(self.tree))

    def test_reviewers_never_deliver_whatever_their_verdict(self):
        def draw(root):
            artist.write(root, {"assets/gear/hat/sprite.lua": b"hat"})

        for name, verdict in (("artist-review", "BLOCKED: x"), ("artist-verify", "DONE")):
            self.launch(name, draw, verdict)
            self.assertEqual(gitx.head(self.tree), self.head)

    def test_tools_get_a_writable_temp_folder_inside_the_workspace(self):
        """#59: Playwright's mkdtemp in /tmp failed with EROFS inside the Codex sandbox."""
        seen = {}

        def draw(root):
            seen["root"] = root
            self.assertTrue((root / artist.SCRATCH).is_dir())
            (root / artist.SCRATCH / "playwright-artifacts").mkdir()

        self.assertEqual(self.launch("artist", draw, "DONE").verdict, "DONE")
        self.assertEqual(gitx.head(self.tree), self.head)  # the temp folder is never imported

        self.assertFalse(seen["root"].parent.exists())

    def test_storage_shortage_stops_before_launch(self):
        for error in (errno.EDQUOT, errno.ENOSPC):
            with self.subTest(error=error), mock.patch.object(
                    os, "posix_fallocate", create=True, side_effect=OSError(error, "full")):
                result = self.launch("artist-review", lambda root: self.fail(), "PASS")
                self.assertEqual(result.verdict, "NEEDS-HUMAN")
                self.assertIn("user quota", result.first_line)
        with mock.patch.object(artist.shutil, "disk_usage", return_value=mock.Mock(free=0)):
            result = self.launch("compositor", lambda root: self.fail(), "DONE")
            self.assertEqual(result.verdict, "BLOCKED")
            self.assertIn("storage exhausted", result.first_line)

    def test_unsupported_allocation_probe_uses_free_space_check(self):
        with mock.patch.object(os, "posix_fallocate", create=True,
                               side_effect=OSError(errno.EOPNOTSUPP, "unsupported")):
            self.assertEqual(self.launch("artist", lambda root: None, "DONE").verdict, "DONE")

    def test_command_points_tmpdir_into_the_workspace(self):
        role = config.role(config.load(), "artist")
        with mock.patch.object(artist.shutil, "which", return_value=sys.executable):
            argv = artist.command(role, self.root / "studio", self.root / "report", self.main)
        policy = next(a for a in argv if a.startswith("shell_environment_policy.set="))
        self.assertIn(f'TMPDIR="{self.root / "studio" / artist.SCRATCH}"', policy)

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

    def test_capture_summary_keeps_gallery_playback_for_the_verifier(self):
        path = self.card / "capture.md"
        path.write_text("CAPTURE: PASS\nPASS walk: /x/a.png\n"
                        "PASS gallery docs/art/studies/s/a.png hit: 7 frames at 1x 640x360\n")
        self.assertEqual(artist.card_input(path),
                         "CAPTURE: PASS\nPASS gallery docs/art/studies/s/a.png hit: 7 frames at 1x 640x360")
        path.write_text("CAPTURE: FAIL\nFAIL gallery x: frame 2 left before its 100 ms\n")
        self.assertEqual(artist.card_input(path), path.read_text())

    def test_gate_summary_keeps_lint_and_full_failure(self):
        path = self.card / "checks.md"
        path.write_text("GATE: PASS\nHEAD: abc\nverbose build\nart lint passed (4 assets)")
        self.assertEqual(artist.card_input(path), "GATE: PASS\nHEAD: abc\nart lint passed (4 assets)")
        path.write_text("GATE: FAIL\nfull diagnostics")
        self.assertEqual(artist.card_input(path), path.read_text())
