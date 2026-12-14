"""Capacity pauses: a provider's usage or rate limit holds every job that uses it.

A worker that stops on a usage limit, a rate limit, or an overloaded API isn't a failed
step. The loop records the limit here, in jobs/capacity.json, and stops with WAITING; the
PM holds every card whose roles use that provider until the pause ends, then resumes them.

One entry per provider (a runtime in config.json: claude, codex):

  until     when work may start again: the reported reset plus BUFFER, or a backoff
  kind      usage, rate, or unavailable
  message   the provider's own words, such as "You've hit your 5-hour limit · resets 8pm"
  reset_at  the reset the message names, or null when it names none
  since     when the pause began
  strikes   limits in a row without a known reset; sets the next backoff
  issues    the cards that stopped on it

A pause that ends stays in the file until a worker of that provider gives a verdict, so
the backoff keeps growing while the limit lasts. The file is read and written under
capacity.lock, so workers of several cards that hit one limit share one pause.
"""
import contextlib
import fcntl
import json
import os
import re
from dataclasses import asdict, dataclass
from datetime import datetime, timedelta, timezone, tzinfo
from pathlib import Path
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

STATE = "capacity.json"
LEGACY_CODEX = "codex-retry-at"  # older PMs kept the Codex deadline here
BUFFER = 120  # seconds after a reported reset, for the provider's clock and ours
BACKOFF = {"rate": (5 * 60, 60 * 60), "unavailable": (5 * 60, 60 * 60),
           "usage": (30 * 60, 2 * 60 * 60)}  # (first wait, longest wait) without a known reset
MAX_AHEAD = timedelta(days=8)  # a weekly limit is the longest; a later reset is misread
LATE = timedelta(minutes=15)  # a clock this far past is a reset that just happened
PROVIDERS = {"claude": "Claude", "codex": "Codex"}
KINDS = {"usage": "usage limit", "rate": "rate limit", "unavailable": "API overloaded"}


@dataclass(frozen=True)
class Limit:
    """A worker stopped for capacity, not for anything in the card."""
    provider: str
    kind: str  # usage | rate | unavailable
    message: str
    reset_at: float | None  # the reset the message names, without BUFFER


@dataclass(frozen=True)
class ApiError:
    """The API refused the worker for a reason the owner must fix, such as a login."""
    provider: str
    status: int | None
    type: str
    message: str

    def line(self) -> str:
        what = " ".join(str(p) for p in (self.status, self.type) if p)
        return f"{PROVIDERS.get(self.provider, self.provider)} API error {what}: {self.message}"


def _one_line(text: str, limit: int = 300) -> str:
    return " ".join(str(text).split())[:limit]


def claude_result(stdout: str) -> dict | None:
    """The result object of `claude -p --output-format json`, or the last result line."""
    try:
        data = json.loads(stdout)
        if isinstance(data, dict):
            return data
    except ValueError:
        pass
    for line in reversed(stdout.splitlines()):
        line = line.strip()
        if line.startswith("{"):
            try:
                data = json.loads(line)
            except ValueError:
                continue
            if isinstance(data, dict) and data.get("type") == "result":
                return data
    return None


_HIT = re.compile(r"\bhit your\b.*\blimit\b|\busage_limit_reached\b", re.I)
_RATE = re.compile(r"\b429\b|too many requests|rate.?limit", re.I)
_DOWN = re.compile(r"\boverloaded|service unavailable|internal server error|gateway time-?out"
                   r"|\b(?:status|error)\W{0,3}5\d\d\b", re.I)
_CAPACITY_STATUS = {408: "unavailable", 429: "rate", 529: "unavailable"}
_CAPACITY_TYPES = {"rate_limit_error": "rate", "overloaded_error": "unavailable"}
# API errors no retry fixes: a login, a permission, a request or a model the owner must change.
_PERMANENT_STATUS = {400, 401, 403, 404, 413}
_PERMANENT_TYPES = {"authentication_error", "permission_error", "invalid_request_error",
                    "not_found_error", "request_too_large", "billing_error"}


def kind_of(message: str) -> str | None:
    """The capacity kind a CLI error message names, or None: for Codex's error events."""
    if _HIT.search(message):
        return "usage"
    if _RATE.search(message):
        return "rate"
    if _DOWN.search(message):
        return "unavailable"
    return None


def detect_claude(stdout: str, now: float, local: tzinfo | None = None) -> Limit | ApiError | None:
    """What stopped a Claude worker, from the CLI's own result fields; None when no API error.

    Only a result marked is_error counts: a result's text is otherwise the model's words.
    """
    result = claude_result(stdout)
    if not result or result.get("is_error") is not True:
        return None
    status = result.get("api_error_status")
    status = status if type(status) is int else None
    etype = result.get("api_error_type") if isinstance(result.get("api_error_type"), str) else ""
    code = result.get("api_error") if isinstance(result.get("api_error"), str) else ""
    message = _one_line(result.get("result") or "") if isinstance(result.get("result"), str) else ""
    if code == "usage_limit_reached" or _HIT.search(message):
        kind = "usage"
    elif status in _CAPACITY_STATUS or etype in _CAPACITY_TYPES:
        kind = _CAPACITY_STATUS.get(status) or _CAPACITY_TYPES[etype]
    elif (status is not None and status >= 500) or re.search("timeout|connection", etype, re.I):
        kind = "unavailable"
    elif status in _PERMANENT_STATUS or etype in _PERMANENT_TYPES:
        return ApiError("claude", status, etype or code, message or "no message")
    else:
        return None  # another error: the step's usual retry, then "gave no verdict"
    return Limit("claude", kind, message or code or etype, parse_reset(message, now, local))


