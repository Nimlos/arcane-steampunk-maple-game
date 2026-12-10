"""What the owner reads when a card stops in Needs human: the reason, the questions, how to answer.

A worker writes its questions in its result file. The rest of that file is for the next
worker, so only these sections reach the owner.
"""
import re

ASK = "## Questions for the owner"
ADD = "## Add to the card"
# What a worker found wrong when it had no question: coder-review's section, then coder-verify's.
FOUND = ("## Findings", "## Criteria")
LIMIT = 3000  # characters of one section, so a runaway report can't flood the issue


def section(text: str, heading: str) -> str:
    """The text under the heading, up to the next ## heading. Headings in code fences don't count."""
    found, inside, fenced = [], False, False
    for line in text.splitlines():
        if line.lstrip().startswith("```"):
            fenced = not fenced
        elif not fenced and line.startswith("## "):
            inside = line.strip() == heading
            continue
        if inside:
            found.append(line)
    return "\n".join(found).strip()


def _safe(text: str) -> str:
    """The text with @names broken up, so GitHub notifies nobody, and cut at LIMIT."""
    if len(text) > LIMIT:
        text = text[:LIMIT].rstrip() + "\n\n(cut short)"
        if text.count("```") % 2:
            text += "\n```"
    return re.sub(r"(?<!\w)@(?=\w)", "@​", text)


def compose(issue: int, reason: str, status: str, report: str = "", path: str = "") -> str:
    """The note for a card leaving status: the reason first, then the questions and how to answer.

    report is the text of the worker's result file, and path is where it is in the card folder.
    """
    ask, add = section(report, ASK), section(report, ADD)
    found = next((s for s in (section(report, h) for h in FOUND) if s), "")
    parts = [reason]
    if ask:
        parts.append(f"## Questions for you\n\n{_safe(ask)}")
    elif found:
        parts.append(f"## What failed\n\n{_safe(found)}")
    elif report:
        parts.append("The worker didn't give a question.")
    if add:
        parts.append(f"## Add this to the card\n\n{_safe(add)}")

    if status == "Ready":
        answer = "Fix the card, then move it to **Ready** again."
    elif add:
        answer = ("1. Edit this issue's description. Add the text above, changed to match your "
                  "answers.\n2. Move the card to **Ready**. If you edit the description after "
                  "that, the factory doesn't start the card.")
    elif ask:
        answer = f"Tell the PM your answers, for example `#{issue}: 1A, 2B`."
    else:
        answer = (f"Tell the PM what to do, for example `#{issue}: try again` or "
                  f"`#{issue}: move it back to Backlog`.")
    parts.append(f"## How to answer\n\n{answer}")
    if path:
        parts.append(f"The full report is in `factory/jobs/{issue}/{path}`.")
    return "\n\n".join(parts)
