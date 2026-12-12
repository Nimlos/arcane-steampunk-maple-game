"""Codex JSONL telemetry and a shared artist cooldown for the PM."""
import json
import re
import time
from datetime import datetime, timedelta, timezone
from pathlib import Path


COUNTERS = ("input_tokens", "cached_input_tokens", "output_tokens", "reasoning_output_tokens")


def events(stdout: str) -> tuple[dict, str]:
    """Only trust CLI event types, never messages nested inside tool output."""
    usage = {}
    limit = ""
    for line in stdout.splitlines():
        if not line.startswith("{"):
            continue
        try:
            event = json.loads(line)
        except ValueError:
            continue
        if not isinstance(event, dict):
            continue
        if event.get("type") == "turn.completed" and isinstance(event.get("usage"), dict):
            for key in COUNTERS:
                count = event["usage"].get(key)
                if type(count) is int and count >= 0:
                    usage[key] = usage.get(key, 0) + count
        if event.get("type") in ("turn.failed", "error"):
            error = event.get("error", event)
            if isinstance(error, dict):
                message = str(error.get("message", ""))
                if "hit your usage limit" in message.lower() or error.get("code") == "usage_limit_reached":
                    limit = message or "usage_limit_reached"
    return usage, limit


def retry_at(message: str, now: float) -> float:
    """The CLI prints a local wall clock. Leave a minute for the reset."""
    match = re.search(r"try again at (\d{1,2}:\d{2})\s*(AM|PM)?\b", message, re.I)
    if match:
        try:
            value, suffix = match.groups()
            clock = datetime.strptime(value + (suffix or ""), "%I:%M%p" if suffix else "%H:%M")
            current = datetime.fromtimestamp(now)
            target = current.replace(hour=clock.hour, minute=clock.minute, second=0, microsecond=0)
            if target + timedelta(minutes=1) <= current:
                target += timedelta(days=1)
            return target.timestamp() + 60
        except ValueError:
            pass
    return now + 30 * 60


def deadline(folder: Path) -> float:
    try:
        return float((folder / "codex-retry-at").read_text())
    except (FileNotFoundError, ValueError):
        return 0


def pause(folder: Path, until: float) -> None:
    path = folder / "codex-retry-at"
    tmp = path.with_suffix(f".{time.time_ns()}")
    tmp.write_text(str(max(until, deadline(folder))))
    tmp.replace(path)


def waiting(folder: Path) -> str:
    until = deadline(folder)
    if until <= time.time():
        return ""
    return "Codex usage limit until " + datetime.fromtimestamp(until, timezone.utc).isoformat()
