"""Linux bubblewrap profiles for the judge: the same boundaries as the macOS .sb files.

checks, build and download start from a read-only view of the whole filesystem and bind
back the few folders they may write. The guest starts from an empty root with only the
system folders and its own: it must keep one Unix socket, so it can't use the filter below.

Linux reaches its secret stores through Unix sockets on disk (the D-Bus session bus and
keyring in /run/user/<uid>, ssh-agent, IBus in ~/.cache, snaps in /var/snap). Every
profile hides /tmp, /var/tmp and /run behind read-only tmpfs mounts, and checks and build
also run under a seccomp filter that refuses to create AF_UNIX sockets (socketpair still
works). With --unshare-net that matches the .sb files' `deny network*`. The download
profile keeps the host network, as its .sb file does, so abstract sockets stay reachable
there; it runs only the go tool.

Every folder bound writable or protected must be a real folder: a symlink planted there by
earlier sandboxed code (the gate's checks can write all of JUDGE) would otherwise lead the
bind to any folder on the host, so wrap refuses one.

Never pass --new-session: run_bounded kills the caller's process group, and a setsid child
would escape it. --die-with-parent and --unshare-pid end everything inside instead.
"""
import functools
import os
import platform
import struct
import subprocess
import tempfile
from dataclasses import dataclass
from pathlib import Path

# Relative to HOME: the .sb files' credential reads, without macOS's Library/*, plus what
# Linux keeps elsewhere: the keyring, pass, NSS certificates, and browser and app data.
CREDENTIALS = (
    ".config", ".aws", ".claude", ".claude.json", ".gnupg", ".docker", ".kube", ".npmrc",
    ".pypirc", ".ssh", ".netrc", ".git-credentials", ".codex",
    ".local/share/keyrings", ".password-store", ".pki", ".mozilla", "snap", ".var/app",
)

HIDDEN = ("/tmp", "/var/tmp", "/run")
SYSTEM = ("/usr", "/bin", "/sbin", "/lib", "/lib32", "/lib64", "/libx32", "/etc")
RESOLV_CONF = Path("/etc/resolv.conf")


@dataclass(frozen=True)
class Profile:
    network: bool
    writable: tuple[str, ...]
    protected: tuple[str, ...] = ()
    socket: bool = False
    no_unix_sockets: bool = False  # run under the seccomp filter
    minimal_root: bool = False     # see only SYSTEM and the profile's own folders


PROFILES = {
    "checks": Profile(False, ("{WORKTREE}", "{JUDGE}"), ("{WORKTREE}/.git", "{JUDGE}/mod"),
                      no_unix_sockets=True),
    "build": Profile(False, tuple(f"{{JUDGE}}/{n}" for n in ("go-build", "tmp", "home", "bin")),
                     no_unix_sockets=True),
    "download": Profile(True, ("{CACHE}",)),
    "guest": Profile(False, ("{JUDGE}/tmp", "{JUDGE}/home"), socket=True, minimal_root=True),
}

_OURS = ("{JUDGE}", "{CACHE}")  # folders the factory owns, so wrap may create in them

# machine: (AUDIT_ARCH_*, socket nr, io_uring_setup nr, x32 syscall bit or None)
_ARCH = {
    "x86_64": (0xC000003E, 41, 425, 0x40000000),
    "aarch64": (0xC00000B7, 198, 425, None),
}


def socket_filter(machine: str | None = None) -> bytes:
    """The seccomp program for machine (default: this one); ValueError for another.

    It refuses socket(AF_UNIX, ...) and io_uring_setup (io_uring opens sockets without the
    socket syscall) with EACCES, refuses every syscall of another ABI, and allows the rest.
    """
    machine = machine or platform.machine()
    if machine not in _ARCH:
        raise ValueError(f"no socket filter for {machine}")
    arch, sock, uring, x32 = _ARCH[machine]
    ld, jeq, jge = 0x20, 0x15, 0x35  # BPF_LD|W|ABS, BPF_JMP|JEQ|K, BPF_JMP|JGE|K
    # (code, k, jump if true, jump if false): jumps name a label or None for the next one.
    prog = [(ld, 4, None, None),             # seccomp_data.arch
            (jeq, arch, None, "deny"),
            (ld, 0, None, None)]             # seccomp_data.nr
    if x32 is not None:
        prog.append((jge, x32, "deny", None))
    prog += [(jeq, uring, "deny", None),
             (jeq, sock, None, "allow"),
             (ld, 16, None, None),           # args[0], low word on little endian
             (jeq, 1, "deny", "allow")]      # AF_UNIX
    labels = {"deny": len(prog), "allow": len(prog) + 1}

    def skip(label, i):
        return 0 if label is None else labels[label] - i - 1
    out = b"".join(struct.pack("<HBBI", code, skip(t, i), skip(f, i), k)
                   for i, (code, k, t, f) in enumerate(prog))
    ret = 0x06  # BPF_RET|K
    return out + struct.pack("<HBBI", ret, 0, 0, 0x00050000 | 13) + \
        struct.pack("<HBBI", ret, 0, 0, 0x7FFF0000)


