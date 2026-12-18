"""Owner-reviewed factory scope. A label, status or closed issue cannot approve art."""
import hashlib
import re
import subprocess
from pathlib import Path

from . import config


def fingerprint(title, body):
    return hashlib.sha256((title + "\n" + body).encode()).hexdigest()


def check(cfg, number, title, body, labels, worktree=None):
    """Return a hold reason, or an empty string. Read policy from the trusted checkout."""
    roles = [s for s in labels if s.startswith("implementer:")]
    if "implementer:artist" in roles or "studio:art" in labels or "for human" in labels:
        return "Art Studio owns artwork"
    entry = cfg.get("art_intake", {}).get(str(number))
    if not entry:
        return "Art Studio review missing"
    if entry.get("hold"):
        return entry["hold"]
    if (entry.get("role") not in {"coder", "compositor"}
            or roles != ["implementer:" + entry["role"]]
            or entry.get("brief") != fingerprint(title, body)):
        return "scope or role changed since art review"
    if entry.get("no_art") and roles == ["implementer:coder"] and not entry.get("delivery"):
        return ""
    delivery = cfg.get("art_deliveries", {}).get(entry.get("delivery"))
    if not delivery or not delivery.get("approval") or not delivery.get("files"):
        return "missing approved art delivery"
    base = "origin/" + cfg["base_branch"]
    files = delivery["files"]
    if "scene_proof" in delivery:
        from . import scene_delivery
        try:
            proof = scene_delivery.registered(delivery)
            files = {**files, **proof.record["files"]}
        except (OSError, KeyError, TypeError, AttributeError, ValueError) as exc:
            return f"invalid approved scene: {exc}"
    for path, digest in files.items():
        if (Path(path).is_absolute() or ".." in Path(path).parts
                or not re.fullmatch(r"[a-f0-9]{64}", digest)):
            return "invalid approved art path or hash"
        try:
            data = subprocess.check_output(["git", "show", f"{base}:{path}"],
                                           cwd=config.REPO, stderr=subprocess.DEVNULL)
            if hashlib.sha256(data).hexdigest() != digest:
                return f"art changed on {base}: {path}"
            if worktree is not None:
                src = worktree / path
                if src.resolve() != worktree.resolve() / path or hashlib.sha256(
                        src.read_bytes()).hexdigest() != digest:
                    return f"stale art in worker checkout: {path}"
        except (OSError, RuntimeError, subprocess.CalledProcessError):
            return f"cannot verify approved input {path}"
    return ""


def card_hold(cfg, card, worktree=None):
    if card.truncated:
        return "incomplete GitHub labels or dependencies"
    return check(cfg, card.number, card.title, card.body, card.labels, worktree)
