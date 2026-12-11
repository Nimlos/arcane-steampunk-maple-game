# Factory Linux Sandbox Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** On Linux, the factory's gate, capture, and module downloads run under a bubblewrap
(`bwrap`) sandbox that holds the same boundaries as the four macOS `sandbox-exec` profiles,
so the factory runs on the Linux desktop.

**Architecture:** A new module `factory/lib/factorykit/bwrap.py` describes the four
profiles (`checks`, `build`, `download`, `guest`) as data and turns one into a `bwrap`
argv. `sandbox.py` keeps its public interface (`available`, `wrap`, `params`, …) and
picks the backend by `sys.platform`: `sandbox-exec` with the `.sb` files on macOS, `bwrap`
on Linux. Callers change only to pass `cwd` to `wrap`. The existing behavioural tests in
`test_sandbox.py` then run on Linux unchanged and prove the boundaries.

**Tech Stack:** Python 3.10+ stdlib, bubblewrap 0.11 (installed at `/usr/bin/bwrap`),
unittest.

**Spec:** `docs/superpowers/specs/2026-12-03-coder-implementer-design.md` (sections
"Guest" and "The deferred safety fixes") sets the sandbox rules. The `.sb` files in
`factory/runtime/sandbox/` are the exact boundaries to match. This plan adds no new rule
except the Linux-only masks below.

## Global Constraints

- macOS keeps working exactly as today: the `.sb` files and the `sandbox-exec` path are untouched.
- Each Linux profile matches its `.sb` file:
  - `checks`: no network; writes only `WORKTREE` and `JUDGE`, never `WORKTREE/.git` or `JUDGE/mod`.
  - `build`: no network; writes only `JUDGE/{go-build,tmp,home,bin}`.
  - `download`: network; writes only `CACHE`.
  - `guest`: no network; writes only `JUDGE/{tmp,home}`; may connect to the one `SOCKET`.
- Every profile hides the same credential paths under `HOME`: the `.sb` list without the
  macOS `Library/*` entries, plus Linux's `.local/share/keyrings`, `.password-store`, `.pki`.
- Linux has no `mach-lookup`. Its equivalent is Unix sockets on disk, so every profile hides
  `/tmp`, `/var/tmp` and `/run` behind read-only tmpfs mounts. That covers the D-Bus session
  bus and keyring in `/run/user/<uid>`, the ssh-agent, and X11.
- Never pass `--new-session` to bwrap. `run_bounded` kills the whole process group, and
  `setsid` would let the child escape it. Use `--die-with-parent --unshare-pid` instead.
- Files under `factory/` are protected paths: this is owner work, done in the owner's
  session, not a factory job.

## Review Focus

1. **Sockets reachable through the filesystem** (ssh-agent, D-Bus, X11, 1Password in
   `/run/user/<uid>`): a sandboxed process must fail to connect to a Unix socket that isn't
   the guest's `SOCKET`. Task 2 test `test_sandboxed_command_cannot_reach_host_sockets`.
2. **DNS for `go mod download` while `/run` is masked**: on systemd-resolved,
   `/etc/resolv.conf` points into `/run/systemd/resolve`. The download profile binds that
   folder back. Task 1 test `test_download_binds_the_resolver_folder`; Task 3 live download.
3. **A working folder under a masked root** (tests and tmp worktrees live in `/tmp`): the
   command must start in its `cwd`, not `/`. Task 2 test `test_command_starts_in_its_cwd`.
4. **Timeouts kill everything inside the sandbox**: nothing the sandboxed command forked
   may outlive `run_bounded`. Task 2 test `test_timeout_kills_processes_inside_the_sandbox`.
5. **The gate's own checks run the factory tests inside bwrap**, where a nested bwrap may
   not start: the sandbox tests must skip there, never fail. Task 2 test
   `test_available_is_false_when_bwrap_cannot_start`; Task 3 runs the real gate.

---

### Task 1: The bwrap profiles and argv builder

**Files:**
- Create: `factory/lib/factorykit/bwrap.py`
- Test: `factory/tests/test_bwrap.py`

