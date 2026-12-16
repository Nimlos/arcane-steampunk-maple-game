# Glasswater distant wetland — round 2

[distant-wetland.lua](distant-wetland.lua) and [distant-wetland.png](distant-wetland.png)
are the original procedural study, revised from the retained round-1 files.

Native canvas: **800×360**, transparent. Anchor **(0,0)**, horizontal parallax
**25%**. Screen waterline **y100**; camera Y62 is not added to these authored
coordinates. Camera X0 / X304 / X640 samples source x0 / x76 / x160.
Static tag **DistantWetland**, frame 1, **1600 ms**, held indefinitely.
No host travel, contact poses, or effect overlays apply.

## Review findings addressed

- Banks at x290–410 and x494–630 now have paired shallow tongues and narrow
  tips. Uneven rooted reed groups at (326,85), (375,89), (536,87), and (590,88)
  rise 6–9 pixels above their bases. At 1× these read as vegetation rather than
  ridge-edge ticks. Interior accents are shorter and stay below the silhouettes.
- Hills at x245–414 have secondary shoulders around x280, x342, x365, and x403.
  Broken upper-left light clusters at x257–307 and x344–405 interrupt the broad
  fills without outlining each crest. Far shoulders also vary around x300–408.

## Native-size comparison

Inspected the original glasswater-yard-v1.png, the revised PNG, the retained
round-1 PNG, and all three 640×360 crops at 1×. Preserved reference cues:

1. Overlapping blue ranges keep the target mountain height, with visible pixels
   beginning at y56 and an open sky above.
2. Pale far hills and deeper blue nearer hills retain atmospheric separation and
   upper-left light. The central shoulders now have more of the target variation.
3. Low wetland tongues now carry recognizable compact reed fans. They remain
   soft scenery, with no bright continuous caps suggesting landings.

Compared with round 1, reeds are taller and less uniform, the two reviewed banks
have distinct lobes, and central hill faces have broken light patches. The target
still has much denser foliage and rock texture; distant scenery simplifies those
into nine atmospheric colors and grouped shapes. Meridian Skyline supplies the
subdued depth benchmark, while the golden body supplies a foreground scale and
contrast check. No target pixels were embedded, traced, or resampled.

Crops at x0, x76, and x160 retain continuous hill coverage to both edges. The last
crop ends exactly at x799. Reed tips remain subordinate to the hill silhouettes.
All rows 100–359, including the bottom 54-pixel HUD reserve, are transparent.

## Verification

Using the exact launcher-supplied art command prefix:

```text
<art> study docs/art/studies/glasswater-distant-wetland/distant-wetland.lua
<art> lint
```

Rendered the revision, then rerendered twice. Python byte comparisons passed for
both rerenders. SHA-256:
`acad2c04fae41a75449aa4c61d3bd140b527223d5e4b0bdc72b3de7efa1c4c5a`.
Pillow assertions confirm 800×360, nontransparent bounds x0–799/y56–99,
continuous opaque row 99, and completely transparent rows 100–359.

Global art lint passed: **4 assets, 25 studies**.
