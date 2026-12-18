"""Read-only shadow comparison. No job state, model calls, publishing or approval."""
import argparse
import hashlib
from io import BytesIO
from itertools import groupby
import json
from pathlib import Path
import sys

import PIL
from PIL import Image, ImageChops

from artkit.context import ArtContext

from scene_motion import schedule


class Hold(ValueError):
    """The trusted inputs or current checkout need reconciliation before comparison."""


class Difference(ValueError):
    """The intact capture or candidate layout differs from the reference."""


def sha(blob):
    return hashlib.sha256(blob).hexdigest()


def renderer(root):
    tools = Path(__file__).resolve().parent
    files = {name: sha((tools / name).read_bytes()) for name in (
        "scene.py", "scene.html", "artkit/timeline.py", "artkit/lua.py", "scene_motion.py",
        "scene_packets.py", "inspect_scene.py", "gallery_check.py", "scene_proof.py")}
    return dict(tools=files, pillow=PIL.__version__, px=sha(ArtContext.from_env(root).px_lua.read_bytes()))


def read(root, name, limit=16*1024**2):
    path = root / name
    if (path.resolve() != path or not path.is_relative_to(root) or not path.is_file()
            or path.stat().st_size > limit):
        raise ValueError(f"missing, linked or oversized evidence {name}")
    return path.read_bytes()


def rgba(data, size):
    with Image.open(BytesIO(data), formats=["PNG"]) as image:
        if image.size != tuple(size):
            raise ValueError(f"unexpected image size {image.size}, expected {size}")
        return image.convert("RGBA")


def pixels(path, size):
    return sha(rgba(path.read_bytes(), size).tobytes())


def same_json(left, right):
    # Preserve type distinctions such as true vs 1, and all array order.
    return json.dumps(left, sort_keys=True) == json.dumps(right, sort_keys=True)


def inventory(folder, record, layout_digest):
    """Reconstruct the exact raw and variant schedule. Never follow candidate filenames."""
    slug = record["slug"]
    profile = record["profile"]
    scene = record["layout"]
    index = read(folder, f"scene-{slug}-motion.md")
    manifest = json.loads(read(folder, f"scene-{slug}-sheets.md"))
    if manifest["index"] != sha(index) or not same_json(manifest["profile"], profile):
        raise ValueError("unbound motion index or fixture profile")
    if not same_json(manifest["clips"], record["clips"]):
        raise Difference("resolved animation timeline differs")
    rows = index.decode().splitlines()
    if not rows or rows[0] != layout_digest:
        raise ValueError("capture belongs to a different layout")
    width, height = scene["width"], scene["height"]
    cols, lines = 2 if width <= 640 else 1, 2 if height <= 360 else 1
    if manifest["grid"] != [cols, lines]:
        raise ValueError("wrong grid")
    frames = list(schedule(dict(scene=scene, clips=record["clips"])))
    if len(rows) != len(frames)+1:
        raise ValueError("incomplete frame schedule")
    expected = {}
    groups = []
    for (phase, x, t), row in zip(frames, rows[1:], strict=True):
        prefix = "" if phase == "stop" else phase + "-"
        name = f"scene-{slug}-{prefix}x{x}-t{t}.png"
        digest, actual = row.split()
        if actual != name or name in expected:
            raise ValueError(f"missing or out-of-order frame {name}")
        expected[name] = digest, (width, height)
        groups.append(f"x{x}" if phase == "stop" else phase)
    sheets = iter(manifest["sheets"])
    start = 0
    for group, items in groupby(groups):
        remaining = len(list(items))
        while remaining:
            count = min(remaining, cols*lines)
            sheet = next(sheets, None)
            if not sheet or (sheet["start"], sheet["count"], sheet["group"]) != (start, count, group):
                raise ValueError(f"wrong sheet coverage at {start}")
            sizes = {"raw": (width*cols, height*lines)}
            if profile["hud"] == "expedition":
                sizes["hud"] = sizes["raw"]
            details = profile.get("details")
            if details:
                sizes["detail"] = sum(d[2] for d in details), count*max(d[3] for d in details)
            if sheet["images"].keys() != sizes.keys():
                raise ValueError(f"wrong variants at {start}")
            for mode, size in sizes.items():
                name = f"sheet-{slug}-{group}-{start:04}-{mode}.png"
                expected[name] = sheet["images"][mode], size
            start += count
            remaining -= count
    if next(sheets, None) is not None:
        raise ValueError("unexpected extra sheet")
    for name, (digest, _) in expected.items():
        if sha(read(folder, name)) != digest:
            raise ValueError(f"corrupt evidence {name}")
    return expected


