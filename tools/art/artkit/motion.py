"""Inspect a tagged Pixelaite clip, including optional actor/FX registration."""
from pathlib import Path

from PIL import Image, ImageDraw

from artkit.images import composite, layer_frames
from artkit.lua import ArtError, run_sprite


def clip(ctx, source, tag):
    path = Path(source).resolve()
    if not path.is_relative_to(ctx.root) or path.suffix != ".lua" or not path.is_file():
        raise ArtError("expected a Lua sprite inside the workspace")
    data = run_sprite(ctx, path, seed=1)
    matches = [t for t in data["tags"] if t["name"] == tag]
    if len(matches) != 1:
        raise ArtError(f"expected one tag {tag!r} in {path.name}")
    start, end = matches[0]["from"], matches[0]["to"]
    if not 1 <= start <= end <= len(data["frames"]):
        raise ArtError(f"invalid range for {tag}")
    data["frames"] = data["frames"][start - 1:end]
    ms = [f["duration"] for f in data["frames"]]
    if any(d <= 0 for d in ms):
        raise ArtError(f"nonpositive duration in {tag}")
    size = data["w"], data["h"]
    return composite([layer_frames(data)], None, len(ms), size), ms


def contacts(frames, floor, travel):
    """Report world x of the occupied sole pixels. Empty rows allow flight."""
    rows = []
    for i, frame in enumerate(frames):
        if not 0 < floor <= frame.height:
            raise ArtError("floor must be within the frame or at its lower edge")
        alpha = frame.getchannel("A")
        bounds = alpha.getbbox()
        if bounds and bounds[3] > floor:
            raise ArtError(f"pose {i+1} crosses floor y={floor} at y={bounds[3]-1}")
        xs = [str(x + i * travel) for x in range(frame.width) if alpha.getpixel((x, floor-1))]
        rows.append(",".join(xs) or "air")
    return rows


def sheet(frames, ms, overlay=None, start=1, offset=(0, 0), scale=1):
    """Place both canvases in their union, preserving negative overlay offsets."""
    w, h = frames[0].size
    x, y = offset
    left = top = 0
    if overlay:
        fx, times = overlay
        if start < 1 or start + len(fx) - 1 > len(frames):
            raise ArtError("overlay extends outside the selected clip")
        if ms[start-1:start-1+len(times)] != times:
            raise ArtError("overlay durations differ from actor poses")
        left, top = min(0, x), min(0, y)
        w, h = max(w, x+fx[0].width)-left, max(h, y+fx[0].height)-top
    cols = min(len(frames), max(1, 1200 // (w*scale)), 8)
    tw, th = max(76, w*scale), h*scale + 16
    size = cols*tw, ((len(frames)+cols-1)//cols)*th
    if size[0]*size[1] > 32_000_000:
        raise ArtError("sheet too large, use a smaller scale or shorter clip")
    out = Image.new("RGB", size, "#201b2b")
    draw = ImageDraw.Draw(out)
    for i, frame in enumerate(frames):
        tile = Image.new("RGBA", (w, h), "#837484" if i % 2 else "#716679")
        tile.alpha_composite(frame, (-left, -top))
        if overlay and 0 <= i+1-start < len(fx):
            tile.alpha_composite(fx[i+1-start], (x-left, y-top))
        u, v = i % cols * tw, i // cols * th
        out.paste(tile.resize((w*scale, h*scale), Image.Resampling.NEAREST), (u, v))
        draw.text((u+2, v+h*scale), f"{i+1}  {ms[i]}ms", fill="white")
    return out


def cmd_motion(ctx, args):
    frames, ms = clip(ctx, args.source, args.tag)
    if args.travel and args.floor is None:
        raise ArtError("--travel requires --floor")
    if args.floor is not None:
        for i, row in enumerate(contacts(frames, args.floor, args.travel), 1):
            print(f"pose {i} ground x: {row}")
    if not args.overlay and (args.start != 1 or any(args.offset)):
        raise ArtError("--start and --offset require --overlay")
    fx = clip(ctx, *args.overlay) if args.overlay else None
    image = sheet(frames, ms, fx, args.start, args.offset, args.scale)
    path = Path(args.out)
    protected = (ctx.assets, ctx.root / "docs/art/studies")
    if (path.suffix.lower() != ".png" or path.is_symlink()
            or any(path.resolve().is_relative_to(folder) for folder in protected)
            or (path.exists() and (not path.is_file() or path.stat().st_nlink != 1))):
        raise ArtError("choose a scratch PNG outside assets and docs/art/studies")
    path.parent.mkdir(parents=True, exist_ok=True)
    image.save(path)
    print(f"{args.tag}: {len(ms)} poses, {sum(ms)} ms, {args.scale}x, wrote {path}")
    return 0
