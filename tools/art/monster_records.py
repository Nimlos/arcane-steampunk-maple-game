"""Resolve studio species files into one catalogue entry per monster form."""
import json
import re
from pathlib import Path

LIBRARY = Path("docs/production/monster-library")
RANKS = ("Ordinary", "Tough", "Elite", "Mini-boss", "Boss", "World Boss")
STAGES = ("Concept", "Designed", "In production", "Ready for integration", "Game-ready", "Archived")
RANGES = ("Unknown", "Widespread", "Regional", "Localised", "Unique")


def _require(ok, message):
    if not ok:
        raise ValueError(message)


def _unique_fields(pairs):
    record = {}
    for key, value in pairs:
        _require(key not in record, f"duplicate field: {key}")
        record[key] = value
    return record


def _file(root, name, suffix):
    _require(isinstance(name, str) and not Path(name).is_absolute(), f"expected relative path: {name}")
    path = (root / name).resolve()
    _require(path.is_relative_to(root) and path.suffix in suffix and path.is_file(),
             f"missing or invalid reference: {name}")
    return path


def strip_path(source):
    """Use the production convention for registered sprites and adjacent PNGs for studies."""
    return source.with_name("render.png") if source.name == "sprite.lua" else source.with_suffix(".png")


def _text(value):
    return isinstance(value, str) and bool(value.strip())


def _tags(values, field):
    _require(isinstance(values, list) and all(map(_text, values)) and len(set(values)) == len(values),
             f"{field} must be a list of distinct labels")


def _pair(value, field, minimum):
    _require(isinstance(value, list) and len(value) == 2 and
             all(type(n) is int and n >= minimum for n in value), f"invalid {field}: {value}")


def _appearance(root, placement, kind):
    """Check the current playtest's legacy markers without using rank as identity."""
    path = _file(root, placement["map"], (".json", ".tmj"))
    selector = "area" if path.suffix == ".tmj" else "actor"
    _require(set(placement) == {"map", selector} and _text(placement[selector]),
             f"placement expects only map and {selector}: {placement}")
    data = json.loads(path.read_text())
    matches = []
    if path.suffix == ".tmj":
        area = placement["area"]
        label = f"Pumping station · {area.title()}"
        for layer in data["layers"]:
            for obj in layer.get("objects", []):
                if obj.get("type") == "monster":
                    props = {p["name"]: p["value"] for p in obj["properties"]}
                    if props["area"] == area and props["kind"] == kind:
                        matches.append(props)
    else:
        label = data["name"]
        matches = [actor for actor in data["patrols"]
                   if actor["name"] == placement["actor"] and actor["kind"] == kind]
    _require(matches, f"unmatched placement for {kind}: {placement}")
    _require(all("level" not in marker for marker in matches), "placement cannot override form level")
    return label


def _playtest(root, kind):
    tuning = json.loads(_file(root, "data/tuning.json", (".json",)).read_text())["monsters"]
    _require(kind in tuning, f"unknown playtest tuning: {kind}")
    t = tuning[kind]
    # The simulation uses 256 subpixels to the pixel and 60 steps per second.
    return [t["width_px"], t["height_px"]], {
        "HP": t["hp"], "Contact damage": t["contact_damage"], "XP": t["xp"],
        "Patrol": f'{t["walk_speed"] * 60 / 256:g} px/s',
        "Pursuit": f'{t["chase_speed"] * 60 / 256:g} px/s',
        "Turn": f'{t["turn_pause_ticks"] / 60:g} s',
        "Respawn": f'{t["respawn_ticks"] / 60:g} s',
    }


def _entry(root, species, form):
    # A study shares identity, tuning and placements with the current playtest.
    base = dict(form)
    study = base.pop("study", None)
    row = _resolve(root, species, base)
    if "study" in form:
        _require(isinstance(study, dict) and set(study) == {"source", "concept", "anchor", "sounds", "notes"},
                 "study must provide only artwork, anchor, sounds and notes")
        row["study"] = _resolve(root, species, {**base, **study})
    return row


