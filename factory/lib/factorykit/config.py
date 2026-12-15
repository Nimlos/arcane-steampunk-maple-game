"""Load and validate factory/config.json."""
import json
import math
from dataclasses import dataclass
from pathlib import Path

REPO = Path(__file__).resolve().parents[3]
FACTORY = REPO / "factory"
JOBS = FACTORY / "jobs"
SKILLS = FACTORY / "skills"
RUNTIME = FACTORY / "runtime"

TIERS = ("high", "medium", "low")
EFFORTS = ("low", "medium", "high")


CHECKS_TIMEOUT_MINUTES = 20  # when config.json doesn't set checks_timeout_minutes


class ConfigError(Exception):
    """The config is missing a key or has a bad value."""


@dataclass(frozen=True)
class Role:
    name: str
    runtime: str
    model: str
    effort: str


def load(path: Path = FACTORY / "config.json") -> dict:
    """Parse the config and validate it. Raises ConfigError naming the bad key."""
    try:
        cfg = json.loads(Path(path).read_text())
    except (OSError, ValueError) as e:
        raise ConfigError(f"cannot read {path}: {e}")
    for key in ("github", "implementers", "forbidden_paths", "tiers", "roles", "ports"):
        if key not in cfg:
            raise ConfigError(f"missing key '{key}'")
    gh = cfg["github"]
    for key in ("repo", "owner_login", "factory_gh_config"):
        if not gh.get(key):
            raise ConfigError(f"missing key 'github.{key}'")
    project = gh.get("project") or {}
    if not project.get("owner"):
        raise ConfigError("missing key 'github.project.owner'")
    if not isinstance(project.get("number"), int):
        raise ConfigError("missing key 'github.project.number'")
    minutes = cfg.get("checks_timeout_minutes", CHECKS_TIMEOUT_MINUTES)
    if isinstance(minutes, bool) or not isinstance(minutes, (int, float)) or minutes <= 0:
        raise ConfigError("checks_timeout_minutes must be a positive number")
    budget = cfg.get("claude_card_budget", {})
    if not isinstance(budget, dict) or set(budget) - {"output_tokens", "usd"}:
        raise ConfigError("invalid claude_card_budget keys")
    for key, value in budget.items():
        types = (int,) if key == "output_tokens" else (int, float)
        if type(value) not in types or value <= 0 or not math.isfinite(value):
            raise ConfigError(f"invalid claude_card_budget.{key}")
    issues = cfg.get("opus_coder_issues", [])
    if not isinstance(issues, list) or any(type(n) is not int or n <= 0 for n in issues):
        raise ConfigError("opus_coder_issues must list positive issue numbers")
    for name, r in cfg["roles"].items():
        where = f"roles.{name}"
        if r.get("runtime") not in cfg["tiers"]:
            raise ConfigError(f"{where}.runtime '{r.get('runtime')}' is not in tiers")
        if r.get("tier") not in TIERS:
            raise ConfigError(f"{where}.tier must be one of {'|'.join(TIERS)}")
        if r.get("effort") not in EFFORTS:
            raise ConfigError(f"{where}.effort must be one of {'|'.join(EFFORTS)}")
    return cfg


def role(cfg: dict, name: str) -> Role:
    """Resolve a role's tier to a model. A null model is an error here, not in load."""
    r = cfg["roles"].get(name)
    if r is None:
        raise ConfigError(f"no role '{name}'")
    model = cfg["tiers"][r["runtime"]].get(r["tier"])
    if not model:
        raise ConfigError(
            f"role '{name}' needs tiers.{r['runtime']}.{r['tier']}, which has no model"
        )
    return Role(name, r["runtime"], model, r["effort"])


def checks_timeout(cfg: dict) -> float:
    """Seconds that checks.sh, the guest build, and the host build may each take."""
    return float(cfg.get("checks_timeout_minutes", CHECKS_TIMEOUT_MINUTES)) * 60


def port(cfg: dict, issue: int, offset: int = 0) -> int:
    """The dev-server port for an issue."""
    return cfg["ports"]["base"] + cfg["ports"]["step"] * issue + offset


def factory_gh_dir(cfg: dict) -> Path:
    """The factory account's gh config directory, with ~ expanded."""
    return Path(cfg["github"]["factory_gh_config"]).expanduser()
