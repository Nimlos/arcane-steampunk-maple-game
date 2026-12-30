"""Publish trusted, self-contained art previews to the desktop's private review site."""
import argparse
import base64
import fcntl
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
from datetime import datetime, timezone
from io import BytesIO
from pathlib import Path

from PIL import Image

import gallery
import monsters
import world
from artkit.context import ArtContext
from artkit.lua import ArtError

ROOT = Path(__file__).resolve().parents[2]
HOME = Path.home() / ".local/share/arcane-art"
STAGES = ("owner", "director", "working", "library")
DECISIONS = ("changes", "approved", "rejected")


def digest(data):
    return hashlib.sha256(data).hexdigest()


def atomic(path, data):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    os.replace(tmp.name, path)


def read_file(path):
    path = path.absolute()
    if path.resolve() != path or not path.is_file():
        raise ValueError(f"{path}: expected an unlinked regular file")
    data = path.read_bytes()
    if path.suffix == ".png":
        with Image.open(BytesIO(data), formats=["PNG"]) as im:
            im.verify()
    elif path.suffix == ".html":
        if not re.search(r"<!doctype html|<html\b", data.decode("utf8"), re.I):
            raise ValueError(f"{path}: expected a standalone HTML document")
    else:
        raise ValueError(f"{path}: use a PNG or standalone HTML preview")
    return data


def prepare(slug, title, artist, question, kind, issue, source, data, suffix, cover, tab=""):
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,79}", slug):
        raise ValueError("slug: use 1–80 lowercase letters, digits or hyphens")
    if (tab and (suffix != ".html" or not re.fullmatch(r"[a-zA-Z0-9_-]+", tab))):
        raise ValueError("tab: expected a simple HTML fragment")
    if issue is not None and issue < 1:
        raise ValueError("issue: expected a positive number")
    for field, value in dict(title=title, artist=artist, question=question, kind=kind).items():
        if not value.strip():
            raise ValueError(f"{field}: must not be empty")
    with Image.open(BytesIO(cover), formats=["PNG"]) as im:
        im.thumbnail((640, 360), Image.Resampling.NEAREST)
        thumb = BytesIO()
        im.convert("RGBA").save(thumb, "PNG")
    files = {digest(data) + suffix: data, digest(thumb.getvalue()) + ".png": thumb.getvalue()}
    row = dict(slug=slug, title=title, artist=artist, question=question, kind=kind,
               issue=issue, source=source, file=digest(data) + suffix, tab=tab,
               cover=digest(thumb.getvalue()) + ".png")
    return row, files


def first_frame(item):
    with Image.open(BytesIO(base64.b64decode(item["image"]))) as im:
        cover = BytesIO()
        im.crop((0, 0, item["w"], item["h"])).save(cover, "PNG")
        return cover.getvalue()


def preview(args, source):
    data = read_file(args.file)
    suffix = args.file.suffix
    cover = data if suffix == ".png" else None
    if args.strip:
        path = args.file.absolute()
        if suffix != ".png" or not path.is_relative_to(ROOT):
            raise ValueError("strip: use a project PNG paired with a trusted Lua timeline")
        group = "Studies" if path.is_relative_to(ROOT / "docs/art/studies") else "Sprites"
        item = gallery.entry(ArtContext.from_env(ROOT), group, path)
        if len(item["ms"]) < 2:
            raise ValueError(f"{path}: no animation found")
        data, cover, suffix = gallery.page([item]).encode(), first_frame(item), ".html"
    if args.cover:
        if args.cover.suffix != ".png":
            raise ValueError("cover: expected a PNG")
        cover = read_file(args.cover)
    if cover is None:
        raise ValueError("cover: include --cover still.png for an interactive preview")
    return prepare(args.slug, args.title, args.artist, args.ask, args.kind, args.issue,
                   source, data, suffix, cover, args.tab)


def monster_preview(ctx, source):
    from playwright.sync_api import sync_playwright

    portraits = {}
    html = monsters.page(ctx, portraits=portraits)
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        tab = browser.new_page(viewport={"width": 1200, "height": 675}, offline=True,
                               reduced_motion="reduce")
        tab.set_content(html)
        tab.wait_for_selector(".card", timeout=5000)
        cover = tab.screenshot()
        browser.close()
    entry, blobs = prepare("monster-library", "Monster Library", "Creative Director",
                           "Which forms fit the habitat and the encounter?",
                           "Monster Library", None, source, html.encode(), ".html", cover)
    blobs.update(portraits)
    return entry, blobs


def library(ctx, source):
    """Reuse the gallery player, with one small page per searchable asset."""
    if (ctx.root / "docs/production/monster-library").is_dir():
        yield monster_preview(ctx, source)
    for item in gallery.items(ctx):
        path = Path(item["path"])
        name = path.parent.name
        if path.stem not in ("render", name):
            name += " · " + path.stem
        yield prepare("asset-" + digest(item["path"].encode())[:20],
                      name.replace("-", " ").title(), "Art Studio", item["path"],
                      item["group"], None, source, gallery.page([item]).encode(),
                      ".html", first_frame(item))


