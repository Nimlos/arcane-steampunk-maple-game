"""Card-wide Claude usage from completed worker calls, including interrupted attempts."""
import json
from dataclasses import dataclass
from pathlib import Path


@dataclass
class Spending:
    usd: float = 0
    output: int = 0
    reads: int = 0
    writes: int = 0
    fresh: int = 0
    missing: int = 0

    def exhausted(self, budget: dict) -> str | None:
        for key, used in (("output_tokens", self.output), ("usd", self.usd)):
            if key in budget and used >= budget[key]:
                return f"Claude card budget reached ({key} limit {budget[key]})"
        return None


def total(folder: Path) -> Spending:
    result = Spending()
    path = folder / "runs.jsonl"
    if path.exists():
        for line in path.read_text().splitlines():
            if not line.strip():
                continue
            run = json.loads(line)
            if run.get("runtime") != "claude":
                continue
            usage = run.get("usage") or {}
            result.usd += run.get("cost_usd") or 0
            result.missing += int("output_tokens" not in usage or run.get("cost_usd") is None)
            result.output += usage.get("output_tokens", 0)
            result.reads += usage.get("cache_read_input_tokens", 0)
            result.writes += usage.get("cache_creation_input_tokens", 0)
            result.fresh += usage.get("input_tokens", 0)
    return result
