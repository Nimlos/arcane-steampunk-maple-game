import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import questions, workers  # noqa: E402

ASK = """BLOCKED: needs a YAML module

## Questions for the owner
1. **Can the game use a YAML library?**
   - **A (recommended):** Yes.
   - **B:** No.

## Changes
None.
"""
ADD = """
## Add to the card
```markdown
## Decisions this card makes
- Add example.com/yaml v1.0.0.
```

## Checks
Not run.
"""


def compose(report="", status="In progress", path="round-1/implement.md"):
    return questions.compose(2, "needs a YAML module", status, report, path)


class SectionTest(unittest.TestCase):
    def test_a_section_ends_at_the_next_heading(self):
        self.assertTrue(questions.section(ASK, questions.ASK).endswith("**B:** No."))

    def test_a_heading_inside_a_code_fence_does_not_end_it(self):
        text = questions.section(ASK + ADD, questions.ADD)
        self.assertIn("## Decisions this card makes\n- Add example.com/yaml v1.0.0.\n```", text)
        self.assertNotIn("Not run.", text)

    def test_a_heading_inside_a_code_fence_does_not_start_one(self):
        self.assertEqual(questions.section(f"```\n{questions.ASK}\nfake\n```\n", questions.ASK), "")

    def test_a_missing_section_is_empty(self):
        self.assertEqual(questions.section("BLOCKED: x\n", questions.ASK), "")


class ComposeTest(unittest.TestCase):
    def test_the_reason_is_the_first_line(self):
        self.assertEqual(compose(ASK).splitlines()[0], "needs a YAML module")

    def test_questions_are_answered_through_the_pm(self):
        text = compose(ASK)
        self.assertIn("Can the game use a YAML library?", text)
        self.assertNotIn("None.", text)
        self.assertIn("Tell the PM", text)
        self.assertIn("#2:", text)

    def test_a_decision_is_answered_on_the_card(self):
        text = compose(ASK + ADD)
        self.assertIn("- Add example.com/yaml v1.0.0.", text)
        self.assertIn("**Ready**", text)
        self.assertNotIn("Tell the PM", text)

    def test_a_failed_review_shows_its_findings(self):
        text = compose("CHANGES\n\n## Findings\n1. sim.go:3 wrong sign\n", path="round-3/review.md")
        self.assertIn("1. sim.go:3 wrong sign", text)
        self.assertIn("factory/jobs/2/round-3/review.md", text)

    def test_a_report_without_questions_says_so_and_where_it_is(self):
        text = compose("BLOCKED: x\n")
        self.assertIn("didn't give a question", text)
        self.assertIn("factory/jobs/2/round-1/implement.md", text)

    def test_a_card_refused_from_ready_goes_back_to_ready(self):
        text = questions.compose(2, "the issue is closed", "Ready")
        self.assertIn("move it to **Ready** again", text)
        self.assertNotIn("Tell the PM", text)

    def test_worker_text_cannot_mention_anyone(self):
        text = compose(ASK.replace("a YAML library", "@someone and x@v1"))
        self.assertNotIn("@someone", text)
        self.assertIn("x@v1", text)

    def test_long_worker_text_is_cut(self):
        text = compose(ASK.replace("a YAML library", "x" * 20000))
        self.assertLess(len(text), 8000)
        self.assertIn("factory/jobs/2/round-1/implement.md", text)


class SkillsTest(unittest.TestCase):
    def test_every_worker_that_can_stop_a_card_asks_questions(self):
        for role in ("coder", "coder-review", "coder-verify"):
            text = workers.skill_path(role).read_text()
            self.assertIn(questions.ASK, text, role)

    def test_the_workers_that_ask_for_decisions_write_the_text_to_add(self):
        for role in ("coder", "coder-review"):
            self.assertIn(questions.ADD, workers.skill_path(role).read_text(), role)

    def test_the_pm_shows_the_questions(self):
        self.assertIn("the whole of its latest `factory/jobs/<n>/needs-human-<k>.md`",
                      " ".join(workers.skill_path("pm").read_text().split()))


if __name__ == "__main__":
    unittest.main()