def publish(site, entries=(), stage="library", change=None):
    """Serialize concurrent artists. Publish complete files before swapping the manifest."""
    site.mkdir(mode=0o700, parents=True, exist_ok=True)
    files = site / "files"
    files.mkdir(exist_ok=True)
    manifest = site / "reviews.json"
    with (site / ".lock").open("a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        rows = json.loads(manifest.read_text()) if manifest.exists() else []
        latest = {r["slug"]: r for r in rows}
        result = []
        if change:
            revision, new_stage = change
            row = next((r for r in latest.values() if r["id"] == revision), None)
            if not row:
                raise ValueError("Unknown or superseded revision. Check the latest preview.")
            row["stage"] = new_stage
            result.append(row)
        for entry, blobs in entries:
            previous = latest.get(entry["slug"])
            # Retrying the same export cannot reset a decision or create a review.
            if previous and all(previous[k] == v for k, v in entry.items() if k != "source"):
                result.append(previous)
                continue
            if previous and previous["issue"] != entry["issue"]:
                raise ValueError(f"{entry['slug']}: keep the same issue or use a new slug")
            for name, blob in blobs.items():
                target = files / name
                if not target.exists():
                    atomic(target, blob)
                elif target.is_symlink() or target.read_bytes() != blob:
                    raise ValueError(f"Corrupt published file {name}")
            version = previous["version"] + 1 if previous else 1
            row = dict(entry, version=version, stage=stage, id=f"{entry['slug']}.{version}",
                       date=datetime.now(timezone.utc).isoformat(timespec="seconds"))
            rows.append(row)
            latest[row["slug"]] = row
            result.append(row)
        atomic(site / "index.html", Path(__file__).with_name("review.html").read_bytes())
        atomic(manifest, json.dumps(rows, ensure_ascii=False, indent=2).encode())
        return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--home", type=Path, default=HOME, help="private state outside the checkout")
    sub = parser.add_subparsers(dest="action", required=True)
    add = sub.add_parser("publish", help="publish a trusted standalone HTML or PNG")
    add.add_argument("slug")
    add.add_argument("file", type=Path)
    add.add_argument("--cover", type=Path)
    add.add_argument("--strip", action="store_true", help="play a trusted Pixelaite timeline")
    add.add_argument("--tab", default="")
    add.add_argument("--issue", type=int)
    add.add_argument("--stage", choices=STAGES, required=True)
    for name in ("title", "kind", "artist", "ask"):
        add.add_argument("--" + name, required=True)
    update = sub.add_parser("stage", help="update one exact current revision on the local index")
    update.add_argument("revision")
    update.add_argument("stage", choices=STAGES + DECISIONS)
    sub.add_parser("library", help="refresh searchable gallery assets from a trusted checkout")
    sub.add_parser("world", help="publish the world map with concept and pixel scenes")
    monster = sub.add_parser("monsters", help="publish the current Monster Library")
    mode = monster.add_mutually_exclusive_group()
    mode.add_argument("--out", type=Path, help="write standalone HTML instead of publishing")
    mode.add_argument("--check", action="store_true", help="validate only")
    sub.add_parser("index", help="install or refresh the static index")
    args = parser.parse_args()
    site = args.home / "public"
    if args.action == "stage":
        rows = publish(site, change=(args.revision, args.stage))
    elif args.action == "index":
        rows = publish(site)
    else:
        source = subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip()
        if args.action == "world":
            html, cover, files = world.build(ROOT, site)
            entry, blobs = prepare("world-art", "World map", "Art Studio",
                                   "Browse locations and compare concept art with pixel scenes.",
                                   "World atlas", None, source, html, ".html", cover)
            blobs.update(files)
            rows = publish(site, [(entry, blobs)])
        elif args.action == "monsters":
            ctx = ArtContext.from_env(ROOT)
            if args.check:
                monsters.package(ctx)
                print("Monster Library checked")
                return
            if args.out:
                atomic(args.out, monsters.page(ctx).encode())
                return
            rows = publish(site, [monster_preview(ctx, source)])
        elif args.action == "library":
            rows = publish(site, list(library(ArtContext.from_env(ROOT), source)))
        else:
            rows = publish(site, [preview(args, source)], stage=args.stage)
    address = args.home / "url"
    url = address.read_text().strip().rstrip("/") if address.exists() else "http://127.0.0.1:8765"
    if len(rows) == 1:
        row = rows[0]
        print(f"{url}/#{row['id']}  [{row['stage']}]  SHA-256 {row['file'].split('.')[0]}")
    else:
        print(f"{url}/  ({len(rows)} entries processed)")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError, ArtError, subprocess.CalledProcessError) as error:
        sys.exit(f"review: {error}")
