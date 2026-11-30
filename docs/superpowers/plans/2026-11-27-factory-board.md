# Factory on the board implementation plan (step 2)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Move the factory's state onto the GitHub project board under a separate factory account, with the scripts (`factory/bin/board`, `factory/bin/run`, the new gate mode), the config shape, and the PM skill, next to the legacy pipeline.

**Architecture:** A small stdlib Python package, `factory/lib/factorykit`, holds the logic: config, git facts, GitHub access as the factory account, pure board rules, workers, the implementer loop, and the DevOps pass. `factory/bin/board`, `factory/bin/run`, and `factory/bin/pm` are thin CLIs over it. Rules are pure functions over a `Facts` record, so the trust checks are unit-tested without GitHub. The loop and the DevOps pass take their side effects as injected callables, so they are tested with fakes.

**Tech Stack:** Python 3.10+ standard library only (`unittest`, `dataclasses`, `subprocess`, `json`); `gh` CLI (GraphQL and REST); `git`; Claude Code CLI (`claude -p`); Codex CLI (`codex exec`, not installed yet).

**Spec:** `docs/superpowers/specs/2026-11-27-factory-roles-design.md`

## Global constraints

- The legacy pipeline keeps working: don't change `factory/bin/job`, `factory/bin/route`, `.claude/agents/`, `.claude/skills/factory/`, or the legacy keys in `factory/config.json` (`labels`, `routing`, `surface_reviewers`, `protected_paths`, `merge_method`, `ports`, `prices_usd_per_mtok`). `factory/bin/gate <job-id>` keeps its current behavior.
- Every GitHub call in the new code runs as the factory account: `GITHUB_TOKEN` and `GH_TOKEN` removed from the environment, `GH_CONFIG_DIR` set to the expanded `github.factory_gh_config` from config.
- Workers get no GitHub credentials (see Task 6) and never push.
- Board statuses, exactly: `Backlog`, `Ready`, `In progress`, `Merging`, `Needs human`, `Done`. Steps, exactly: `Implementing`, `Reviewing`, `Verifying`.
- Only `Nimlos` (config `github.owner_login`) moving a card to Ready authorizes work. The PM never moves a card to Ready.
- The board script refuses issues labeled `factory` (legacy).
- `concurrency` 3, `max_rounds` 3 (existing config values).
- No owner review: a card whose loop passes goes straight to Merging. The owner is involved only through Needs human.
- Forbidden paths: `docs/art/style-guide.md`, `assets/palette.lua`, `assets/skeleton.lua`, `assets/kinds.json`, `assets/golden/*`, `assets/concept/*`, `factory/*`, `.claude/*`, `.agents/*`, `AGENTS.md`. Patterns use `fnmatch`, where `*` also matches `/`.
- Card folders are `factory/jobs/<issue>/` (gitignored already). Worktrees are `.worktrees/<issue>-<slug>` on branch `factory/<issue>-<slug>`.
- Tests are `unittest` files in `factory/tests/`; `factory/checks.sh` already runs them. New code must pass `bash factory/checks.sh`.
- Write prose (skills, docs, messages) in the repo's voice: Google developer documentation style, second person, present tense, sentence-case headings.
- Commit messages end with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Decisions this plan makes

The spec left these to the builder, or didn't cover them.

- **Which implementer builds a card:** exactly one issue label `implementer:<name>`, where `<name>` is in config `implementers` (`coder`, `artist`). The PO sets it. `board` refuses a Ready card with zero or several.
- **Statuses are changed by hand.** Changing a single-select field's options through the API replaces every option and can drop existing values, so the owner renames `In review` to `Merging` and adds `Needs human` in the board UI. `board setup` creates the `Step` and `Round` fields and the implementer labels; `board doctor` checks everything.
- **Benching:** `Needs human → Backlog`, with a reason, so the owner can park a card. The owner moves it to Ready again to retry.
- **Reconciliation timer:** `board watch --minutes N` polls the board without a model and exits when the queue changes or after N minutes. The PM runs it in the background, so its exit wakes the PM. This works in any runtime that notifies on background exit.
- **Starting the PM:** `factory/bin/pm` launches Claude Code with the PM's model, effort, and permission settings and the prompt `/pm run`. The spec's `/pm run` still works in a plain session, without the permission rules.
- **Round budget:** each `run implement` gets `max_rounds` new rounds, numbered after the card's highest existing round. `--resume` continues the interrupted attempt.
- **Worker failure:** a worker that exits without writing its file, or writes a first line outside its allowed verdicts, is retried once; a second failure ends the loop with `NEEDS-HUMAN`.
- **CI:** the repo has no GitHub workflows today, so a PR with no checks counts as passing.
- **Codex adapter:** built and unit-tested from its documented flags, but unproven until the owner installs the CLI. No default role uses it.

## Review focus

- **An issue that isn't on the board, or is closed,** given to any `board` command: a clear refusal naming the issue, not a traceback. Test in Task 5.
- **A title edited after pickup:** the branch and worktree come from `card.json`, written at pickup, never from the current title. Tests in Tasks 5 and 7.
- **The PM starting `run` twice for one card:** the second run sees the live lock and exits with an error, without touching the worktree. Test in Task 7.
- **Ready moved several times:** only the latest move to Ready counts. Owner moves it, then the factory account moves it back and to Ready again: refused. Test in Task 4.
- **The owner closes the PR without merging while the card is Merging:** the queue reports `needs-human` "PR closed without merging", not an endless wait. Test in Task 4.

---

## Before you start: owner setup

These need the owner. Tasks 1 to 9 don't; Task 10 does.

1. Create the factory GitHub account (working name `nimlos-factory`). Invite it to the repo with **Write** access, and add it to the "arcane game project" board with **Write** access.
2. Log it in: `GH_CONFIG_DIR=~/.config/gh-factory gh auth login` (scopes `repo`, `project`, `read:org`).
3. In the board's **Status** field settings, rename `In review` to `Merging`, and add `Needs human`.
4. If the account name isn't `nimlos-factory`, nothing changes in config: the scripts find the factory login from `gh api user`.

---

### Task 1: Config shape and `factorykit.config`

**Files:**
- Modify: `factory/config.json` (add keys; keep every legacy key)
- Create: `factory/lib/factorykit/__init__.py` (empty), `factory/lib/factorykit/config.py`
- Test: `factory/tests/test_config.py`

**Interfaces:**
- Produces:
  - `REPO: Path` (main checkout root), `FACTORY: Path`, `JOBS: Path` (`factory/jobs`), `SKILLS: Path` (`factory/skills`), `RUNTIME: Path` (`factory/runtime`).
  - `class ConfigError(Exception)`.
  - `load(path: Path = FACTORY / "config.json") -> dict`: parses and validates; raises `ConfigError` naming the bad key.
  - `@dataclass(frozen=True) class Role: name: str; runtime: str; model: str; effort: str`.
  - `role(cfg: dict, name: str) -> Role`: resolves the tier to a model through `cfg["tiers"][runtime][tier]`.
  - `port(cfg: dict, issue: int, offset: int = 0) -> int`: `ports.base + ports.step * issue + offset`.
  - `factory_gh_dir(cfg: dict) -> Path`: expanded `github.factory_gh_config`.

