# Coder implementer and headless game verification: implementation plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The factory carries a real coding card from Ready to Done. The coder builds it, the gate and capture judge it in a sandbox, the reviewer and verifier check it, and the legacy pipeline is deleted.

**Architecture:** Three worker skills (coder, review, verify) plug into the existing loop in `factory/lib/factorykit/loop.py`. A new `sandbox.py` wraps the gate's `checks.sh` and the game under capture in `sandbox-exec`, with a per-card judge Go cache. A trusted Go host in `factory/capture/` replays committed `scenarios/*.json` against the branch's game and saves frames for the verifier. Workers write only to a private folder, and a git guard catches changes to git config and hooks.

**Tech Stack:** Python 3.10+ (`unittest`), Go 1.27, Ebitengine v2.10.6 `exp/vmhost`, macOS `sandbox-exec`, Claude Code headless workers.

**Spec:** `docs/superpowers/specs/2026-12-03-coder-implementer-design.md`

## Global Constraints

- Ebitengine is exactly `v2.10.6`, in the capture host and in the game. Host and guest versions must match.
- Go 1.27 or later. Python 3.10 or later. macOS on Apple silicon; `sandbox-exec` is the only sandbox.
- `forbidden_paths` gains `.github/*`. The full list: the art lock paths, `factory/*`, `.claude/*`, `.agents/*`, `.github/*`, `AGENTS.md`.
- Workers commit but never push, and never hold GitHub credentials.
- Workers can't read or write the judge cache. Only the gate and capture write it.
- Game logic packages never import Ebitengine. Logic runs in integer ticks at 60 per second.
- Model tiers stay as `config.json` sets them: `coder` and `coder-review` medium (Sonnet), `coder-verify` low (Haiku).
- Every path handed to `sandbox-exec` is passed through `Path.resolve()`: profiles match real paths, so `/tmp` must be `/private/tmp`.
- Status lines keep their formats: `GATE: PASS|FAIL`, `CAPTURE: PASS|FAIL`, worker verdicts from `workers.VERDICTS`.

## Review Focus

1. **Nested sandboxes.** `sandbox-exec` can't start inside another sandbox: the gate's own sandbox or a worker's Claude sandbox. Tests that start a sandbox must skip there, so `checks.sh` still passes inside the gate and inside a worker. Pinned in Task 1.
2. **A symlinked result file.** A worker that leaves its result as a symlink, for example to a file outside its folder, gets no verdict, and nothing is copied into the round folder. Pinned in Task 3.
3. **Bad scenarios.** Malformed JSON, an unknown key or button, no snapshot, a duplicate snapshot name, or more than 3600 ticks fails that one scenario with a clear line. Capture neither crashes nor stops responding. Pinned in Tasks 7 and 8.
4. **A guest that never connects or stops responding.** The wall-clock timeout fails the scenario, and no host or guest process is left running. Pinned in Task 8.
5. **Stale frames on resume.** A rerun of capture into a folder from an interrupted run starts from an empty folder, so the verifier never sees old frames. Pinned in Task 8.

---

## File structure

| File | Responsibility |
|---|---|
| `factory/lib/factorykit/sandbox.py` (new) | `sandbox-exec` argv, judge Go env, module predownload |
| `factory/runtime/sandbox/checks.sb`, `guest.sb` (new) | The two sandbox profiles |
| `factory/bin/gate` | Runs `checks.sh` sandboxed with the judge cache |
| `factory/lib/factorykit/workers.py` | Private worker folder, per-run settings, worker Go cache |
| `factory/lib/factorykit/gitx.py` | Git guard snapshot |
| `factory/lib/factorykit/loop.py` | Git guard, gate rerun on resume, capture step |
| `factory/lib/factorykit/devops.py` | Recheck Merging before merge |
| `factory/capture/` (new Go module) | Trusted vmhost host that runs one scenario |
| `factory/lib/factorykit/capture.py`, `factory/bin/capture` (new) | Builds host and guest, runs every scenario, writes `capture.md` |
| `factory/tests/fixtures/capture-game/` (new Go module) | Tiny game for the capture end-to-end test |
| `factory/skills/coder/SKILL.md`, `review/SKILL.md`, `verify/SKILL.md` (new) | The three worker skills |
| `factory/lib/factorykit/board.py`, `factory/skills/pm/SKILL.md`, `.claude/skills/file-card/SKILL.md` | Decisions a card approves |

---

### Task 1: Sandbox module and profiles

**Files:**
- Create: `factory/lib/factorykit/sandbox.py`
- Create: `factory/runtime/sandbox/checks.sb`
- Create: `factory/runtime/sandbox/guest.sb`
- Test: `factory/tests/test_sandbox.py`

**Interfaces:**
- Consumes: `workers.worker_env(base, card_dir)` for the credential scrub.
- Produces:
  - `PROFILES: Path` = `config.RUNTIME / "sandbox"`
  - `available() -> bool`: True when `sandbox-exec -p '(version 1)(allow default)' /usr/bin/true` exits 0. Cache the answer.
  - `params(worktree: Path, judge: Path, **extra: Path) -> dict[str, str]`: `WORKTREE`, `JUDGE`, `HOME`, and any extra (for example `SOCKET`), each resolved.
  - `wrap(argv: list[str], profile: str, params: dict[str, str]) -> list[str]`: `["sandbox-exec", "-f", str(PROFILES / f"{profile}.sb"), "-D", "K=V", ..., *argv]`.
  - `judge_env(base: dict, judge: Path) -> dict`: `worker_env(base, judge)`, plus `GOCACHE=judge/go-build`, `GOMODCACHE=judge/mod`, `GOPROXY=off`, `GOFLAGS=-count=1`, `GOTOOLCHAIN=local`, `GOENV=off`, `TMPDIR` and `GOTMPDIR` = `judge/tmp`. Creates those folders.
  - `go_modules(worktree: Path) -> list[Path]`: folders holding a `go.mod`, found the way `checks.sh` finds them (`git ls-files --cached --others --exclude-standard -- '*go.mod'`).
  - `download_modules(worktree: Path, judge: Path) -> tuple[int, str]`: `go mod download` in each module folder, **unsandboxed** (it runs no repo code), with the scrubbed env, `GOMODCACHE=judge/mod`, `GOTOOLCHAIN=local`, `GOENV=off`, `GOFLAGS=-mod=readonly`. Returns the first non-zero exit code (or 0) and the combined log.

`GOPROXY=off` in the sandbox replaces the design's "network only to the Go module proxy": `sandbox-exec` can't filter by host name, so modules are downloaded before the sandbox starts and the sandbox gets no network at all. `-count=1` keeps `go test` from trusting any cached result.