_MONTHS = "jan feb mar apr may jun jul aug sep oct nov dec".split()
_DAYS = "mon tue wed thu fri sat sun".split()
_CLOCK = r"(?P<h>\d{1,2})(?::(?P<m>\d{2}))?\s*(?P<ampm>[ap]\.?m\b\.?)?"
_WHEN = re.compile(
    r"\b(?:resets?|try again)\s+(?:at\s+|on\s+)?"
    r"(?:(?P<mon>" + "|".join(_MONTHS) + r")[a-z]*\.?\s+(?P<day>\d{1,2})(?:st|nd|rd|th)?"
    r"(?:\s*,?\s*(?P<year>\d{4})\b)?"
    r"|(?P<wd>" + "|".join(_DAYS) + r")[a-z]*)?\s*,?\s*(?:at\s+)?"
    + _CLOCK + r"(?:\s*\((?P<tz>[^()]{1,64})\))?", re.I)
_ISO = re.compile(r"\b(?:resets?|try again)\s+(?:at\s+|on\s+)?"
                  r"(\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}(?::\d{2})?(?:\.\d+)?(?:Z|[+-]\d{2}:?\d{2}))",
                  re.I)


def parse_reset(message: str, now: float, local: tzinfo | None = None) -> float | None:
    """The reset time a limit message names, as a timestamp; None when it names none.

    "resets 8:10pm (Europe/Copenhagen)" is read in that zone, a clock without a zone in
    local (the system's zone by default). A clock already past is tomorrow's; a weekday
    or a date is the next one. A zone that doesn't exist, a clock that isn't one, or a
    reset more than MAX_AHEAD away makes the message unreadable: None.
    """
    found = _ISO.search(message)
    if found:
        try:
            target = datetime.fromisoformat(found.group(1).replace("Z", "+00:00"))
        except ValueError:
            return None
        return _sane(target, now)
    found = _WHEN.search(message)
    if not found:
        return None
    h, m, ampm = int(found["h"]), int(found["m"] or 0), (found["ampm"] or "").lower()
    if not found["m"] and not ampm:
        return None  # "resets 5" isn't a clock
    if ampm:
        if not 1 <= h <= 12:
            return None
        h = h % 12 + (12 if ampm.startswith("p") else 0)
    if h > 23 or m > 59:
        return None
    zone = local
    if found["tz"]:
        try:
            zone = ZoneInfo(found["tz"].strip())
        except (ZoneInfoNotFoundError, ValueError):
            return None
    current = datetime.fromtimestamp(now, zone or datetime.now().astimezone().tzinfo)
    try:
        if found["mon"]:
            target = current.replace(year=int(found["year"] or current.year),
                                     month=_MONTHS.index(found["mon"].lower()) + 1,
                                     day=int(found["day"]), hour=h, minute=m, second=0,
                                     microsecond=0)
            if not found["year"] and target < current - timedelta(days=1):
                target = target.replace(year=target.year + 1)
        else:
            target = current.replace(hour=h, minute=m, second=0, microsecond=0)
            if found["wd"]:
                ahead = (_DAYS.index(found["wd"].lower()) - current.weekday()) % 7
                target += timedelta(days=ahead)
                if target < current - LATE:
                    target += timedelta(days=7)
            elif target < current - LATE:
                target += timedelta(days=1)  # overnight: 8pm at 11pm is tomorrow's 8pm
    except ValueError:  # Feb 30
        return None
    return _sane(target, now)


def _sane(target: datetime, now: float) -> float | None:
    stamp = target.timestamp()
    return stamp if stamp - now <= MAX_AHEAD.total_seconds() else None


def wait_until(limit: Limit, strikes: int, now: float) -> float:
    """When to try again: the reset plus BUFFER, else a backoff that doubles to its cap."""
    if limit.reset_at is not None:
        return max(limit.reset_at, now) + BUFFER
    first, cap = BACKOFF.get(limit.kind, BACKOFF["rate"])
    return now + min(first * 2 ** min(strikes, 16), cap)


