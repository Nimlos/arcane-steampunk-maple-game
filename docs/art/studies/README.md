# Direct art studies

The Meridian studies explore [Meridian Sunset v2](../targets/README.md).
They remain experiments outside the art lock. Open each study for source and rendering notes.

[First Crossing · approved animations](first-crossing-motion/) · [Playtest integration brief](first-crossing-motion/INTEGRATION.md)

[Animation guide](../animation-guide.md) · [Traveller runtime audit](first-crossing-motion/audit.md)

[Aether koi ferry · animated study](aether-koi/) · [Open the scene instructions](../scenes/README.md)

[![Aether train carriage](aether-train/carriage.png)](aether-train/)

## Archived studies

[The Traveller in vector](vector-traveller/) · 1 January 2027

We explored Lua export, a selective redraw and a six-part SVG illustration.
The owner rejected the vector direction. Keep the existing pixel art.

[Swallow Compass Traveller](swallow-compass/) · 22 December 2026

The 129-frame concept and 200-frame trial explored a saffron cape and a
compass needle that turns into a bird. We kept the
[First Crossing Traveller](first-crossing-motion/).

## Working directly with the artist

1. Pick one object and one visual question with the owner. Start a fresh branch
   and worktree from origin/main. Leave existing factory worktrees alone.
2. Write a temporary `issue.md` with the desired silhouette, scale, lighting,
   output paths and what to preserve. Include a line like
   `Visual target: meridian-sunset-v2` using an ID from
   [the approved registry](../targets/approved.json).
3. From the main checkout, run
   `factory/bin/artist-study .worktrees/<study> /path/to/issue.md`.
   This launches one isolated implementation at high effort. Use
   `--effort medium` to compare with the factory default. The runner can
   commit accepted files in the chosen worktree, including unverified work
   from a blocked artist. It leaves board and PM state alone. Compare the [metrics](../../../factory/README.md)
   in `factory/study-runs.jsonl` after each run.
4. Ask for deterministic Pixelaite Lua, a rendered PNG and a short README in
   one study folder. Use the [shared helpers](../../../assets/arcane/README.md).
   Save the first complete drawing early. Keep each successful pass before
   starting another so an interrupted run cannot lose the previous version.
5. Run `make -s gallery > /tmp/study.html` in the study worktree and open the resulting HTML
   locally. Publish the selected study on the [review desk](../../production/art-previews.md)
   for the owner. Use `--strip` for animation playback.
   Review the silhouette at 1× on light and dark backgrounds, then inspect
   edges at 2× or 4×. Compare with the target and the previous pass. Ask the
   owner which specific change to keep before expanding the scene.

## Preserving an approved pass

Extract reusable techniques only after approval. Keep unique details in the
drawing. From the worktree root, verify the refactor against the approved PNG.
For the carriage, run the following before and after editing as indicated.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
study=docs/art/studies/aether-train/carriage
approved=$(mktemp)
cp "$study.png" "$approved"
# Edit the Lua, then render and compare.
"$main/.venv/bin/python" tools/art/art.py study "$study.lua"
cmp "$approved" "$study.png"
bash ../../factory/checks.sh
```

Preserve source, PNG and notes together through a PR. For production work,
link the merged study and target in the card and identify what must remain
unchanged. The owner moves the card to Ready. The normal factory pipeline
starts with implementation and performs its own review and verification.
Coordinate any unmerged branch with the PM first.
