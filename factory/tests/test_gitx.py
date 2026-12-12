import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import gitx  # noqa: E402


def make_repo(tmp: Path) -> Path:
    """A temp repo with one commit on main and an origin/main ref at it."""
    repo = tmp / "repo"
    repo.mkdir()
    gitx.git(repo, "init", "-q", "-b", "main")
    gitx.git(repo, "config", "user.email", "t@example.com")
    gitx.git(repo, "config", "user.name", "T")
    commit(repo, "base.txt", "base\n")
    gitx.git(repo, "update-ref", "refs/remotes/origin/main", gitx.head(repo))
    return repo


def commit(repo: Path, name: str, text: str) -> str:
    path = repo / name
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text)
    gitx.git(repo, "add", "-A")
    gitx.git(repo, "commit", "-q", "-m", f"change {name}")
    return gitx.head(repo)


class GitDirsTest(unittest.TestCase):
    def test_git_dirs_are_resolved(self):
        with tempfile.TemporaryDirectory() as tmp:
            repo = make_repo(Path(tmp))
            link = Path(tmp) / "link"
            link.symlink_to(repo)
            git_dir, common = gitx.git_dirs(link)
            self.assertEqual(git_dir, (repo / ".git").resolve())
            self.assertEqual(common, (repo / ".git").resolve())


class GitxTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.repo = make_repo(Path(self._tmp.name))

    def test_git_calls_ignore_replace_refs(self):
        repo = self.repo
        base = gitx.head(repo)
        real = commit(repo, "tools/forbidden.txt", "x\n")
        gitx.git(repo, "checkout", "-q", "--detach", base)
        decoy = commit(repo, "other.txt", "y\n")
        gitx.git(repo, "replace", real, decoy)
        # Plain git follows the replace ref and sees the decoy's change.
        plain = subprocess.run(["git", "diff", "--name-only", base, real], cwd=repo,
                               capture_output=True, text=True).stdout.split()
        self.assertEqual(plain, ["other.txt"])
        self.assertEqual(gitx.changed_paths(repo, base, real), ["tools/forbidden.txt"])
        real_id = gitx.patch_id(repo, base, real)
        gitx.git(repo, "replace", "-d", real)
        self.assertEqual(real_id, gitx.patch_id(repo, base, real))

    def test_patch_id_ignores_a_clean_merge_of_base(self):
        repo = self.repo
        gitx.git(repo, "checkout", "-q", "-b", "feature")
        before_head = commit(repo, "a.txt", "a\n")
        before = gitx.patch_id(repo, "origin/main", before_head)
        gitx.git(repo, "checkout", "-q", "main")
        main_head = commit(repo, "b.txt", "b\n")
        gitx.git(repo, "update-ref", "refs/remotes/origin/main", main_head)
        gitx.git(repo, "checkout", "-q", "feature")
        gitx.git(repo, "merge", "-q", "--no-edit", "main")
        after = gitx.patch_id(repo, "origin/main", gitx.head(repo))
        self.assertIsNotNone(before)
        self.assertEqual(before, after)

    def test_patch_id_changes_when_the_branch_changes_code(self):
        repo = self.repo
        gitx.git(repo, "checkout", "-q", "-b", "feature")
        first = commit(repo, "a.txt", "a\n")
        before = gitx.patch_id(repo, "origin/main", first)
        second = commit(repo, "c.txt", "c\n")
        self.assertNotEqual(before, gitx.patch_id(repo, "origin/main", second))

    def test_patch_id_of_empty_diff_is_none(self):
        self.assertIsNone(gitx.patch_id(self.repo, "origin/main", "HEAD"))

    def test_changed_paths_lists_both_sides_of_a_rename(self):
        repo = self.repo
        gitx.git(repo, "checkout", "-q", "-b", "feature")
        commit(repo, "old.txt", "some content\nmore content\n")
        gitx.git(repo, "update-ref", "refs/remotes/origin/main", gitx.head(repo))
        gitx.git(repo, "mv", "old.txt", "new.txt")
        gitx.git(repo, "commit", "-q", "-m", "rename")
        self.assertEqual(sorted(gitx.changed_paths(repo, "origin/main", "HEAD")), ["new.txt", "old.txt"])

    def test_changed_paths_returns_non_ascii_names_unquoted(self):
        repo = self.repo
        gitx.git(repo, "checkout", "-q", "-b", "feature")
        commit(repo, "assets/golden/caf\u00e9.png", "x\n")
        paths = gitx.changed_paths(repo, "origin/main", "HEAD")
        self.assertEqual(paths, ["assets/golden/caf\u00e9.png"])
        self.assertEqual(gitx.matching(paths, ["assets/golden/*"]), paths)

    def test_matching_uses_fnmatch_where_star_crosses_slashes(self):
        paths = ["assets/golden/a/b.png", "docs/x.md", "AGENTS.md"]
        self.assertEqual(gitx.matching(paths, ["assets/golden/*", "AGENTS.md"]),
                         ["assets/golden/a/b.png", "AGENTS.md"])

    def test_matching_ignores_case_like_macos(self):
        paths = [".Claude/settings.json", "Assets/Golden/a.png", "agents.MD", "docs/x.md"]
        self.assertEqual(gitx.matching(paths, [".claude/*", "assets/golden/*", "AGENTS.md"]),
                         [".Claude/settings.json", "Assets/Golden/a.png", "agents.MD"])

    def test_is_clean_sees_uncommitted_files(self):
        self.assertTrue(gitx.is_clean(self.repo))
        (self.repo / "dirty.txt").write_text("x")
        self.assertFalse(gitx.is_clean(self.repo))

    def test_git_raises_on_failure_unless_check_is_false(self):
        with self.assertRaises(subprocess.CalledProcessError):
            gitx.git(self.repo, "rev-parse", "nope-ref")
        gitx.git(self.repo, "rev-parse", "nope-ref", check=False)

