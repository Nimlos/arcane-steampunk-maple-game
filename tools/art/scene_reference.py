"""Build an offline, immutable comparison set in the *trusted* studio checkout.

A reference is only a proposal until its digest is pinned outside the candidate.
Run in the gallery sandbox. The candidate verifier never executes scene code.
"""
import argparse
import base64
import json
from pathlib import Path

from playwright.sync_api import sync_playwright

import scene
import scene_packets
from scene_motion import PROFILES, schedule, validate_profile
from scene_proof import inventory, renderer, pixels, sha


def source_files(layout, profile):
    files = set()
    for layer in layout["layers"]:
        image = Path(layer["image"])
        files.add(image)
        if "animation" in layer:
            source = image.with_suffix(".lua")
            if image.name == "render.png" and image.parts[0] == "assets":
                source = image.with_name("sprite.lua")
            files.add(source)
    if "target" in layout:
        files.add(Path("docs/art/targets") / (layout["target"] + ".png"))
    if profile["hud"] == "expedition":
        files.update(map(Path, ("tools/art/spawn-bars.json", "data/maps/box-expedition.tmj",
                                "internal/hud/hud.go")))
    return sorted(files)


def pose(layer, clip, camera, ms, width):
    """Integer oracle independent of the JavaScript player. Return x, y and strip index."""
    x = layer["x"] - (camera * layer.get("parallax", 100) + 50) // 100
    i = 0
    if clip:
        anim = layer["animation"]
        t = (ms * anim.get("speed", 100) // 100 + anim.get("offsetMs", 0)) % sum(clip["ms"])
        i = clip["start"]
        for delay in clip["ms"]:
            if t < delay:
                break
            t -= delay
            i += 1
        period = anim.get("travelMs")
        if period:
            w = max(1, (clip["width"] * layer.get("scale", 100) + 50) // 100)
            span = width + w
            x = (x + w + (ms % period) * span // period) % span - w
    return [x, layer["y"], i]


def probes(bundle):
    """Check both neighbours of each first-cycle transition, even at an offset wrap."""
    times = {0}
    for layer in bundle["scene"]["layers"]:
        clip = bundle["clips"].get(layer["id"])
        if not clip:
            continue
        anim = layer["animation"]
        duration = sum(clip["ms"])
        offset = anim.get("offsetMs", 0)
        speed = anim.get("speed", 100)
        end = 0
        for delay in clip["ms"]:
            end += delay
            distance = (end - offset) % duration or duration
            tick = (distance * 100 + speed - 1) // speed
            times.update((tick - 1, tick, tick + 1))
        if anim.get("travelMs"):
            period = anim["travelMs"]
            times.update((period - 1, period, period + 1))
    return sorted(times)


def check_poses(page, bundle, samples):
    layout = bundle["scene"]
    layers = layout["layers"]
    for start in range(0, len(samples), 128):
        chunk = samples[start:start+128]
        observed = page.evaluate("""samples => samples.map(([x, t]) => {
            el('camera').value = x
            if (+el('camera').value !== x) throw Error('Camera clamped')
            return scene.layers.map(layer => {
                const c = clips.get(layer.id)
                return [screenX(layer,c,t), layer.y, c ? frameAt(c,layer.animation,t) : 0]
            })
        })""", chunk)
        for (x, t), states in zip(chunk, observed, strict=True):
            for layer, actual in zip(layers, states, strict=True):
                expected = pose(layer, bundle["clips"].get(layer["id"]), x, t, layout["width"])
                if expected != actual:
                    raise ValueError(f"{layer['id']} X{x} t{t} expected {expected}, got {actual}")


def render(browser, out, slug, bundle, layout_digest):
    page = browser.new_page(offline=True)
    try:
        page.set_content(scene.page(bundle))
        page.wait_for_selector("#png[href]", state="attached")
        frames = list(schedule(bundle))
        samples = sorted({(x, t) for _, x, t in frames} | {(0, t) for t in probes(bundle)})
        check_poses(page, bundle, samples)
        rows = [layout_digest]
        total = 0
        for phase, x, t in frames:
            prefix = "" if phase == "stop" else phase + "-"
            name = f"scene-{slug}-{prefix}x{x}-t{t}.png"
            data = page.evaluate("""([x,t]) => {
                el('camera').value = x
                seek(t)
                return el('png').href.split(',')[1]
            }""", [x, t])
            blob = base64.b64decode(data, validate=True)
            total += len(blob)
            if len(blob) > 16*1024**2 or total > 256*1024**2:
                raise ValueError("reference exceeds gallery budget")
            (out / name).write_bytes(blob)
            rows.append(f"{sha(blob)} {name}")
        index = out / f"scene-{slug}-motion.md"
        index.write_text("\n".join(rows) + "\n")
        scene_packets.build(out, slug, bundle, index)
        return len(samples)
    finally:
        page.close()


def export(root, slug, layout_path, revision, out, dependencies):
    out = out.resolve()
    if not revision.strip() or any(p.is_absolute() or ".." in p.parts for p in dependencies):
        raise ValueError("specify a revision and repository-relative dependencies")
    profile = PROFILES[slug]
    bundle = scene.pack(root, layout_path)
    validate_profile(profile, bundle)
    layout = bundle["scene"]
    paths = set(source_files(layout, profile)) | set(dependencies)
    # Lua may require any module under assets. Bind this small search tree too.
    paths.update(p.relative_to(root) for p in (root / "assets").rglob("*.lua"))
    files = {str(p): sha(scene.local(root, root / p).read_bytes()) for p in sorted(paths)}
    out.mkdir(exist_ok=False)
    with sync_playwright() as pw:
        browser = pw.chromium.launch()
        samples = render(browser, out, slug, bundle, sha(layout_path.read_bytes()))
        version = browser.version
        browser.close()
    record = dict(version=1, revision=revision, slug=slug, layout=layout,
                  clips=bundle["clips"], files=files, profile=json.loads(json.dumps(profile)),
                  renderer=renderer(root), chromium=version, samples=samples)
    rows = inventory(out, record, sha(layout_path.read_bytes()))
    record["images"] = {name: [digest, pixels(out / name, size)]
                        for name, (digest, size) in rows.items()}
    manifest = json.dumps(record, sort_keys=True, separators=(",", ":")).encode()
    (out / "reference.json").write_bytes(manifest)
    print(f"{slug} revision={revision} poses={samples} images={len(rows)} sha256={sha(manifest)}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("slug", choices=PROFILES)
    parser.add_argument("layout", type=Path)
    parser.add_argument("revision")
    parser.add_argument("out", type=Path)
    parser.add_argument("--dependency", action="append", type=Path, default=[])
    args = parser.parse_args()
    export(Path.cwd(), args.slug, Path.cwd()/args.layout, args.revision, args.out, args.dependency)