@contextlib.contextmanager
def _locked(folder: Path):
    folder.mkdir(parents=True, exist_ok=True)
    with open(folder / "capacity.lock", "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        try:
            yield
        finally:
            fcntl.flock(lock, fcntl.LOCK_UN)


def _read(folder: Path) -> dict:
    try:
        data = json.loads((folder / STATE).read_text())
    except (OSError, ValueError):
        data = {}
    data = {k: v for k, v in data.items() if isinstance(v, dict)} if isinstance(data, dict) else {}
    try:  # an older PM's Codex deadline still holds
        legacy = float((folder / LEGACY_CODEX).read_text())
    except (OSError, ValueError):
        legacy = 0
    if legacy and legacy > float(data.get("codex", {}).get("until") or 0):
        data["codex"] = {**data.get("codex", {}), "until": legacy, "kind": "usage",
                         "message": data.get("codex", {}).get("message", "Codex usage limit"),
                         "issues": data.get("codex", {}).get("issues", [])}
    return data


def _write(folder: Path, data: dict) -> None:
    path = folder / STATE
    tmp = path.with_name(f".{STATE}.{os.getpid()}")
    tmp.write_text(json.dumps(data, indent=2, sort_keys=True) + "\n")
    tmp.replace(path)


def record(folder: Path, limit: Limit, issue: int | None, now: float) -> dict:
    """Pause limit.provider for every job, and return its entry.

    A worker that hits a pause already running joins it: the later reset wins, and the
    strikes don't grow, so several workers stopping at once back off as one.
    """
    with _locked(folder):
        data = _read(folder)
        old = data.get(limit.provider) or {}
        active = float(old.get("until") or 0) > now
        strikes = int(old.get("strikes") or 0)
        if active:  # join it: only a later known reset moves it
            until = float(old["until"])
            if limit.reset_at is not None:
                until = max(until, wait_until(limit, strikes, now))
        else:
            until = wait_until(limit, strikes, now)
            if limit.reset_at is None:
                strikes += 1
        issues = set(old.get("issues") or []) if active else set()
        if issue is not None:
            issues.add(issue)
        entry = {
            "until": until,
            "kind": limit.kind, "message": limit.message, "reset_at": limit.reset_at,
            "since": old.get("since", now) if active else now, "strikes": strikes,
            "issues": sorted(issues),
        }
        data[limit.provider] = entry
        _write(folder, data)
        if limit.provider == "codex":  # the legacy file would otherwise outlive the pause
            with contextlib.suppress(FileNotFoundError):
                (folder / LEGACY_CODEX).unlink()
        return entry


def clear(folder: Path, provider: str, now: float) -> None:
    """A worker of provider gave a verdict: forget an ended pause and its strikes."""
    if not (folder / STATE).exists() and not (folder / LEGACY_CODEX).exists():
        return
    with _locked(folder):
        data = _read(folder)
        entry = data.get(provider)
        if entry is None or float(entry.get("until") or 0) > now:
            return
        del data[provider]
        _write(folder, data)
        if provider == "codex":
            with contextlib.suppress(FileNotFoundError):
                (folder / LEGACY_CODEX).unlink()


def paused(folder: Path, provider: str, now: float) -> dict | None:
    """provider's entry while its pause runs, else None."""
    entry = _read(folder).get(provider)
    return entry if entry and float(entry.get("until") or 0) > now else None


def pauses(folder: Path, now: float) -> dict[str, dict]:
    """Every running pause, by provider."""
    return {p: e for p, e in _read(folder).items() if float(e.get("until") or 0) > now}


def clock(stamp: float) -> str:
    """A timestamp as the host's wall clock, with its zone: 2026-12-14 20:12 CET."""
    return datetime.fromtimestamp(stamp, timezone.utc).astimezone().strftime("%Y-%m-%d %H:%M %Z")


def left(until: float, now: float) -> str:
    """The time left as 1h 23m, or 4m."""
    minutes = max(0, int((until - now + 59) // 60))
    return f"{minutes // 60}h {minutes % 60:02d}m" if minutes >= 60 else f"{minutes}m"


def describe(provider: str, entry: dict) -> str:
    """One stable line for a pause, the same at every poll: no time left in it."""
    name = PROVIDERS.get(provider, provider)
    return f"{name} {KINDS.get(entry.get('kind'), 'limit')} until {clock(float(entry['until']))}"


def status_lines(folder: Path, now: float) -> list[str]:
    """One line per running pause, for people: the reason, the cards, and the time left."""
    out = []
    for provider, entry in sorted(pauses(folder, now).items()):
        cards = ", ".join(f"#{n}" for n in entry.get("issues") or []) or "no card yet"
        out.append(f"{describe(provider, entry)} ({left(float(entry['until']), now)} left): "
                   f"waiting {cards}. {entry.get('message', '')}".rstrip())
    return out


def providers(cfg: dict, implementer: str) -> list[str]:
    """The runtimes an implementer's card uses: its own, its reviewer's, and its verifier's."""
    roles = cfg.get("roles", {})
    names = (implementer, f"{implementer}-review", f"{implementer}-verify")
    return sorted({roles[n]["runtime"] for n in names if n in roles})


def held(folder: Path, cfg: dict, implementer: str, now: float) -> tuple[str, dict] | None:
    """The first running pause among the implementer's providers: (provider, entry)."""
    for provider in providers(cfg, implementer):
        entry = paused(folder, provider, now)
        if entry:
            return provider, entry
    return None


def as_dict(limit: Limit | ApiError) -> dict:
    return asdict(limit)
