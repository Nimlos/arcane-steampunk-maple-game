"""Git facts the factory relies on: heads, clean trees, patch ids, changed paths."""
import fnmatch
import os
import subprocess
from pathlib import Path


def git(cwd: Path, *args: str, check: bool = True, env: dict | None = None) -> str:
    """Run git in cwd and return stdout, stripped. Raises CalledProcessError when check is set."""
    res = subprocess.run(
        ["git", *args], cwd=cwd, capture_output=True, text=True, check=check,
        env={**os.environ, **env} if env else None,
    )
    return res.stdout.strip()


# Git files a worker must not write: they run code or set git's behaviour.
# GUARDED_COMMON entries live under the common dir, GUARDED_WORKTREE under the worktree's git dir.
GUARDED_COMMON = ("config", "config.worktree", "hooks", "info")
GUARDED_WORKTREE = ("config", "config.worktree", "commondir", "gitdir")


def git_dirs(worktree: Path) -> tuple[Path, Path]:
    """(git dir, common dir) of the worktree, both absolute and resolved."""
    git_dir = Path(git(worktree, "rev-parse", "--absolute-git-dir")).resolve()
    common = (worktree / git(worktree, "rev-parse", "--git-common-dir")).resolve()
    return git_dir, common


def head(cwd: Path) -> str:
    """The full sha of HEAD."""
    return git(cwd, "rev-parse", "HEAD")


def is_clean(cwd: Path) -> bool:
    """True when the tree has no staged, unstaged, or untracked changes."""
    return git(cwd, "status", "--porcelain") == ""


def patch_id(cwd: Path, base: str, head: str) -> str | None:
    """The stable patch id of the branch's own change, or None for an empty diff.

    The diff runs from the merge base, so merging the base branch in doesn't change the id.
    """
    merge_base = git(cwd, "merge-base", base, head)
    diff = subprocess.run(
        ["git", "diff", merge_base, head], cwd=cwd, capture_output=True, text=True, check=True
    ).stdout
    if not diff:
        return None
    out = subprocess.run(
        ["git", "patch-id", "--stable"], cwd=cwd, input=diff, capture_output=True, text=True,
        check=True,
    ).stdout
    return out.split()[0] if out.strip() else None


def changed_paths(cwd: Path, base: str, head: str) -> list[str]:
    """Every path the branch touched, both sides of renames and copies."""
    # -z prints names verbatim: no quoting of non-ASCII, tabs, or newlines.
    tokens = git(cwd, "diff", "--name-status", "-z", f"{base}...{head}").split("\0")
    paths: list[str] = []
    i = 0
    while i < len(tokens) and tokens[i]:
        count = 2 if tokens[i][0] in "RC" else 1
        paths.extend(tokens[i + 1 : i + 1 + count])
        i += 1 + count
    return paths


def matching(paths: list[str], patterns: list[str]) -> list[str]:
    """The paths matching any fnmatch pattern, where `*` also matches `/`, ignoring case.

    macOS file systems ignore case, so .Claude/settings.json is .claude/settings.json.
    """
    lowered = [pat.lower() for pat in patterns]
    return [p for p in paths if any(fnmatch.fnmatchcase(p.lower(), pat) for pat in lowered)]
