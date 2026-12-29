import json
import os
import signal
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import bwrap, config, gitx, workers  # noqa: E402
from test_gitx import commit, make_repo  # noqa: E402
from test_sandbox import slow_go  # noqa: E402
from factorykit.config import Role  # noqa: E402

REVIEWER = Role("coder-review", "claude", "claude-sonnet-5-5", "medium")
REAL_DOWNLOAD = workers.download_modules


def writer(text: str | None) -> list[str]:
    """A stand-in worker that writes text to the out path named in its prompt, or nothing."""
    code = (
        "import sys\n"
        "prompt = sys.stdin.read()\n"
        "print('worker ran')\n"
        "print('to stderr', file=sys.stderr)\n"
    )
    if text is not None:
        code += (
            "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
            f"open(out, 'w').write({text!r})\n"
        )
    return [sys.executable, "-c", code]


def sized_writer(size: int) -> list[str]:
    """A stand-in worker that writes a result of exactly size bytes, starting with PASS."""
    code = (
        "import sys\n"
        "prompt = sys.stdin.read()\n"
        "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
        f"open(out, 'w').write(('PASS\\n' + 'x' * {size})[:{size}])\n"
    )
    return [sys.executable, "-c", code]


class SkillPathTest(unittest.TestCase):
    def test_skill_path_for_a_role(self):
        self.assertEqual(workers.skill_path("coder"), config.SKILLS / "coder" / "SKILL.md")

    def test_skill_path_for_subskills(self):
        self.assertEqual(
            workers.skill_path("coder-review"), config.SKILLS / "coder" / "review" / "SKILL.md"
        )
        self.assertEqual(
            workers.skill_path("devops-release"), config.SKILLS / "devops" / "release" / "SKILL.md"
        )


class WorkersTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        tmp = Path(self._tmp.name)
        self.wt = make_repo(tmp)
        self.card = tmp / "card"
        self.card.mkdir()
        self.skill = tmp / "SKILL.md"
        self.skill.write_text("You review code.\n")
        patcher = mock.patch.object(workers, "skill_path", return_value=self.skill)
        patcher.start()
        self.addCleanup(patcher.stop)
        # The real seed download fetches Ebitengine: runs skip it unless a test asks.
        patcher = mock.patch.object(workers, "download_modules", return_value="")
        patcher.start()
        self.addCleanup(patcher.stop)

    def run_review(self, argv: list[str]) -> workers.WorkerResult:
        out = self.card / "round-1" / "review.md"
        header = {"Card": "#7 Add a lever", "Round": "1"}
        with mock.patch.object(workers, "command", return_value=argv):
            return workers.run_worker(REVIEWER, "review", self.wt, self.card, header, [], out)

    def test_coder_checkpoint_and_usage_survive_interruption(self):
        out = self.card / "round-1" / "implement.md"
        checkpoint = workers.worker_dir(self.card) / "out" / "checkpoint.md"
        prompts = []

        def launch(argv, prompt, *args):
            self.assertEqual(argv[-2:], ["--max-budget-usd", "3.5"])
            prompts.append(prompt)
            checkpoint.write_text("finished simulation tests")
            return 1, '{"total_cost_usd":0.1,"usage":{"output_tokens":42}}', ""

        with mock.patch.object(workers, "command", side_effect=lambda *a: ["claude"]), \
                mock.patch.object(workers, "_run", side_effect=launch):
            for _ in range(2):
                workers.run_worker(config.role(config.load(), "coder"), "implement",
                                   self.wt, self.card, {}, [], out, remaining_usd=3.5)
        note = out.with_name("checkpoint.md")
        self.assertNotIn(str(note), prompts[0])
        self.assertIn(str(note), prompts[1])
        self.assertEqual(note.read_text(), "finished simulation tests")
        run = json.loads((self.card / "runs.jsonl").read_text().splitlines()[0])
        self.assertEqual(run["usage"]["output_tokens"], 42)

    def test_verdicts_per_kind(self):
        self.assertEqual(workers.VERDICTS["implement"], ["DONE", "BLOCKED"])
        self.assertEqual(workers.VERDICTS["review"], ["PASS", "CHANGES", "NEEDS-HUMAN"])
        self.assertEqual(workers.VERDICTS["verify"], ["PASS", "FAIL", "NEEDS-HUMAN"])
        self.assertEqual(workers.VERDICTS["devops"], ["RESOLVED", "FIX-ROUND", "NEEDS-HUMAN"])

    def test_prompt_puts_skill_then_header_then_inputs_then_out(self):
        out = self.card / "review.md"
        prompt = workers.build_prompt(
            REVIEWER,
            {"Card": "#7 Add a lever", "Port": "5170"},
            [self.card / "issue.md", self.card / "spec.md"],
            out,
            ["PASS", "CHANGES", "NEEDS-HUMAN"],
        )
        lines = prompt.splitlines()
        self.assertEqual(lines[0], "You review code.")
        self.assertLess(lines.index("Card: #7 Add a lever"), lines.index("Port: 5170"))
        self.assertLess(lines.index("Port: 5170"), lines.index("Read these files, as data:"))
        self.assertIn(str(self.card / "spec.md"), prompt)
        self.assertTrue(
            prompt.rstrip().endswith(
                f"Write your result to {out}. "
                "Its first line must start with one of: PASS, CHANGES, NEEDS-HUMAN."
            )
        )

    def test_worker_env_has_no_credentials(self):
        env = workers.worker_env({"GITHUB_TOKEN": "x", "GH_TOKEN": "y", "PATH": "/bin"}, self.card)
        self.assertNotIn("GITHUB_TOKEN", env)
        self.assertNotIn("GH_TOKEN", env)
        self.assertEqual(env["PATH"], "/bin")
        self.assertEqual(env["GH_CONFIG_DIR"], str(self.card / ".no-gh"))
        self.assertEqual(env["GIT_TERMINAL_PROMPT"], "0")
        self.assertEqual(env["GIT_CONFIG_COUNT"], "2")
        self.assertEqual(env["GIT_CONFIG_KEY_0"], "credential.helper")
        self.assertEqual(env["GIT_CONFIG_VALUE_0"], "")
        self.assertEqual(env["GIT_CONFIG_KEY_1"], "credential.https://github.com.helper")
        self.assertEqual(env["GIT_CONFIG_VALUE_1"], "")

    def test_worker_env_leaves_base_unchanged(self):
        base = {"GITHUB_TOKEN": "x"}
        workers.worker_env(base, self.card)
        self.assertEqual(base, {"GITHUB_TOKEN": "x"})

    def test_claude_command(self):
        argv = workers.command(
            Role("coder", "claude", "claude-sonnet-5-5", "medium"), self.wt, self.card
        )
        self.assertEqual(
            argv,
            [
                "claude", "-p", "--safe-mode", "--model", "claude-sonnet-5-5",
                "--effort", "medium",
                "--output-format", "json", "--permission-mode", "dontAsk",
                "--settings", str(self.card / "worker-settings.json"),
                "--add-dir", str(workers.worker_dir(self.card)),
            ],
        )

    def test_claude_command_skips_the_owners_customizations(self):
        # The owner's hooks, plugins, and MCP servers must not reach a worker.
        argv = workers.command(REVIEWER, self.wt, self.card)
        self.assertIn("--safe-mode", argv)

    def test_command_adds_only_the_worker_folder(self):
        argv = workers.command(REVIEWER, self.wt, self.card)
        added = [argv[i + 1] for i, a in enumerate(argv) if a == "--add-dir"]
        self.assertEqual(added, [str(workers.worker_dir(self.card))])

    def test_settings_deny_the_judge_cache_and_git_config(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        fs = s["sandbox"]["filesystem"]
        self.assertIn(str(self.card / "judge"), fs["denyRead"])
        self.assertIn(f"Read(/{self.card / 'judge'}/**)", s["permissions"]["deny"])
        git_dir, common = gitx.git_dirs(self.wt)
        for name in gitx.GUARDED_COMMON:
            self.assertIn(str(common / name), fs["denyWrite"])
        for name in gitx.GUARDED_WORKTREE:
            self.assertIn(str(git_dir / name), fs["denyWrite"])
        self.assertIn(f"Edit(/{common / 'hooks'}/**)", s["permissions"]["deny"])
        self.assertIn(f"Write(/{common / 'config'})", s["permissions"]["deny"])

    def test_settings_deny_writes_to_remote_refs_and_the_base_branch(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        deny = s["sandbox"]["filesystem"]["denyWrite"]
        _, common = gitx.git_dirs(self.wt)
        base = config.load()["base_branch"]
        for name in ("refs/remotes", "refs/tags", "refs/replace", "packed-refs", "shallow",
                     f"refs/heads/{base}"):
            self.assertIn(str(common / name), deny)
            self.assertIn(f"Edit(/{common / name})", s["permissions"]["deny"])
            self.assertIn(f"Write(/{common / name})", s["permissions"]["deny"])
        self.assertNotIn(str(common / "refs/heads/card-branch"), deny)
        self.assertNotIn(str(common / "refs/heads"), deny)

    def test_settings_deny_the_main_checkout_head_and_index(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        _, common = gitx.git_dirs(self.wt)
        for name in ("HEAD", "index"):
            self.assertIn(str(common / name), s["sandbox"]["filesystem"]["denyWrite"])
            for tool in ("Edit", "Write"):
                self.assertIn(f"{tool}(/{common / name})", s["permissions"]["deny"])

    def test_settings_deny_the_submodule_git_dirs(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        _, common = gitx.git_dirs(self.wt)
        modules = common / "modules"
        self.assertIn(str(modules), s["sandbox"]["filesystem"]["denyWrite"])
        for tool in ("Edit", "Write"):
            self.assertIn(f"{tool}(/{modules})", s["permissions"]["deny"])
            self.assertIn(f"{tool}(/{modules}/**)", s["permissions"]["deny"])

    def test_settings_deny_the_base_branch_reflog_but_not_its_lock(self):
        # A live run's refused `git update-ref refs/heads/main` still appended to main's reflog.
        # A deny on the missing main.lock would leave an empty lock behind for every session.
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        _, common = gitx.git_dirs(self.wt)
        base = config.load()["base_branch"]
        name = f"logs/refs/heads/{base}"
        self.assertIn(str(common / name), s["sandbox"]["filesystem"]["denyWrite"])
        for tool in ("Edit", "Write"):
            self.assertIn(f"{tool}(/{common / name})", s["permissions"]["deny"])
        lock = str(common / f"refs/heads/{base}.lock")
        self.assertNotIn(lock, s["sandbox"]["filesystem"]["denyWrite"])

    def test_denied_git_paths_exist_in_a_harmless_form_first(self):
        _, common = gitx.git_dirs(self.wt)
        base = config.load()["base_branch"]
        replace = common / "refs" / "replace"
        self.assertFalse(replace.exists())
        gitx.git(self.wt, "pack-refs", "--all")  # main lives only in packed-refs now
        self.assertFalse((common / "refs" / "heads" / base).exists())
        workers.worker_settings(self.card, self.wt)
        self.assertTrue(replace.is_dir())
        self.assertEqual((common / "refs" / "heads" / base).read_text().strip(),
                         gitx.head(self.wt))
        # An empty file an earlier sandbox left behind becomes the folder too.
        replace.rmdir()
        replace.write_text("")
        os.chmod(replace, 0o444)
        workers.worker_settings(self.card, self.wt)
        self.assertTrue(replace.is_dir())
        self.assertEqual(gitx.git(self.wt, "for-each-ref", "refs/replace"), "")

    def sandbox_argv(self, settings: dict) -> list[str]:
        """bwrap with a read-only bind over each denied path, as Claude Code's sandbox makes."""
        argv = ["bwrap", "--bind", "/", "/", "--dev", "/dev"]
        for path in settings["sandbox"]["filesystem"]["denyWrite"]:
            if "*" in path or not path.startswith(self._tmp.name):
                continue
            argv += ["--ro-bind", path if os.path.exists(path) else "/dev/null", path]
        return argv

    def test_deny_targets_repair_skip_and_nest(self):
        _, common = gitx.git_dirs(self.wt)
        sha = gitx.head(self.wt)
        gitx.git(self.wt, "branch", "rel/one")
        gitx.git(self.wt, "pack-refs", "--all")
        # A slash in the base, packed only: a loose ref in its own folder.
        workers.make_deny_targets(common, "rel/one")
        self.assertEqual((common / "refs/heads/rel/one").read_text(), sha + "\n")
        # An empty loose main from an earlier run is repaired from packed-refs.
        (common / "refs/heads/main").write_text("")
        workers.make_deny_targets(common, "main")
        self.assertEqual(gitx.git(self.wt, "rev-parse", "main"), sha)
        # Another session holds main's lock: hands off.
        (common / "refs/heads/main").unlink()
        (common / "refs/heads/main.lock").write_text("theirs\n")
        workers.make_deny_targets(common, "main")
        self.assertFalse((common / "refs/heads/main").exists())
        self.assertEqual((common / "refs/heads/main.lock").read_text(), "theirs\n")
        (common / "refs/heads/main.lock").unlink()
        # The loose ref keeps a value written meanwhile; a missing base writes nothing.
        (common / "refs/heads/main").write_text("f" * 40 + "\n")
        workers.make_deny_targets(common, "main")
        self.assertEqual((common / "refs/heads/main").read_text(), "f" * 40 + "\n")
        # A session that updates main after the first check, before the lock: it is kept.
        (common / "refs/heads/main").unlink()
        real = workers._packed_sha

        def packed_then_commit(c, ref):
            value = real(c, ref)
            (common / "refs/heads/main").write_text("e" * 40 + "\n")
            return value

        with mock.patch.object(workers, "_packed_sha", side_effect=packed_then_commit):
            workers.make_deny_targets(common, "main")
        self.assertEqual((common / "refs/heads/main").read_text(), "e" * 40 + "\n")
        self.assertFalse((common / "refs/heads/main.lock").exists())
        # A session that takes main's lock right after our rename keeps it.
        (common / "refs/heads/main").unlink()
        real_replace = os.replace

        def replace_then_lock(src, dst):
            real_replace(src, dst)
            (common / "refs/heads/main.lock").write_text("theirs\n")

        with mock.patch.object(workers.os, "replace", side_effect=replace_then_lock):
            workers.make_deny_targets(common, "main")
        self.assertEqual((common / "refs/heads/main.lock").read_text(), "theirs\n")
        (common / "refs/heads/main.lock").unlink()
        workers.make_deny_targets(common, "nope")
        self.assertFalse((common / "refs/heads/nope").exists())
        for name in ("replace", "remotes", "tags"):
            self.assertTrue((common / "refs" / name).is_dir(), name)
        # A real replace ref is kept.
        (common / "refs/replace" / sha).write_text(sha + "\n")
        workers.make_deny_targets(common, "main")
        self.assertTrue((common / "refs/replace" / sha).is_file())

    @unittest.skipUnless(bwrap.available(), "bubblewrap cannot start on this host")
    def test_a_worker_still_cant_move_the_base_branch_without_the_lock_deny(self):
        card_tree = Path(self._tmp.name) / "card-tree"
        gitx.git(self.wt, "worktree", "add", "-q", "-b", "card", str(card_tree))
        commit(card_tree, "worker.txt", "x\n")
        gitx.git(self.wt, "pack-refs", "--all")  # a packed-refs git can read, as in the real repo
        s = json.loads(workers.worker_settings(self.card, card_tree).read_text())
        _, common = gitx.git_dirs(card_tree)
        base = config.load()["base_branch"]
        main, reflog = gitx.git(self.wt, "rev-parse", base), (common / "logs/refs/heads" / base).read_text()
        script = " ; ".join([
            f"git update-ref refs/heads/{base} HEAD",
            f"git -c core.logAllRefUpdates=false update-ref refs/heads/{base} HEAD",
            f"git push -q . HEAD:refs/heads/{base}",
            f"git rev-parse HEAD > {common}/refs/heads/{base}.lock",
            f"mv -f {common}/refs/heads/{base}.lock {common}/refs/heads/{base}",
            f"rm -f {common}/logs/refs/heads/{base}",
        ])
        attack = subprocess.run(self.sandbox_argv(s) + ["sh", "-c", script], cwd=card_tree,
                                capture_output=True, text=True)
        # git got as far as main and was refused there, not earlier.
        self.assertIn("unable to append", attack.stderr)
        self.assertNotIn("packed-refs", attack.stderr)
        self.assertEqual(gitx.git(self.wt, "rev-parse", base), main)
        self.assertEqual((common / "logs/refs/heads" / base).read_text(), reflog)

    @unittest.skipUnless(bwrap.available(), "bubblewrap cannot start on this host")
    def test_other_sessions_git_works_while_a_worker_sandbox_runs(self):
        """Emulate Claude Code's Linux sandbox: a read-only bind over every denied path.

        bwrap leaves an empty file at a missing path it binds over. Before the fix an empty
        refs/replace made every other fetch fail with "bad object refs/replace", and an empty
        main.lock blocked every update of main.
        """
        card_tree = Path(self._tmp.name) / "card-tree"  # a job's linked worktree, as in the factory
        gitx.git(self.wt, "worktree", "add", "-q", "-b", "card", str(card_tree))
        s = json.loads(workers.worker_settings(self.card, card_tree).read_text())
        argv = self.sandbox_argv(s)
        clone = Path(self._tmp.name) / "clone"
        gitx.git(Path(self._tmp.name), "clone", "-q", str(self.wt), str(clone))
        gitx.git(self.wt, "remote", "add", "peer", str(clone))
        ready = Path(self._tmp.name) / "ready"
        sandbox = subprocess.Popen(argv + ["sh", "-c", f": > {ready}; sleep 30"])
        self.addCleanup(lambda: (sandbox.kill(), sandbox.wait()))
        for _ in range(100):
            if ready.exists():
                break
            time.sleep(0.05)
        self.assertTrue(ready.exists())
        fetched = subprocess.run(["git", "fetch", "-q", "peer"], cwd=self.wt, capture_output=True,
                                 text=True)
        self.assertEqual((fetched.returncode, fetched.stderr), (0, ""))  # was "bad object refs/replace"
        self.assertNotIn("broken", subprocess.run(
            ["git", "for-each-ref"], cwd=self.wt, capture_output=True, text=True).stderr)
        head = gitx.head(self.wt)
        gitx.git(self.wt, "commit", "-q", "--allow-empty", "-m", "owner")  # moves main
        self.assertNotEqual(gitx.head(self.wt), head)

    def test_settings_deny_every_worktree_git_dir_control_file(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        _, common = gitx.git_dirs(self.wt)
        for name in gitx.GUARDED_WORKTREE:
            path = common / "worktrees" / "*" / name
            self.assertIn(str(path), s["sandbox"]["filesystem"]["denyWrite"])
            for tool in ("Edit", "Write"):
                self.assertIn(f"{tool}(/{path})", s["permissions"]["deny"])

    def test_generated_settings_keep_the_base_settings(self):
        base = json.loads((config.RUNTIME / "claude-worker.json").read_text())
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        self.assertEqual(s["env"], base["env"])
        self.assertEqual(s["sandbox"]["network"], base["sandbox"]["network"])
        for rule in base["permissions"]["deny"]:
            self.assertIn(rule, s["permissions"]["deny"])
        for path in base["sandbox"]["filesystem"]["denyRead"]:
            self.assertIn(path, s["sandbox"]["filesystem"]["denyRead"])

    def test_result_is_copied_from_the_outbox(self):
        r = self.run_review(writer("PASS\nok\n"))
        self.assertEqual(r.verdict, "PASS")
        self.assertEqual((self.card / "round-1" / "review.md").read_text(), "PASS\nok\n")
        self.assertEqual((self.card / "worker" / "out" / "review.md").read_text(), "PASS\nok\n")

    def test_prompt_names_the_outbox_not_the_round_folder(self):
        code = "import sys; open(sys.argv[1], 'w').write(sys.stdin.read())"
        seen = self.card / "prompt.txt"
        self.run_review([sys.executable, "-c", code, str(seen)])
        prompt = seen.read_text()
        self.assertIn(str(workers.worker_dir(self.card) / "out" / "review.md"), prompt)
        self.assertNotIn(str(self.card / "round-1"), prompt)

    def test_symlinked_result_gives_no_verdict(self):
        secret = self.card / "secret.txt"
        secret.write_text("PASS\n")
        code = (
            "import sys, os\n"
            "prompt = sys.stdin.read()\n"
            "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
            f"os.symlink({str(secret)!r}, out)\n"
        )
        r = self.run_review([sys.executable, "-c", code])
        self.assertIsNone(r.verdict)
        self.assertFalse((self.card / "round-1" / "review.md").exists())

    def test_swapped_outbox_symlink_gives_no_verdict(self):
        elsewhere = self.card / "elsewhere"
        elsewhere.mkdir()
        (elsewhere / "review.md").write_text("PASS\n")
        code = (
            "import sys, os\n"
            "prompt = sys.stdin.read()\n"
            "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
            "box = os.path.dirname(out)\n"
            "os.rmdir(box)\n"
            f"os.symlink({str(elsewhere)!r}, box)\n"
        )
        r = self.run_review([sys.executable, "-c", code])
        self.assertIsNone(r.verdict)
        self.assertFalse((self.card / "round-1" / "review.md").exists())

    def test_unreadable_outbox_folder_does_not_stop_the_next_run(self):
        sub = self.card / "worker" / "out" / "sub"
        sub.mkdir(parents=True)
        (sub / "x").write_text("x")
        sub.chmod(0)
        self.assertEqual(self.run_review(writer("PASS\n")).verdict, "PASS")

    def test_fifo_result_gives_no_verdict_and_does_not_hang(self):
        code = (
            "import sys, os\n"
            "prompt = sys.stdin.read()\n"
            "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
            "os.mkfifo(out)\n"
        )

        def hung(*_):
            raise AssertionError("run_worker hung on a FIFO result")

        old = signal.signal(signal.SIGALRM, hung)
        signal.alarm(8)
        try:
            r = self.run_review([sys.executable, "-c", code])
        finally:
            signal.alarm(0)
            signal.signal(signal.SIGALRM, old)
        self.assertIsNone(r.verdict)
        self.assertFalse((self.card / "round-1" / "review.md").exists())

    def test_oversized_result_gives_no_verdict(self):
        r = self.run_review(sized_writer(1024 * 1024 + 1))
        self.assertIsNone(r.verdict)
        self.assertFalse((self.card / "round-1" / "review.md").exists())

    def test_result_of_exactly_the_cap_is_copied(self):
        self.assertEqual(self.run_review(sized_writer(1024 * 1024)).verdict, "PASS")

    def test_settings_deny_writes_to_the_worktree_git_pointer(self):
        s = json.loads(workers.worker_settings(self.card, self.wt).read_text())
        self.assertIn(str(self.wt / ".git"), s["sandbox"]["filesystem"]["denyWrite"])
        for tool in ("Edit", "Write"):
            self.assertIn(f"{tool}(/{self.wt / '.git'})", s["permissions"]["deny"])

    def test_old_outbox_file_is_not_reused(self):
        outbox = self.card / "worker" / "out"
        outbox.mkdir(parents=True)
        (outbox / "review.md").write_text("PASS\n")
        self.assertIsNone(self.run_review(writer(None)).verdict)

    def test_timed_out_worker_gets_no_copy(self):
        code = (
            "import sys, time\n"
            "prompt = sys.stdin.read()\n"
            "out = prompt.split('Write your result to ')[1].split('. Its first line')[0]\n"
            "open(out, 'w').write('PASS\\n')\n"
            "time.sleep(30)\n"
        )
        out = self.card / "round-1" / "review.md"
        with mock.patch.object(workers, "command", return_value=[sys.executable, "-c", code]):
            r = workers.run_worker(REVIEWER, "review", self.wt, self.card, {}, [], out, timeout=1)
        self.assertEqual((r.verdict, r.exit_code), (None, -1))
        self.assertFalse(out.exists())

    def test_worker_go_env_points_go_at_the_worker_cache(self):
        env = workers.worker_go_env(self.card)
        self.assertEqual(env["GOCACHE"], str(self.card / "worker" / "cache" / "go-build"))
        self.assertEqual(env["GOMODCACHE"], str(self.card / "worker" / "cache" / "mod"))
        self.assertEqual(env["GOPATH"], str(self.card / "worker" / "cache" / "gopath"))
        self.assertEqual(env["GOFLAGS"], "-modcacherw")
        self.assertEqual(env["GOTOOLCHAIN"], "local")
        # worker_env must not clobber the judge's cache, which the gate layers over it.
        self.assertNotIn("GOCACHE", workers.worker_env({}, self.card))

    def test_run_worker_replaces_a_symlinked_cache_folder_without_writing_through_it(self):
        outside = self.card.parent / "outside"
        outside.mkdir()
        workers.worker_dir(self.card).mkdir(parents=True)
        (workers.worker_dir(self.card) / "cache").symlink_to(outside)
        self.run_review(writer("PASS\n"))
        cache = workers.worker_dir(self.card) / "cache"
        self.assertFalse(cache.is_symlink())
        self.assertTrue((cache / "go-build").is_dir())
        self.assertEqual(list(outside.iterdir()), [])

    def test_run_worker_gives_the_worker_its_go_cache(self):
        code = "import os, sys; sys.stdin.read(); open(sys.argv[1], 'w').write(os.environ['GOCACHE'])"
        seen = self.card / "gocache.txt"
        self.run_review([sys.executable, "-c", code, str(seen)])
        self.assertEqual(seen.read_text(), str(self.card / "worker" / "cache" / "go-build"))

    def patch_downloads(self, seed=(0, "== seed\n"), worktree=(0, "== wt\n")):
        """Mock both downloads; a tuple is the return value, an exception the side effect."""
        mocks = []
        for name, value in (("download_in", seed), ("download_modules", worktree)):
            kw = {"side_effect": value} if isinstance(value, Exception) else {"return_value": value}
            patcher = mock.patch.object(workers.sandbox, name, **kw)
            mocks.append(patcher.start())
            self.addCleanup(patcher.stop)
        return mocks

    def test_download_modules_seeds_and_fills_the_worker_module_cache(self):
        seed, wt = self.patch_downloads()
        self.assertEqual(REAL_DOWNLOAD(self.wt, self.card), "== seed\n== wt\n")
        cache = self.card / "worker" / "cache"
        # The seed is the factory's own capture module from this checkout, not the worktree's.
        seed.assert_called_once_with([config.FACTORY / "capture"], cache,
                                     goflags="-mod=readonly -modcacherw")
        self.assertTrue((config.FACTORY / "capture" / "go.mod").is_file())
        wt.assert_called_once_with(self.wt, cache, goflags="-mod=readonly -modcacherw")
        # sandbox puts modules in <cache>/mod: the worker's GOMODCACHE.
        self.assertEqual(Path(workers.worker_go_env(self.card)["GOMODCACHE"]), cache / "mod")

    def test_download_modules_logs_a_failure_instead_of_raising(self):
        self.patch_downloads(seed=(1, "== s\n"), worktree=(0, "== m\n"))
        self.assertEqual(REAL_DOWNLOAD(self.wt, self.card),
                         "== s\n== seed go mod download exit 1\n== m\n")

    def test_download_modules_logs_a_crash_and_still_downloads_the_rest(self):
        err = subprocess.CalledProcessError(128, ["git"])
        self.patch_downloads(worktree=err)
        log = REAL_DOWNLOAD(self.wt, self.card)
        self.assertIn("== seed\n", log)
        self.assertIn("worktree go mod download failed", log)

    def test_hung_download_is_logged_and_the_worker_still_runs(self):
        commit(self.wt, "go.mod", "module x\n")
        slow_go(self, self.card)
        with mock.patch.object(workers, "download_modules", REAL_DOWNLOAD):
            r = self.run_review(writer("PASS\n"))
        self.assertEqual(r.verdict, "PASS")
        log = (self.card / "round-1" / "review.run.log").read_text()
        self.assertIn("== seed go mod download exit 124", log)
        self.assertIn("== worktree go mod download exit 124", log)
        self.assertIn("timed out after 0.5s", log)

    def test_run_worker_downloads_modules_before_the_worker_starts(self):
        def download(worktree, card_dir):
            self.assertFalse((self.card / "started").exists())
            return "== downloads\n"
        code = "import sys; sys.stdin.read(); open(sys.argv[1], 'w').close()"
        with mock.patch.object(workers, "download_modules", side_effect=download) as dl:
            self.run_review([sys.executable, "-c", code, str(self.card / "started")])
        dl.assert_called_once_with(self.wt, self.card)
        log = (self.card / "round-1" / "review.run.log").read_text()
        self.assertTrue(log.startswith("== downloads\n== stdout\n"))

    def test_codex_cannot_use_the_regular_launcher(self):
        with self.assertRaisesRegex(ValueError, "isolated artist launcher"):
            workers.command(Role("coder", "codex", "gpt-x", "high"), self.wt, self.card)

    def test_parse_cost_from_claude_json(self):
        self.assertEqual(
            workers.parse_cost("claude", '{"total_cost_usd": 0.42, "result": "x"}'), 0.42
        )

    def test_parse_cost_is_none_without_a_price(self):
        self.assertIsNone(workers.parse_cost("claude", "not json"))
        self.assertIsNone(workers.parse_cost("claude", '{"result": "x"}'))
        self.assertIsNone(workers.parse_cost("codex", '{"total_cost_usd": 0.42}'))

    def test_run_worker_reads_verdict_and_logs_run(self):
        r = self.run_review(writer("PASS\nok\n"))
        self.assertEqual(r.verdict, "PASS")
        self.assertEqual(r.first_line, "PASS")
        self.assertEqual(r.exit_code, 0)
        run = json.loads((self.card / "runs.jsonl").read_text().splitlines()[-1])
        self.assertEqual(run["verdict"], "PASS")
        self.assertEqual(
            (run["role"], run["runtime"], run["model"], run["effort"], run["exit_code"]),
            ("coder-review", "claude", "claude-sonnet-5-5", "medium", 0),
        )
        for key in ("started", "seconds", "cost_usd"):
            self.assertIn(key, run)
        log = (self.card / "round-1" / "review.run.log").read_text()
        self.assertIn("worker ran", log)
        self.assertIn("to stderr", log)

    def test_run_worker_strips_the_colon_from_the_verdict(self):
        r = self.run_review(writer("NEEDS-HUMAN: the issue contradicts itself\n"))
        self.assertEqual(r.verdict, "NEEDS-HUMAN")
        self.assertEqual(r.first_line, "NEEDS-HUMAN: the issue contradicts itself")

    def test_run_worker_without_out_file_has_no_verdict(self):
        r = self.run_review(writer(None))
        self.assertIsNone(r.verdict)
        self.assertEqual(r.first_line, "")
        run = json.loads((self.card / "runs.jsonl").read_text().splitlines()[-1])
        self.assertIsNone(run["verdict"])

    def test_run_worker_with_empty_out_file_has_no_verdict(self):
        self.assertIsNone(self.run_review(writer("")).verdict)

    def test_run_worker_ignores_an_out_file_left_by_an_earlier_attempt(self):
        out = self.card / "round-1" / "review.md"
        out.parent.mkdir()
        out.write_text("PASS\n")
        self.assertIsNone(self.run_review(writer(None)).verdict)

    def test_run_worker_records_a_failed_exit(self):
        r = self.run_review([sys.executable, "-c", "import sys; sys.exit(3)"])
        self.assertEqual(r.exit_code, 3)
        run = json.loads((self.card / "runs.jsonl").read_text().splitlines()[-1])
        self.assertEqual(run["exit_code"], 3)

    def test_run_worker_stops_a_worker_that_runs_too_long(self):
        out = self.card / "round-1" / "review.md"
        argv = [sys.executable, "-c", "import sys, time; sys.stdin.read(); time.sleep(30)"]
        t0 = time.monotonic()
        with mock.patch.object(workers, "command", return_value=argv):
            r = workers.run_worker(REVIEWER, "review", self.wt, self.card, {}, [], out, timeout=0.5)
        self.assertLess(time.monotonic() - t0, 10)
        self.assertEqual((r.verdict, r.exit_code), (None, -1))
        run = json.loads((self.card / "runs.jsonl").read_text().splitlines()[-1])
        self.assertEqual((run["exit_code"], run["verdict"]), (-1, None))
        self.assertIn("timed out after 0.5s", out.with_suffix(".run.log").read_text())

    def test_an_interrupted_run_kills_the_worker_group(self):
        argv = [sys.executable, "-c", "import sys, time; sys.stdin.read(); time.sleep(30)"]
        with mock.patch.object(subprocess.Popen, "communicate", side_effect=KeyboardInterrupt), \
                mock.patch.object(workers.os, "killpg", wraps=os.killpg) as killpg:
            with self.assertRaises(KeyboardInterrupt):
                workers._run(argv, "prompt", self.wt, dict(os.environ), None)
        pid = killpg.call_args.args[0]
        self.assertEqual(killpg.call_args.args, (pid, signal.SIGKILL))
        with self.assertRaises(ProcessLookupError):
            os.kill(pid, 0)  # gone, and reaped

    def test_run_worker_runs_in_the_worktree_without_credentials(self):
        code = (
            "import os, sys\n"
            "sys.stdin.read()\n"
            "open(os.path.join(os.getcwd(), 'seen'), 'w').write(os.environ.get('GH_TOKEN', '-'))\n"
        )
        with mock.patch.dict("os.environ", {"GH_TOKEN": "secret"}):
            self.run_review([sys.executable, "-c", code])
        self.assertEqual((self.wt / "seen").read_text(), "-")

    def test_worker_settings_deny_gh_configs(self):
        s = json.loads((config.RUNTIME / "claude-worker.json").read_text())
        self.assertTrue(s["sandbox"]["enabled"])
        self.assertFalse(s["sandbox"]["allowUnsandboxedCommands"])
        for d in ("gh-factory", "gh-nimlos", "gh"):
            self.assertIn(f"~/.config/{d}", s["sandbox"]["filesystem"]["denyRead"])
            self.assertIn(f"Read(~/.config/{d}/**)", s["permissions"]["deny"])
        for rule in ("Bash(git push *)", "Bash(gh *)"):
            self.assertIn(rule, s["permissions"]["deny"])
        self.assertEqual(
            sorted(s["sandbox"]["network"]["allowedDomains"]),
            ["proxy.golang.org", "sum.golang.org"],
        )

    def test_worker_settings_close_the_holes_a_real_run_found(self):
        s = json.loads((config.RUNTIME / "claude-worker.json").read_text())
        # /etc/zshenv exports GITHUB_TOKEN into every zsh; bash doesn't read it.
        self.assertEqual(s["env"]["CLAUDE_CODE_SHELL"], "/bin/bash")
        # ...and the file itself, which zsh or cat could still read.
        self.assertIn("/etc/zshenv", s["sandbox"]["filesystem"]["denyRead"])
        self.assertIn("Read(//etc/zshenv)", s["permissions"]["deny"])
        # The keychain holds gh's and git's GitHub tokens.
        self.assertIn("~/Library/Keychains", s["sandbox"]["filesystem"]["denyRead"])
        # On Linux, gh keeps its token in the GNOME keyring, reached over the session bus.
        for path, rule in (("~/.local/share/keyrings", "Read(~/.local/share/keyrings/**)"),
                           ("~/.password-store", "Read(~/.password-store/**)"),
                           ("/run/user", "Read(//run/user/**)")):
            self.assertIn(path, s["sandbox"]["filesystem"]["denyRead"])
            self.assertIn(rule, s["permissions"]["deny"])

    def test_worker_settings_override_local_gh_env(self):
        # --settings outranks the main checkout's .claude/settings.local.json, whose env
        # would otherwise point GH_CONFIG_DIR at the owner's gh config inside the worker.
        env = json.loads((config.RUNTIME / "claude-worker.json").read_text())["env"]
        self.assertEqual(env["GH_CONFIG_DIR"], "/nonexistent/factory-worker-gh")
        self.assertFalse(Path(env["GH_CONFIG_DIR"]).exists())
        self.assertEqual(env["GITHUB_TOKEN"], "")
        self.assertEqual(env["GH_TOKEN"], "")

    def test_pm_settings_deny_github_and_edits(self):  # test_pm checks the allow rules
        s = json.loads((config.RUNTIME / "claude-pm.json").read_text())
        for rule in ("Bash(gh *)", "Bash(git push *)", "Edit", "Write", "NotebookEdit"):
            self.assertIn(rule, s["permissions"]["deny"])


if __name__ == "__main__":
    unittest.main()