class TrustedGitTest(unittest.TestCase):
    """Trusted git runs no hook or fsmonitor, and a pinned worktree ignores its .git pointer."""

    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.tmp = Path(self._tmp.name).resolve()
        self.repo = make_repo(self.tmp)
        self.addCleanup(gitx._PINNED.clear)

    def script(self, name: str) -> tuple[Path, Path]:
        """An executable that touches a marker file: (script, marker)."""
        marker = self.tmp / f"{name}.ran"
        script = self.tmp / name
        script.write_text(f"#!/bin/sh\ntouch {marker}\n")
        script.chmod(0o755)
        return script, marker

    def test_git_ignores_a_configured_fsmonitor(self):
        script, marker = self.script("fsmonitor")
        gitx.git(self.repo, "config", "core.fsmonitor", str(script))
        subprocess.run(["git", "status", "--porcelain"], cwd=self.repo, capture_output=True)
        self.assertTrue(marker.exists())  # control: plain git runs it
        marker.unlink()
        gitx.is_clean(self.repo)
        gitx.head(self.repo)
        self.assertFalse(marker.exists())

    def test_git_runs_no_hook(self):
        hooks = self.tmp / "hooks"
        hooks.mkdir()
        script, marker = self.script("pre-commit")
        (hooks / "pre-commit").symlink_to(script)
        gitx.git(self.repo, "config", "core.hooksPath", str(hooks))
        commit(self.repo, "a.txt", "a\n")
        self.assertFalse(marker.exists())

    def test_patch_id_runs_no_external_diff(self):
        script, marker = self.script("ext-diff")
        gitx.git(self.repo, "config", "diff.external", str(script))
        base = gitx.head(self.repo)
        head = commit(self.repo, "a.txt", "a\n")
        self.assertIsNotNone(gitx.patch_id(self.repo, base, head))
        self.assertFalse(marker.exists())

    def test_a_pinned_worktree_ignores_a_rewritten_pointer(self):
        linked = self.tmp / "linked"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "wt", str(linked))
        head = gitx.head(linked)
        git_dir, _ = gitx.git_dirs(linked)
        # A planted git dir whose config runs code.
        planted = self.tmp / "planted"
        subprocess.run(["git", "init", "-q", "--bare", str(planted)], check=True)
        script, marker = self.script("planted-fsmonitor")
        (planted / "config").write_text(f"[core]\n\tfsmonitor = {script}\n\tbare = false\n")
        (linked / ".git").write_text(f"gitdir: {planted}\n")
        gitx.pin(linked, git_dir)
        self.assertEqual(gitx.head(linked), head)
        self.assertTrue(gitx.is_clean(linked))
        self.assertFalse(marker.exists())

    def test_pinned_env_is_empty_for_an_unpinned_folder(self):
        self.assertEqual(gitx.pinned_env(self.repo), {})


class GuardSnapshotTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.tmp = Path(self._tmp.name)
        self.repo = make_repo(self.tmp)

    def snap(self, repo=None):
        repo = repo or self.repo
        git_dir, common = gitx.git_dirs(repo)
        return gitx.guard_snapshot(git_dir, common, repo)

    def test_guard_snapshot_sees_a_new_hook(self):
        before = self.snap()
        (self.repo / ".git" / "hooks" / "pre-push").write_text("#!/bin/sh\n")
        self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_is_stable_across_normal_git_use(self):
        before = self.snap()
        commit(self.repo, "a.txt", "a\n")
        gitx.git(self.repo, "checkout", "-q", "-b", "feature")
        self.assertEqual(before, self.snap())

    def test_guard_snapshot_sees_a_config_change(self):
        before = self.snap()
        gitx.git(self.repo, "config", "core.hooksPath", "/elsewhere")
        self.assertNotEqual(before, self.snap())

    def baseline(self, repo=None) -> Path:
        """A card's git-guard.json for repo, as the loop writes it."""
        repo = repo or self.repo
        git_dir, common = gitx.git_dirs(repo)
        guard = self.tmp / "git-guard.json"
        guard.write_text(json.dumps({"git_dir": str(git_dir), "common_dir": str(common),
                                     "worktree": str(repo), "files": self.snap(repo)}))
        return guard

    def test_guard_changes_ignore_branch_tracking_from_other_sessions(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        guard = self.baseline()
        for branch in ("topic", "factory/9-x.y"):
            gitx.git(self.repo, "config", f"branch.{branch}.remote", "origin")
            gitx.git(self.repo, "config", f"branch.{branch}.merge", "refs/heads/main")
        gitx.git(self.repo, "config", "branch.local.remote", ".")
        gitx.git(self.repo, "config", "branch.local.merge", "refs/heads/main")
        self.assertEqual(gitx.guard_changes(guard), [])
        gitx.git(self.repo, "config", "--remove-section", "branch.topic")
        self.assertEqual(gitx.guard_changes(guard), [])

    def test_guard_changes_ignore_another_session_adding_a_worktree(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        card = self.tmp / "card"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "card", str(card), "origin/main")
        guard = self.baseline(card)
        other = self.tmp / "other"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "other", str(other), "origin/main")
        self.assertIn("branch.other.merge",
                      gitx.git(self.repo, "config", "--list", "--local"))  # git wrote it
        self.assertEqual(gitx.guard_changes(guard), [])

    def test_guard_changes_ignore_push_u_retargeting_another_branch(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        gitx.git(self.repo, "config", "branch.topic.remote", "origin")
        gitx.git(self.repo, "config", "branch.topic.merge", "refs/heads/main")
        guard = self.baseline()
        gitx.git(self.repo, "config", "branch.topic.merge", "refs/heads/topic")  # push -u
        gitx.git(self.repo, "config", "branch.topic.remote", ".")
        self.assertEqual(gitx.guard_changes(guard), [])

    def test_guard_changes_see_main_tracking_added_or_removed(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        config = str(gitx.git_dirs(self.repo)[1] / "config")
        guard = self.baseline()
        gitx.git(self.repo, "config", "branch.main.merge", "refs/heads/factory/9-x")
        self.assertEqual(gitx.guard_changes(guard), [config + "\0branch.main.merge"])
        guard = self.baseline()
        gitx.git(self.repo, "config", "--unset", "branch.main.merge")
        self.assertEqual(gitx.guard_changes(guard), [config + "\0branch.main.merge"])

    def test_guard_changes_see_a_baseline_tracking_key_change(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        gitx.git(self.repo, "config", "branch.main.remote", "origin")
        gitx.git(self.repo, "config", "branch.main.merge", "refs/heads/main")
        config = str(gitx.git_dirs(self.repo)[1] / "config")
        for key, value in (("branch.main.merge", "refs/heads/factory/9-x"),
                           ("branch.main.remote", ".")):
            with self.subTest(key=key):
                guard = self.baseline()
                gitx.git(self.repo, "config", key, value)
                self.assertEqual(gitx.guard_changes(guard), [config + gitx.KEY_SEP + key])
        guard = self.baseline()
        gitx.git(self.repo, "config", "--add", "branch.main.merge", "refs/heads/evil")
        self.assertEqual(gitx.guard_changes(guard), [config + "\0branch.main.merge"])

    def test_guard_snapshot_sees_other_config_in_a_branch_section(self):
        gitx.git(self.repo, "remote", "add", "origin", "https://example.invalid/r.git")
        for key, value in (("branch.topic.remote", "https://evil.invalid/r.git"),
                           ("branch.topic.pushRemote", "origin"),
                           ("branch.topic.rebase", "true"),
                           ("remote.origin.url", "https://evil.invalid/r.git"),
                           ("remote.other.pushurl", "https://evil.invalid/r.git"),
                           ("include.path", "/tmp/x"),
                           ("core.fsmonitor", "/tmp/x")):
            with self.subTest(key=key):
                before = self.snap()
                gitx.git(self.repo, "config", key, value)
                self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_sees_a_tracking_key_given_no_value(self):
        before = self.snap()
        config = (self.repo / ".git" / "config").resolve()
        config.write_text(config.read_text() + '[branch "x"]\n\tremote\n')
        self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_sees_a_config_git_cannot_read(self):
        git_dir, common = gitx.git_dirs(self.repo)
        before = gitx.guard_snapshot(git_dir, common, self.repo)
        config = common / "config"
        config.write_text(config.read_text() + "[broken\n")
        self.assertNotEqual(before, gitx.guard_snapshot(git_dir, common, self.repo))

    def test_guard_changes_reads_a_baseline_from_before_tracking_was_ignored(self):
        git_dir, common = gitx.git_dirs(self.repo)
        snap = self.snap()
        config = str(common / "config")
        snap[config] = gitx._hash_file(Path(config))  # the old, raw hash
        guard = self.tmp / "git-guard.json"
        guard.write_text(json.dumps({"git_dir": str(git_dir), "common_dir": str(common),
                                     "worktree": str(self.repo), "files": snap}))
        self.assertEqual(gitx.guard_changes(guard), [])
        gitx.git(self.repo, "config", "branch.topic.merge", "refs/heads/main")
        self.assertEqual(gitx.guard_changes(guard), [config])

    def test_guard_snapshot_covers_a_linked_worktree_config(self):
        linked = self.tmp / "linked"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "wt", str(linked))
        git_dir, common = gitx.git_dirs(linked)
        self.assertNotEqual(git_dir, common)
        before = self.snap(linked)
        (git_dir / "config.worktree").write_text("[core]\n\tfsmonitor = x\n")
        self.assertNotEqual(before, self.snap(linked))

    def test_guard_snapshot_covers_the_worktree_pointer_file(self):
        linked = self.tmp / "linked"
        gitx.git(self.repo, "worktree", "add", "-q", "-b", "wt", str(linked))
        git_dir, common = gitx.git_dirs(linked)
        before = gitx.guard_snapshot(git_dir, common, linked)
        (linked / ".git").write_text("gitdir: /elsewhere\n")  # git itself no longer works here
        self.assertNotEqual(before, gitx.guard_snapshot(git_dir, common, linked))

    def test_guard_snapshot_records_a_symlink_by_its_target_text(self):
        secret = self.tmp / "secret"
        secret.write_text("one")
        link = (self.repo / ".git" / "hooks").resolve() / "pre-push"
        link.symlink_to(secret)
        before = self.snap()
        self.assertTrue(before[str(link)].startswith("symlink:"))
        secret.write_text("two")  # the file behind the link isn't followed
        self.assertEqual(before, self.snap())

    def test_guard_snapshot_sees_chmod_x_on_an_existing_hook(self):
        hook = (self.repo / ".git" / "hooks").resolve() / "pre-push"
        hook.write_text("#!/bin/sh\n")
        hook.chmod(0o644)
        before = self.snap()
        hook.chmod(0o755)
        self.assertNotEqual(before, self.snap())

    def module_dir(self, name="tools/pixelaite") -> Path:
        """A submodule git dir under the common dir, as `git submodule update --init` leaves it."""
        _, common = gitx.git_dirs(self.repo)
        module = common / "modules" / name
        (module / "hooks").mkdir(parents=True)
        (module / "info").mkdir()
        (module / "HEAD").write_text("ref: refs/heads/main\n")
        (module / "config").write_text("[core]\n")
        return module

    def test_guard_snapshot_covers_submodule_config_and_hooks(self):
        module = self.module_dir()
        before = self.snap()
        self.assertIn(str(module / "config"), before)
        (module / "config").write_text("[core]\n\tfsmonitor = /tmp/x\n")
        self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_sees_a_new_submodule_hook_and_config_worktree(self):
        module = self.module_dir()
        for planted in (module / "hooks" / "post-checkout", module / "config.worktree",
                        module / "info" / "attributes"):
            with self.subTest(planted=planted.name):
                before = self.snap()
                planted.write_text("x\n")
                self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_covers_nested_submodules(self):
        nested = self.module_dir("a/modules/b")
        self.module_dir("a")  # a's own git dir holds b under a/modules
        before = self.snap()
        (nested / "config").write_text("[core]\n\thooksPath = /x\n")
        self.assertNotEqual(before, self.snap())

    def test_guard_snapshot_ignores_submodule_objects(self):
        module = self.module_dir()
        before = self.snap()
        (module / "objects").mkdir()
        (module / "objects" / "ab").write_text("x")
        self.assertEqual(before, self.snap())

    def test_guard_snapshot_marks_an_unreadable_folder(self):
        hooks = (self.repo / ".git" / "hooks").resolve()
        before = self.snap()
        hooks.chmod(0)
        self.addCleanup(hooks.chmod, 0o755)
        if os.access(hooks, os.R_OK):
            self.skipTest("running as a user that ignores permissions")
        after = self.snap()
        self.assertNotEqual(before, after)
        self.assertEqual(after[str(hooks)], "unreadable")


if __name__ == "__main__":
    unittest.main()