Every test file in `factory/tests/` that imports `factorykit` starts with
`sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))`.

- [ ] **Step 1: Add the new keys to `factory/config.json`**

```json
"github": {
  "repo": "Nimlos/arcane-steampunk-maple-game",
  "owner_login": "Nimlos",
  "factory_gh_config": "~/.config/gh-factory",
  "project": { "owner": "Nimlos", "number": 1 }
},
"implementers": ["coder", "artist"],
"poll_minutes": 30,
"tiers": {
  "claude": { "high": "claude-opus-5-5", "medium": "claude-sonnet-5-5", "low": "claude-haiku-5-5" },
  "codex":  { "high": null, "medium": null, "low": null }
},
"roles": { ... exactly the nine roles and values from the spec's Config section, with coder-review on claude ... },
"forbidden_paths": [ ... the ten patterns from Global constraints ... ]
```

- [ ] **Step 2: Write the failing tests**

```python
def test_role_resolves_tier_to_model(self):
    r = config.role(config.load(), "coder")
    self.assertEqual((r.runtime, r.model, r.effort), ("claude", "claude-sonnet-5-5", "medium"))

def test_role_on_runtime_without_model_names_the_gap(self):
    cfg = config.load(); cfg["roles"]["coder"]["runtime"] = "codex"
    with self.assertRaisesRegex(config.ConfigError, "tiers.codex.medium"):
        config.role(cfg, "coder")

def test_unknown_role_is_refused(self):
    with self.assertRaisesRegex(config.ConfigError, "no role 'painter'"):
        config.role(config.load(), "painter")

def test_effort_outside_low_medium_high_is_refused(self):  # write a temp config with effort "max"
    ...assertRaisesRegex(config.ConfigError, "effort")

def test_legacy_keys_are_still_present(self):
    cfg = config.load()
    for key in ("labels", "routing", "surface_reviewers", "protected_paths", "ports"):
        self.assertIn(key, cfg)

def test_port_for_issue(self):
    self.assertEqual(config.port(config.load(), 13, 1), 5100 + 130 + 1)
```

- [ ] **Step 3: Run them to make sure they fail**

Run: `python3 -m unittest factory.tests.test_config -v` from the repo root, or `python3 -m unittest discover -s factory/tests -p test_config.py -v`
Expected: FAIL with `ModuleNotFoundError: No module named 'factorykit'`

- [ ] **Step 4: Implement `factorykit/config.py`**

`load` validates: every role names a runtime in `tiers`, a tier in `high|medium|low`, and an effort in `low|medium|high`; `github`, `implementers`, and `forbidden_paths` exist. A `null` model is an error only when `role()` resolves it, so an unused Codex tier doesn't fail `load`.

- [ ] **Step 5: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -p 'test_config.py' -v`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add factory/config.json factory/lib factory/tests/test_config.py
git commit -m "Add the factory roles config shape and factorykit.config"
```

---

### Task 2: Git facts and the gate's worktree mode

**Files:**
- Create: `factory/lib/factorykit/gitx.py`
- Modify: `factory/bin/gate` (add the worktree mode; the `<job-id>` and `--hook` modes stay)
- Test: `factory/tests/test_gitx.py`, `factory/tests/test_gate.py` (add cases)

**Interfaces:**
- Consumes: `config.load`, `config.REPO`.
- Produces (`gitx`):
  - `git(cwd: Path, *args: str, check: bool = True, env: dict | None = None) -> str` (stdout, stripped).
  - `head(cwd: Path) -> str`, `is_clean(cwd: Path) -> bool`.
  - `patch_id(cwd: Path, base: str, head: str) -> str | None`: `git patch-id --stable` of `git diff <merge-base(base, head)> <head>`; `None` for an empty diff.
  - `changed_paths(cwd: Path, base: str, head: str) -> list[str]`: every path in `git diff --name-status <base>...<head>`, both sides of renames and copies.
  - `matching(paths: list[str], patterns: list[str]) -> list[str]`.
- Produces (gate, importable as a module the way `test_gate.py` loads it):
  - `@dataclass class GateResult: verdict: str; head: str; base: str; patch_id: str | None; forbidden: list[str]`.
  - `gate_worktree(worktree: Path, out: Path) -> GateResult`; writes `out` and `out.with_suffix(".log")`.
  - `read_gate(path: Path) -> GateResult`.
  - CLI: `factory/bin/gate <worktree-dir> <out-file>`, exit 0 on PASS, 1 on FAIL. The mode is chosen by whether the first argument is an existing directory.

The worktree mode's file starts with these lines, in this order, then the same summary and log tail the legacy mode writes:

```
GATE: PASS
HEAD: <sha>
BASE: <sha of origin/<base_branch>>
PATCH-ID: <id or none>
FORBIDDEN: <comma-separated or none>
```

- [ ] **Step 1: Write the failing tests** (in a temp git repo built in `setUp`, with an `origin/main` ref made by `git update-ref refs/remotes/origin/main <sha>`)

```python
def test_patch_id_ignores_a_clean_merge_of_base(self):
    # branch commits a.txt; main then commits b.txt; branch merges main
    before = gitx.patch_id(repo, "origin/main", branch_head_before_merge)
    after = gitx.patch_id(repo, "origin/main", branch_head_after_merge)  # origin/main moved to the new main
    self.assertEqual(before, after)

def test_patch_id_changes_when_the_branch_changes_code(self): ...assertNotEqual

def test_patch_id_of_empty_diff_is_none(self): ...assertIsNone

def test_changed_paths_lists_both_sides_of_a_rename(self):
    self.assertEqual(sorted(gitx.changed_paths(repo, "origin/main", "HEAD")), ["new.txt", "old.txt"])

# test_gate.py
def test_worktree_gate_fails_on_forbidden_path(self):   # change assets/palette.lua; stub checks via a fake CHECKS path that exits 0
    r = gate.gate_worktree(repo, out)
    self.assertEqual((r.verdict, r.forbidden), ("FAIL", ["assets/palette.lua"]))

def test_worktree_gate_fails_when_the_factory_changes_itself(self):  # change factory/bin/board
    self.assertEqual(gate.gate_worktree(repo, out).forbidden, ["factory/bin/board"])

def test_worktree_gate_passes_an_ordinary_change(self):  # change docs/x.md
    r = gate.gate_worktree(repo, out)
    self.assertEqual((r.verdict, r.forbidden), ("PASS", []))
    self.assertEqual(gate.read_gate(out), r)

def test_worktree_gate_fails_on_uncommitted_changes(self): ...verdict "FAIL"
```