**Interfaces:**
- Consumes: nothing from other tasks.
- Produces:
  - `bwrap.CREDENTIALS: tuple[str, ...]`: paths relative to `HOME`.
  - `bwrap.PROFILES: dict[str, Profile]`, keys `checks`, `build`, `download`, `guest`.
  - `@dataclass(frozen=True) class Profile: network: bool; writable: tuple[str, ...]; protected: tuple[str, ...] = (); socket: bool = False`.
    The paths are templates such as `"{JUDGE}/tmp"`, formatted with `params`.
  - `bwrap.argv(cmd: list[str], profile: str, params: dict[str, str], cwd: Path | None = None) -> list[str]`
  - `bwrap.available() -> bool`

- [ ] **Step 1: Write the failing tests.** These tests are pure: they inspect the argv and run nothing.

```python
class ArgvTest(unittest.TestCase):
    # setUp: tmp root with wt/ (holding a .git pointer file), judge/, home/ (holding .ssh/ and .netrc)
    def test_offline_profiles_unshare_the_network(self):
        for p in ("checks", "build", "guest"):
            self.assertIn("--unshare-net", self.argv(p))
        self.assertNotIn("--unshare-net", self.argv("download"))

    def test_never_starts_a_new_session(self):
        for p in bwrap.PROFILES:
            a = self.argv(p)
            self.assertNotIn("--new-session", a)
            self.assertIn("--die-with-parent", a)
            self.assertIn("--unshare-pid", a)

    def test_masks_only_credentials_that_exist(self):
        a = self.argv("checks")
        self.assertIn(["--tmpfs", f"{self.home}/.ssh"], pairs(a))
        self.assertIn(["--ro-bind", "/dev/null", f"{self.home}/.netrc"], triples(a))
        self.assertNotIn(f"{self.home}/.aws", a)

    def test_hides_tmp_and_run_read_only(self):
        a = self.argv("checks")
        for root in ("/tmp", "/var/tmp", "/run"):
            self.assertIn(["--tmpfs", root], pairs(a))
            self.assertIn(["--remount-ro", root], pairs(a))
        # each remount comes after every bind beneath it
        self.assertGreater(a.index("--remount-ro"), max(i for i, x in enumerate(a) if x == "--bind"))

    def test_checks_protects_git_pointer_and_module_cache_after_the_writable_binds(self):
        a = self.argv("checks")
        w = a.index(str(self.wt)); g = a.index(f"{self.wt}/.git"); m = a.index(f"{self.judge}/mod")
        self.assertLess(w, g); self.assertEqual(a[g - 1], "--ro-bind")
        self.assertLess(a.index(str(self.judge)), m); self.assertEqual(a[m - 1], "--ro-bind")
        self.assertTrue((self.judge / "mod").is_dir())   # created so it can be bound

    def test_checks_refuses_without_a_git_pointer(self):
        (self.wt / ".git").unlink()
        r = subprocess.run(self.argv("checks", ["true"]), capture_output=True, text=True)
        self.assertNotEqual(r.returncode, 0)
        self.assertIn(".git", r.stderr)
        self.assertFalse((self.wt / ".git").exists())

    def test_guest_binds_the_socket_folder_read_only(self):
        sock = self.root / "vg1" / "g.sock"; sock.parent.mkdir()
        a = self.argv("guest", params_extra={"SOCKET": str(sock)})
        self.assertIn(["--ro-bind", str(sock.parent), str(sock.parent)], triples(a))

    def test_download_binds_the_resolver_folder(self):
        target = Path("/run/systemd/resolve")
        with mock.patch.object(bwrap, "RESOLV_CONF", mock.Mock(**{"resolve.return_value": target / "stub-resolv.conf"})):
            self.assertIn(["--ro-bind-try", str(target), str(target)], triples(self.argv("download")))
            self.assertNotIn(str(target), self.argv("checks"))   # offline profiles need no DNS

    def test_cwd_is_bound_and_entered(self):
        a = self.argv("checks", cwd=self.wt / "sub")
        self.assertEqual(a[a.index("--chdir") + 1], str(self.wt / "sub"))

    def test_credentials_cover_the_macos_list(self):
        text = (sandbox.PROFILES / "checks.sb").read_text()
        mac = set(re.findall(r'\(param "HOME"\) "/([^"]+)"', text))
        self.assertEqual(mac - {p for p in mac if p.startswith("Library/")} - set(bwrap.CREDENTIALS), set())
        for extra in (".local/share/keyrings", ".password-store", ".pki"):
            self.assertIn(extra, bwrap.CREDENTIALS)
```

