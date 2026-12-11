"""Linux bubblewrap profiles for the judge: the same boundaries as the macOS .sb files.

Each profile starts from a read-only view of the whole filesystem and binds back the few
folders it may write. Linux reaches its secret stores through Unix sockets on disk (the
D-Bus session bus and keyring in /run/user/<uid>, ssh-agent, X11), so every profile hides
/tmp, /var/tmp and /run behind read-only tmpfs mounts: that is this backend's equivalent
of the .sb files' mach-lookup denials. Bind mounts resolve their source when the sandbox
starts, so a symlink planted in a writable folder can't lead a write out of it.

Never pass --new-session: run_bounded kills the caller's process group, and a setsid child
would escape it. --die-with-parent and --unshare-pid end everything inside instead.
"""
import functools
import subprocess
from dataclasses import dataclass
from pathlib import Path

# Relative to HOME: the .sb files' credential reads, without macOS's Library/*, plus the
# Linux keyring, pass, and the NSS certificate store.
CREDENTIALS = (
    ".config", ".aws", ".claude", ".claude.json", ".gnupg", ".docker", ".kube", ".npmrc",
    ".pypirc", ".ssh", ".netrc", ".git-credentials",
    ".local/share/keyrings", ".password-store", ".pki",
)

HIDDEN = ("/tmp", "/var/tmp", "/run")
RESOLV_CONF = Path("/etc/resolv.conf")


@dataclass(frozen=True)
class Profile:
    network: bool
    writable: tuple[str, ...]
    protected: tuple[str, ...] = ()
    socket: bool = False


PROFILES = {
    "checks": Profile(False, ("{WORKTREE}", "{JUDGE}"), ("{WORKTREE}/.git", "{JUDGE}/mod")),
    "build": Profile(False, tuple(f"{{JUDGE}}/{n}" for n in ("go-build", "tmp", "home", "bin"))),
    "download": Profile(True, ("{CACHE}",)),
    "guest": Profile(False, ("{JUDGE}/tmp", "{JUDGE}/home"), socket=True),
}

_OURS = ("{JUDGE}", "{CACHE}")  # folders the factory owns, so wrap may create in them


def _refuse(why: str) -> list[str]:
    return ["/bin/sh", "-c", 'echo "$0" >&2; exit 1', f"sandbox: {why}"]


def argv(cmd: list[str], profile: str, params: dict[str, str], cwd: Path | None = None) -> list[str]:
    """cmd, run under the named profile. params are real paths, as sandbox.params makes them."""
    p = PROFILES[profile]
    cwd = None if cwd is None else Path(cwd).resolve()  # bwrap can't chdir to a relative path
    out = ["bwrap", "--die-with-parent", "--unshare-pid", "--unshare-ipc", "--unshare-uts"]
    if not p.network:
        out.append("--unshare-net")
    out += ["--ro-bind", "/", "/", "--dev", "/dev", "--proc", "/proc"]
    masks = list(HIDDEN)
    for root in HIDDEN:
        out += ["--tmpfs", root]
    if p.network:
        resolver = RESOLV_CONF.resolve().parent
        if Path("/run") in resolver.parents:
            out += ["--ro-bind-try", str(resolver), str(resolver)]
    # The .sb profiles let a sandbox read everything but credentials: keep the folders it
    # works with readable when they sit under a hidden root (a judge or worktree in /tmp).
    for key, value in sorted(params.items(), key=lambda kv: len(kv[1])):  # parents first
        path = Path(value)
        if key != "SOCKET" and any(path == Path(r) or Path(r) in path.parents for r in HIDDEN):
            out += ["--ro-bind-try", value, value]
    if p.socket:
        folder = str(Path(params["SOCKET"]).parent)
        out += ["--ro-bind", folder, folder]
    if cwd is not None:
        out += ["--ro-bind-try", str(cwd), str(cwd)]
    for kind, templates in (("--bind", p.writable), ("--ro-bind", p.protected)):
        for template in templates:
            path = Path(template.format(**params))
            if not path.exists():
                if not template.startswith(_OURS):
                    return _refuse(f"{path} is missing; refusing to run")
                # Ours to create. Callers may make them only after wrap, and a missing
                # protected folder under a writable one could be planted.
                path.mkdir(parents=True, exist_ok=True)
            out += [kind, str(path), str(path)]
    # Last, so no bind above can uncover a credential.
    home = Path(params["HOME"])
    for rel in CREDENTIALS:
        path = home / rel
        if path.is_dir() and not path.is_symlink():
            out += ["--tmpfs", str(path)]
            masks.append(str(path))
        elif path.exists() or path.is_symlink():
            out += ["--ro-bind", "/dev/null", str(path)]
    for mask in masks:
        out += ["--remount-ro", mask]
    if cwd is not None:
        out += ["--chdir", str(cwd)]
    return out + ["--", *cmd]


@functools.cache
def available() -> bool:
    """True when bwrap can start a sandbox here. It may not inside another sandbox."""
    try:
        done = subprocess.run(
            ["bwrap", "--ro-bind", "/", "/", "--unshare-net", "--unshare-pid",
             "--die-with-parent", "/bin/true"],
            capture_output=True,
        )
    except OSError:
        return False
    return done.returncode == 0
