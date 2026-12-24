"""Early diagnostics inside the coder's sandbox, before a capture costs a round."""
import json
from pathlib import Path
import subprocess
import sys


MAX_SCENARIOS = 21  # Preserve the 18 pump runs plus three Caelbridge scales.
MAX_SNAPSHOTS = 24  # Keep in sync with factory/capture/scenario.go.


def snapshots(scenario):
    return [s["snapshot"] for s in scenario["steps"] if "snapshot" in s]


def check(root: Path, base: str | None):
    paths = sorted((root / "scenarios").glob("*.json"))
    if len(paths) > MAX_SCENARIOS:
        yield f"{len(paths)} scenarios exceed the factory limit of {MAX_SCENARIOS}"
    for path in paths:
        if path.is_symlink() or not path.is_file():
            yield f"{path.name}: expected a regular file"
            continue
        try:
            scenario = json.loads(path.read_text())
            if scenario.get("route", "pump") not in ("pump", "caelbridge"):
                yield f"{path.name}: route must be pump or caelbridge"
            names = snapshots(scenario)
            if not 1 <= len(names) <= MAX_SNAPSHOTS or len(set(names)) != len(names):
                yield f"{path.name}: need 1 to {MAX_SNAPSHOTS} unique snapshots, found {len(names)}"
            if not scenario.get("criterion", "").strip():
                yield f"{path.name}: missing criterion"
            if base:
                old = subprocess.run(["git", "show", f"{base}:scenarios/{path.name}"],
                                     cwd=root, capture_output=True, text=True)
                if old.returncode == 0:
                    previous = json.loads(old.stdout)
                    added = sorted(set(names) - set(snapshots(previous)))
                    if added and previous.get("criterion") == scenario.get("criterion"):
                        # Extra coverage of an existing criterion is legitimate.
                        print(f"{path.name}: new snapshots {', '.join(added)} with unchanged "
                              "criterion. Include each new card criterion and verify the scale.",
                              file=sys.stderr)
        except (ValueError, KeyError, TypeError, AttributeError, OSError) as exc:
            yield f"{path.name}: invalid scenario: {exc}"


if __name__ == "__main__":
    base = subprocess.run(["git", "merge-base", "HEAD", "origin/main"],
                          capture_output=True, text=True).stdout.strip()
    errors = list(check(Path.cwd(), base))
    if errors:
        sys.exit("\n".join(errors))