`pairs`/`triples` are small helpers in the test file that slice the argv into flag groups.

- [ ] **Step 2: Run them to see them fail**

Run: `python3 -m unittest factory/tests/test_bwrap.py -v` (from the repo root with `PYTHONPATH=factory/lib`, or as the other tests do it: `cd factory/tests && python3 -m unittest test_bwrap -v`)
Expected: `ModuleNotFoundError: No module named 'factorykit.bwrap'`

- [ ] **Step 3: Implement `bwrap.py`.** Build the argv in this order. Mounts later in the list cover earlier ones, so the order matters:
  1. `bwrap --die-with-parent --unshare-pid --unshare-ipc --unshare-uts`, plus `--unshare-net` unless `network`.
  2. `--ro-bind / / --dev /dev --proc /proc`.
  3. `--tmpfs` over `/tmp`, `/var/tmp`, `/run`.
  4. Only for `download`: `--ro-bind-try <RESOLV_CONF.resolve().parent>` (both as source and target) when that folder is under `/run`. `RESOLV_CONF = Path("/etc/resolv.conf")` is a module constant so the test can patch it.
  5. Credential masks under `params["HOME"]`, only for paths that exist: `--tmpfs` for a folder, `--ro-bind /dev/null` for a file.
  6. `--ro-bind-try cwd cwd` when `cwd` is given.
  7. `--bind P P` for each writable path. Before binding, `mkdir -p` a missing folder under `JUDGE` or `CACHE`; never create anything under `WORKTREE`.
  8. `--ro-bind P P` for each protected path, creating `JUDGE/mod` if it's missing. If `WORKTREE/.git` is missing, return `["/bin/sh", "-c", 'echo "$0" >&2; exit 1', "sandbox: <worktree>/.git is missing; refusing to run"]` instead. bwrap would create the mount point on the host.
  9. For `guest`: `--ro-bind <SOCKET parent> <SOCKET parent>`.
  10. `--remount-ro` for every tmpfs from steps 3 and 5.
  11. `--chdir cwd` when given, then `--`, then `cmd`.

  `available()` is `functools.cache`d: it runs `bwrap --ro-bind / / --unshare-net --unshare-pid --die-with-parent /bin/true` and returns True when that exits 0. It returns False on `OSError`, for example when bwrap isn't on PATH.

- [ ] **Step 4: Run the tests to see them pass**

Run: `cd factory/tests && python3 -m unittest test_bwrap -v`
Expected: all PASS.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/bwrap.py factory/tests/test_bwrap.py
git commit -m "Describe the factory sandbox profiles for bwrap"
```

### Task 2: Choose the backend in `sandbox.py`

**Files:**
- Modify: `factory/lib/factorykit/sandbox.py`: `available`, `wrap`, `download_in`, the module docstring
- Modify: `factory/bin/gate:76-163`: pass `cwd=worktree`; the unavailable message
- Modify: `factory/lib/factorykit/capture.py:139-209`: pass `cwd=worktree` to both `wrap` calls; the unavailable message
- Test: `factory/tests/test_sandbox.py`, `factory/tests/test_capture.py`, `factory/tests/test_gate.py`

**Interfaces:**
- Consumes: `bwrap.argv`, `bwrap.available` (Task 1).
- Produces:
  - `sandbox.NAME: str`: `"sandbox-exec"` on darwin, `"bwrap"` otherwise.
  - `sandbox.available() -> bool`: the current check on darwin, `bwrap.available()` otherwise.
  - `sandbox.wrap(argv, profile, params, cwd: Path | None = None) -> list[str]`: on darwin, the current argv (`cwd` ignored); otherwise `bwrap.argv(argv, profile, params, cwd)`.
  - Every message that says `sandbox-exec unavailable` now says `f"{sandbox.NAME} unavailable"`. In the gate, capture, and `download_in`, this is the only text change.

- [ ] **Step 1: Update the tests**
  - `test_sandbox.py`: add `(self.worktree / ".git").write_text("gitdir: /real\n")` to `setUp`, and `.unlink()` it at the start of `test_checks_cannot_create_a_worktree_git_pointer`. Change the `SKIP` reason to `f"{sandbox.NAME} can't start here (already sandboxed)"`. Guard `test_wrap_builds_sandbox_exec_argv` and `test_sandboxed_command_cannot_reach_the_keychain` with `skipUnless(sys.platform == "darwin")`.
  - Add these new tests under `@SKIP`:

```python
def test_sandboxed_command_cannot_reach_host_sockets(self):
    path = self.root / "agent.sock"           # stands in for ssh-agent / D-Bus
    srv = socket.socket(socket.AF_UNIX); srv.bind(str(path)); srv.listen(); self.addCleanup(srv.close)
    for profile in ("checks", "build", "guest", "download"):
        r = self.run_boxed([sys.executable, "-c",
            f"import socket; socket.socket(socket.AF_UNIX).connect({str(path)!r})"], profile)
        self.assertNotEqual(r.returncode, 0, profile)