def _refuse(why: str) -> list[str]:
    return ["/bin/sh", "-c", 'echo "$0" >&2; exit 1', f"sandbox: {why}"]


def _real(path: Path) -> bool:
    """True when no part of path is a symlink (params are already real paths)."""
    return Path(os.path.realpath(path)) == path


def _system_root() -> list[str]:
    out = []
    for folder in SYSTEM:
        path = Path(folder)
        if path.is_symlink():  # merged /usr: /bin -> usr/bin
            out += ["--symlink", os.readlink(path), folder]
        elif path.is_dir():
            out += ["--ro-bind", folder, folder]
    return out


def argv(cmd: list[str], profile: str, params: dict[str, str], cwd: Path | None = None) -> list[str]:
    """cmd, run under the named profile. params are real paths, as sandbox.params makes them."""
    p = PROFILES[profile]
    cwd = None if cwd is None else Path(cwd).resolve()  # bwrap can't chdir to a relative path
    out = ["bwrap", "--die-with-parent", "--unshare-pid", "--unshare-ipc", "--unshare-uts"]
    if not p.network:
        out.append("--unshare-net")
    out += _system_root() if p.minimal_root else ["--ro-bind", "/", "/"]
    out += ["--dev", "/dev", "--proc", "/proc"]
    masks = list(HIDDEN)
    for root in HIDDEN:
        out += ["--tmpfs", root]
    if p.network:
        resolver = RESOLV_CONF.resolve().parent
        if Path("/run") in resolver.parents:
            out += ["--ro-bind-try", str(resolver), str(resolver)]
    # The .sb profiles let a sandbox read everything but credentials: keep the folders it
    # works with readable when they are hidden (under /tmp; anywhere for the guest, though
    # never its HOME).
    skip = {"SOCKET", "HOME"} if p.minimal_root else {"SOCKET"}
    for key, value in sorted(params.items(), key=lambda kv: len(kv[1])):  # parents first
        path = Path(value)
        hidden = any(path == Path(r) or Path(r) in path.parents for r in HIDDEN)
        if key not in skip and (p.minimal_root or hidden):
            out += ["--ro-bind-try", value, value]
    if p.socket:
        folder = Path(params["SOCKET"]).parent
        if not _real(folder):
            return _refuse(f"{folder} is a symlink or under one; refusing to run")
        out += ["--ro-bind", str(folder), str(folder)]
    if cwd is not None:
        out += ["--ro-bind-try", str(cwd), str(cwd)]
    for kind, templates in (("--bind", p.writable), ("--ro-bind", p.protected)):
        for template in templates:
            path = Path(template.format(**params))
            if not _real(path):  # also a dangling symlink, which mkdir would trip on
                return _refuse(f"{path} is a symlink or under one; refusing to run")
            if not path.exists():
                if not template.startswith(_OURS):
                    return _refuse(f"{path} is missing; refusing to run")
                # Ours to create. Callers may make them only after wrap, and a missing
                # protected folder under a writable one could be planted.
                path.mkdir(parents=True, exist_ok=True)
            out += [kind, str(path), str(path)]
    if not p.minimal_root:  # the guest's root holds nothing of HOME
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
    if not p.no_unix_sockets:
        return out + ["--", *cmd]
    # bwrap reads the filter from fd 3: a private temp file, opened and removed before
    # bwrap starts, so nothing else can swap it.
    fd, bpf = tempfile.mkstemp(prefix="factory-seccomp-", suffix=".bpf")
    with os.fdopen(fd, "wb") as f:
        f.write(socket_filter())
    return ["/bin/sh", "-c", 'exec 3<"$0" && rm -f -- "$0" && exec "$@"', bpf,
            *out, "--seccomp", "3", "--", *cmd]


@functools.cache
def available() -> bool:
    """True when bwrap can start a sandbox here, on a machine the socket filter covers.
    It may not start inside another sandbox."""
    if platform.machine() not in _ARCH:
        return False
    try:
        done = subprocess.run(
            ["bwrap", "--ro-bind", "/", "/", "--unshare-net", "--unshare-pid",
             "--die-with-parent", "/bin/true"],
            capture_output=True,
        )
    except OSError:
        return False
    return done.returncode == 0
