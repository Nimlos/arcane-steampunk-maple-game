# Concept art and visual targets

These are local references for deterministic Pixelaite work. Keep concept
images separate from production assets and the art lock. Use studio originals
or material cleared for this use. Keep third-party inspiration links in
[Art references](../references.md). Record the source and permitted use for
each new image here.

## Meridian Gateway · sunset v2 · approved by the owner on 13 December 2026

![Meridian Gateway at sunset with the arriving traveller, a flying koi ferry and levitating luggage](meridian-sunset-v2.png)

[Concept 02 — Aether at work](meridian-sunset-v2.png) is the visual target
for the station. Generated for this project by editing the original concept
with the image generation tool. Use it as studio reference for original
Pixelaite work. Select it on the card with the following line.

```text
Visual target: meridian-sunset-v2
```

The owner chose this balance of magic and industry. Show what aether does
in ordinary life. The crystal feeds the carriage through visible pipes,
the mechanic lifts luggage and a glass koi ferry carries passengers.
Keep the warm skyline and clear stride against steam. Reserve bright violet
for the working machinery and the small accent at the traveller’s belt.

Compare with the sunset frame of [#64](../studies/meridian-gateway/arrival.png).
Keep the 640×360 gameplay view and roughly 48 px hero. The closer framing
in both concepts exaggerates the figure. Simplify ornament first if it
competes with the silhouette, foot contact or the visible path of energy.
This approval covers visual direction only. The production art lock is unchanged.

## Meridian Gateway · sunset v1 · superseded exploration

[Open the original concept](meridian-sunset-v1.png) and compare the middle
frame of [study #64](../studies/meridian-gateway/arrival.png). Generated
with the image generation tool for this project on 13 December 2026 from
an original written brief. This draft explores a creative direction.

| Look at | Proposed visual goal | Test in a future translation |
|---|---|---|
| Anatomy and clothing | A small profile, open stride and trailing asymmetric mantle | Preserve the gap between the legs and the distinct satchel at 1×. |
| Materials | Broken bright edges on brass, broad shadows on cloth, dark iron ribs | Can you still identify the materials in greyscale? |
| Architecture | Botanical ironwork echoes the banners and carriage trim | Repeat one motif across two surfaces without obscuring the platform edge. |
| Depth | Bright steam, softer viaduct and skyline, quiet mountains | Can you locate the traveller before the clock face? |
| Aether | Violet fluid in visible pipework and a tiny cool accent at the belt | Keep the actor distinct from equipment and lamps. |
| Motion | Cloth and hair suggest a direction of travel | Check the still pose. Timing needs its own study. |

The concept is 1672×941. The traveller occupies about 28% of the image
height. A 48 px hero in 360 px occupies 13%. Preserve the existing game
camera in any translation unless the owner explicitly revises it. Recompose
the steam, simplify trim and reserve clear space around small figures.
Do not trace or shrink the concept into the game.

## Approval and handoff

1. Show the concept alongside the existing study. Record the owner's choice
   and rationale, the agreed cues, and the intended gameplay scale. Any
   art-lock change still follows the separate art direction workflow.
2. After explicit owner approval, record the versioned PNG's SHA-256 from
   `sha256sum docs/art/targets/<slug>.png` under its slug in
   [approved.json](approved.json). Keep that file a JSON object mapping
   each approved slug to its lowercase digest. Use a new slug for a revision.
   Merge the registration through review and sync the factory host.
3. Put one plain line `Visual target: <slug>` in the issue body, replacing
   the placeholder with the approved name. Use lowercase letters, digits
   and hyphens, beginning with a letter or digit, up to 64 characters.
   Provide one PNG up to 8 MiB per card. A multi-reference board can be
   a single PNG. Include any baseline study path and concrete comparisons.
4. Let the owner move the refined card to Ready. Review actual pixels at
   game scale. Record where simplification changed the result. Approval of
   a concept does not approve any implementation or production changes.
