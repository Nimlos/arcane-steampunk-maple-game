# Meridian sunset skyline

[skyline.lua](skyline.lua) → [skyline.png](skyline.png): original deterministic
368×148 RGBA city elevation. One static **Skyline** tag, frame 1, **1600 ms**.
All drawing coordinates are scene coordinates plus 16 px horizontally; host
placement is **(-16, 0)**. Includes both 16 px bleed regions. No animation.

## Native-size review

Compared the supplied `meridian-sunset-v2.png`, including a one-fifth-size
reference thumbnail, with the actual PNG at 1×. Also inspected it at 1× on a
temporary apricot/mauve backdrop; this was a visibility check, not the host scene.

- **Clock tower:** scene (232,49) golden dial, distinct hands and hour ticks,
  pinnacle at y13, indigo peaked roof, satellite turrets, paired luminous
  lancets, recessed civic entrance and unequal cascading buttresses.
- **Glass dome:** centered near x273, roof y75–90; curved gold ribs, warm western
  panes and lavender eastern panes retain the target's conservatory silhouette.
- **Viaduct:** x66–203, y86–121 vicinity; smaller distant arches lead into three
  broader openings. Overlapping civic wings and stepped terraces establish depth.

The target's carved tracery is simplified into single-pixel jambs, roof caps,
clock ticks and ribs. Distant roof groups use fewer values; the lower city fades
into broad quiet mauve facades. No near-black outline or foreground brass ramp.
The golden hat/coat PNGs informed directional highlights and compact clusters;
this distant layer deliberately uses softer contrast. Compared with the earlier
`meridian-gateway/arrival.png`, the generic rectangular skyline is replaced by
specific Gothic tower, observatory and open-arch silhouettes. That study is unchanged.

Three rendered passes: shifted the dome 4 px right; added subdued roof shoulders
at scene x211–302, y101–109; moved/shortened left-wing spires that entered the
koi corridor. Final inspection found clear landmarks without dense lower-band noise.
Shared `arcane.curves` supplies dome ribs; shared libraries and palette are unchanged.

## Verification

Using the exact launcher-supplied `<art>` command:

```text
<art> study docs/art/studies/meridian-skyline/skyline.lua
<art> lint
```

Pixel checks: exactly 368×148, 21 opaque colors, alpha only 0/255; the full koi
rectangle x110–208/y32–75 and sun neighborhood x70–90/y46–66 are transparent.
Six sampled viaduct interiors are transparent. No sky, sun, hills, characters,
canopy, train, koi, railing, platform or luggage is drawn. Nothing extends below
y147. Render matching and determinism are checked by lint.

## Scene review

The offline gallery and art lint passed. Two seed renders matched the saved
PNG byte for byte. The city covers the full camera slider range behind the
station. At camera zero the lamps clear the clock face, and hiding the city
restores the previous platform scene exactly.
