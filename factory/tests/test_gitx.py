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


if __name__ == "__main__":
    unittest.main()
