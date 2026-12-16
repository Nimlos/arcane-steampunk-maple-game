# Glasswater violet current

One transparent environmental light asset: `violet-current.lua` and `violet-current.png`, native **960×260**. Original Lua geometry using `arcane.curves` and `arcane.lighting`; no concept pixels copied. Master palette is copied and extended with study-local RGBA violet light, following the shared helper's translucent-study convention.

## Placement and timing

Top-left layer origin **(0,100)** at camera X=0. Horizontal parallax **50%**; draw at screen X = −cameraX × 0.5. The supplied screen coordinates already describe the camera Y=62 view: do not subtract 62 again. This is the requested origin contract; #153's actual layer is absent from this workspace.

Tag **`static`**, frame 1, **1000 ms**, held indefinitely. No host travel, moving contact, or separate timed overlay. The fixed core and halo meet the willow at local **(896,14)** for the entire hold/repeat. The one-frame choice preserves registration without animation drift.

| Camera X | Source offset | Visible source X | Willow screen coordinate |
| --- | --- | --- | --- |
| 0 | 0 | 0–639 | (896,114), outside viewport |
| 304 | 152 | 152–791 | (744,114), outside viewport |
| 640 | 320 | 320–959 | **(576,114)** |

All three 640×360 crops inspected at 1× on a blue water test field. Alpha bounds are local x=342–902, y=2–68, hence screen y=102–168. The near bright turn is around local (452,38); the right-hand connector stays near screen y=111–114. Nothing enters the HUD strip y=306–359. The right join's glints reach screen y=130 at most.

**Integration limitation:** no #153 render, patrol positions, or health-bar bounds were supplied. Offset arithmetic, stationary attachment and HUD clearance are checked; exact overlap with patrol silhouettes and their bars must be checked by the scene compositor against those missing layers. No scene assembly is included.

## Visual review

Compared the actual attached `glasswater-yard-v1.png` and this PNG at 1×. Preserved three cues: a winding narrow core around screen x=345–455/y=123–161 at offset zero; violet halo surrounding it; broken horizontal glints beneath the bends. The target's many tiny ripples are reduced to deliberate short clusters, and its distant light is extended into a quiet, nearly horizontal connector to the specified willow anchor. The halo is translucent, not a solid outlined object. Top-left pale crests interrupt the purple core; there is no black contour around emitted light.

Golden body and golem scene were inspected for gameplay scale. This background effect is finer and lower contrast than their solid silhouettes. There is no previous current study in the workspace. Critique found the near banks readable at 1× and no clipped glow: top alpha begins at y=2, with room above it. The fixed join pixel (896,14) is nontransparent RGBA (250,230,254,244).

## Verification

Using the exact supplied art runner, ran `study docs/art/studies/glasswater-violet-current/violet-current.lua` initially and twice again after source cleanup. Both final renders have identical SHA-256:

`fb9153e5932822e4571b4dc777ef3bce2accba9e5730e356a5069188ba1c417e`

Required global `lint` passed: **4 assets, 25 studies**. Deliver only this README, Lua source and rendered PNG; viewport test sheets are scratch evidence, not additional assets.
