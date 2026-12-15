# Concept art and visual targets

These are local references for deterministic Pixelaite work. Keep concept
images separate from production assets and the art lock. Use studio originals
or material cleared for this use. Keep third-party inspiration links in
[Art references](../references.md). Record the source and permitted use for
each new image here.

## Caelbridge

The owner approved both views on 15 December 2026.

The [opening direction](../../studio-direction.md#caelbridge) ties these views
to the existing [station concept](meridian-sunset-v2.png). Its historical
`meridian-sunset-v2` identifier stays valid for station cards. Both new images
were generated for this project from studio references. Use them as visual
references for original deterministic Pixelaite art.

### Grand Aetherbridge panorama

![Caelbridge at sunrise with the inhabited bridge over the water](caelbridge-panorama-v1.png)

```text
Visual target: caelbridge-panorama-v1
```

The station reference informed the palette, train and glass koi ferry.
Preserve the neighbourhood above the arches, the train crossing the span
and the view toward the wetlands beneath it. Ancient masonry supports the
city's newer brass fittings and glass conduits. Use this view to establish
scale and district relationships. Place figures on actual surfaces when
translating the scene. A few appear to float in the concept.

### Founders’ Plaza

![Street-level view of the fountain, market, lift and open plaza](founders-plaza-v1.png)

```text
Visual target: founders-plaza-v1
```

The station and panorama informed this street view. Keep the fountain
recognisable as a meeting point, with the market stairs on the left,
the aether lift on the right and a clear view of the bridge behind them.
Leave room for groups on the main path. Check silhouettes and footing
with the 48 px traveller at 640×360. The artwork suggests routes and
entrances. Exact platforms, collision and connections await level design.

## Planning a hunting ground

For production, aim to develop the hunting ground and its monsters together
before commissioning pixel art. Quick experiments can still start from a brief.

1. Sketch the ground from the gameplay camera with the traveller for scale.
   Show the routes, landing areas, local light and one landmark. Include rough
   monster silhouettes where players will encounter them.
2. Make a side-view sheet for each new monster. Show what ties it to the
   habitat, its size beside the traveller and how it moves and reacts to a hit.
   Pick two or three features that should survive at native resolution.
3. Review the sheets together with the owner. Register each approved PNG and
   select one target per factory card. Use the landscape for scenery work and
   the creature sheet for its sprite. Carry shared lighting and scale into both briefs.
4. Check the deterministic sprites in the assembled ground at 1×. Can a player
   spot a monster in motion and still see where to land?

## Dewclaw · approved visual target for the creature trial, 14 December 2026

[Creature sheet](dewclaw-v1.png) generated for this project from the written
freshwater crab brief using the image generation tool. Use it as a studio
reference for original Pixelaite drawings. Select it with this card line.

```text
Visual target: dewclaw-v1
```

Preserve the open pincer, expressive eyes and warm crescent shell. Keep the
purple drop distinct above the shell as it trails the scuttle and flattens
on recoil. Simplify the surface ornament at half the traveller's height.
The owner preferred [B3](../studies/dewclaw-concept/README.md) over the
[written-brief study](../studies/dewclaw/README.md). The open claw, paired
eyes and curling drop make B3 the reference for future Dewclaw work.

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
