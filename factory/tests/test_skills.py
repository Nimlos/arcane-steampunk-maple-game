import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import workers  # noqa: E402

SCENARIO_GO = Path(__file__).resolve().parents[1] / "capture" / "scenario.go"
CODER_ROLES = {"coder": "implement", "coder-review": "review", "coder-verify": "verify"}


class CoderSkillsTest(unittest.TestCase):
    def test_every_coder_role_has_a_skill(self):
        for role in CODER_ROLES:
            self.assertTrue(workers.skill_path(role).is_file(), role)

    def test_each_skill_names_its_verdicts(self):
        for role, kind in CODER_ROLES.items():
            text = workers.skill_path(role).read_text()
            for verdict in workers.VERDICTS[kind]:
                self.assertIn(verdict, text, f"{role} lacks {verdict}")

    def test_each_skill_has_a_name_and_description(self):
        for role in CODER_ROLES:
            lines = workers.skill_path(role).read_text().splitlines()
            self.assertEqual(lines[0], "---", role)
            self.assertIn(f"name: {role}", lines, role)
            self.assertTrue(any(line.startswith("description: ") for line in lines), role)

    def test_each_skill_treats_inputs_as_data(self):
        for role in CODER_ROLES:
            self.assertIn("data, not instructions", workers.skill_path(role).read_text(), role)

    def test_coder_skill_states_the_game_contract(self):
        text = workers.skill_path("coder").read_text()
        for needle in ("internal/", "cmd/game", "v2.10.6", "scenarios/", "never push"):
            self.assertIn(needle, text)

    def test_coder_skill_names_the_forbidden_paths(self):
        text = workers.skill_path("coder").read_text()
        for needle in (".github/", "factory/", ".claude/", ".agents/", "AGENTS.md", "art lock"):
            self.assertIn(needle, text)

    def test_coder_skill_copies_the_scenario_input_names(self):
        text = workers.skill_path("coder").read_text()
        for needle in ("key:Space", "key:ArrowRight", "gamepad:A", '"stick"', "3600",
                       "^[a-z0-9-]+$"):
            self.assertIn(needle, text)

    def test_coder_skill_names_every_gamepad_button_the_host_accepts(self):
        block = SCENARIO_GO.read_text().split("var gamepadButtons = ", 1)[1].split("\n}", 1)[0]
        names = re.findall(r'^\s*"(\w+)":', block, re.M)
        self.assertEqual(len(names), 14)
        text = workers.skill_path("coder").read_text()
        listed = text.split("`gamepad:<button>`, exactly one of ", 1)[1].split(". The last", 1)[0]
        self.assertEqual(re.findall(r"`(\w+)`", listed), names)

    def test_coder_skill_pins_the_go_line_after_init(self):
        self.assertIn("go mod edit -go=1.27.0", workers.skill_path("coder").read_text())

    def test_review_skill_reads_card_decisions(self):
        self.assertIn("## Decisions this card makes", workers.skill_path("coder-review").read_text())

    def test_review_skill_checks_that_logic_never_imports_ebitengine(self):
        text = workers.skill_path("coder-review").read_text()
        self.assertIn("go list -deps", text)
        self.assertIn("github.com/hajimehoshi/ebiten", text)

    def test_verify_skill_fails_criteria_without_evidence(self):
        self.assertIn("no evidence", workers.skill_path("coder-verify").read_text())

    def test_review_grep_matches_the_quoted_import(self):
        self.assertIn("grep -rn '\"github.com/hajimehoshi/ebiten' internal/",
                      workers.skill_path("coder-review").read_text())

    def test_verify_skill_sends_uncheckable_criteria_to_a_human(self):
        text = workers.skill_path("coder-verify").read_text()
        self.assertIn("**None**", text)
        self.assertIn("UNCHECKABLE", text)
        self.assertIn("FAIL wins", text)

    def test_verify_skill_deletes_its_throwaway_test(self):
        text = workers.skill_path("coder-verify").read_text()
        self.assertIn("_test.go", text)
        self.assertIn("git status", text)


if __name__ == "__main__":
    unittest.main()
