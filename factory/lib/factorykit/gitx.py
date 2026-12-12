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


# Branch keys that `git worktree add -b x origin/main`, `git branch --track` and
# `git push -u` write to the shared config. Any session in the repo adds, changes or drops
# them for its own branch, so the guard ignores them, except for PROTECTED_BRANCHES: the
# owner's `git pull` on main follows branch.main.merge.
TRACKING_KEYS = ("remote", "merge")
PROTECTED_BRANCHES = ("main",)
# Joins a config path and a key in a snapshot. No file path holds a NUL.
KEY_SEP = "\0"


def _config_entries(path: Path) -> list[tuple[str, str | None]] | None:
    """The (key, value) entries of one config file in file order, or None when git can't read it.

    Runs only `git config --file`, with no repository, no system or global config, and no
    includes: it reads the file as text and runs nothing the file names.
    """
    env = {k: v for k, v in os.environ.items() if not k.startswith("GIT_")}
    env.update(GIT_DIR="/nonexistent", GIT_CONFIG_NOSYSTEM="1", GIT_CONFIG_GLOBAL="/dev/null")
    res = subprocess.run(
        ["git", "config", "--file", os.path.abspath(path), "--no-includes", "--list", "-z"],
        cwd="/", capture_output=True, env=env,
    )
    if res.returncode != 0:
        return None
    entries = []
    for item in res.stdout.split(b"\0")[:-1]:
        key, sep, value = item.decode("utf-8", "surrogateescape").partition("\n")
        entries.append((key, value if sep else None))
    return entries


def _hash_config(path: Path) -> dict[str, str]:
    """The guard's snapshot entries for a shared config file.

    The file's own entry hashes its mode and every config entry except the tracking keys:
    branch.<name>.remote when the remote is "." or a remote the file defines, and
    branch.<name>.merge. Each branch's tracking keys get their own entry, keyed
    "<path>\\0<key>", which guard_changes checks only for PROTECTED_BRANCHES. A file git
    can't read, or a link, gets only its _hash_file entry, so any change to it counts.
    """
    raw = _hash_file(path)
    if raw.startswith("symlink:") or raw == "unreadable":
        return {str(path): raw}
    entries = _config_entries(path)
    if entries is None:
        return {str(path): raw}
    remotes = {".", *(k[len("remote."):-len(".url")] for k, _ in entries
                      if k.startswith("remote.") and k.endswith(".url")
                      and len(k) > len("remote..url"))}

    def tracking(key: str, value: str | None) -> bool:
        section, _, rest = key.partition(".")
        branch, _, name = rest.rpartition(".")
        if section != "branch" or not branch or name not in TRACKING_KEYS or value is None:
            return False
        return name == "merge" or value in remotes

    kept, tracked = [], {}
    for key, value in entries:
        if tracking(key, value):
            tracked.setdefault(key, []).append(value)
        else:
            kept.append((key, value))
    digest = hashlib.sha256(json.dumps(kept).encode("utf-8", "surrogateescape")).hexdigest()
    found = {str(path): f"{raw.partition(':')[0]}:config:{digest}"}
    for key, values in tracked.items():
        found[str(path) + KEY_SEP + key] = json.dumps(values)
    return found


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
    """Absolute path to sha256 hex, for every guarded file that exists.

    It runs no git in a repository: only `git config --file` on the shared config, so new
    branch tracking keys that other sessions write don't trip the guard (see _hash_config).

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
    config = common_dir / "config"  # after both: in a main checkout git_dir is common_dir
    if str(config) in found:
        found.update(_hash_config(config))
    _hash_modules(common_dir / "modules", found)
    if worktree is not None:
        pointer = worktree / ".git"
        if pointer.is_symlink() or pointer.is_file():
            found[str(pointer)] = _hash_file(pointer)
    return found


def guard_changes(guard_file: Path) -> list[str]:
    """Guarded paths added, changed, or removed since the baseline in guard_file, sorted.

    guard_file is a card's git-guard.json. Runs no git in a repository (see guard_snapshot).
    """
    base = json.loads(guard_file.read_text())
    now = guard_snapshot(Path(base["git_dir"]), Path(base["common_dir"]), Path(base["worktree"]))
    before = base["files"]
    config = str(Path(base["common_dir"]) / "config")
    if ":config:" not in before.get(config, ":config:") and config in now:
        now[config] = _hash_file(Path(config))  # a baseline from before _hash_config
    return sorted(p for p in before.keys() | now.keys() if before.get(p) != now.get(p)
                  and (KEY_SEP not in p or _tracked_branch(p) in PROTECTED_BRANCHES))


def _tracked_branch(entry: str) -> str:
    """The branch of a "<config>\\0branch.<name>.<key>" snapshot entry."""
    key = entry.partition(KEY_SEP)[2]
    return key.partition(".")[2].rpartition(".")[0]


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
