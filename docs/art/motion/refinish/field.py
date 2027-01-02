"""Pack the Traveller for the live Spring renderer, reusing the locked joint keys."""
import argparse
import json
import os
from pathlib import Path
import sys
import tempfile

from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
STUDY = HERE.parents[1] / "studies/traveller-refinish"
PLAY = HERE.parent / "play"
BASE = ROOT / "internal/travellerframes"
sys.path.insert(0, str(HERE.parent))
from render import ArtContext, combat_rows, output, painter as composite, run_sprite, strip


def render(ctx, source, compose=composite):
    with tempfile.TemporaryDirectory() as tmp:
        script = Path(tmp) / "field.lua"
        script.write_text(source)
        data = run_sprite(ctx, script, seed=1)
    draw = compose(data)
    return draw(), draw, data["tags"]


def put(grid, start, cells):
    cols = grid.width // 64
    for i, cell in enumerate(cells, start):
        grid.paste(cell, (i % cols * 64, i // cols * 64))


# The approved Lua files predate the new painter. Take their joint tables and
# calls to draw verbatim, so we never maintain two versions of a transition.
def fragment(text, start, end=None):
    if text.count(start) != 1 or (end and text.count(end) != 1):
        raise ValueError(f"Check the motion source boundaries for {start!r}")
    return text[text.index(start):text.index(end) if end else None]


def transitions(ctx, painter, name, first, size, compose=composite):
    keys = fragment((PLAY / f"{name}.lua").read_text(), first)
    frames, _, _ = render(ctx, painter + """
local count=0
local function draw(body,near,far,front,rear)
  count=count+1
  paint("Transition",count,body,near,far,front,rear)
  s:duration(count,40)
end
""" + keys, compose)
    if len(frames) != size:
        raise ValueError(f"Unexpected {name} frame count")
    return frames


def combat(ctx, painter, clips, legs, compose=composite):
    source = (PLAY / "combat.lua").read_text()
    keys = fragment(source, "local gait={", "local function draw(")
    rows = fragment(source, "local index=ROW or 1")
    atlas, parts = combat_rows(ctx, painter + "local pose=require('arcane.pose')\n" + keys + """
local function draw(cell,walk,k,run,air,hit)
  local n=k+1
  local name=hit==strike[n] and 'BasicAttack' or hit==heavy[n] and 'HeavyStrike'
          or hit==pulse[n] and 'PalmWave' or 'Hurt'
  local body,near,far,front,rear,shift,rise=joints(revision,n,hit)
  -- A moving belt can compress the chest. Keep both hands on the effect clock.
  local dy=math.max(0,body[1]-rise-3)
  body[1]=body[1]-dy
  local function hand(key)
    return {key[1],key[2]+dy,key[3],key[4]+dy}
  end
  paint(name,n,body,hand(near),hand(far),front,rear,shift,nil,rise)
end
""" + rows, compose)
    # Column zero uses the reviewed standing gestures including their hand shapes.
    actions = clips["BasicAttack"] + clips["HeavyStrike"] + clips["PalmWave"] + clips["Hurt"]
    for row, cell in enumerate(actions):
        put(atlas, row * 55, [cell])
    put(parts, 872, legs["Walk"])
    put(parts, 908, legs["Run"])
    return atlas, parts


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    px = Path("tools/pixelaite/px/px.lua")
    if not (ROOT / px).exists():
        os.environ.setdefault("PIXELAITE_PX", str(ROOT.parents[1] / px))
    ctx = ArtContext.from_env(ROOT)

    def save(name, image):
        target = BASE if name == "field" else HERE
        print(name, flush=True)
        output(image, target / (name + ".png"), args.check)

    pack(ctx, save)


def pack(ctx, save, prelude="", compose=composite):
    study = (STUDY / "traveller.lua").read_text()
    painter = prelude + fragment(study, "local palette =", 'clip("Idle",24,100')
    # The original interrupted jumps and aerial combat trail the toe one
    # pixel farther forward than the free leg on the Spring running cycle.
    painter += 'boots.trail = {".rhb...",".bhb...","..bhb..","...bhb.","....bh.",".....bb"}\n'
    source = study.rstrip().removesuffix("return s") + (HERE / "movement.lua").read_text()
    frames, draw, tags = render(ctx, prelude + source + "\nreturn s\n", compose)
    if not prelude:
        output(strip(frames[:237]), STUDY / "traveller.png", True)
    feet = draw(["far leg", "near leg"])
    clips = {t["name"]: frames[t["from"]-1:t["to"]] for t in tags}
    legs = {t["name"]: feet[t["from"]-1:t["to"]] for t in tags}

    # Keep the offsets from travellerview/smooth.go. A–F retain their own grids.
    motion = Image.new("RGBA", (24 * 64, 38 * 64))
    put(motion, 156, clips["Walk"])
    start = 444
    for name in ("REFJump", "Leap", "REFLand", "BrakeLeap", "REFCatch", "REFBlock",
                 "REFTap", "Run", "REFLaunch", "REFRecover", "REFTurn1", "REFTurn2", "REFTurn3"):
        put(motion, start, clips[name])
        start += len(clips[name])
    if start != 908:
        raise ValueError("Unexpected Spring layout")
    save("study", motion)
    air = transitions(ctx, painter, "air", "local vertical={", 59, compose)
    save("air", strip(air))
    save("stride", strip(transitions(ctx, painter, "stride", "local relaxedLegs={", 29, compose)))
    save("walk", strip(clips["Walk"][::3]))

    # Preserve the shared flashes and unused archival tags pixel for pixel.
    atlas = Image.open(BASE / "atlas.png").convert("RGBA")
    if prelude:
        atlas = Image.new("RGBA", atlas.size)
    poses = {"Idle": clips["Idle"], "Walk": clips["Walk"][::3], "Run": clips["Run"][::6],
             "StartJump": air[:3], "Jump": air[3:9], "Fall": air[9:14],
             "Land": air[14:18] + clips["Idle"][:1]}
    for name in ("BasicAttack", "HeavyStrike", "PalmWave", "Hurt"):
        poses[name] = clips[name] + clips["Idle"][:1]
    for tag in json.loads((BASE / "timing.json").read_text())["tags"]:
        cells = poses.get(tag["name"])
        if cells:
            if len(cells) != tag["to"] - tag["from"] + 1:
                raise ValueError(f"Unexpected timing for {tag['name']}")
            put(atlas, tag["from"] - 1, cells)
    save("field", atlas)
    attacks, parts = combat(ctx, painter, clips, legs, compose)
    save("combat", attacks)
    save("combat-layers", parts)


if __name__ == "__main__":
    main()