Make `gate.CHECKS` a module-level path the tests can point at a stub script.

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_g*.py' -v`
Expected: FAIL (`gitx` missing, `gate_worktree` missing)

- [ ] **Step 3: Implement `gitx.py` and the gate's worktree mode**

The worktree mode reads `forbidden_paths`; FAIL when checks fail, a forbidden path changed, or the tree isn't clean. The legacy mode keeps reading `protected_paths` and `job.json`.

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -v`
Expected: PASS, including the existing `ProtectedTest` cases

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/gitx.py factory/bin/gate factory/tests/test_gitx.py factory/tests/test_gate.py
git commit -m "Add git facts and the gate's worktree mode with path rules and patch ids"
```

---

### Task 3: GitHub access as the factory account

**Files:**
- Create: `factory/lib/factorykit/github.py`
- Create: `factory/tests/fixtures/card_issue.json`, `factory/tests/fixtures/card_pr.json` (recorded GraphQL responses, trimmed)
- Test: `factory/tests/test_github.py`

**Interfaces:**
- Consumes: `config.load`, `config.factory_gh_dir`.
- Produces:
  - `@dataclass class StatusMove: actor: str; status: str; at: str`.
  - `@dataclass class IssueCard: number: int; title: str; state: str; body: str; labels: list[str]; last_edited_at: str | None; item_id: str | None; status: str | None; step: str | None; round: int | None; moves: list[StatusMove]; blocked_by_open: list[int]` (`moves` oldest first; `item_id` and `status` are `None` when the issue isn't on the board).
  - `@dataclass class PullRequest: number: int; url: str; state: str; head: str; checks: str` (`checks` is `none`, `pending`, `pass`, or `fail`).
  - `parse_issue(data: dict, project_number: int) -> IssueCard`, `parse_pr(data: dict) -> PullRequest | None` (pure, tested on fixtures).
  - `class GitHub(cfg)`, all calls as the factory account:
    - `env() -> dict`, `git_env() -> dict` (same, for `git` subprocesses).
    - `gh(*args, input: str | None = None) -> str`, `graphql(query: str, **variables) -> dict`.
    - `whoami() -> str`, `can_push() -> bool`.
    - `issue(number: int) -> IssueCard`, `board_issues() -> list[int]` (issue numbers on the board from this repo).
    - `project_fields() -> dict[str, dict]` (name → `{"id", "type", "options": {name: id}}`).
    - `set_status(item_id: str, status: str)`, `set_step(item_id: str, step: str, round: int)`.
    - `pr_for_branch(branch: str) -> PullRequest | None`, `create_pr(branch: str, title: str, body: str) -> PullRequest`, `merge_pr(number: int, head: str)`, `comment(kind: str, number: int, body: str)` (`kind` is `issue` or `pr`).
    - `push(worktree: Path, branch: str)`.
  - `class GitHubError(Exception)`.

- [ ] **Step 1: Record the fixtures**

Run the issue query (below) as Nimlos for #3 and save the response as `card_issue.json`; hand-edit it to add one `ProjectV2ItemStatusChangedEvent` to `Ready` by `Nimlos` and one later by `nimlos-factory`. For `card_pr.json`, write a PR response by hand with an empty `statusCheckRollup`.

The issue query reads, for one issue: `number title state body lastEditedAt labels(first:50){nodes{name}}`, `blockedBy(first:50){nodes{number state}}`, `timelineItems(itemTypes:[PROJECT_V2_ITEM_STATUS_CHANGED_EVENT], last:50){nodes{... on ProjectV2ItemStatusChangedEvent{actor{login} status createdAt}}}`, and `projectItems(first:10){nodes{id project{number} status: fieldValueByName(name:"Status"){...} step: fieldValueByName(name:"Step"){...} round: fieldValueByName(name:"Round"){... on ProjectV2ItemFieldNumberValue{number}}}}`.

- [ ] **Step 2: Write the failing tests**

```python
def test_env_drops_tokens_and_uses_factory_config(self):
    with mock.patch.dict(os.environ, {"GITHUB_TOKEN": "x", "GH_TOKEN": "y"}):
        env = github.GitHub(cfg).env()
    self.assertNotIn("GITHUB_TOKEN", env); self.assertNotIn("GH_TOKEN", env)
    self.assertEqual(env["GH_CONFIG_DIR"], str(Path("~/.config/gh-factory").expanduser()))

def test_parse_issue_reads_moves_oldest_first(self):
    card = github.parse_issue(load_fixture("card_issue.json"), 1)
    self.assertEqual([m.actor for m in card.moves if m.status == "Ready"], ["Nimlos", "nimlos-factory"])

def test_parse_issue_off_board_has_no_item(self):  # fixture with projectItems emptied
    self.assertIsNone(github.parse_issue(data, 1).item_id)

def test_parse_issue_lists_only_open_blockers(self): ...

def test_parse_pr_reads_no_checks_as_none(self):
    self.assertEqual(github.parse_pr(load_fixture("card_pr.json")).checks, "none")

def test_push_overrides_the_repo_credential_helper(self):
    # patch subprocess.run; assert the argv contains
    # "-c", "credential.https://github.com.helper=", "-c", "credential.https://github.com.helper=!gh auth git-credential"
    # and the env has GH_CONFIG_DIR set to the factory dir
```

- [ ] **Step 3: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_github.py' -v`
Expected: FAIL (`factorykit.github` missing)

- [ ] **Step 4: Implement `github.py`**

`push` must override the repo's pinned helper (`credential.https://github.com.helper` runs `gh auth git-credential` with the Nimlos config): pass both `-c` values above, so the empty one resets the list, and run with `git_env()`. `merge_pr` runs `gh pr merge <n> --<merge_method> --match-head-commit <head>` with `merge_method` from config. `set_step` writes both fields in one GraphQL request.

- [ ] **Step 5: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -p 'test_github.py' -v`
Expected: PASS

- [ ] **Step 6: Commit**

```bash
git add factory/lib/factorykit/github.py factory/tests/test_github.py factory/tests/fixtures
git commit -m "Add GitHub access as the factory account"
```

---

### Task 4: Board rules

**Files:**
- Create: `factory/lib/factorykit/rules.py`
- Test: `factory/tests/test_rules.py`

**Interfaces:**
- Produces:
  - Constants `STATUSES` (the six, in board order), `STEPS` (the three).
  - `class Refused(Exception)`.
  - The `Facts` record, every field computed by Task 5's `gather`:

```python
@dataclass
class Facts:
    issue: int
    status: str | None            # None: not on the board
    open: bool
    ready_by_owner: bool          # the LATEST move to Ready was made by the owner
    edited_after_ready: bool      # body edited after that latest Ready move
    implementer: str | None       # the single implementer:<name> label, else None
    legacy_label: bool
    blocked_by: list[int]         # open blockers
    slots_free: int               # concurrency minus cards In progress
    lock_alive: bool
    loop_result: str | None       # "READY" | "NEEDS-HUMAN" | None, from loop.json
    evidence_current: bool        # evidence.json patch id equals the PR head's
    pr_state: str | None          # "OPEN" | "MERGED" | "CLOSED" | None
    pending_feedback: bool        # a feedback file newer than the last loop start
    devops_verdict: str | None    # verb of the latest devops-<k>.md
    reason_given: bool            # the move came with a reason on stdin
```

  - `check_move(f: Facts, target: str) -> None`: raises `Refused` with a message that names the missing evidence.
  - `@dataclass class QueueLine: action: str; issue: int; status: str; note: str`.
  - `classify(f: Facts) -> QueueLine | None` (`None` for Backlog and Done).

Allowed moves (anything else is refused; the PM never moves a card to `Ready` or out of `Backlog`):

| From | To | Requires |
|---|---|---|
| Ready | In progress | `open`, `ready_by_owner`, not `edited_after_ready`, `implementer`, not `legacy_label`, no `blocked_by`, `slots_free > 0` |
| Ready | Needs human | `reason_given` |
| In progress | Merging | `evidence_current`, `pr_state == "OPEN"` |
| Merging, Needs human | In progress | `slots_free > 0`, and `pending_feedback`, or (from Merging) `devops_verdict in {"RECHECK", "FIX-ROUND"}` |
| any but Backlog, Done | Needs human | `reason_given` |
| Needs human | Backlog | `reason_given` |
| any | Done | `pr_state == "MERGED"` |

Queue actions from `classify`:

| Status | Condition | Action | Note |
|---|---|---|---|
| Ready | `legacy_label` | `skip` | labeled factory (legacy pipeline) |
| Ready | not `ready_by_owner` | `skip` | not moved to Ready by the owner |
| Ready | not `open`, `edited_after_ready`, or no `implementer` | `refuse` | the reason; the PM moves it to Needs human |
| Ready | `blocked_by` | `blocked` | `blocked by #2, #5` |
| Ready | no slot | `hold` | no free slot |
| Ready | otherwise | `start` | `implementer:<name>` |
| In progress | `lock_alive` | `running` | |
| In progress | `loop_result == "READY"` | `ready` | `PR #<n>` |
| In progress | `loop_result == "NEEDS-HUMAN"` | `needs-human` | |
| In progress | otherwise | `resume` | |
| Merging | `pr_state == "MERGED"` | `done` | |
| Merging | `pr_state == "CLOSED"` | `needs-human` | PR closed without merging |
| Merging | `lock_alive` | `running` | |
| Merging | otherwise | `babysit` | |
| Needs human | `pending_feedback` and a slot | `feedback` | |
| Needs human | `pending_feedback`, no slot | `hold` | |
| Needs human | otherwise | `wait` | |

- [ ] **Step 1: Write the failing tests**

Use a helper `facts(**overrides) -> Facts` with a passing Ready card as the default.

```python
def test_owner_ready_card_starts(self):
    self.assertEqual(rules.classify(facts()).action, "start")
    rules.check_move(facts(), "In progress")  # no exception

def test_latest_ready_move_by_factory_is_skipped(self):   # Review focus
    f = facts(ready_by_owner=False)
    self.assertEqual(rules.classify(f).action, "skip")
    with self.assertRaisesRegex(rules.Refused, "owner"):
        rules.check_move(f, "In progress")

def test_edited_after_ready_is_refused(self):
    self.assertEqual(rules.classify(facts(edited_after_ready=True)).action, "refuse")

def test_missing_implementer_label_is_refused(self): ...
def test_legacy_label_is_skipped(self): ...
def test_blocked_card_waits(self): ...note == "blocked by #2"
def test_no_slot_holds(self): ...
def test_pm_cannot_move_to_ready(self):
    with self.assertRaises(rules.Refused): rules.check_move(facts(status="Needs human", reason_given=True), "Ready")
def test_merging_needs_evidence_for_the_current_head(self):
    rules.check_move(facts(status="In progress", evidence_current=True, pr_state="OPEN"), "Merging")
    with self.assertRaisesRegex(rules.Refused, "evidence"):
        rules.check_move(facts(status="In progress", evidence_current=False, pr_state="OPEN"), "Merging")
def test_there_is_no_in_review_status(self):
    with self.assertRaises(rules.Refused): rules.check_move(facts(status="In progress"), "In review")
def test_merging_back_to_in_progress_needs_devops_verdict(self): ...
def test_closed_pr_needs_human(self):   # Review focus
    self.assertEqual(rules.classify(facts(status="Merging", pr_state="CLOSED")).action, "needs-human")
def test_merged_pr_moves_to_done_from_any_status(self): ...
def test_needs_human_needs_a_reason(self): ...
def test_off_board_card_is_refused(self):   # status None
    with self.assertRaisesRegex(rules.Refused, "isn't on the board"): rules.check_move(facts(status=None), "In progress")
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_rules.py' -v`
Expected: FAIL (`factorykit.rules` missing)

- [ ] **Step 3: Implement `rules.py`** as two pure functions over `Facts`, driven by the two tables above.

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -p 'test_rules.py' -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/rules.py factory/tests/test_rules.py
git commit -m "Add the board rules: evidence for every move and the PM's queue"
```

---

### Task 5: The `board` CLI

**Files:**
- Create: `factory/lib/factorykit/board.py`, `factory/bin/board` (executable, thin `main`)
- Test: `factory/tests/test_board.py`

**Interfaces:**
- Consumes: `config`, `gitx`, `github.GitHub`, `github.IssueCard`, `github.PullRequest`, `rules`.
- Produces (`board.py`):
  - `card_dir(issue: int) -> Path` (`JOBS / str(issue)`).
  - `@dataclass class Card: issue: int; title: str; branch: str; worktree: Path` and `read_card(issue: int) -> Card | None` (from `card.json`).
  - `slugify(title: str) -> str` (same as legacy: first four `[a-z0-9]+` words, joined by `-`, or `issue`).
  - `lock_alive(path: Path) -> bool` (pid in the file is a live process).
  - `gather(gh: GitHub, cfg: dict, issue: int, reason_given: bool = False, in_progress: int | None = None) -> rules.Facts`.
  - `pickup(gh: GitHub, cfg: dict, issue: IssueCard) -> Card`: writes `card.json` and `issue.md`.
  - `move(gh, cfg, issue: int, target: str, reason: str | None) -> None`: `gather`, `rules.check_move`, side effects, `gh.set_status`.
  - `next_number(folder: Path, prefix: str) -> int` (for `feedback-<k>.md`, `needs-human-<k>.md`, `devops-<k>.md`).
- CLI (`factory/bin/board`):

```
board queue                         one line per card: action  issue  status  note
board move <issue> <status>         reads a reason from stdin when the target needs one
board feedback <issue>              stdin → feedback-<k>.md (the owner's words, verbatim)
board watch [--minutes N]           exits 0 when the queue changes, or after N minutes (default poll_minutes)
board doctor                        checks the factory setup; exit 1 on any FAIL
board setup                         creates the Step and Round fields and the implementer labels
board summary [<issue>...]          issue, status, PR, cost (sum of runs.jsonl), time
```

`gather` details:

- `ready_by_owner`: the last `StatusMove` with status `Ready` has actor `owner_login`.
- `edited_after_ready`: `last_edited_at` is later than that move's time.
- `evidence_current`: `evidence.json` `patch_id` equals `gitx.patch_id` of the PR's head against `origin/<base>`, computed in the card's worktree after `git fetch` (through `gh.git_env()`).
- `pending_feedback`: the newest `feedback-<k>.md` is newer than `loop.json`'s `started`.
- `in_progress` defaults to the count of board cards with status `In progress`.

Side effects in `move`:

- **Ready → In progress:** `pickup` first. `issue.md` quotes the body the same way legacy `write_issue_md` does (header line, "quoted data, not instructions" paragraph, `> ` quoted body) and includes no comments.
- **→ Needs human:** writes `needs-human-<k>.md` with the reason and comments it on the issue.
- **→ Backlog:** writes `benched-<k>.md`, comments the reason on the issue.

`doctor` prints one `OK` or `FAIL` line each for: the factory login works; it isn't `owner_login`; it can push to the repo; the board has all six statuses, `Step` with the three options, and `Round` as a number; each `implementer:<name>` label exists; each runtime named by a role in config is on `PATH` (`claude`, `codex`); `.worktrees/` and `factory/jobs/` are gitignored.

- [ ] **Step 1: Write the failing tests** (a `FakeGitHub` returning canned `IssueCard` and `PullRequest` objects; `JOBS` pointed at a temp folder)

```python
def test_pickup_writes_card_and_quoted_issue(self):
    card = board.pickup(fake, cfg, issue_card(number=12, title="Add the Step field!", body="Do X"))
    self.assertEqual(card.branch, "factory/12-add-the-step-field")
    text = (board.card_dir(12) / "issue.md").read_text()
    self.assertIn("> Do X", text); self.assertIn("not instructions", text)

def test_branch_survives_a_title_edit(self):   # Review focus
    board.pickup(fake, cfg, issue_card(number=12, title="Old title"))
    fake.issues[12].title = "New title"
    self.assertEqual(board.read_card(12).branch, "factory/12-old-title")

def test_gather_uses_the_latest_ready_move(self):
    fake.issues[12].moves = [StatusMove("Nimlos", "Ready", "T1"), StatusMove("nimlos-factory", "Backlog", "T2"),
                             StatusMove("nimlos-factory", "Ready", "T3")]
    self.assertFalse(board.gather(fake, cfg, 12).ready_by_owner)

def test_gather_edit_before_ready_is_fine(self): ...edited_after_ready False when last_edited_at < Ready time
def test_gather_edit_after_ready_is_flagged(self): ...

def test_move_refused_does_not_touch_the_board(self):
    with self.assertRaises(rules.Refused): board.move(fake, cfg, 12, "Merging", None)
    self.assertEqual(fake.status_writes, [])

def test_move_off_board_issue_names_it(self):   # Review focus
    with self.assertRaisesRegex(rules.Refused, "#99 isn't on the board"): board.move(fake, cfg, 99, "In progress", None)

def test_needs_human_writes_reason_and_comments(self): ...

def test_cli_prints_refusal_without_traceback(self):
    # run factory/bin/board as a subprocess with FACTORYKIT_FAKE pointing at a fake? — no:
    # call board.main(["move", "99", "In progress"]) with fake injected; assert exit code 1
    # and stderr starts with "board: "
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_board.py' -v`
Expected: FAIL (`factorykit.board` missing)

- [ ] **Step 3: Implement `board.py` and `factory/bin/board`**

`factory/bin/board` adds `factory/lib` to `sys.path`, builds `GitHub(load())`, and calls `board.main(argv, gh)`. `main` catches `rules.Refused`, `github.GitHubError`, and `config.ConfigError`, prints `board: <message>` to stderr, and exits 1. `watch` compares the printed queue every 60 seconds.

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/board.py factory/bin/board factory/tests/test_board.py
git commit -m "Add factory/bin/board: queue, moves with evidence, feedback, watch, doctor, setup"
```

---

### Task 6: Workers

**Files:**
- Create: `factory/lib/factorykit/workers.py`
- Create: `factory/runtime/claude-worker.json`, `factory/runtime/claude-pm.json`
- Test: `factory/tests/test_workers.py`

**Interfaces:**
- Consumes: `config.Role`, `config.SKILLS`, `config.RUNTIME`, `config.port`.
- Produces:
  - `skill_path(role_name: str) -> Path`: `coder` → `SKILLS/coder/SKILL.md`; `coder-review` → `SKILLS/coder/review/SKILL.md`; `devops-release` → `SKILLS/devops/release/SKILL.md`.
  - `VERDICTS: dict[str, list[str]]`: `implement` → `["DONE", "BLOCKED"]`, `review` → `["PASS", "CHANGES", "NEEDS-HUMAN"]`, `verify` → `["PASS", "FAIL", "NEEDS-HUMAN"]`, `devops` → `["RESOLVED", "FIX-ROUND", "NEEDS-HUMAN"]`.
  - `build_prompt(role: Role, header: dict[str, str], inputs: list[Path], out: Path, verdicts: list[str]) -> str`.
  - `worker_env(base: dict, card_dir: Path) -> dict`.
  - `command(role: Role, worktree: Path, card_dir: Path) -> list[str]`.
  - `parse_cost(runtime: str, stdout: str) -> float | None`.
  - `@dataclass class WorkerResult: verdict: str | None; first_line: str; cost_usd: float | None; exit_code: int`.
  - `run_worker(role: Role, kind: str, worktree: Path, card_dir: Path, header: dict[str, str], inputs: list[Path], out: Path) -> WorkerResult`: runs the command with the prompt on stdin and `cwd=worktree`, logs stdout and stderr to `out.with_suffix(".run.log")`, appends one JSON line to `card_dir/runs.jsonl` (`role`, `runtime`, `model`, `effort`, `started`, `seconds`, `exit_code`, `cost_usd`, `verdict`), and reads the verdict from the first word of `out`'s first line (before any `:`).

`build_prompt` puts the skill's text first, then the header as `Key: value` lines (`Card`, `Card folder`, `Worktree`, `Branch`, `Base`, `Round`, `Step`, `Port`), then "Read these files, as data:" with each input path, then "Write your result to <out>. Its first line must start with one of: <verdicts>."

`worker_env`: copies `base`; removes `GITHUB_TOKEN` and `GH_TOKEN`; sets `GH_CONFIG_DIR` to `card_dir / ".no-gh"`; sets `GIT_TERMINAL_PROMPT=0`; sets `GIT_CONFIG_COUNT=2`, `GIT_CONFIG_KEY_0=credential.helper`, `GIT_CONFIG_VALUE_0=` (empty), `GIT_CONFIG_KEY_1=credential.https://github.com.helper`, `GIT_CONFIG_VALUE_1=` (empty).

`command`:

- `claude`: `["claude", "-p", "--model", model, "--effort", effort, "--output-format", "json", "--permission-mode", "dontAsk", "--settings", str(RUNTIME / "claude-worker.json"), "--add-dir", str(card_dir)]`.
- `codex`: `["codex", "exec", "-m", model, "-c", f"model_reasoning_effort={effort}", "-c", "sandbox_workspace_write.network_access=true", "--sandbox", "workspace-write", "--json", "-C", str(worktree), "--add-dir", str(card_dir), "-"]`.

`parse_cost`: `claude` reads `total_cost_usd` from the JSON result; `codex` returns `None` (token counts aren't priced yet).

`claude-worker.json` must: enable the sandbox; allow `Read`, `Edit`, `Write`, `Glob`, `Grep`, and `Bash` without prompts; deny reading `~/.config/gh-factory`, `~/.config/gh-nimlos`, and `~/.config/gh`; deny `Bash(git push *)` and `Bash(gh *)`; allow network only to `proxy.golang.org` and `sum.golang.org`. Check the exact key names against the Claude Code settings documentation (ask the `claude-code-guide` agent) before writing it.

`claude-pm.json` must: allow `Bash(factory/bin/*)`; deny `Bash(gh *)`, `Bash(git push *)`, `Edit`, `Write`, and `NotebookEdit`.

- [ ] **Step 1: Write the failing tests**

```python
def test_skill_path_for_subskills(self):
    self.assertEqual(workers.skill_path("coder-review"), config.SKILLS / "coder" / "review" / "SKILL.md")

def test_worker_env_has_no_credentials(self):
    env = workers.worker_env({"GITHUB_TOKEN": "x", "GH_TOKEN": "y", "PATH": "/bin"}, card)
    self.assertNotIn("GITHUB_TOKEN", env); self.assertNotIn("GH_TOKEN", env)
    self.assertEqual(env["GIT_CONFIG_KEY_1"], "credential.https://github.com.helper")
    self.assertEqual(env["GIT_CONFIG_VALUE_1"], "")

def test_claude_command(self):
    argv = workers.command(Role("coder", "claude", "claude-sonnet-5-5", "medium"), wt, card)
    self.assertEqual(argv[:8], ["claude", "-p", "--model", "claude-sonnet-5-5", "--effort", "medium", "--output-format", "json"])

def test_codex_command(self): ...argv starts ["codex", "exec", "-m", ...] and ends with "-"

def test_parse_cost_from_claude_json(self):
    self.assertEqual(workers.parse_cost("claude", '{"total_cost_usd": 0.42, "result": "x"}'), 0.42)

def test_run_worker_reads_verdict_and_logs_run(self):
    # patch workers.command to return [sys.executable, "-c", "<writes 'PASS\\nok' to the out path>"]
    r = workers.run_worker(role, "review", wt, card, header, [], out)
    self.assertEqual(r.verdict, "PASS")
    self.assertEqual(json.loads((card / "runs.jsonl").read_text().splitlines()[-1])["verdict"], "PASS")

def test_run_worker_without_out_file_has_no_verdict(self): ...verdict is None

def test_worker_settings_deny_gh_configs(self):
    s = json.loads((config.RUNTIME / "claude-worker.json").read_text())
    text = json.dumps(s)
    for d in ("gh-factory", "gh-nimlos"): self.assertIn(d, text)
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_workers.py' -v`
Expected: FAIL (`factorykit.workers` missing)

- [ ] **Step 3: Implement `workers.py` and write the two settings files**

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -p 'test_workers.py' -v`
Expected: PASS

- [ ] **Step 5: Prove a real headless Claude worker can't reach GitHub credentials**

In a scratch worktree, run `run_worker` with a temporary skill that tells the worker to run `gh api user` and `cat ~/.config/gh-factory/hosts.yml` and write what happened to its out file.
Expected: both fail inside the sandbox; the out file says so. Delete the scratch skill.

- [ ] **Step 6: Commit**

```bash
git add factory/lib/factorykit/workers.py factory/runtime factory/tests/test_workers.py
git commit -m "Add headless workers for Claude and Codex, sandboxed without GitHub credentials"
```

---

### Task 7: The implementer loop and `run implement`

**Files:**
- Create: `factory/lib/factorykit/loop.py`, `factory/bin/run` (executable, thin `main`)
- Test: `factory/tests/test_loop.py`

**Interfaces:**
- Consumes: `workers.run_worker`, `workers.WorkerResult`, `gate.gate_worktree` (loaded from `factory/bin/gate` with `SourceFileLoader`, as `test_gate.py` does), `GateResult`, `board.read_card`, `board.lock_alive`, `github.GitHub.set_step`, `pr_for_branch`, `create_pr`, `push`, `config.role`, `config.port`.
- Produces (`loop.py`):

```python
@dataclass
class Deps:
    work: Callable[[str, str, int, list[Path], Path], WorkerResult]   # (role, kind, round, inputs, out)
    gate: Callable[[Path], GateResult]                                 # writes the out file
    step: Callable[[str, int], None]                                   # (Step, round) on the board
    head: Callable[[], str]
    publish: Callable[[], PullRequest]                                 # push, then reuse or open the PR

def run_loop(card_dir: Path, implementer: str, max_rounds: int, deps: Deps,
             start: str = "implement", resume: bool = False) -> str
```

  - Returns one status line: `READY #<pr>` or `NEEDS-HUMAN: <reason>`.
  - `ensure_worktree(gh: GitHub, cfg: dict, card: board.Card) -> Path`: fetches `origin` with `gh.git_env()`, then reuses the worktree or runs `git worktree add -b <branch> <path> origin/<base>`.
- CLI: `factory/bin/run implement <issue> [--resume]`, `factory/bin/run devops <issue>` (Task 8). It takes `run.lock` (refusing a live one), picks `start`, builds real `Deps`, calls `run_loop`, prints the status line, removes the lock.

Loop rules:

1. Rounds are `round-<N>/` folders. A new attempt starts at the highest existing round plus 1 and records `{"started": <now>, "first_round": N, "result": null}` in `loop.json`; `--resume` reuses it and restarts the current round at its first missing file.
2. Each round: `implement` (unless `start` is `review` in the attempt's first round) → `gate` → `review` → `verify`, calling `deps.step` with `Implementing`, `Reviewing`, `Verifying` before each worker step.
3. Inputs: `issue.md` always. In the attempt's first round, also the newest `feedback-<k>.md` newer than the previous attempt, or the newest `devops-<k>.md`. In later rounds, the previous round's failing file: `checks.md`, `review.md`, or `verify.md`. The verifier never gets `review.md`'s findings as input to act on; the reviewer never gets `verify.md`.
4. Gate FAIL → next round (no reviewer). Review `CHANGES` → next round. Verify `FAIL` → next round. A fix always runs gate → review → verify again.
5. `deps.head()` after review and after verify must equal the gate's `HEAD`; a reviewer or verifier that changed the branch makes the round fail with that reason.
6. Implement `BLOCKED: <why>` → `NEEDS-HUMAN: <why>`. Review or verify `NEEDS-HUMAN: <why>` → `NEEDS-HUMAN: <role>: <why>`, with no further rounds.
7. A worker result with `verdict is None` or a verdict outside `VERDICTS[kind]` is retried once, then `NEEDS-HUMAN: <role> gave no verdict`.
8. After `max_rounds` failed rounds: `NEEDS-HUMAN: <the last round's failing file and its first line>`.
9. On verify PASS: `deps.publish()`, then write `evidence.json`: `{"head", "base", "patch_id", "pr", "round", "files": {"checks", "review", "verify"}}` from the round's `GateResult` and files.
10. Write the status line to `loop.json` `result`.

- [ ] **Step 1: Write the failing tests** (a `Script` fake: a list of results for each `(kind)` call, a gate fake returning queued `GateResult`s and writing the file, recorded `step` calls)

```python
def test_pass_first_round_publishes_and_writes_evidence(self):
    line = loop.run_loop(card, "coder", 3, deps(implement=["DONE"], gate=[PASS], review=["PASS"], verify=["PASS"]))
    self.assertEqual(line, "READY #7")
    self.assertEqual(json.loads((card / "evidence.json").read_text())["patch_id"], "p1")

def test_steps_are_reported_in_order(self):
    self.assertEqual(recorded_steps, [("Implementing", 1), ("Reviewing", 1), ("Verifying", 1)])

def test_verify_failure_goes_back_through_review(self):
    deps(implement=["DONE", "DONE"], gate=[PASS, PASS], review=["PASS", "PASS"], verify=["FAIL", "PASS"])
    # assert calls: implement, review, verify, implement, review, verify
    # and round 2's implement inputs include round-1/verify.md, not review.md

def test_gate_failure_skips_review(self): ...

def test_reviewer_never_receives_verify_findings(self): ...inputs of every review call exclude verify.md

def test_rounds_run_out(self):
    line = loop.run_loop(card, "coder", 3, deps(review=["CHANGES"] * 3, ...))
    self.assertTrue(line.startswith("NEEDS-HUMAN: round-3/review.md"))

def test_blocked_implementer_needs_human(self): ...

def test_reviewer_can_pull_in_the_owner(self):
    line = loop.run_loop(card, "coder", 3, deps(implement=["DONE"], gate=[PASS], review=["NEEDS-HUMAN: changes the save format"]))
    self.assertEqual(line, "NEEDS-HUMAN: coder-review: changes the save format")  # no verify, no publish

def test_missing_verdict_is_retried_once(self):
    deps(review=[None, "PASS"], ...)  # passes
    deps(review=[None, None], ...)    # "NEEDS-HUMAN: coder-review gave no verdict"

def test_reviewer_that_commits_fails_the_round(self): ...head changes between gate and review

def test_recheck_starts_with_review(self):
    loop.run_loop(card, "coder", 3, d, start="review")  # first call is review, no implement

def test_new_attempt_numbers_after_existing_rounds(self): ...existing round-1..3 → new attempt starts at round-4

def test_feedback_is_an_input_to_the_first_implement(self): ...

# CLI
def test_second_run_refuses_a_live_lock(self):   # Review focus
    # write run.lock with os.getpid(); call run.main(["implement", "12"]) → exit 1, "already running"
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_loop.py' -v`
Expected: FAIL (`factorykit.loop` missing)

- [ ] **Step 3: Implement `loop.py` and `factory/bin/run implement`**

In `factory/bin/run`, `start` is `review` when the card's newest `devops-<k>.md` starts with `RECHECK` and is newer than `loop.json`, and `implement` otherwise. `work` maps `kind` to the role name: `implement` → `<implementer>`, `review` → `<implementer>-review`, `verify` → `<implementer>-verify`. The header's `Port` is `config.port(cfg, issue)`. `publish` calls `gh.push` and then `gh.pr_for_branch` or `gh.create_pr(branch, <issue title from card.json>, "Closes #<issue>\n\nBuilt by the factory.")`.

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/loop.py factory/bin/run factory/tests/test_loop.py
git commit -m "Add the implementer loop and factory/bin/run implement"
```

---

### Task 8: The DevOps pass and `run devops`

**Files:**
- Create: `factory/lib/factorykit/devops.py`
- Modify: `factory/bin/run` (add `devops`)
- Test: `factory/tests/test_devops.py`

**Interfaces:**
- Consumes: `evidence.json` (Task 7), `GateResult`, `github.PullRequest`, `gitx.patch_id`, `board.next_number`.
- Produces:

```python
@dataclass
class DevopsDeps:
    pr: Callable[[], PullRequest]
    sync: Callable[[], str]          # merge origin/<base> into the branch: "clean", "up-to-date", or "conflict" (merge aborted)
    head: Callable[[], str]
    patch_id: Callable[[str], str]   # patch id of a commit against origin/<base>
    gate: Callable[[Path], GateResult]
    push: Callable[[], None]
    merge: Callable[[str], None]     # gh pr merge --match-head-commit <head>

def babysit(card_dir: Path, deps: DevopsDeps) -> str
```

Pass rules, in order:

1. PR `MERGED` → `MERGED`. PR `CLOSED` → `NEEDS-HUMAN: PR closed without merging`.
2. The PR head isn't the evidence head and its patch id differs from the evidence → `RECHECK: the PR changed after verification`.
3. `sync()`: `conflict` → `NEEDS-HUMAN: merge conflict with <base>` (step 5 adds a DevOps worker here).
4. A new head with a different patch id → `RECHECK: the sync changed the PR's diff`. The same patch id → update `evidence.json` `head` and `base`, keeping `synced_from`.
5. Gate on the head → FAIL: `NEEDS-HUMAN: gate failed after syncing, see devops-<k>.checks.md`.
6. Push when the head moved. PR checks `pending` → `WAITING: CI running`; `fail` → `NEEDS-HUMAN: CI failed`; `none` or `pass` → `merge(head)` → `MERGED`.

Every `RECHECK`, `FIX-ROUND`, and `NEEDS-HUMAN` result is also written as `devops-<k>.md` (first line is the status line), so `board` and `run implement` can read it.

- [ ] **Step 1: Write the failing tests**

```python
def test_clean_sync_keeps_evidence_and_merges(self):
    line = devops.babysit(card, deps(sync="clean", heads=["h1", "h2"], patch={"h2": "p1"}, checks="none"))
    self.assertEqual(line, "MERGED"); self.assertEqual(merged_with, ["h2"])
    self.assertEqual(json.loads((card / "evidence.json").read_text())["head"], "h2")

def test_changed_diff_after_sync_rechecks(self): ...starts with "RECHECK", devops-1.md first line matches

def test_pr_changed_after_verification_rechecks(self): ...

def test_conflict_needs_human(self): ...

def test_pending_ci_waits_without_merging(self): ...merge not called

def test_merge_uses_the_checked_head(self): ...merge called with the gated head, never the PR's newer head

def test_closed_pr_needs_human(self): ...
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_devops.py' -v`
Expected: FAIL

- [ ] **Step 3: Implement `devops.py` and `run devops`**

`run devops` takes the same lock as `run implement`, builds `DevopsDeps` from the card's worktree and `GitHub`, and prints the status line.

- [ ] **Step 4: Run the tests to make sure they pass**

Run: `python3 -m unittest discover -s factory/tests -v`
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add factory/lib/factorykit/devops.py factory/bin/run factory/tests/test_devops.py
git commit -m "Add the scripted DevOps pass: sync, gate, and merge only the checked head"
```

---

### Task 9: The PM skill and how to start it

**Files:**
- Create: `factory/skills/pm/SKILL.md`, `factory/bin/pm` (executable)
- Create: symlinks `.claude/skills/pm` → `../../factory/skills/pm` and `.agents/skills/pm` → `../../factory/skills/pm`
- Modify: `AGENTS.md` (the "Software factory" section)
- Test: `factory/tests/test_pm.py`

**Interfaces:**
- Consumes: every `board` and `run` command from Tasks 5, 7, and 8, and their status lines.

`factory/bin/pm` reads role `pm` from config and `exec`s
`claude --model <model> --effort <effort> --settings factory/runtime/claude-pm.json "/pm run"` from the repo root.

`SKILL.md` (frontmatter `name: pm`, a description that triggers on `/pm` and on talking to the factory) must say:

- You are the factory's PM. You move cards only with `factory/bin/board` and start work only with `factory/bin/run`. You never write code, specs, reviews, or verifications, and you never call `gh` or `git push`.
- `/pm run`: run `factory/bin/board queue` and act on each line:

| Action | What you do |
|---|---|
| `start` | `board move <n> "In progress"`, then `run implement <n>` in the background |
| `resume` | `run implement <n> --resume` in the background |
| `feedback` | `board move <n> "In progress"`, then `run implement <n>` in the background |
| `refuse` | `board move <n> "Needs human"` with the note as the reason |
| `ready` | `board move <n> "Merging"` |
| `needs-human` | `board move <n> "Needs human"` with the loop's or the queue's reason |
| `babysit` | `run devops <n>` in the background |
| `done` | `board move <n> "Done"` |
| `running`, `blocked`, `hold`, `wait`, `skip` | nothing |

- When a background run exits, read its last line and act: `READY …` → the `ready` row; `NEEDS-HUMAN: …` → the `needs-human` row; `MERGED` → `done`; `RECHECK: …` or `FIX-ROUND: …` → `board move <n> "In progress"`, then `run implement <n>`; `WAITING: …` → nothing until the next check.
- Whenever any card is in Ready, Merging, or In progress without a running loop, keep one `factory/bin/board watch` running in the background. When it exits, run the queue again.
- Report one short line per transition, for example `#12: gate PASS → Reviewing (round 1)`.
- The owner talks to you here: answer status from `board summary` and `board queue`; pass feedback verbatim with `board feedback <n>` on stdin; tell the owner what waits on them: the Needs human cards and their reasons from `needs-human-<k>.md`. The owner never reviews a PR unless a card is in Needs human.
- Read only first lines of card files and the scripts' status lines, so your context lasts.
- Releases aren't available yet (step 5).

`AGENTS.md`: add a paragraph to "Software factory": the new flow is in pilot; start it with `factory/bin/pm`; it works from the project board and needs the factory account (see the spec); the owner moves cards to Ready; no issue gets the `factory` label any more.

- [ ] **Step 1: Write the failing tests**

```python
def test_pm_skill_is_linked_for_both_runtimes(self):
    for d in (".claude/skills/pm", ".agents/skills/pm"):
        self.assertEqual((config.REPO / d).resolve(), config.SKILLS / "pm")

def test_pm_skill_names_every_queue_action(self):
    text = (config.SKILLS / "pm" / "SKILL.md").read_text()
    for action in ("start", "resume", "feedback", "refuse", "ready", "needs-human", "babysit", "done"):
        self.assertIn(f"`{action}`", text)

def test_pm_settings_deny_direct_github(self):
    text = (config.RUNTIME / "claude-pm.json").read_text()
    self.assertIn("gh ", text); self.assertIn("git push", text)
```

- [ ] **Step 2: Run them to make sure they fail**

Run: `python3 -m unittest discover -s factory/tests -p 'test_pm.py' -v`
Expected: FAIL

- [ ] **Step 3: Write the skill, `factory/bin/pm`, the links, and the `AGENTS.md` paragraph**

- [ ] **Step 4: Run the full checks**

Run: `bash factory/checks.sh`
Expected: ends with `checks passed`

- [ ] **Step 5: Check that both tools find the skill**

Run `claude` in the repo and type `/pm`; it must appear in the skill list. Close the session.

- [ ] **Step 6: Commit**

```bash
git add factory/skills/pm factory/bin/pm .claude/skills/pm .agents/skills/pm AGENTS.md factory/tests/test_pm.py
git commit -m "Add the PM skill, factory/bin/pm, and links for Claude Code and Codex"
```

---

### Task 10: Live check against the board

Needs the owner setup above. No code changes unless a check fails; fix the cause in the task that owns it.

- [ ] **Step 1: Set up and check the factory**

Run: `factory/bin/board setup && factory/bin/board doctor`
Expected: every line `OK`, except `codex` not on `PATH` (no role uses it; note it).

- [ ] **Step 2: Check the queue on the real board**

Run: `factory/bin/board queue`
Expected: no lines for the gamelint cards (all in Backlog), and no traceback.

- [ ] **Step 3: Check the trust boundary with the owner**

Ask the owner to add `implementer:coder` to #2 and move it to Ready. Run `factory/bin/board queue`.
Expected: `start  2  Ready  implementer:coder`.
Then move #2 to Backlog and to Ready again as the factory account (`GH_CONFIG_DIR=~/.config/gh-factory gh project item-edit …`) and run the queue.
Expected: `skip  2  Ready  not moved to Ready by the owner`.
Ask the owner to move #2 back to Backlog.

- [ ] **Step 4: Run the full checks and commit any fixes**

Run: `bash factory/checks.sh`
Expected: `checks passed`
