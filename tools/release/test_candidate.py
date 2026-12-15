"""Offline release checks. No GitHub account or real release is used."""
import hashlib
import os
from pathlib import Path
import subprocess
import tempfile
import unittest
from unittest.mock import Mock, patch
import zipfile

import draft
import package

VERSION = "v0.0.0-rc.999"
SHA = "a" * 40
GUIDE = b"Playtest guide\n"


class CandidateTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.zips = [self.root / f"Arcane-{VERSION}-{t}.zip" for t in draft.TARGETS]
        for path in self.zips:
            self.write_zip(path)
        self.seal()
        (self.root / "notes.md").write_bytes(draft.notes(VERSION, SHA, GUIDE))
        self.gh = Mock(return_value=subprocess.CompletedProcess([], 0, stdout=""))

    def write_zip(self, path, mode=0o100755, guide=GUIDE, stamp=draft.identity(VERSION, SHA)):
        name = "Arcane.exe" if "windows" in path.name else "Arcane"
        with zipfile.ZipFile(path, "w") as archive:
            for filename, data in [(name, b"fixture"), ("PLAYTEST.md", guide), ("REVISION.txt", stamp)]:
                info = zipfile.ZipInfo(filename)
                info.external_attr = (mode if filename == name else 0o100644) << 16
                archive.writestr(info, data)

    def seal(self):
        manifest = "".join(f"{hashlib.sha256(z.read_bytes()).hexdigest()}  {z.name}\n"
                           for z in self.zips).encode()
        (self.root / "SHA256SUMS").write_bytes(manifest)
        self.digest = hashlib.sha256(manifest).hexdigest()

    def create(self):
        draft.create(self.root, VERSION, SHA, GUIDE, self.digest, "owner/repo", run=self.gh)

    def test_only_draft_at_exact_revision_with_four_assets(self):
        self.create()
        self.assertEqual(self.gh.call_count, 3)
        releases, tags, create = (call.args[0] for call in self.gh.call_args_list)
        for args, endpoint in [(releases, "releases"), (tags, "tags")]:
            self.assertIn("--paginate", args)
            self.assertIn(f"repos/owner/repo/{endpoint}?per_page=100", args)
        self.assertEqual(create[:4], ["gh", "release", "create", VERSION])
        self.assertEqual(create[create.index("--target")+1], SHA)
        for flag in ("--draft", "--prerelease", "--latest=false"):
            self.assertIn(flag, create)
        self.assertEqual(create[-4:], [*map(str, self.zips), str(self.root / "SHA256SUMS")])

    def test_custom_description_is_verified_and_passed_as_data(self):
        with patch.dict(os.environ, RC_TITLE="UI preview", RC_NOTES="Test $HOME and `Tab`"):
            notes = draft.notes(VERSION, SHA, GUIDE)
            self.assertIn(b"Test $HOME and `Tab`", notes)
            (self.root / "notes.md").write_bytes(notes)
            self.create()
            args = self.gh.call_args.args[0]
            self.assertEqual(args[args.index("--title")+1], "UI preview " + VERSION)
            os.environ["RC_NOTES"] = "different"
            with self.assertRaisesRegex(ValueError, "notes"):
                self.create()

    def test_require_the_selected_sheet_in_every_package(self):
        self.assertEqual(package.required_art(self.root, "legacy"), {})
        with self.assertRaises(FileNotFoundError):
            package.required_art(self.root, "brass")
        sheet = self.root / "internal/uiparts/brass-ui.png"
        study = self.root / "docs/art/studies/brass-ui/ui.png"
        for path in (sheet, study):
            path.parent.mkdir(parents=True)
            path.write_bytes(b"\x89PNG\r\n\x1a\nfixture")
        art = package.required_art(self.root, "brass")
        package.verify_art(b"header" + sheet.read_bytes(), art)
        with self.assertRaisesRegex(ValueError, "Missing embedded"):
            package.verify_art(b"other", art)
        with self.assertRaises(ValueError):
            package.required_art(self.root, "legacy")
        sheet.write_bytes(sheet.read_bytes() + b"bad")
        with self.assertRaisesRegex(ValueError, "differs"):
            package.required_art(self.root, "brass")

    def test_existing_releases_and_tags_block_creation(self):
        for endpoint in ("tags", "releases"):
            def response(args, **kwargs):
                return Mock(stdout=f"older\n{VERSION}\n" if f"/{endpoint}?" in args[3] else "")
            self.gh.side_effect = response
            with self.assertRaisesRegex(ValueError, "already exists"):
                self.create()
            self.assertTrue(all(call.args[0][1] == "api" for call in self.gh.call_args_list))

    def test_listing_error_and_partial_upload_never_trigger_a_retry_or_cleanup(self):
        for before in (0, 1, 2):
            self.gh.reset_mock()
            self.gh.side_effect = [Mock(stdout="")] * before + [subprocess.CalledProcessError(1, "gh")]
            with self.assertRaises(subprocess.CalledProcessError):
                self.create()
            self.assertEqual(self.gh.call_count, before + 1)

    def test_missing_extra_or_corrupt_assets(self):
        path = self.zips[0]
        original = path.read_bytes()
        path.unlink()
        with self.assertRaises(ValueError):
            self.create()
        path.write_bytes(original + b"bad")
        with self.assertRaises(ValueError):
            self.create()
        path.write_bytes(original)
        (self.root / "surprise.zip").touch()
        with self.assertRaises(ValueError):
            self.create()
        self.gh.assert_not_called()

    def test_rewritten_manifest_and_changed_notes(self):
        digest = self.digest
        self.write_zip(self.zips[0], guide=b"other")
        self.seal()
        self.digest = digest
        with self.assertRaisesRegex(ValueError, "Manifest"):
            self.create()
        self.write_zip(self.zips[0])
        self.seal()
        with (self.root / "notes.md").open("ab") as stream:
            stream.write(b"changed")
        with self.assertRaisesRegex(ValueError, "notes"):
            self.create()
        self.gh.assert_not_called()

    def test_bad_metadata_even_with_matching_hashes(self):
        for kwargs in ({"mode": 0o100644}, {"guide": b"wrong"},
                       {"stamp": draft.identity(VERSION, "b" * 40)},
                       {"stamp": draft.identity("v1.0.0-rc.2", SHA)},
                       {"stamp": b"no Go version"}):
            self.write_zip(self.zips[0], **kwargs)
            self.seal()
            with self.assertRaises(ValueError):
                self.create()
        self.gh.assert_not_called()

    def test_malformed_and_reserved_inputs(self):
        for version in ("v0.1.0-rc.1", "v1.0.0", "v0.0.0-rc.0", VERSION+"\n", "../"+VERSION):
            with self.assertRaises(ValueError):
                draft.validate_inputs(version, SHA)
        for revision in ("main", SHA[:10], SHA+"0", "g"*40):
            with self.assertRaises(ValueError):
                draft.validate_inputs(VERSION, revision)

    def test_commit_must_be_on_fetched_main_even_after_it_advances(self):
        def git(*args):
            return subprocess.check_output(["git", "-c", "user.name=Test", "-c",
                "user.email=test@example.invalid", *args], text=True).strip()

        self.addCleanup(os.chdir, Path.cwd())
        os.chdir(self.root)
        git("init", "-q", "-b", "main")
        git("commit", "--allow-empty", "-qm", "selected")
        selected = git("rev-parse", "HEAD")
        git("commit", "--allow-empty", "-qm", "newer")
        git("update-ref", "refs/remotes/origin/main", "HEAD")
        package.validate(VERSION, selected)
        git("tag", "-a", "candidate", "-m", "annotated", selected)
        for obj in ("HEAD^{tree}", "refs/tags/candidate"):
            with self.assertRaises(ValueError):
                package.validate(VERSION, git("rev-parse", obj))
        git("commit", "--allow-empty", "-qm", "off main")
        with self.assertRaises(subprocess.CalledProcessError):
            package.validate(VERSION, git("rev-parse", "HEAD"))
