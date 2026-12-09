import os
import subprocess
import tempfile
import unittest
from pathlib import Path

CHECKS = Path(__file__).resolve().parents[1] / "checks.sh"
GOFMT_FAIL = "gofmt: these files need formatting"
FORMATTED = "package main\n\nfunc main() {}\n"
UNFORMATTED = "package main\nfunc  main( ) {  }\n"


class GofmtStepTest(unittest.TestCase):
    """checks.sh formats only the Go files git lists, module by module.

    Each test runs the real script in a scratch repo with a root module. The script stops
    after the Go modules (the scratch repo has no art runner), so only the Go output counts.
    """

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.repo = Path(tmp.name)
        subprocess.run(["git", "init", "-q", str(self.repo)], check=True)
        self.write(".gitignore", ".worktrees/\n")
        self.write("go.mod", "module scratch\n\ngo 1.27.0\n")
        self.write("main.go", FORMATTED)

    def write(self, rel: str, text: str) -> None:
        path = self.repo / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)

    def run_checks(self) -> str:
        subprocess.run(["git", "add", "-A"], cwd=self.repo, check=True)
        done = subprocess.run(["bash", str(CHECKS)], cwd=self.repo, env=os.environ,
                              text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        return done.stdout

    def test_an_ignored_unformatted_file_is_not_read(self):
        self.write(".worktrees/card/bad.go", UNFORMATTED)
        out = self.run_checks()
        self.assertNotIn(GOFMT_FAIL, out)
        self.assertNotIn("bad.go", out)

    def test_a_tracked_unformatted_file_fails(self):
        self.write("internal/sim/bad.go", UNFORMATTED.replace("main", "sim", 1))
        out = self.run_checks()
        self.assertIn(GOFMT_FAIL, out)
        self.assertIn("internal/sim/bad.go", out)

    def test_a_nested_module_is_checked_on_its_own(self):
        self.write("sub/go.mod", "module sub\n\ngo 1.27.0\n")
        self.write("sub/bad.go", UNFORMATTED)
        out = self.run_checks()
        root, _, nested = out.partition("== sub")
        self.assertNotIn(GOFMT_FAIL, root)
        self.assertIn(GOFMT_FAIL, nested)
        self.assertIn("sub/bad.go", nested)


if __name__ == "__main__":
    unittest.main()
