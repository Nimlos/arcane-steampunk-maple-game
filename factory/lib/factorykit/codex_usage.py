"""Codex JSONL telemetry: token usage, render counts, and a usage-limit message."""
import json
import re

from .capacity import kind_of


COUNTERS = ("input_tokens", "cached_input_tokens", "output_tokens", "reasoning_output_tokens")


def events(stdout: str) -> tuple[dict, str, int]:
    """Only trust CLI event types, never messages nested inside tool output."""
    usage = {}
    renders = 0
    complete_inputs = True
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
            counts = event["usage"]
            total, cached = counts.get("input_tokens"), counts.get("cached_input_tokens")
            if not (type(total) is int and type(cached) is int and 0 <= cached <= total):
                complete_inputs = False
            for key in COUNTERS:
                count = event["usage"].get(key)
                if type(count) is int and count >= 0:
                    usage[key] = usage.get(key, 0) + count
        item = event.get("item")
        if (event.get("type") == "item.completed" and isinstance(item, dict)
                and item.get("type") == "command_execution"):
            command, output = item.get("command"), item.get("aggregated_output")
            if (isinstance(command, str) and isinstance(output, str)
                    and re.search(r"\bart\.py\s+(?:--root\s+\S+\s+)?(?:study|render)\s", command)):
                renders += sum(line.startswith("rendered ") for line in output.splitlines())
        if event.get("type") in ("turn.failed", "error"):
            error = event.get("error", event)
            if isinstance(error, dict):
                message = str(error.get("message", ""))
                code = str(error.get("code", ""))
                if kind_of(code) or kind_of(message):  # usage, rate, or overloaded
                    limit = message or code
    if complete_inputs and "input_tokens" in usage:
        usage["uncached_input_tokens"] = usage["input_tokens"] - usage["cached_input_tokens"]
    return usage, limit, renders
