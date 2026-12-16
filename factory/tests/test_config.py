import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "lib"))

from factorykit import config  # noqa: E402


class ConfigTest(unittest.TestCase):
    def test_role_resolves_tier_to_model(self):
        r = config.role(config.load(), "coder")
        self.assertEqual((r.runtime, r.model, r.effort), ("claude", "claude-sonnet-5-5", "medium"))

    def test_role_on_runtime_without_model_names_the_gap(self):
        cfg = config.load()
        cfg["roles"]["coder"]["runtime"] = "codex"
        cfg["tiers"]["codex"]["medium"] = None
        with self.assertRaisesRegex(config.ConfigError, "tiers.codex.medium"):
            config.role(cfg, "coder")

    def test_unknown_role_is_refused(self):
        with self.assertRaisesRegex(config.ConfigError, "no role 'painter'"):
            config.role(config.load(), "painter")

    def test_effort_outside_low_medium_high_is_refused(self):
        cfg = config.load()
        cfg["roles"]["coder"]["effort"] = "max"
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "config.json"
            path.write_text(json.dumps(cfg))
            with self.assertRaisesRegex(config.ConfigError, "effort"):
                config.load(path)

    def test_legacy_keys_are_still_present(self):
        cfg = config.load()
        for key in ("labels", "routing", "surface_reviewers", "protected_paths", "ports"):
            self.assertIn(key, cfg)

    def test_port_for_issue(self):
        self.assertEqual(config.port(config.load(), 13, 1), 5100 + 130 + 1)

    def test_factory_gh_dir_is_expanded(self):
        self.assertEqual(config.factory_gh_dir(config.load()), Path.home() / ".config" / "gh-factory")

    def test_shipped_config_has_twelve_roles_and_eleven_forbidden_paths(self):
        cfg = config.load()
        self.assertEqual(len(cfg["roles"]), 12)
        self.assertEqual(len(cfg["forbidden_paths"]), 11)

    def test_checks_timeout_is_minutes_in_seconds_with_a_default(self):
        self.assertEqual(config.checks_timeout({"checks_timeout_minutes": 20}), 1200.0)
        self.assertEqual(config.checks_timeout({}), 1200.0)
        self.assertEqual(config.load()["checks_timeout_minutes"], 20)

    def test_a_bad_checks_timeout_is_refused(self):
        cfg = config.load()
        cfg["checks_timeout_minutes"] = 0
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "config.json"
            path.write_text(json.dumps(cfg))
            with self.assertRaisesRegex(config.ConfigError, "checks_timeout_minutes"):
                config.load(path)

    def test_missing_github_subkey_is_named(self):
        cfg = config.load()
        del cfg["github"]["project"]["number"]
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "config.json"
            path.write_text(json.dumps(cfg))
            with self.assertRaisesRegex(config.ConfigError, "github.project.number"):
                config.load(path)


if __name__ == "__main__":
    unittest.main()
