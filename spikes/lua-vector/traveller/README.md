# The Traveller in six vector assets

**Archived on 1 January 2027. Do not implement or merge.** The owner
rejected this design. See the [visual comparison and decision](../../../docs/art/studies/vector-traveller/).

This is a hand-drawn, right-facing standing pose for the
[Lua to vector study](../README.md). Six artists worked from the same
[Traveller reference](../../../docs/art/studies/traveller-refinish/README.md)
and shared attachment points. The SVG paths are the source for this experiment.
The art lock, game assets and player animation are unchanged.

## Inspect the figure

The art director's brief kept the swept copper ponytail, the break between
chin and collar, the two gold-edged mantle tips and the long stance.
Upper-left highlights and deep plum contours tie the drawings together.
The hand artist softened the knuckle contours after the first assembly.

| Source | Owns | Where it fits |
| --- | --- | --- |
| [Head](parts/head.svg) | Profile, ear, ponytail, tie, neck | Eye near (367, 121). Neck behind the cowl |
| [Mantle](parts/mantle.svg) | Both folds and gold binding | Attaches beneath the left side of the collar |
| [Tunic](parts/torso.svg) | Coat, belt, ivory cowl and brooch | Waist at y266–282. Brooch near (344, 191) |
| [Arms](parts/arms.svg) | Sleeves, bracers and hands | Shoulders near (305, 198) and (352, 200) |
| [Legs](parts/legs.svg) | Breeches and boots | Hips tucked under the belt. Soles meet y560 |
| [Field kit](parts/kit.svg) | Strap, bag and mana vial | Runs from the right clasp to the left hip |

Each SVG uses the full transparent 640 × 640 canvas. The common foot
anchor is (320, 560), equivalent to (32, 56) in the 64 × 64 game cell.
[assemble.py](assemble.py) interleaves nine groups to tuck the far arm
behind the torso and put the near arm over the field kit. The group overlaps apply only to this standing pose.

## Rebuild

From the worktree root, make a standalone transparent SVG using only
the Python standard library.

```sh
out="$(mktemp -d)"
study=spikes/lua-vector/traveller
python3 "$study/assemble.py" "$out"
echo "$out/traveller.svg"
```

For the interactive sheet, use the parent study's background export.
Only the original pixel environments enter this comparison. Reuse an
existing data.json by setting `backgrounds` to its folder and skipping
the parent build.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
python="$main/.venv/bin/python"
backgrounds="$(mktemp -d)"
"$python" spikes/lua-vector/build.py "$backgrounds"
"$python" "$study/assemble.py" "$out" --backgrounds "$backgrounds/data.json"
"$python" "$study/check.py" "$out"
echo "$out/index.html"
```

Select a thumbnail to see a single part and download its editable SVG.
Select **Full figure** to restore the complete assembly. Compare on both
backdrops, then use **Original** and **Vector** in the hunting ground.
The 1×, 2× and 3× examples use the first idle pose on a common floor.

The Chromium check verifies all seven downloads against their sources,
measures the baseline, checks each room at native size, inspects phone
layout and captures review stills outside the checkout.
