# Glasswater distant wetland — round 4

## Round 4: approved artwork retained

Owner feedback states that #152 is approved. No drawing changes were requested;
the Lua and PNG remain unchanged from round 3. Rechecked the supplied original,
the full study, Meridian Skyline, the golden body, and native 640×360 crops
starting at source x0, x76, and x160. Overlapping blue shoulders, pale far
ranges, and low rooted reed banks survive at 1×. Broad facets and muted reeds
simplify the original's fine foliage and saturated slopes. All crop edges
retain hill coverage; no bright bank rim suggests a landing.

Ran the supplied `<art> study` command twice and `<art> lint` again. Both renders
match the retained PNG byte for byte, with the SHA-256 recorded below. Lint
passed (4 assets, 25 studies). Pixel assertions reconfirm 800×360, nontransparent
bounds (0,56)–(800,100), fully opaque row 99 across each crop, and zero alpha
through rows 100–359, including the HUD reserve. Anchor, parallax, static tag,
and timing below are unchanged.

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

## Round 3: observable gameplay-scale comparison

Compared the actual supplied `glasswater-yard-v1.png` (640×360) with three
640×360 windows of [distant-wetland.png](distant-wetland.png), each displayed
at native size: source rectangles (0,0)–(640,360), (76,0)–(716,360), and
(160,0)–(800,360), with exclusive right/bottom endpoints. No resizing of the
800 px layer to 640 px was used. One source pixel remains one screen pixel;
screen x = source x minus crop start, and screen y = source y. The black empty
area in the image viewer is transparency, not painted scenery. These are
isolated layer comparisons, not assembled scene previews.

The original is the visual benchmark. Three cues checked at 1×:

| Cue in the 640×360 original | Observable result in the study at 1× |
| --- | --- |
| Blue mountain shoulders occupy roughly y55–95, especially visible to the right of the wheel at x270–640. | In crop x0, the pale summit at (350,56), middle shoulder at (365,67), and nearer ridge at (319,80) form overlapping ranges above the y100 water boundary. The vertical band is comparable; the individual contours differ. |
| Far ranges are lighter; nearer hills have darker blue faces and broken light facets. | In crop x0, the pale x294–350 shoulder sits above the middle x340–391 face and the darker x285–344 ridge. These remain distinguishable at native scale. The study is grayer and flatter than the target's saturated blue, finely mottled slopes; broad light patches replace the small rock and foliage marks. |
| Small reed-covered wetland banks interrupt the distant shore, including the target's tuft near x330–355/y80–100. | Crop x0 has a compact fan at x326/y85–95 and a low tongue at x308–350/y93–99. Its rooted, splayed strokes are visible at 1×, but quieter and smaller than the target's yellow-green grasses. Target floating islands, purple glow, reflections and banks below y100 are omitted from this distant layer. |

The same native-scale comparison was repeated for camera movement:

| Camera X / source start | Visible screen-coordinate observations |
| --- | --- |
| 0 / 0 | Main pale summit (350,56); reed fans near x326 and x536. Low banks finish at y99 across the full width. |
| 304 / 76 | The same summit moves to (274,56); fans move to x250 and x460. A pale shoulder near (547,57) balances the right side. Both crop edges continue into filled foothills without gaps. |
| 640 / 160 | Summit moves to (190,56); fans move to x166 and x376, with the final fan at x618. The right edge is source x799; coverage still reaches it through y99. |

All three windows retain the target's shallow horizon-band proportions while
the mountains and reeds translate together at 25% parallax. None acquires a
bright continuous bank cap that resembles the target's foreground walkable
ledge. Compared with Meridian Skyline, the layer uses the same broad, subdued
overlap principle without architectural silhouettes. Against the golden body,
the tiny muted reed marks remain background detail beside the character's dark
outline and larger readable features.

Round 3 changes only this evidence: the retained round-2 Lua and rendered pixels
are unchanged. The earlier round-1 comparison below is retained historical
documentation, not a new inspection of a round-1 file in this workspace.

## Retained round-2 comparison notes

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

Round 3 reran the study command twice and global lint. Both PNGs were
byte-identical to the retained round-2 PNG by Python byte comparison. SHA-256:
`acad2c04fae41a75449aa4c61d3bd140b527223d5e4b0bdc72b3de7efa1c4c5a`.
Pillow assertions confirm 800×360, nontransparent bounds x0–799/y56–99,
continuous opaque row 99, and completely transparent rows 100–359.

Global art lint passed: **4 assets, 25 studies**.
