"""Git facts the factory relies on: heads, clean trees, patch ids, changed paths."""
import fnmatch
import hashlib
import json
import os
import subprocess
from pathlib import Path


# A worker can write refs/replace in the shared .git; the judge's git must not follow them.
NO_REPLACE = {"GIT_NO_REPLACE_OBJECTS": "1"}
# Trusted git never runs a hook or an fsmonitor, whatever a config it reads says.
SAFE = ("-c", "core.fsmonitor=false", "-c", "core.hooksPath=/dev/null")

# Worktree (resolved) to the env that pins its git dir: see pin.
_PINNED: dict[str, dict[str, str]] = {}


def pin(worktree: Path, git_dir: Path) -> None:
    """Run every later trusted git call in worktree with GIT_DIR=git_dir.

    git then ignores the worktree's .git pointer file, so a rewritten pointer can't send
    trusted git to a planted git dir. The loop pins from git-guard.json, written at baseline.
    """
    tree = str(Path(worktree).resolve())
    _PINNED[tree] = {"GIT_DIR": str(git_dir), "GIT_WORK_TREE": tree}


def pinned_env(cwd: Path) -> dict[str, str]:
    """GIT_DIR and GIT_WORK_TREE when cwd is a pinned worktree, else nothing."""
    return dict(_PINNED.get(str(Path(cwd).resolve()), {}))


def trusted_env(cwd: Path, extra: dict | None = None) -> dict:
    """The env for a trusted git call in cwd: no replace refs, and the pinned git dir."""
    return {**os.environ, **NO_REPLACE, **pinned_env(cwd), **(extra or {})}


def git(cwd: Path, *args: str, check: bool = True, env: dict | None = None) -> str:
    """Run git in cwd and return stdout, stripped. Raises CalledProcessError when check is set."""
    res = subprocess.run(
        ["git", *SAFE, *args], cwd=cwd, capture_output=True, text=True, check=check,
        env=trusted_env(cwd, env),
    )
    return res.stdout.strip()


# Git files a worker must not write: they run code or set git's behaviour.
# GUARDED_COMMON entries live under the common dir, GUARDED_WORKTREE under the worktree's git dir.
GUARDED_COMMON = ("config", "config.worktree", "hooks", "info")
# Also under the common dir: refs and files that change what the gate's git sees.
GUARDED_REFS = ("refs/remotes", "refs/tags", "refs/replace", "packed-refs", "shallow")
GUARDED_WORKTREE = ("config", "config.worktree", "commondir", "gitdir")
# Under every submodule git dir in <common>/modules. The owner's git in the main checkout
# reads them (git status recurses into submodules).
GUARDED_MODULE = ("config", "config.worktree", "hooks", "info")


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


def _hash_modules(root: Path, found: dict[str, str]) -> None:
    """Add every submodule git dir under root (<common>/modules), nested ones too.

    A git dir is a folder holding HEAD: its GUARDED_MODULE entries are hashed, and only its
    modules/ folder is searched further, so objects and refs are skipped. Links are recorded
    by their target text and never followed.
    """
    if root.is_symlink():
        found[str(root)] = _hash_file(root)
        return
    stack = [root]
    while stack:
        folder = stack.pop()
        if folder != root and (folder / "HEAD").is_file():
            for name in GUARDED_MODULE:
                _hash_tree(folder / name, found)
            nested = folder / "modules"
            if nested.is_symlink():
                found[str(nested)] = _hash_file(nested)
            elif nested.is_dir():
                stack.append(nested)
            continue
        try:
            entries = list(os.scandir(folder))
        except FileNotFoundError:
            continue
        except OSError:
            found[str(folder)] = "unreadable"
            continue
        for entry in entries:
            path = Path(entry.path)
            if entry.is_symlink():
                found[str(path)] = _hash_file(path)
            elif entry.is_dir(follow_symlinks=False):
                stack.append(path)


def guard_snapshot(git_dir: Path, common_dir: Path, worktree: Path | None = None) -> dict[str, str]:
    """Absolute path to sha256 hex, for every guarded file that exists. Runs no git.

    Folders are walked without following links. A link is recorded by its target text and a
    folder that can't be read as "unreadable", so either counts as a change. With worktree,
    its `.git` pointer file is guarded too (a `.git` folder is covered by the git dirs).
    Every submodule git dir under <common>/modules is guarded as well.
    """
    found: dict[str, str] = {}
    for name in GUARDED_COMMON:
        _hash_tree(common_dir / name, found)
    for name in GUARDED_WORKTREE:
        _hash_tree(git_dir / name, found)
    _hash_modules(common_dir / "modules", found)
    if worktree is not None:
        pointer = worktree / ".git"
        if pointer.is_symlink() or pointer.is_file():
            found[str(pointer)] = _hash_file(pointer)
    return found


def guard_changes(guard_file: Path) -> list[str]:
    """Guarded paths added, changed, or removed since the baseline in guard_file, sorted.

    guard_file is a card's git-guard.json. Runs no git.
    """
    base = json.loads(guard_file.read_text())
    now = guard_snapshot(Path(base["git_dir"]), Path(base["common_dir"]), Path(base["worktree"]))
    before = base["files"]
    return sorted(p for p in before.keys() | now.keys() if before.get(p) != now.get(p))


def pin_from_guard(guard_file: Path) -> None:
    """Pin the worktree in guard_file to the git dir recorded at baseline, if it still exists."""
    if not guard_file.exists():
        return
    base = json.loads(guard_file.read_text())
    if Path(base["git_dir"]).is_dir():
        pin(Path(base["worktree"]), Path(base["git_dir"]))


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
        ["git", *SAFE, "diff", "--no-ext-diff", "--no-textconv", merge_base, head], cwd=cwd,
        capture_output=True, text=True, check=True, env=trusted_env(cwd),
    ).stdout
    if not diff:
        return None
    out = subprocess.run(
        ["git", *SAFE, "patch-id", "--stable"], cwd=cwd, input=diff, capture_output=True,
        text=True, check=True, env=trusted_env(cwd),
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
