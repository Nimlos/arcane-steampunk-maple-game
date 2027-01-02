"""Pack the eye anchor, occlusion and dye instructions for each live player cel.

The Lua artists supply both cuts, and the same pose and layer packers as the
reviewed sheets place them. No frame lists or animation clocks live here.
"""
import argparse
import json
import os
from pathlib import Path

from PIL import Image

import field
from render import ArtContext, output, strip

DEST = field.ROOT / "internal/avatar/data"
# The first ten palette entries encode the five hair positions and flinch.
ANCHOR = """
local function FITTING(c,x,y,lag,hurt)
  local phase = math.max(-2,math.min(2,math.floor(lag+.5)))+3
  c:px(x,y,require('palette')[phase+(hurt and 5 or 0)][1])
end
"""

# The first and last inks run from deepest shadow to the lit edge. Respect
# layer boundaries: the Vanguard's sword shares blue inks with the coat.
RAMPS = {
    "traveller": (("shadow", "skin_d", "skin", "skin_l"),
                  ("indigo", "iris", "blue", "lilac")),
    "machinist": (("shade", "skin_d", "sand", "skin_l"),
                  ("wine", "fold", "ruby", "edge")),
    "vanguard": (("umber", "cheek", "apricot", "warm"),
                 ("indigo", "iris", "blue", "sky")),
}
FIXED = {"slab", "glove glint", "visor", "guard", "feed", "ballast", "bag and vial"}


class Fitting:
    def __init__(self, job):
        self.job = job
        self.palette = None

    def __call__(self, data):
        inks = data["palette"]
        names = {p["name"]: i for i, p in enumerate(inks, 1)}
        colors = [0] + [p["r"] << 16 | p["g"] << 8 | p["b"] for p in inks]
        skin, cloth = RAMPS[self.job]
        if len(colors) > 240:
            raise ValueError("Palette overlaps variable inks")
        palette = {"inks": colors, "cloth": [colors[names[n]] for n in cloth]}
        if self.job == "machinist":
            palette["cloth"].append(colors[names["flame"]])
        if self.palette and self.palette != palette:
            raise ValueError("Different palettes within a job")
        self.palette = palette
        mapping = bytearray(range(256))
        for i, name in enumerate(skin + cloth):
            mapping[names[name]] = 240 + i
        # Treat the orange sleeve middle as the sunlit side of a dyed fold.
        if self.job == "machinist":
            mapping[names["flame"]] = 248
        w, h = data["w"], data["h"]
        order = data["layers"]

        def pack(frame, layers):
            cels = frame["cels"] or {}
            base, broad, in_front = (bytearray(w*h) for _ in range(3))
            anchor = None
            for name in layers:
                if name not in cels:
                    continue
                cel = bytes(cels[name])
                if name == "head":
                    if not any(cel):
                        continue
                    idx, = (i for i, n in enumerate(cel) if n)
                    anchor = idx % w, idx // w, cel[idx]
                    continue
                if name not in FIXED:
                    cel = cel.translate(mapping)
                for i, n in enumerate(cel):
                    if n:
                        broad[i] = n
                        if name != "broad":
                            base[i] = n
                        if anchor:
                            in_front[i] = 2 if name == "visor" else 1

            # One rectangular upload can change a whole pose. R and G are the
            # two cuts, B marks visible head pixels. Keep unchanged inks inside
            # the rectangle too, so no GPU readback is needed after a change.
            mask = bytearray(w*h*4)
            left, top, right, bottom = w, h, 0, 0
            if anchor:
                x, y, phase = anchor
                if not 1 <= phase <= 10 or base[0] or broad[0]:
                    raise ValueError(f"Bad eye marker {anchor}")
                mask[:4] = bytes((*anchor, 255))
                # Include the longest lock of the earlier ponytail so switching
                # to a short style also restores any cloth behind that curl.
                left, top = max(0, x-21), max(1, y-8)
                right, bottom = min(x+7, w), min(y+10, h)
            for i, (a, b) in enumerate(zip(base, broad)):
                if a != b or a >= 240 or in_front[i] == 2:
                    v, u = divmod(i, w)
                    left, top = min(left, u), min(top, v)
                    right, bottom = max(right, u+1), max(bottom, v+1)
            if left < right:
                if top == 0:
                    raise ValueError("The first row is reserved for placement information")
                mask[4:8] = bytes((left, top, right, 255))
                mask[8:12] = bytes((bottom, 0, 0, 255))
                for v in range(top, bottom):
                    for u in range(left, right):
                        i = v*w+u
                        can_draw = int(bool(anchor) and not in_front[i] and
                                       x-18 <= u < x+6 and y-7 <= v < y+9)
                        mask[4*i:4*i+4] = bytes((base[i], broad[i], can_draw, 255))
            return Image.frombytes("RGBA", (w, h), bytes(mask))

        def draw(only=None):
            names = order if only is None else [n for n in order if n in only or
                                                 (n == "broad" and "torso" in only)]
            return [pack(f, names) for f in data["frames"]]

        return draw


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    parser.add_argument("jobs", nargs="*")
    args = parser.parse_args()
    px = Path("tools/pixelaite/px/px.lua")
    if not (field.ROOT / px).exists():
        os.environ.setdefault("PIXELAITE_PX", str(field.ROOT.parents[1] / px))
    ctx = ArtContext.from_env(field.ROOT)
    if not args.check:
        DEST.mkdir(parents=True, exist_ok=True)

    def save(name, grid):
        print(name, flush=True)
        output(grid, DEST / (name + ".png"), args.check)

    for job in args.jobs or ("machinist", "vanguard", "traveller"):
        packer = Fitting(job)
        if job == "traveller":
            field.pack(ctx, save, ANCHOR, packer)
        else:
            filename = {"machinist": "operator.lua", "vanguard": "guard.lua"}[job]
            source = (field.STUDY.parent / job / filename).read_text()
            frames, _, _ = field.render(ctx, ANCHOR + source, packer)
            save(job, strip(frames))
        path = DEST / (job + ".json")
        content = json.dumps(packer.palette) + "\n"
        if args.check:
            if content != path.read_text():
                raise SystemExit(f"Palette differs from its source: {path}")
        else:
            path.write_text(content)


if __name__ == "__main__":
    main()