def _resolve(root, species, form):
    row = {**form, "speciesId": species["id"], "species": species["name"]}
    row.setdefault("habitats", species["habitats"])
    row.setdefault("distribution", species["distribution"])
    _require(_text(row["name"]), "missing form name")
    _require(row["status"] in STAGES, "invalid status")
    _require(row["distribution"] in RANGES, "invalid distribution")
    _require(row["rank"] is None or row["rank"] in RANKS, "invalid rank")
    _require(row["corruption"] in ("Healthy", "Corrupted", "Unknown"), "invalid corruption")
    level = row["level"]
    _require(level is None or (type(level) is int and level >= 0), "expected one fixed level or null")
    for key in ("habitats", "behaviours", "roles", "movement"):
        _tags(row[key], key)
    row["notes"] = {**species["notes"], **form["notes"]}
    _require(all(_text(k) and _text(v) for k, v in row["notes"].items()), "invalid notes")
    if row["source"] is not None:
        source = _file(root, row["source"], (".lua",))
        _file(root, str(strip_path(source.relative_to(root))), (".png",))
        _pair(row["anchor"], "anchor", 0)
    else:
        row.setdefault("anchor", None)
    if row["concept"] is not None:
        _file(root, row["concept"], (".png",))
    row.setdefault("lift", 0)
    _require(type(row["lift"]) is int and row["lift"] >= 0, "invalid lift")
    sounds = row.setdefault("sounds", {})
    _require(isinstance(sounds, dict) and all(map(_text, sounds)), "invalid sounds")
    for sound in sounds.values():
        _file(root, sound, (".wav",))
    kind = row.get("tuning")
    if kind is not None:
        _require("contact" not in row and "stats" not in row, "playtest tuning already defines contact and stats")
        row["contact"], row["stats"] = _playtest(root, kind)
    if row.setdefault("contact", None) is not None:
        _pair(row["contact"], "contact", 1)
    stats = row.setdefault("stats", {})
    _require(isinstance(stats, dict) and all(_text(k) and (_text(v) or type(v) in (int, float))
                                          for k, v in stats.items()), "invalid stats")
    _require(isinstance(row["placements"], list), "placements must be a list")
    row["appearances"] = [_appearance(root, p, kind) for p in row.pop("placements")]
    _tags(row["appearances"], "appearances")
    if row["status"] in ("Ready for integration", "Game-ready"):
        for key in ("level", "rank", "source", "concept", "contact"):
            _require(row[key] is not None, f"{row['status']} requires {key}")
    return row


def load(root: Path, *, only=None) -> list[dict]:
    """Fail with the record path and form ID when a catalogue cannot be built."""
    root = root.resolve()
    rows = []
    species_ids, form_ids = set(), set()
    for path in sorted((root / LIBRARY).glob("*.json")):
        owner = path.name
        try:
            species = json.loads(path.read_text(), object_pairs_hook=_unique_fields)
            sid = species["id"]
            _require(re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", sid), "invalid species ID")
            _require(sid not in species_ids, f"duplicate species ID: {sid}")
            species_ids.add(sid)
            _require(_text(species["name"]) and species["forms"], "missing species name or forms")
            _require(species["distribution"] in RANGES, "invalid distribution")
            _tags(species["habitats"], "habitats")
            for form in species["forms"]:
                fid = form["id"]
                owner = f"{path.name} ({fid})"
                _require(re.fullmatch(r"[a-z0-9]+(?:-[a-z0-9]+)*", fid), "invalid form ID")
                _require(fid not in form_ids, f"duplicate form ID: {fid}")
                form_ids.add(fid)
                if only is None or fid in only:
                    rows.append(_entry(root, species, form))
        except (KeyError, TypeError, ValueError) as error:
            raise ValueError(f"{owner}: {error}") from error
    if only is not None and (missing := set(only) - form_ids):
        raise ValueError(f"Unknown forms: {sorted(missing)}")
    _require(rows, f"no species records in {LIBRARY}")
    return rows