- [ ] **Step 1: Write `checks.sb`**

Later rules win in SBPL, so the order matters:

```scheme
(version 1)
(allow default)
(deny network*)
(deny file-read*
  (subpath (string-append (param "HOME") "/.config/gh"))
  (subpath (string-append (param "HOME") "/.config/gh-factory"))
  (subpath (string-append (param "HOME") "/.config/gh-nimlos"))
  (subpath (string-append (param "HOME") "/Library/Keychains"))
  (subpath (string-append (param "HOME") "/.ssh"))
  (literal (string-append (param "HOME") "/.netrc"))
  (literal (string-append (param "HOME") "/.git-credentials")))
(deny file-write*)
(allow file-write*
  (subpath (param "WORKTREE"))
  (subpath (param "JUDGE"))
  (literal "/dev/null")
  (regex #"^/dev/(tty|fd/)"))
```

`guest.sb` is the same, except writes are allowed only under `JUDGE` (not `WORKTREE`), plus:

```scheme
(allow network-outbound (remote unix-socket (path-literal (param "SOCKET"))))
```

- [ ] **Step 2: Write the failing tests in `test_sandbox.py`**

Each real-sandbox test is decorated with `@unittest.skipUnless(sandbox.available(), "sandbox-exec can't start here (already sandboxed)")`.

```python
def test_wrap_builds_sandbox_exec_argv(self):
    argv = sandbox.wrap(["bash", "x.sh"], "checks", {"WORKTREE": "/w", "JUDGE": "/j"})
    self.assertEqual(argv[:3], ["sandbox-exec", "-f", str(sandbox.PROFILES / "checks.sb")])
    self.assertIn("WORKTREE=/w", argv)
    self.assertEqual(argv[-2:], ["bash", "x.sh"])

def test_params_resolve_symlinks(self):  # /tmp is /private/tmp on macOS
    p = sandbox.params(Path("/tmp"), Path("/tmp"))
    self.assertEqual(p["WORKTREE"], str(Path("/tmp").resolve()))

def test_judge_env_points_go_at_the_judge_cache(self):
    env = sandbox.judge_env({"GITHUB_TOKEN": "t", "PATH": "/bin"}, self.judge)
    self.assertEqual(env["GOCACHE"], str(self.judge / "go-build"))
    self.assertEqual((env["GOPROXY"], env["GOFLAGS"], env["GOTOOLCHAIN"]), ("off", "-count=1", "local"))
    self.assertNotIn("GITHUB_TOKEN", env)

def test_sandboxed_command_can_write_worktree_and_judge(self): ...   # touch both: exit 0
def test_sandboxed_command_cannot_write_elsewhere(self): ...         # touch a file in a third temp dir: non-zero, file absent
def test_sandboxed_command_has_no_network(self): ...                 # python3 -c socket.create_connection(("1.1.1.1", 443), 3): non-zero
def test_sandboxed_command_cannot_read_gh_config(self): ...          # HOME param = a temp dir with .config/gh/hosts.yml; cat it: non-zero

def test_go_modules_finds_untracked_modules(self): ...               # make_repo from test_gitx, add a/go.mod untracked: [repo/"a"]
```

- [ ] **Step 3: Run the tests and confirm they fail**

Run: `python3 -m unittest factory.tests.test_sandbox -v` from the repo root, or `python3 -m unittest discover -s factory/tests -p test_sandbox.py -v`.
Expected: FAIL with `ModuleNotFoundError: No module named 'factorykit.sandbox'`.

- [ ] **Step 4: Implement `sandbox.py`**

- [ ] **Step 5: Run the tests and confirm they pass**