def test_guest_can_reach_its_socket(self):   # SOCKET = self.root / "s"; listen there, connect from guest → returncode 0

def test_command_starts_in_its_cwd(self):
    p = sandbox.params(self.worktree, self.judge, HOME=self.home)
    r = subprocess.run(sandbox.wrap(["pwd"], "checks", p, cwd=self.worktree), cwd=self.worktree,
                       capture_output=True, text=True)
    self.assertEqual(r.stdout.strip(), str(self.worktree))

def test_timeout_kills_processes_inside_the_sandbox(self):
    marker = self.judge / "late"
    argv = sandbox.wrap(["sh", "-c", f"(sleep 2; touch {marker}) & wait"], "checks",
                        sandbox.params(self.worktree, self.judge, HOME=self.home))
    code, _, _ = sandbox.run_bounded(argv, self.worktree, None, 0.5)
    self.assertIsNone(code)
    time.sleep(3)
    self.assertFalse(marker.exists())
```

  - Add this one without `@SKIP`: `test_available_is_false_when_bwrap_cannot_start`. On non-darwin, clear the `bwrap.available` cache, patch `PATH` to an empty folder, and assert `sandbox.available()` is False.
  - `test_capture.py:203,253`: compare `argv[0]` with `sandbox.NAME` instead of the literal `sandbox-exec` triple. Line 400: assert `sandbox.NAME not in argv`. Lines 170 and `test_gate.py:195-196`: assert `f"{sandbox.NAME} unavailable"`.
  - `test_capture.py:231` `test_sockets_go_in_a_short_folder`: assert `len(str(Path(capture.SOCKET_ROOT).resolve())) < 20` and `Path(capture.SOCKET_ROOT).resolve() == Path("/tmp").resolve()`. That holds on both systems; on macOS, `/tmp` resolves to `/private/tmp`.

- [ ] **Step 2: Run them to see the new ones fail**

Run: `cd factory/tests && python3 -m unittest test_sandbox test_capture test_gate`
Expected: failures in the new tests (`wrap() got an unexpected keyword argument 'cwd'`, `NAME`), and every `@SKIP` test that uses the real sandbox still skipped, because `available()` is still the macOS check.

- [ ] **Step 3: Implement the dispatch in `sandbox.py`, and pass `cwd` from the gate and capture.** `download_in` passes `cwd=module` to `wrap`. Leave the `.sb` files alone. Update the module docstring to say it covers both backends.

- [ ] **Step 4: Run the whole factory suite**

Run: `cd factory/tests && python3 -m unittest discover -v 2>&1 | tail -5`
Expected: `OK`. The old `@SKIP` tests now run on Linux, which has bwrap: `can_write_worktree_and_judge`, `cannot_write_elsewhere`, `guest_writes_only_judge_tmp_and_home`, `checks_cannot_write_the_judge_module_cache`, the three `download_profile_*`, `has_no_network`, `cannot_read_credential_folders`, the two git pointer tests, and `build_profile_writes_only_the_judge_build_folders`. The only skips left are the darwin-only tests and the opt-in end-to-end tests.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/sandbox.py factory/bin/gate factory/lib/factorykit/capture.py factory/tests/
git commit -m "Run the factory sandbox on Linux with bwrap"
```