def evidence(root, folder, slug, bundle, layout_digest, chromium):
    """Measure gallery outputs inside the judge sandbox, never decode job images on the host."""
    from scene_motion import PROFILES
    data = dict(slug=slug, layout=bundle["scene"], clips=bundle["clips"],
                profile=json.loads(json.dumps(PROFILES[slug])),
                renderer=renderer(root), chromium=chromium)
    rows = inventory(folder, data, layout_digest)
    data["images"] = {name: [digest, pixels(folder / name, size)]
                      for name, (digest, size) in rows.items()}
    return data


def report_difference(reference, name, data, size, wanted, out, neighbours):
    original = rgba(read(reference, name), size)
    if sha(original.tobytes()) != wanted:
        raise ValueError(f"damaged reference image {name}")
    actual = rgba(data, size)
    delta = ImageChops.difference(original, actual)
    # Include colour-only changes when both alpha channels are identical.
    mask = Image.new("L", size)
    for channel in delta.split():
        mask = ImageChops.lighter(mask, channel)
    box = mask.getbbox()
    if box is None:
        raise ValueError(f"inconsistent reference digest {name}")
    x, y, r, b = box
    crop = max(0, x-12), max(0, y-12), min(size[0], r+12), min(size[1], b+12)
    if out:
        out.mkdir(exist_ok=False)
        original.crop(crop).save(out / "expected.png")
        actual.crop(crop).save(out / "actual.png")
        mask.crop(crop).point(lambda p: 255 if p else 0).save(out / "changed.png")
        (out / "context.json").write_text(json.dumps(
            dict(image=name, bounds=box, crop=crop, sequence=neighbours), indent=2))
    raise Difference(f"{name} changed bounds {box}, comparison crop {crop}")


def verify(reference, pin, root, layout_path, folder, out=None):
    raw = read(reference, "reference.json")
    if sha(raw) != pin:
        raise Hold("reference does not match trusted delivery digest")
    record = json.loads(raw)
    if record["version"] != 1 or not record["revision"] or record["renderer"] != renderer(root):
        raise Hold("unversioned reference or changed renderer, review the delivery")
    for name, digest in record["files"].items():
        if not (root / name).is_file() or sha(read(root, name)) != digest:
            raise Hold(f"delivery input changed {name}")
    layout = read(root, layout_path)
    if not same_json(json.loads(layout), record["layout"]):
        raise Difference("ordered layout differs from approved scene")
    items = inventory(folder, record, sha(layout))
    if items.keys() != record["images"].keys() or not items:
        raise ValueError("reference coverage mismatch")
    decoded = 0
    ordered = list(items)
    for i, (name, (digest, size)) in enumerate(items.items()):
        encoded, wanted = record["images"][name]
        # An exact match reuses the trusted decode. No mutable success cache.
        if digest == encoded:
            continue
        data = read(folder, name)
        decoded += 1
        if sha(rgba(data, size).tobytes()) != wanted:
            neighbours = [n for n in ordered[max(0, i-1):i+2]
                          if n.partition("-")[0] == name.partition("-")[0]]
            report_difference(reference, name, data, size, wanted, out, neighbours)
    return dict(revision=record["revision"], images=len(items), decoded=decoded,
                raw=sum(name.startswith("scene-") for name in items))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path)
    parser.add_argument("sha256", help="from a trusted approval record outside the job")
    parser.add_argument("layout", type=Path, help="path inside the input tree")
    parser.add_argument("gallery", type=Path)
    parser.add_argument("--root", type=Path, default=Path.cwd())
    parser.add_argument("--diff", type=Path, help="new directory outside the job")
    args = parser.parse_args()
    try:
        result = verify(args.reference.resolve(), args.sha256, args.root.resolve(),
                        args.layout, args.gallery.resolve(), args.diff)
    except Hold as exc:
        print("INTAKE", exc)
        return 2
    except Difference as exc:
        print("DIFFERENCE", exc)
        return 3
    except (ValueError, KeyError, TypeError, AttributeError, OSError) as exc:
        print("EVIDENCE", exc)
        return 4
    print("MATCH", json.dumps(result))
    return 0


if __name__ == "__main__":
    sys.exit(main())
