"""Git facts the factory relies on: heads, clean trees, patch ids, changed paths."""
import fnmatch
import hashlib
import os
import subprocess
from pathlib import Path


# A worker can write refs/replace in the shared .git; the judge's git must not follow them.
NO_REPLACE = {"GIT_NO_REPLACE_OBJECTS": "1"}


def git(cwd: Path, *args: str, check: bool = True, env: dict | None = None) -> str:
    """Run git in cwd and return stdout, stripped. Raises CalledProcessError when check is set."""
    res = subprocess.run(
        ["git", *args], cwd=cwd, capture_output=True, text=True, check=check,
        env={**os.environ, **NO_REPLACE, **(env or {})},
    )
    return res.stdout.strip()


# Git files a worker must not write: they run code or set git's behaviour.
# GUARDED_COMMON entries live under the common dir, GUARDED_WORKTREE under the worktree's git dir.
GUARDED_COMMON = ("config", "config.worktree", "hooks", "info")
# Also under the common dir: refs and files that change what the gate's git sees.
GUARDED_REFS = ("refs/remotes", "refs/tags", "refs/replace", "packed-refs", "shallow")
GUARDED_WORKTREE = ("config", "config.worktree", "commondir", "gitdir")


def git_dirs(worktree: Path) -> tuple[Path, Path]:
    """(git dir, common dir) of the worktree, both absolute and resolved."""
    git_dir = Path(git(worktree, "rev-parse", "--absolute-git-dir")).resolve()
    common = (worktree / git(worktree, "rev-parse", "--git-common-dir")).resolve()
    return git_dir, common


def _hash_file(path: Path) -> str:
    """"<mode>:<sha256>" of a file; a link is its target text, never the file behind it."""
    if path.is_symlink():
        return "symlink:" + os.readlink(path)
    try:
        digest = hashlib.sha256()
        with open(path, "rb") as f:
            mode = os.fstat(f.fileno()).st_mode
            for block in iter(lambda: f.read(1 << 16), b""):
                digest.update(block)
        return f"{mode:o}:{digest.hexdigest()}"
    except OSError:
        return "unreadable"


def _hash_tree(root: Path, found: dict[str, str]) -> None:
    """Add root to found: a file, a link, or every entry under a folder. Follows no link."""
    if root.is_symlink() or not root.is_dir():
        if root.is_symlink() or root.exists():
            found[str(root)] = _hash_file(root)
        return

    def unreadable(error: OSError) -> None:
        found[str(error.filename or root)] = "unreadable"

    for folder, dirs, files in os.walk(root, onerror=unreadable, followlinks=False):
        for name in files + dirs:
            path = Path(folder, name)
            if name in files or path.is_symlink():
                found[str(path)] = _hash_file(path)
    if not os.access(root, os.R_OK | os.X_OK):
        found[str(root)] = "unreadable"


def guard_snapshot(git_dir: Path, common_dir: Path, worktree: Path | None = None) -> dict[str, str]:
    """Absolute path to sha256 hex, for every guarded file that exists. Runs no git.

    Folders are walked without following links. A link is recorded by its target text and a
    folder that can't be read as "unreadable", so either counts as a change. With worktree,
    its `.git` pointer file is guarded too (a `.git` folder is covered by the git dirs).
    """
    found: dict[str, str] = {}
    for name in GUARDED_COMMON:
        _hash_tree(common_dir / name, found)
    for name in GUARDED_WORKTREE:
        _hash_tree(git_dir / name, found)
    if worktree is not None:
        pointer = worktree / ".git"
        if pointer.is_symlink() or pointer.is_file():
            found[str(pointer)] = _hash_file(pointer)
    return found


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
        ["git", "diff", merge_base, head], cwd=cwd, capture_output=True, text=True, check=True,
        env={**os.environ, **NO_REPLACE},
    ).stdout
    if not diff:
        return None
    out = subprocess.run(
        ["git", "patch-id", "--stable"], cwd=cwd, input=diff, capture_output=True, text=True,
        check=True, env={**os.environ, **NO_REPLACE},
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