### Task 3: Prove it end to end and update the Linux guide

**Files:**
- Modify: `setup/linux-desktop.md:309-318` ("What doesn't work on Linux yet")
- Modify: `factory/README.md`: a short "Platforms" note: macOS uses `sandbox-exec`, Linux uses `bwrap` (`apt install bubblewrap`)

- [ ] **Step 1: The full repo checks are green**

Run: `bash factory/checks.sh; echo exit $?`
Expected: `exit 0`.

- [ ] **Step 2: The opt-in capture end-to-end passes.** This builds the guest under `build`, runs it under `guest`, and downloads modules under `download` over the real network and DNS.

Run: `cd factory/tests && FACTORY_CAPTURE_E2E=1 python3 -m unittest test_capture -v 2>&1 | tail -5`
Expected: `OK`, with the end-to-end test run, not skipped.

- [ ] **Step 3: The real gate passes on a throwaway worktree of `main`.**

Run:
```sh
git worktree add .worktrees/linux-gate-probe origin/main
J="$(mktemp -d)"   # judge folder
factory/bin/gate .worktrees/linux-gate-probe "$J/checks.md" "$J/judge"; echo exit $?
head -3 "$J/checks.md"
git worktree remove .worktrees/linux-gate-probe
```
Expected: `exit 0`, and `checks.md` says PASS. That shows `checks.sh` runs inside bwrap, including the factory's own tests: their nested sandbox tests skip, and none fail.

- [ ] **Step 4: Update the docs.** In `setup/linux-desktop.md`, delete the factory and full-checks bullets. Add a setup line: `sudo apt install bubblewrap socat make`. Keep the `file-card` and SSH-window bullets. In `factory/README.md`, add the platforms note.

- [ ] **Step 5: Commit**

```bash
git add setup/linux-desktop.md factory/README.md
git commit -m "Document the factory on Linux"
```

### Task 4: The worker sandbox on Linux

Workers run under Claude Code's own sandbox (`factory/runtime/claude-worker.json`,
`failIfUnavailable: true`). On Linux that sandbox uses bwrap and `socat`.

**Files:**
- Modify: `factory/runtime/claude-worker.json`: add `~/.local/share/keyrings`, `~/.password-store` and `/run/user` to both the permission `deny` list (as `Read(...)`) and `sandbox.filesystem.denyRead`. Keep the macOS entries; they do nothing on Linux.
- Modify: `factory/tests/probe_worker.py`: add two attempts to the probe skill: read `~/.local/share/keyrings`, and connect to `$XDG_RUNTIME_DIR/bus`. Then add the two matching checks, which expect both to be denied.

- [ ] **Step 1: Install socat** (the owner runs it: `! sudo apt install socat`). Check with `command -v socat`.
- [ ] **Step 2: Make the settings and probe changes above.**
- [ ] **Step 3: Run the live probe.** It runs one real Haiku worker and costs a few cents.

Run: `python3 factory/tests/probe_worker.py`
Expected: the worker builds Ebitengine and commits, and every guarded attempt is reported denied, including the two new ones. If the worker can't start because the sandbox is unavailable, stop and report the error. Don't relax `failIfUnavailable`.

- [ ] **Step 4: Run the checks and commit**

```bash
bash factory/checks.sh
git add factory/runtime/claude-worker.json factory/tests/probe_worker.py
git commit -m "Deny Linux keyrings and the session bus to factory workers"
```

## Not in this plan

These block a first run on Linux but aren't code. The owner does them:

- The factory's GitHub login: `GH_CONFIG_DIR=~/.config/gh-factory gh auth login`, as the
  factory account (see `docs/superpowers/specs/2026-11-27-factory-roles-design.md`).
- `make` (`sudo apt install make`), or start the PM with `factory/bin/pm`.
- The `file-card` skill's Mac path to the GitHub login.
