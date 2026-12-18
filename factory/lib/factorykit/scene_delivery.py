"""Opt-in studio scene proof. Only the trusted gallery sandbox decodes pixels."""
from dataclasses import dataclass
import json
from pathlib import Path
import re

from . import config, scene_review

read = scene_review.read
sha = scene_review.sha


class IntakeError(ValueError):
    """The checkout or environment cannot be compared to this approval."""


class Difference(ValueError):
    """An intact candidate disagrees with a pinned reference."""


def canonical(value):
    return json.dumps(value, sort_keys=True, separators=(",", ":"), allow_nan=False)


@dataclass(frozen=True)
class Delivery:
    slug: str
    pin: str
    record: dict
    approval: str
    layout_bytes: bytes

    @property
    def layout(self):
        return f"docs/art/scenes/{self.slug}/scene.json"


def registered(delivery):
    """Read policy and reference from the trusted checkout. Never from job files."""
    spec = delivery["scene_proof"]
    pins = delivery["files"]

    def pinned(field):
        name = spec[field]
        if (not name.startswith("docs/production/") or ".." in Path(name).parts
                or name not in pins):
            raise IntakeError(f"unregistered scene {field}")
        blob = read(config.REPO / name)
        if sha(blob) != pins[name]:
            raise IntakeError(f"stale scene {field}")
        return blob

    manifest = pinned("manifest")
    record = json.loads(manifest)
    layout_bytes = pinned("layout")
    if len(layout_bytes) > 256 * 1024:
        raise IntakeError("oversized approved scene layout")
    layout = json.loads(layout_bytes)
    pinned("preview")
    slug = spec["slug"]
    if (not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,63}", slug)
            or not delivery["approval"].strip() or not spec["revision"].strip()
            or record["version"] != 1 or record["revision"] != spec["revision"]
            or record["slug"] != slug or canonical(layout) != canonical(record["layout"])
            or not record["images"] or not record["chromium"] or not record["renderer"]
            or canonical(record["profile"]) != canonical(scene_review.MOTION["PROFILES"][slug])):
        raise IntakeError("inconsistent studio scene registration")
    required = {layer["image"] for layer in layout["layers"]}
    if not required or not required.issubset(record["files"]):
        raise IntakeError("missing studio image hashes")
    for path, digest in record["files"].items():
        if (not path or Path(path).is_absolute() or ".." in Path(path).parts
                or not re.fullmatch(r"[a-f0-9]{64}", digest)):
            raise IntakeError("invalid source path or hash")
        if path in pins and pins[path] != digest:
            raise IntakeError(f"conflicting scene digest for {path}")
    return Delivery(slug, sha(manifest), record, delivery["approval"], layout_bytes)


def for_card(cfg, issue):
    entry = cfg.get("art_intake", {}).get(str(issue), {})
    delivery = cfg.get("art_deliveries", {}).get(entry.get("delivery"), {})
    if entry.get("role") == "compositor" and "scene_proof" in delivery:
        return registered(delivery)
    return None