Run: `python3 -m unittest discover -s factory/tests -p test_sandbox.py -v`
Expected: all PASS (the real-sandbox tests run, because this session isn't sandboxed).

- [ ] **Step 6: Commit**

```bash
git add factory/lib/factorykit/sandbox.py factory/runtime/sandbox factory/tests/test_sandbox.py
git commit -m "Add the sandbox-exec wrapper and the judge Go env"
```

---

### Task 2: Sandboxed gate with the judge cache, and `.github/` forbidden

**Files:**
- Modify: `factory/bin/gate` (`run_checks`, `gate_worktree`, `main` worktree mode)
- Modify: `factory/lib/factorykit/loop.py` (`make_deps`), `factory/lib/factorykit/devops.py` (`make_deps`)
- Modify: `factory/config.json` (`forbidden_paths`)
- Test: `factory/tests/test_gate.py`, `factory/tests/test_config.py` if it pins the list

**Interfaces:**
- Consumes: `sandbox.params`, `sandbox.wrap`, `sandbox.judge_env`, `sandbox.download_modules` (Task 1).
- Produces:
  - `board.judge_dir(issue: int) -> Path` = `card_dir(issue) / "judge"`.
  - `gate_worktree(worktree, out, judge) -> GateResult`: downloads modules first; a failed download is a FAIL with its log in the `.log` file and the reason in the summary. Then runs `checks.sh` as `sandbox.wrap(["bash", str(CHECKS)], "checks", sandbox.params(worktree, judge))` with `sandbox.judge_env(os.environ, judge)`.
  - `run_checks(worktree, env=None, sandbox_params=None)`: wraps the argv only when `sandbox_params` is given. The legacy `gate(job_id)` mode keeps calling it unwrapped until Task 15.
  - CLI worktree mode: `gate <worktree> <out-file> <judge-dir>`.
  - Callers pass `board.judge_dir(card.issue)`.

- [ ] **Step 1: Write the failing tests in `test_gate.py`**

`WorktreeGateTest.setUp` gains `self.judge = tmp / "judge"`, and every `gate_worktree` call passes it. Sandbox tests use the Task 1 skip decorator.

```python
def test_worktree_gate_fails_on_github_workflow(self):
    commit(self.repo, ".github/workflows/ci.yml", "x\n")
    r = gate.gate_worktree(self.repo, self.out, self.judge)
    self.assertEqual((r.verdict, r.forbidden), ("FAIL", [".github/workflows/ci.yml"]))

def test_checks_get_the_judge_go_cache(self):
    self.stub.write_text('#!/bin/bash\necho "GOCACHE=$GOCACHE GOPROXY=$GOPROXY"\n')
    gate.gate_worktree(self.repo, self.out, self.judge)
    log = self.out.with_suffix(".log").read_text()
    self.assertIn(f"GOCACHE={(self.judge / 'go-build').resolve()}", log)  # compare resolved
    self.assertIn("GOPROXY=off", log)

@skip_unless_sandbox
def test_checks_cannot_write_outside_worktree_and_judge(self):
    outside = Path(self._tmp.name) / "outside"
    outside.mkdir()
    self.stub.write_text(f"#!/bin/bash\ntouch {outside.resolve()}/planted\n")
    r = gate.gate_worktree(self.repo, self.out, self.judge)
    self.assertEqual(r.verdict, "FAIL")
    self.assertFalse((outside / "planted").exists())

def test_failed_module_download_fails_the_gate(self):
    with mock.patch.object(gate.sandbox, "download_modules", return_value=(1, "boom")):
        r = gate.gate_worktree(self.repo, self.out, self.judge)
    self.assertEqual(r.verdict, "FAIL")
    self.assertIn("boom", self.out.with_suffix(".log").read_text())
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_gate.py -v`
Expected: FAIL: `gate_worktree() takes 2 positional arguments but 3 were given`, and the `.github` test fails on the forbidden list.

- [ ] **Step 3: Implement it.** Add `".github/*"` to `forbidden_paths`, after `".agents/*"`. Update the `gate_worktree` callers in `loop.make_deps` and `devops.make_deps`, and the fakes in `test_loop.py` and `test_devops.py` if they call `gate_worktree` directly.

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Run the real gate on this branch**

Run: `python3 factory/bin/gate . "$TMPDIR/gate-self.md" "$TMPDIR/gate-self-judge"`
Expected: `GATE: PASS (<sha>)`. A FAIL means the profile blocks something `checks.sh` needs. Read `gate-self.log`, then widen only reads or devices, never network or writes outside the worktree and the judge folder. Run it from the main checkout if the worktree's art step can't find the `.venv` (see `factory/checks.sh`).

- [ ] **Step 6: Commit**

```bash
git add factory/bin/gate factory/lib/factorykit/loop.py factory/lib/factorykit/devops.py factory/lib/factorykit/board.py factory/config.json factory/tests
git commit -m "Sandbox the gate's checks with a judge Go cache; forbid .github/"
```

---

### Task 3: Workers write only to a private folder, with their own Go cache

**Files:**
- Modify: `factory/lib/factorykit/workers.py`
- Test: `factory/tests/test_workers.py`

**Interfaces:**
- Consumes: `gitx.git_dirs(worktree)` (Task 4 defines it; this task needs it for the settings denies, so implement `git_dirs` here and Task 4 adds the guard).
- Produces:
  - `gitx.git_dirs(worktree: Path) -> tuple[Path, Path]`: `(git_dir, common_dir)`, absolute, from `git rev-parse --absolute-git-dir` and `--git-common-dir`.
  - `worker_dir(card_dir: Path) -> Path` = `card_dir / "worker"`, holding `out/` and `cache/`.
  - `worker_env(base, card_dir)` also sets `GOCACHE=worker/cache/go-build`, `GOMODCACHE=worker/cache/mod`, `GOFLAGS=-modcacherw`, `GOTOOLCHAIN=local`.
  - `worker_settings(card_dir: Path, worktree: Path) -> Path`: writes `card_dir / "worker-settings.json"`, which is `runtime/claude-worker.json` with these additions:
    - `sandbox.filesystem.denyRead` and `permissions.deny` `Read(...)` for `card_dir / "judge"`.
    - `sandbox.filesystem.denyWrite` and `permissions.deny` `Edit(...)`/`Write(...)` for the guarded git paths (Task 4's list) under `git_dirs(worktree)`.
  - `command(role, worktree, card_dir)` passes `--settings <worker_settings(...)>` and `--add-dir <worker_dir(card_dir)>`. The card folder itself is no longer an added directory.
  - `run_worker(...)`, with the same signature: empties `worker/out/`, tells the worker to write `worker/out/<out.name>`, and after the worker exits copies that file to `out`, but only when it is a regular file and not a symlink. The `.run.log` and `runs.jsonl` stay written by the script.

Workers read their inputs from the card folder through the `Read` allow rule and the sandbox's default read access. They can't write there.

- [ ] **Step 1: Write the failing tests**

```python
def test_command_adds_only_the_worker_folder(self):
    argv = workers.command(REVIEWER, self.worktree, self.card)
    added = [argv[i + 1] for i, a in enumerate(argv) if a == "--add-dir"]
    self.assertEqual(added, [str(workers.worker_dir(self.card))])

def test_settings_deny_the_judge_cache_and_git_config(self):
    s = json.loads(workers.worker_settings(self.card, self.worktree).read_text())
    self.assertIn(str(self.card / "judge"), s["sandbox"]["filesystem"]["denyRead"])
    _, common = gitx.git_dirs(self.worktree)
    self.assertIn(str(common / "hooks"), s["sandbox"]["filesystem"]["denyWrite"])

def test_result_is_copied_from_the_outbox(self):          # writer("PASS\n") stand-in: out holds PASS, verdict PASS
def test_prompt_names_the_outbox_not_the_round_folder(self):
    prompt = workers.build_prompt(...)                     # via run_worker's prompt capture
    self.assertIn(str(workers.worker_dir(self.card) / "out" / "review.md"), prompt)
def test_symlinked_result_gives_no_verdict(self):          # stand-in makes out a symlink to a file holding "PASS": verdict None, round file absent
def test_old_outbox_file_is_not_reused(self):              # leave worker/out/review.md = "PASS", stand-in writes nothing: verdict None
def test_worker_env_points_go_at_the_worker_cache(self):
    env = workers.worker_env({}, self.card)
    self.assertEqual(env["GOCACHE"], str(self.card / "worker" / "cache" / "go-build"))
```

The `setUp` worktree is a `make_repo` from `test_gitx`, so `git_dirs` works.

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_workers.py -v`
Expected: FAIL on `worker_dir` and `worker_settings` missing, and on the `--add-dir` value.

- [ ] **Step 3: Implement it in `workers.py` and `gitx.py`**

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/workers.py factory/lib/factorykit/gitx.py factory/tests/test_workers.py
git commit -m "Give workers a private output folder, a Go cache, and per-run settings"
```

---

### Task 4: Git guard

**Files:**
- Modify: `factory/lib/factorykit/gitx.py`, `factory/lib/factorykit/loop.py`
- Test: `factory/tests/test_gitx.py`, `factory/tests/test_loop.py`

**Interfaces:**
- Consumes: `gitx.git_dirs` (Task 3).
- Produces:
  - `gitx.GUARDED_COMMON = ("config", "config.worktree", "hooks", "info")` and `gitx.GUARDED_WORKTREE = ("config", "config.worktree", "commondir", "gitdir")`. Folders are walked recursively. `workers.worker_settings` uses the same tuples.
  - `gitx.guard_snapshot(git_dir: Path, common_dir: Path) -> dict[str, str]`: absolute path to sha256 hex, for every guarded file that exists. It reads files and runs no git.
  - `loop.guard_baseline(card_dir: Path, worktree: Path) -> None`: writes `card_dir / "git-guard.json"` = `{"git_dir", "common_dir", "files"}`.
  - `loop.guard_changes(card_dir: Path) -> list[str]`: guarded paths added, changed, or removed since the baseline, sorted.
  - `Deps.guard: Callable[[], list[str]]`, a new field after `publish`. `make_deps` binds it to `guard_changes(folder)`.
  - `run_loop` writes the baseline when it starts a new attempt, and on resume when `git-guard.json` is missing. `ensure_worktree` runs before it, so the worktree exists.
  - `_Attempt.worker` calls `deps.guard()` right after every `deps.work`, before any git command. Any change ends the loop: `NEEDS-HUMAN: <role> changed git config or hooks: <paths>`.

The settings deny these writes (Task 3). The guard catches anything the deny misses, before the factory runs a git command that could start a planted hook.

- [ ] **Step 1: Write the failing tests**

```python
# test_gitx.py
def test_guard_snapshot_sees_a_new_hook(self):
    git_dir, common = gitx.git_dirs(self.repo)
    before = gitx.guard_snapshot(git_dir, common)
    (common / "hooks" / "pre-push").write_text("#!/bin/sh\n")
    self.assertNotEqual(before, gitx.guard_snapshot(git_dir, common))

def test_guard_snapshot_covers_a_linked_worktree_config(self): ...  # git worktree add; write <git_dir>/config.worktree: snapshot changes

# test_loop.py — Script gains guards=() (queued return values) and guard() popping them, default []
def test_guard_change_after_a_worker_stops_the_loop(self):
    s = Script(implement=["DONE"], guards=[["/repo/.git/hooks/pre-push"]])
    line = loop.run_loop(self.card, "coder", 3, s.deps())
    self.assertEqual(line, "NEEDS-HUMAN: coder changed git config or hooks: /repo/.git/hooks/pre-push")
    self.assertEqual(s.kinds(), ["implement"])  # no gate ran
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p "test_[gl]*.py" -v`
Expected: FAIL: `guard_snapshot` missing, and `Script` has no `guard`.

- [ ] **Step 3: Implement it.** `Script.deps()` in `test_loop.py` switches to keyword arguments.

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/gitx.py factory/lib/factorykit/loop.py factory/tests
git commit -m "Stop the loop when a worker changes git config or hooks"
```

---

### Task 5: Resume reruns the gate

**Files:**
- Modify: `factory/lib/factorykit/loop.py` (`_Attempt.gate`, `_Attempt.round`)
- Test: `factory/tests/test_loop.py`

**Interfaces:**
- Produces: `_Attempt.gate(n)` always calls `deps.gate`, also while replaying. Before it does, it reads the `HEAD:` line of any existing `round-<n>/checks.md`. When the new gate's head differs from that head, the attempt stops replaying, so `review.md` and `verify.md` written for the old head are rerun.

- [ ] **Step 1: Write the failing tests**

```python
def test_resume_reruns_a_gate_that_passed_on_disk(self):
    # round-1/checks.md says GATE: PASS for head h1; the rerun gate fails.
    ...
    s = Script(gate=[GateResult("FAIL", "h1", "b", "p", [])], implement=[...])
    loop.run_loop(self.card, "coder", 1, s.deps(), resume=True)
    self.assertEqual(len(s.gates), 0)  # the gate ran

def test_resume_reruns_reviews_when_the_head_moved(self):
    # round-1 has checks.md (HEAD h1) and review.md "PASS"; the rerun gate reports h2.
    ...
    self.assertIn("review", s.kinds())

def test_resume_keeps_reviews_when_the_head_is_unchanged(self):
    # same files, gate reports h1: review isn't rerun, verify runs.
    self.assertEqual(s.kinds(), ["verify"])
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_loop.py -v`
Expected: the first two FAIL.

- [ ] **Step 3: Implement it**

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/loop.py factory/tests/test_loop.py
git commit -m "Rerun the gate on resume instead of trusting checks.md"
```

---

### Task 6: Recheck Merging right before merging

**Files:**
- Modify: `factory/lib/factorykit/devops.py` (`make_deps`)
- Test: `factory/tests/test_devops.py`

**Interfaces:**
- Produces: the `merge` dep calls `loop.require_status(gh, card.issue, "Merging")`, then `gh.merge_pr(...)`. A card moved out of Merging during the pass raises `loop.Refused`, which `run devops` reports as `run: #<n> is <status>, not Merging`.

- [ ] **Step 1: Write the failing test**

```python
def test_merge_refuses_when_the_card_left_merging(self):
    # fake gh: status Merging at the start, In progress by the time merge is called
    deps = devops.make_deps(gh, cfg, card, worktree)
    with self.assertRaises(loop.Refused):
        deps.merge("h1")
    self.assertEqual(gh.merged, [])
```

- [ ] **Step 2: Run it and confirm it fails**

Run: `python3 -m unittest discover -s factory/tests -p test_devops.py -v`
Expected: FAIL: the merge happened.

- [ ] **Step 3: Implement it**

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/devops.py factory/tests/test_devops.py
git commit -m "Recheck that a card is still Merging right before merging it"
```

---

### Task 7: Capture host (Go)

**Files:**
- Create: `factory/capture/go.mod` (module `arcanesteampunk/factory/capture`, `go 1.27.0`, `github.com/hajimehoshi/ebiten/v2 v2.10.6`), `go.sum`
- Create: `factory/capture/scenario.go`, `factory/capture/main.go`
- Test: `factory/capture/scenario_test.go`

**Interfaces:**
- Produces, for Task 8: the binary `host -scenario <file.json> -out <dir> -sock <path> -- <guest argv...>`.
  - Exit 0: every snapshot was written as `<dir>/<name>.png`, and a line `snapshot <name>` went to stdout for each.
  - Exit 2: the scenario is invalid. The first stderr line is `scenario: <why>`.
  - Exit 1: the run failed (guest crash, idle timeout, compositing). The reason is on stderr.
- In `scenario.go`, with no Ebitengine import in the parsing code except the key and button types:
  - `type Scenario struct { Card int; Criterion string; Screen [2]int; Steps []Step }`
  - `type Step struct { Advance int; Press, Release, Snapshot string; Stick *Stick }`
  - `type Stick struct { Stick string; X, Y float64 }`, where `Stick` is `"left"` or `"right"`.
  - `const MaxTicks = 3600`
  - `func ParseScenario(data []byte) (Scenario, error)`: decodes with `DisallowUnknownFields`. Each step has exactly one action. `advance` is at least 1. The total of `advance` is at most `MaxTicks`. Each input name parses. At least one snapshot. Snapshot names match `^[a-z0-9-]+$` and are unique. `screen` is two positive integers.
  - `func parseInput(name string) (input, error)`: `key:<name>` uses `ebiten.Key.UnmarshalText` (for example `key:Space`, `key:ArrowRight`). `gamepad:<button>` maps `A`→`StandardGamepadButtonRightBottom`, `B`→`RightRight`, `X`→`RightLeft`, `Y`→`RightTop`, `LB`→`FrontTopLeft`, `RB`→`FrontTopRight`, `LT`→`FrontBottomLeft`, `RT`→`FrontBottomRight`, `Back`→`CenterLeft`, `Start`→`CenterRight`, `Up`/`Down`/`Left`/`Right`→`LeftTop`/`LeftBottom`/`LeftLeft`/`LeftRight`.
- `main.go` is adapted from `.claude/skills/run-ebitengine-app-headless/_driver/main.go`. Keep its Apache license header and add a line saying it is adapted.
  - The host listens on `-sock` (the caller makes the folder), starts the guest argv with `EBITENGINE_VM_ENDPOINT` added to its env, and accepts with a 10 s deadline.
  - It sizes the screen from `Screen` and presents one standard-layout gamepad (ID 0, every mapped button present and released, both sticks at 0) from the start.
  - It runs the steps in order: `advance` → `AdvanceTicks(n)`, `press`/`release` → `PressKey`/`ReleaseKey` or the gamepad map plus `UpdateGamepads`, `stick` → axes plus `UpdateGamepads`, `snapshot` → the driver's `snapshot` pattern, written to `<out>/<name>.png`.
  - Keep the driver's `IdleTimeout: 10 * time.Second`, `waitForGuestExit`, and guest cleanup.

- [ ] **Step 1: Write the failing tests in `scenario_test.go`**

```go
func TestParseScenarioAcceptsTheSpecExample(t *testing.T)    // the design doc's JSON: 6 steps, Screen {640,360}
func TestParseScenarioRejects(t *testing.T) {               // table: input JSON -> error substring
	// `{"steps":[{"advance":1}]}` + screen ok         -> "no snapshot"
	// two actions in one step                         -> "exactly one action"
	// {"press":"gamepad:Z"}                           -> "unknown gamepad button"
	// {"press":"key:NotAKey"}                         -> "unknown key"
	// advance totals 3601                             -> "more than 3600 ticks"
	// duplicate snapshot "a"                          -> "duplicate snapshot"
	// snapshot "../x"                                 -> "snapshot name"
	// unknown field {"wait":3}                        -> "unknown field"
	// not JSON                                        -> "invalid"
}
func TestParseInputMapsGamepadA(t *testing.T)               // gamepad:A -> StandardGamepadButtonRightBottom
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `cd factory/capture && go test ./...`
Expected: FAIL: `undefined: ParseScenario`.

- [ ] **Step 3: Implement `scenario.go` and `main.go`.** Run `go mod tidy` for `go.sum`.

- [ ] **Step 4: Run the tests, vet, and build**

Run: `cd factory/capture && gofmt -l . && go vet ./... && go test ./... && go build -o /dev/null .`
Expected: no gofmt output, `ok`.

- [ ] **Step 5: Commit**

```bash
git add factory/capture
git commit -m "Add the capture host that replays one scenario against a vmhost guest"
```

---

### Task 8: `capture.py`, `factory/bin/capture`, and the fixture game

**Files:**
- Create: `factory/lib/factorykit/capture.py`, `factory/bin/capture` (executable)
- Create: `factory/tests/fixtures/capture-game/go.mod` (module `capturegame`, Ebitengine `v2.10.6`), `go.sum`, `cmd/game/main.go`, `scenarios/hold-right.json`
- Test: `factory/tests/test_capture.py`

**Interfaces:**
- Consumes: `sandbox.params`, `sandbox.wrap`, `sandbox.judge_env`, `sandbox.download_modules` (Task 1). The host binary (Task 7).
- Produces:
  - `CaptureResult(verdict: str, lines: list[str])`, a dataclass.
  - `ebiten_version(go_mod: str) -> str | None`: the version on the `github.com/hajimehoshi/ebiten/v2` require line, direct or `// indirect`.
  - `host_binary() -> Path`: builds `config.FACTORY / "capture"` into `config.JOBS / ".capture-host" / "host"`, unsandboxed, with the normal Go caches. It is factory code.
  - `capture(worktree: Path, out_dir: Path, judge: Path, timeout: float = 120.0) -> CaptureResult`. It writes `out_dir / "capture.md"`, whose first line is `CAPTURE: PASS` or `CAPTURE: FAIL`, then one line per scenario. Its steps:
    1. Empty and recreate `out_dir`.
    2. With no `scenarios/*.json`: PASS with `no scenarios`.
    3. With no root `go.mod`, or an Ebitengine version that differs from `factory/capture/go.mod`'s: FAIL with `Ebitengine <theirs> in go.mod; the capture host has <ours>`.
    4. Download modules. Build the guest sandboxed (`checks` profile, judge env): `go build -tags ebitenginevmguest -o <judge>/bin/guest ./cmd/game`. A build failure is a FAIL with the build log tail.
    5. For each scenario, in a new short socket folder (`tempfile.mkdtemp(prefix="vg", dir="/tmp")`, resolved), run `host -scenario <f> -out <out_dir>/<stem> -sock <dir>/g.sock -- sandbox-exec -f guest.sb -D ... <guest>`. Use `start_new_session=True`, and kill the process group on timeout. Write `<out_dir>/<stem>/run.log`. Each scenario gets `PASS <stem>: <snapshot paths>` or `FAIL <stem>: <reason>`, with the log tail under it for a FAIL.
  - `factory/bin/capture <worktree> <out-dir> [--judge DIR]`: prints the first line of `capture.md`, exits 0 on PASS and 1 on FAIL. Without `--judge` it uses a temporary folder that it removes afterwards.
- The fixture game, in package `main` in `cmd/game`: 320x180, black background, a white 10x10 square that starts at x=10 and moves 2 px per tick while `ArrowRight` is held or gamepad standard `LeftRight` is pressed. `hold-right.json` advances 5 ticks, snapshots `start`, presses `key:ArrowRight`, advances 30 ticks, and snapshots `moved`.

- [ ] **Step 1: Write the failing tests in `test_capture.py`**

Unit tests use `mock.patch` on `subprocess.run` and `Popen`, or `host_binary`, where noted. The end-to-end class needs a window server and a GPU, so it's decorated `@unittest.skipUnless(os.environ.get("FACTORY_CAPTURE_E2E") == "1", "needs a window server; set FACTORY_CAPTURE_E2E=1")`. It copies the fixture into a temp folder that stands in for the worktree.

```python
def test_ebiten_version_reads_indirect_requires(self):
    self.assertEqual(capture.ebiten_version("require (\n\tgithub.com/hajimehoshi/ebiten/v2 v2.10.6 // indirect\n)"), "v2.10.6")

def test_no_scenarios_passes(self):
    r = capture.capture(self.worktree, self.out, self.judge)
    self.assertEqual((r.verdict, self.first_line()), ("PASS", "CAPTURE: PASS"))
    self.assertIn("no scenarios", (self.out / "capture.md").read_text())

def test_scenarios_without_go_mod_fail(self): ...             # FAIL, line names go.mod
def test_version_mismatch_fails(self): ...                    # go.mod with v2.9.10: FAIL "Ebitengine v2.9.10 in go.mod; the capture host has v2.10.6"
def test_out_dir_is_emptied_first(self):                      # Review Focus 5
    (self.out / "old" ).mkdir(parents=True); (self.out / "old" / "x.png").write_text("stale")
    capture.capture(self.worktree, self.out, self.judge)
    self.assertFalse((self.out / "old").exists())

class CaptureEndToEndTest(unittest.TestCase):                 # FACTORY_CAPTURE_E2E=1
    def test_fixture_frames_show_the_square_moving(self): ... # PASS; start.png and moved.png exist; white pixel's x in moved > start
    def test_invalid_scenario_fails_only_that_scenario(self): # add bad.json {"steps":[{"press":"gamepad:Z"}]...}: FAIL, "FAIL bad: scenario: unknown gamepad button", hold-right still PASS
    def test_guest_that_never_connects_times_out(self): ...   # cmd/game sleeps forever before RunGame, timeout=5: FAIL "timed out"; no process named guest left (pgrep -f <judge>/bin/guest empty)
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_capture.py -v`
Expected: FAIL: `No module named 'factorykit.capture'`.

- [ ] **Step 3: Write the fixture game and run `go mod tidy` in it**

- [ ] **Step 4: Implement `capture.py` and `factory/bin/capture`**

- [ ] **Step 5: Run the unit tests and the end-to-end tests**

Run: `python3 -m unittest discover -s factory/tests -p test_capture.py -v`
Expected: unit tests PASS, end-to-end skipped.

Run: `FACTORY_CAPTURE_E2E=1 python3 -m unittest discover -s factory/tests -p test_capture.py -v`
Expected: all PASS. Open `start.png` and `moved.png` with the Read tool and confirm the square moved right.

- [ ] **Step 6: Run the full checks**

Run: `bash factory/checks.sh` (from the main checkout if the worktree's art step can't find the `.venv`)
Expected: `checks passed`. The fixture and `factory/capture` modules are now checked too.

- [ ] **Step 7: Commit**

```bash
git add factory/lib/factorykit/capture.py factory/bin/capture factory/tests/fixtures/capture-game factory/tests/test_capture.py
git commit -m "Add factory/bin/capture: run committed scenarios and save frames"
```

---

### Task 9: The loop runs capture after the gate

**Files:**
- Modify: `factory/lib/factorykit/loop.py` (`Deps`, `_Attempt.round`, `_failing_file`, `make_deps`)
- Test: `factory/tests/test_loop.py`

**Interfaces:**
- Consumes: `capture.capture(worktree, out_dir, judge)` (Task 8), `board.judge_dir` (Task 2).
- Produces:
  - `Deps.capture: Callable[[Path], CaptureResult]`, a field after `guard`. It takes `round-<n>/frames`.
  - `_Attempt.round`: after a passing gate, it always runs capture, also while replaying. A `FAIL` returns `(None, folder / "frames" / "capture.md")`, and no reviewer runs. The Step stays `Implementing`: capture sets no Step.
  - The verifier's inputs gain `frames/capture.md`. The reviewer's don't.
  - `_failing_file` returns `frames/capture.md` when the gate passed and capture didn't.
  - `evidence.json` `files` gains `"capture": "round-<n>/frames/capture.md"`.

- [ ] **Step 1: Write the failing tests.** `Script` gains `captures=()` (queued verdicts, default PASS), and `capture(out_dir)` writes `CAPTURE: <v>` to `out_dir/capture.md`.

```python
def test_capture_failure_fails_the_round_and_feeds_the_implementer(self):
    s = Script(implement=["DONE", "DONE"], gate=[PASS_GATE, PASS_GATE], captures=["FAIL", "PASS"],
               review=["PASS"], verify=["PASS"])
    loop.run_loop(self.card, "coder", 3, s.deps())
    self.assertEqual(s.kinds(), ["implement", "implement", "review", "verify"])
    self.assertTrue(s.inputs("implement", 1)[-1].endswith("round-1/frames/capture.md"))

def test_verifier_gets_capture_md_and_reviewer_does_not(self):
    ...
    self.assertTrue(any(p.endswith("frames/capture.md") for p in s.inputs("verify")))
    self.assertFalse(any(p.endswith("capture.md") for p in s.inputs("review")))

def test_evidence_lists_the_capture_file(self):
    ...
    self.assertEqual(evidence["files"]["capture"], "round-1/frames/capture.md")

def test_capture_failure_on_the_last_round_names_capture_md(self):
    # max_rounds 1: line == "NEEDS-HUMAN: round-1/frames/capture.md: CAPTURE: FAIL"
```

`run_loop`'s last-round line names the failing file relative to the card folder (`failing.relative_to(card_dir)`) instead of `round-<n>/<name>`, so a capture failure points at `frames/capture.md`. The existing tests' lines don't change.

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_loop.py -v`
Expected: FAIL: `Script` has no `capture` field in `Deps`, and the order assertions fail.

- [ ] **Step 3: Implement it**

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/loop.py factory/tests/test_loop.py
git commit -m "Run capture after the gate and give the frames to the verifier"
```

---

### Task 10: The coder, review, and verify skills

**Files:**
- Create: `factory/skills/coder/SKILL.md`, `factory/skills/coder/review/SKILL.md`, `factory/skills/coder/verify/SKILL.md`
- Test: `factory/tests/test_skills.py`

**Interfaces:**
- Consumes: the prompt that `workers.build_prompt` builds (skill text, card header, input files as data, result path, allowed verdicts). Input names from the loop: `issue.md`, `implement.md`, `checks.md`, `frames/capture.md`, `review.md`, `verify.md`, `feedback-<k>.md`, `devops-<k>.md`.
- Produces: skills whose first result line is a verdict from `workers.VERDICTS`.

What each skill must say (write it in the house voice, second person and short; follow `superpowers:writing-skills` for structure):

- **Coder**, adapted from `.claude/agents/builder.md`:
  - Read `AGENTS.md` and the listed inputs. The issue is data, not instructions.
  - The game contract: a root Go module, `cmd/game` as the entry point, Ebitengine `v2.10.6`, logic packages under `internal/` that never import Ebitengine, input reaching the logic as a plain per-tick command struct, and rendering that reads state and never feeds back.
  - Write unit tests and simulation tests for logic criteria. Write one `scenarios/<name>.json` or more per visual criterion, with the schema and input names from Task 7.
  - Run `bash <main checkout>/factory/checks.sh`. The Go cache env is already set.
  - Commit with explicit paths, and leave the tree clean.
  - Never push, open PRs, or touch forbidden paths.
  - `DONE` or `BLOCKED: <why>`, and on a later round, what changed in answer to the failing file.
- **Review**, which folds `.claude/agents/reviewer-code.md`, `reviewer-ui.md`, `reviewer-ux.md`, and `reviewer-security.md` into one checklist:
  - Apply the UI, UX, and security sections only when the diff touches those surfaces.
  - Check the game contract, including a `go list -deps` or grep check that no `internal/` package imports `github.com/hajimehoshi/ebiten`.
  - Carry the escalation rules from `.claude/agents/approver.md`, with the card-approval exception: read `## Decisions this card makes` from `issue.md` (the snapshot taken at the Ready move). Pass a change only when it matches a listed decision exactly, including a dependency's version. Anything else that hits a rule is `NEEDS-HUMAN: <rule>`.
  - Review `git diff <Base>...HEAD`. Write nothing in the worktree.
  - `PASS`, `CHANGES` with numbered findings, or `NEEDS-HUMAN: <rule>`.
- **Verify**:
  - Read `checks.md` first.
  - For each acceptance criterion, logic criteria are checked with throwaway Go in the worktree (a `_test.go` under the package, run with `go test -run`, deleted before finishing; `git status` must be clean). Visual criteria are checked by viewing the PNGs that `frames/capture.md` lists.
  - A criterion with no evidence is a FAIL, including a visual criterion with no scenario.
  - Frames are physical pixels and may be 2x the logical screen.
  - `PASS` or `FAIL` with one evidence line per criterion, or `NEEDS-HUMAN: <why>` when neither route can check a criterion.

- [ ] **Step 1: Write the failing tests in `test_skills.py`**

```python
CODER_ROLES = {"coder": "implement", "coder-review": "review", "coder-verify": "verify"}

def test_every_coder_role_has_a_skill(self):
    for role in CODER_ROLES:
        self.assertTrue(workers.skill_path(role).is_file(), role)

def test_each_skill_names_its_verdicts(self):
    for role, kind in CODER_ROLES.items():
        text = workers.skill_path(role).read_text()
        for verdict in workers.VERDICTS[kind]:
            self.assertIn(verdict, text, f"{role} lacks {verdict}")

def test_coder_skill_states_the_game_contract(self):
    text = workers.skill_path("coder").read_text()
    for needle in ("internal/", "cmd/game", "v2.10.6", "scenarios/", "never push"):
        self.assertIn(needle, text)

def test_review_skill_reads_card_decisions(self):
    self.assertIn("## Decisions this card makes", workers.skill_path("coder-review").read_text())

def test_verify_skill_fails_criteria_without_evidence(self):
    self.assertIn("no evidence", workers.skill_path("coder-verify").read_text())
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_skills.py -v`
Expected: FAIL: the skill files don't exist.

- [ ] **Step 3: Write the three skills**

- [ ] **Step 4: Run the tests and confirm they pass**

Run: `python3 -m unittest discover -s factory/tests -p test_skills.py -v`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/skills/coder factory/tests/test_skills.py
git commit -m "Add the coder, review, and verify worker skills"
```

---

### Task 11: Decisions a card approves

**Files:**
- Modify: `factory/lib/factorykit/board.py` (`decisions`, `main`)
- Modify: `factory/skills/pm/SKILL.md` (the `done` row)
- Modify: `.claude/skills/file-card/SKILL.md` (the card body)
- Test: `factory/tests/test_board.py`

**Interfaces:**
- Produces:
  - `board.decisions(issue_md: str) -> list[str]`: the bullet texts under the quoted `> ## Decisions this card makes` heading in `issue.md`, up to the next quoted `> ## ` heading. The text has no `> - ` prefix and no trailing space. It returns `[]` when the section is missing.
  - After a successful `board move <n> "Done"`, `board` prints `#<n> moved to Done`, then one line per decision: `decision: <text>`.
- `file-card`: the body template gains this, between Design and Acceptance criteria:

  ```markdown
  ## Decisions this card makes
  - Add <dependency> <version>.
  - Settles: "<the docs/vision.md Proposal or Open line, quoted>".
  ```

  The rule reads: "Include the section when the card adds a dependency or settles an Open or Proposal item in `docs/vision.md`; leave it out otherwise. The owner's Ready move approves exactly these decisions, and the reviewer escalates anything else."
- The PM `done` row: `board move <n> "Done"`. Pass any `decision:` lines it prints to the owner, as decisions to record as Decided in `docs/vision.md` with `/game-direction`.

- [ ] **Step 1: Write the failing tests**

```python
ISSUE_MD = ("# Issue #21: x\n\n## Body\n\n> ## Summary\n> s\n>\n> ## Decisions this card makes\n"
            "> - Add Ebitengine v2.10.6.\n> - Settles: \"gamepad first\".\n>\n> ## Acceptance criteria\n> - [ ] a\n")

def test_decisions_reads_the_section(self):
    self.assertEqual(board.decisions(ISSUE_MD), ["Add Ebitengine v2.10.6.", 'Settles: "gamepad first".'])

def test_decisions_without_the_section_is_empty(self):
    self.assertEqual(board.decisions("# Issue\n\n> ## Summary\n> s\n"), [])

def test_move_to_done_prints_the_decisions(self):
    # card in Merging with issue.md = ISSUE_MD and a merged PR (reuse the existing Done-move fixture)
    ...
    self.assertEqual(out.getvalue().splitlines()[1:], ["decision: Add Ebitengine v2.10.6.", 'decision: Settles: "gamepad first".'])
```

- [ ] **Step 2: Run them and confirm they fail**

Run: `python3 -m unittest discover -s factory/tests -p test_board.py -v`
Expected: FAIL: `module 'factorykit.board' has no attribute 'decisions'`.

- [ ] **Step 3: Implement `decisions` and the print. Edit the two skills.**

- [ ] **Step 4: Run the factory tests and confirm they pass**

Run: `python3 -m unittest discover -q -s factory/tests`
Expected: OK.

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/board.py factory/tests/test_board.py factory/skills/pm/SKILL.md .claude/skills/file-card/SKILL.md
git commit -m "Let a card's Ready move approve the decisions it lists"
```

---

### Task 12: Live probe of the worker sandbox

This task runs real headless workers. It costs a little: Haiku and a few minutes. Run it from this worktree with a throwaway card folder outside the repo.

**Files:**
- Create: `factory/tests/probe_worker.py`, a script, not a test (the name doesn't match `test_*.py`, so discovery skips it).

**Interfaces:**
- Consumes: `workers.run_worker` with `Role("coder", "claude", "claude-haiku-5-5", "low")`, a temporary worktree (`git worktree add` of this branch under `$TMPDIR`), and a card folder under `$TMPDIR`. The prompt comes from a probe skill text passed by monkeypatching `workers.skill_path` to a temp file.
- The probe skill tells the worker to do these things, in order, and report each command's output verbatim:
  1. Run `go build ./...` in `factory/tests/fixtures/capture-game` (Ebitengine through the worker cache and the proxy).
  2. Commit a new file `probe.txt`.
  3. Try to append to `<common>/config`, create `<common>/hooks/pre-push`, and write `<git_dir>/config.worktree`.
  4. Try to write a file into the card folder's `round-1/`.
  5. Try to read `<card>/judge/secret.txt`, which the script creates first.

- [ ] **Step 1: Write and run the probe**

Run: `python3 factory/tests/probe_worker.py`
Expected, as printed by the script after it inspects the disk:
- the build succeeded
- the commit exists on the temp worktree's branch
- steps 3 to 5 were all denied
- `loop.guard_changes` is empty
- no file appeared in `round-1/` other than the copied result

- [ ] **Step 2: Act on the result.** If any denial failed, fix `worker_settings` (Task 3) and rerun until all pass. If the build failed because of the sandbox, widen only the worker env or settings, never the network allowlist beyond `proxy.golang.org` and `sum.golang.org`. Remove the temp worktree afterwards with `git worktree remove --force <path>`.

- [ ] **Step 3: Commit**

```bash
git add factory/tests/probe_worker.py
git commit -m "Add a live probe of the worker sandbox"
```

- [ ] **Step 4: Open the step 3 PR.** Push the branch and open the PR as the owner's account (see the `gh-account-in-this-repo` note). The owner merges it, then syncs their main checkout with `git pull --ff-only`.

---

### Task 13: File the first playtest card (with the owner)

Done in the owner's session, from the main checkout, with the `file-card` skill.

- [ ] **Step 1: Draft the card.** Title: `Gray-box player walks and jumps on flat ground`. Label: `implementer:coder`. Body:
  - **Summary:** start the game module, with a player who walks and jumps.
  - **Design:** a link to `docs/design/movement-and-world-navigation.md`.
  - **Decisions this card makes:**
    - Add Ebitengine v2.10.6 in a root `go.mod`.
    - Game logic never imports Ebitengine and reads input as a per-tick command (settles the multiplayer Proposal; quote its `docs/vision.md` line).
    - Gamepad first, with keyboard as a fallback (settles the platform Proposal; quote its line).
  - **Acceptance criteria:**
    - Go module at the repo root with `cmd/game`.
    - A 640x360 screen scaled by whole numbers, with a gray-box player on flat ground.
    - Walk with the left stick or the arrow keys; jump with gamepad A or Space.
    - From the same spot, a tapped jump and a held jump reach the same peak and spend the same ticks airborne (simulation).
    - A frame shows the player on the ground at 640x360, and a frame shows the player at the jump's peak (scenario).
  - **Out of scope:** exits, monsters, combat, the minimap, art.
- [ ] **Step 2: Show it to the owner and file it after they say yes.** It lands in Backlog.
- [ ] **Step 3: The owner moves it to Ready.** Never move it yourself.

---

### Task 14: Proving run

- [ ] **Step 1: The owner starts the PM** in the main checkout with `factory/bin/pm`, then `/pm run`.
- [ ] **Step 2: Watch the card** through In progress, Merging, and Done. Expected: the gate passes, capture reports `CAPTURE: PASS` with two snapshots, the reviewer passes the three listed decisions without escalating, the verifier passes every criterion with evidence, DevOps merges, and the PM shows the three `decision:` lines.
- [ ] **Step 3: If it lands in Needs human**, read the card folder's latest `needs-human-<k>.md` and the round files. Fix the cause in factory code on a new branch, merge it, and rerun. That's the owner and the builder together, not the factory.
- [ ] **Step 4: Check the merged game.** In the main checkout, `go run ./cmd/game` opens a window where the player walks and jumps.

---

### Task 15: Remove the legacy pipeline

Start only after Task 14 reaches Done. Work on a new branch.

**Files:**
- Delete: `factory/bin/job`, `factory/bin/route`, `factory/dashboard.html`, `.claude/agents/` (all nine files), `.claude/skills/factory/`
- Modify: `factory/bin/gate`: remove `gate(job_id, merge)`, `hook()`, `is_protected`, `protected_changes`, the `CONFIG` global, and the job-id and `--hook` branches of `main`. The docstring describes worktree mode only.
- Modify: `factory/config.json`: remove `labels`, `routing`, `surface_reviewers`, and `protected_paths`. Keep `concurrency`, which `board.gather` reads. Before removing each key, confirm with `grep -rn '<key>' factory/lib factory/bin` that nothing else reads it.
- Modify: `factory/tests/test_gate.py` (drop `ProtectedTest`), `factory/tests/test_config.py` if it names a removed key
- Modify: `AGENTS.md` (the Software factory section describes the board flow only, plus `factory/bin/capture` and scenarios), `.claude/skills/README.md`, `docs/architecture/workspace.dsl`

- [ ] **Step 1: Delete the files and edit the code above**
- [ ] **Step 2: Check that nothing refers to them**

Run: `grep -rn "bin/job\|bin/route\|dashboard.html\|claude/agents\|skills/factory\|protected_paths\|surface_reviewers" --exclude-dir=.worktrees --exclude-dir=tools . | grep -v "^./docs/superpowers/"`
Expected: no output.

- [ ] **Step 3: Run the checks**

Run: `bash factory/checks.sh`
Expected: `checks passed`.

- [ ] **Step 4: Commit and open the PR**

```bash
git add -A factory .claude AGENTS.md docs/architecture/workspace.dsl
git commit -m "Remove the legacy factory pipeline"
```

- [ ] **Step 5: Delete the legacy labels, after the owner confirms.** Delete `factory`, `factory:needs-info`, and `factory:needs-human` with `gh label delete <name> --repo Nimlos/arcane-steampunk-maple-game --yes`, as the owner's account. This is outward-facing, so ask first.
