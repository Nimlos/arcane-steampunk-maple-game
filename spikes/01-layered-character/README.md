# Spike 1: layered character

A throwaway build that answers one question: can pixelaite scripts produce a base body plus
gear that line up, and can Ebitengine put them together at runtime?

Answer: yes. The whole pipeline is about 200 lines of Python and 300 lines of Go.

## Run it

From the repository root:

```sh
python3 -m venv .venv && .venv/bin/pip install lupa pillow
git submodule update --init
cd spikes/01-layered-character
../../.venv/bin/python build.py     # art/*.lua -> game/assets/ and previews/
cd game && go run .                 # Arrows or A/D walk. 1, 2, 3 toggle hat, coat, sword
go run . -screenshot out.png        # scripted input, saves the screen, exits
```

## How it works

- `art/skeleton.lua` is the contract. It defines the 64x64 canvas, the master palette, the
  six frames (stand 2, walk 4), the draw order of every layer, and the anchors per frame.
- `art/body.lua`, `hat.lua`, `coat.lua`, and `sword.lua` each `require("skeleton")` and draw
  only their own layers, relative to anchors such as `head_top` and `hand_f`.
- `build.py` runs every script with pixelaite's `px.lua`, checks it against the skeleton,
  and writes one sheet per layer plus `manifest.json`.
- The game composes the worn parts into one image per frame when the equipment changes,
  caches the result, and draws only the cached frame.

## Findings

- **Anchors are needed only while drawing.** Every part shares the canvas, so the game
  stacks layers without knowing any anchor. Gear authors never use absolute pixels.
- **The palette lock comes for free.** The skeleton owns the palette, so every part uses it.
- **Rigid gear is cheap.** The hat and sword are one drawing each, placed per frame.
- **Fitted gear works but needs care.** The coat sleeves follow the arms. The coat tails are
  rigid while the legs move, which looks stiff in the walk.
- **Rules are already checkable.** `build.py` rejects a part with the wrong canvas size,
  the wrong frame count, a layer that is not in the draw order, or an empty layer in a frame.
  These are the first deterministic rules a subagent can check against.
- **The art build is deterministic.** Two builds give the same hash.
- **48 px works with `px.lua`.** The art here is a first pass with no critique loop. It
  proves the fit, not the final look.

## What the real pipeline needs

- **Per-frame draw order.** One global order works for stand and walk. Attack animations need
  a sword that moves behind the body in some frames.
- **Trimmed atlases.** Each layer stores a full 64x64 canvas per frame, mostly empty. A packer
  should trim and pack them before the asset count grows.
- **A `require` path in pixelaite.** Its `render` command does not set `package.path`, so
  shared modules do not load. This spike uses its own runner. A small upstream change fixes it.
- **The critique loop.** Run the pixelaite render, critique, and edit loop per part, with the
  preview showing the part worn on the body.