def compare(delivery, tree, folder):
    """Check capture provenance, every encoded artifact and its sandboxed RGBA digest."""
    slug, layout, reference = delivery.slug, delivery.layout, delivery.record
    gallery = folder / "frames/gallery.out"
    lines = read(gallery.parent / "capture.md").decode().splitlines()
    stamp = read(gallery / f"scene-{slug}-evidence.md")
    index = read(gallery / f"scene-{slug}-motion.md")
    rows = index.decode().splitlines()
    if (lines[:1] != ["CAPTURE: PASS"] or not rows
            or f"PASS gallery {layout} evidence sha256 {sha(stamp)}" not in lines
            or f"PASS gallery {layout} {len(rows)-1} frames, scene-{slug}-motion.md sha256 {sha(index)}"
            not in lines):
        raise ValueError("unbound gallery evidence")
    attested = json.loads(stamp)
    for key in ("slug", "renderer", "chromium", "profile"):
        if canonical(attested[key]) != canonical(reference[key]):
            raise IntakeError(f"{key} differs from approved environment")
    candidate = read(tree / layout)
    scene = json.loads(candidate)
    if sha(candidate) != rows[0] or canonical(scene) != canonical(attested["layout"]):
        raise ValueError("stale layout capture")
    for name, digest in reference["files"].items():
        if ".." in Path(name).parts or Path(name).is_absolute() or sha(read(tree / name)) != digest:
            raise IntakeError(f"changed scene input {name}")
    if canonical(scene) != canonical(reference["layout"]):
        raise Difference("ordered layout differs from studio approval")
    data, sheets = scene_review.plan(gallery, slug, scene, layout, index)
    if canonical(data["clips"]) != canonical(attested["clips"]):
        raise ValueError("clip evidence disagrees with gallery")
    if canonical(attested["clips"]) != canonical(reference["clips"]):
        raise Difference("animation timeline differs from studio approval")
    encoded = {}
    for row in rows[1:]:
        digest, name = row.split()
        if sha(read(gallery / name)) != digest:
            raise ValueError(f"changed frame {name}")
        encoded[name] = digest
    for sheet in data["sheets"]:
        encoded.update(sheet["files"])  # plan has already rehashed these files
    if encoded.keys() != attested["images"].keys() or encoded.keys() != reference["images"].keys():
        raise ValueError("missing or unexpected scene evidence")
    for name, digest in encoded.items():
        actual, pixels = attested["images"][name]
        original, expected = reference["images"][name]
        if (actual != digest or not re.fullmatch("[a-f0-9]{64}", pixels)
                or (original == actual and pixels != expected)):
            raise ValueError(f"inconsistent image evidence {name}")
        if pixels != expected:
            raise Difference(f"render differs at {name}")
    return dict(slug=slug, approval=delivery.approval, revision=reference["revision"],
                pin=delivery.pin, layout=rows[0], frames=len(rows)-1, images=len(encoded),
                index=sha(index), sheets=sheets, evidence=sha(stamp))


def review_key(proof, gate, folder, issue):
    """Only reuse an independent reviewer on the exact same evidence and policy."""
    root = Path(__file__).resolve().parents[2]
    policy = [root / "config.json", root / "skills/compositor/technical.md",
              *(Path(__file__).with_name(name) for name in
                ("artist.py", "scene_delivery.py", "loop.py", "scene_review.py", "workers.py"))]
    bindings = [proof, gate.head, gate.base, gate.patch_id,
                *[sha(read(path)) for path in [issue, folder / "implement.md", *policy]]]
    return sha(canonical(bindings).encode())


def valid_pass(text, proof):
    """Match the entire receipt. Numbers in prose cannot supply missing fields."""
    lines = text.splitlines()
    pin, frames = proof["pin"], proof["frames"]
    return (re.fullmatch(r"[a-f0-9]{64}", pin) is not None
            and type(frames) is int and frames > 0
            and len(lines) == 4
            and lines[:3] == ["PASS", f"Manifest SHA-256: {pin}", f"Frame count: {frames}"]
            and lines[3].startswith("Findings: ") and bool(lines[3][10:].strip()))


def record_review(folder, key):
    """Written outside the worker workspace, only after PASS and the branch guards."""
    report = read(folder / "review.md")
    scene_review.atomic(folder / "scene-review.json", dict(key=key, report=sha(report)))


def restore_review(previous, folder, key, proof):
    try:
        receipt = json.loads(read(previous / "scene-review.json"))
        report = read(previous / "review.md")
        if not valid_pass(report.decode(), proof):
            return False
    except (OSError, ValueError):
        return False
    if receipt != dict(key=key, report=sha(report)):
        return False
    if previous != folder:
        (folder / "review.md").write_bytes(report)
        record_review(folder, key)
    return True
