"""Preview a hunting ground's tracking checklist and executable coder briefs offline."""
import argparse
import json
from pathlib import Path

from .artplan import issue, line, require


def preview(data):
    epic = issue(data["epic"])
    decisions = data["decisions"]
    rows = [f"## {line(data['name'])} · {epic}", line(data["goal"]), "", "### Studio decisions"]
    for key in ("concept", "gameplay", "layout", "scene", "playtest"):
        evidence = decisions.get(key)
        rows.append(f"- [x] {key} — {line(evidence)}" if evidence else f"- [ ] {key}")
    rows += ["", "### Factory work"]
    cards, held, keys, assigned = [], [], {}, {epic}
    require(isinstance(data["work"], list), "work must be a list")
    for task in data["work"]:
        key, title = line(task["key"]), line(task["title"])
        require(key not in keys and not key.startswith("#"), f"duplicate or reserved key {key}")
        kind = task["kind"]
        require(kind in ("art", "assembly", "gameplay", "integration"), f"unknown work kind {kind}")
        if "issue" in task:
            ref = issue(task["issue"])
            require(ref not in assigned, f"duplicate issue {ref}")
            assigned.add(ref)
            keys[key] = ref
            rows.append(f"- [ ] {ref} {title}")
            continue
        require(kind in ("gameplay", "integration"), "plan artwork in Art Studio and use approved inputs for assembly")
        needs = ["concept", "gameplay", "layout"]
        if kind == "integration":
            needs.append("scene")
        missing = [k for k in needs if not decisions.get(k)]
        blockers = []
        require(isinstance(task.get("after", []), list), f"{key} needs a list of prerequisites")
        for dep in task.get("after", []):
            require(dep in keys, f"{key} must follow an earlier task, unknown dependency {dep}")
            if keys[dep] is None:
                missing.append(dep)
            else:
                blockers.append(keys[dep])
        if task.get("question"):
            missing.append("open decision")
        if missing:
            keys[key] = None
            question = " · " + line(task["question"]) if task.get("question") else ""
            held.append(f"- {title} — {', '.join(missing)}{question}")
            continue
        checks = task["checks"]
        require(isinstance(checks, list) and checks, f"{key} needs acceptance checks")
        keys[key] = key
        decisions_text = []
        if task.get("decisions"):
            require(isinstance(task["decisions"], list), f"{key} needs a list of decisions")
            decisions_text = ["## Decisions this card makes",
                              *(f"- {line(d)}" for d in task["decisions"]), ""]
        cards.append("\n".join([
            f"### {key} · {title}", "implementer:coder",
            "Blocked by " + (", ".join(blockers) or "nothing"), "",
            "## Summary", f"{line(task['summary'])} Part of {epic}.", "",
            "## Design", line(task["design"]), "", *decisions_text, "## Acceptance criteria",
            *(f"- [ ] {line(check)}" for check in checks),
            "", "## Out of scope", line(task["exclude"])]))
    return "\n".join(rows + ["", "### Studio holds", *(held or ["None"]),
                             "", "## Coder previews for owner review", *(cards or ["None"])]) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("plan", type=Path)
    args = parser.parse_args()
    try:
        print(preview(json.loads(args.plan.read_text())), end="")
    except (ValueError, KeyError, TypeError, OSError, AttributeError) as error:
        parser.error(str(error))
