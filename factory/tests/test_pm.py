import json
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config  # noqa: E402


class PmTest(unittest.TestCase):
    def test_pm_skill_is_linked_for_both_runtimes(self):
        for d in (".claude/skills/pm", ".agents/skills/pm"):
            self.assertEqual((config.REPO / d).resolve(), config.SKILLS / "pm")

    def test_pm_skill_names_every_queue_action(self):
        text = (config.SKILLS / "pm" / "SKILL.md").read_text()
        for action in ("start", "resume", "feedback", "refuse", "ready", "needs-human",
                       "babysit", "done"):
            self.assertIn(f"`{action}`", text)

    def test_pm_skill_says_where_the_loops_reason_is(self):
        text = (config.SKILLS / "pm" / "SKILL.md").read_text()
        self.assertIn("loop.json", text)

    def test_pm_skill_has_frontmatter(self):
        text = (config.SKILLS / "pm" / "SKILL.md").read_text()
        self.assertTrue(text.startswith("---\nname: pm\ndescription: "))

    def test_pm_settings_deny_direct_github(self):
        text = (config.RUNTIME / "claude-pm.json").read_text()
        self.assertIn("gh ", text)
        self.assertIn("git push", text)

    def test_pm_settings_allow_only_status_and_feedback(self):
        allow = json.loads((config.RUNTIME / "claude-pm.json").read_text())["permissions"]["allow"]
        self.assertEqual(sorted(allow), [
            "Bash(factory/bin/board feedback *)", "Bash(factory/bin/board queue)",
            "Bash(factory/bin/board summary *)", "Bash(factory/bin/board summary)",
        ])

    def test_pm_launches_claude_from_the_repo_root_with_the_roles_model(self):
        role = config.role(config.load(), "pm")
        with tempfile.TemporaryDirectory() as d:
            fake = Path(d) / "claude"
            fake.write_text('#!/bin/sh\necho "cwd=$(pwd -P)"\necho "args=$*"\n')
            fake.chmod(0o755)
            env = dict(os.environ, PATH=f"{d}:{os.environ['PATH']}")
            out = subprocess.run([str(config.FACTORY / "bin" / "pm"), "--chat"], cwd=d, env=env,
                                 capture_output=True, text=True, check=True).stdout
        self.assertIn(f"cwd={config.REPO.resolve()}", out)
        self.assertIn(f"args=--model {role.model} --effort {role.effort} "
                      f"--settings factory/runtime/claude-pm.json /pm chat", out)


if __name__ == "__main__":
    unittest.main()
