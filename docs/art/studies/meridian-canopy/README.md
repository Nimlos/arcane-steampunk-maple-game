# Meridian canopy finishing pass

Static transparent 336×160 study. Playback tag: `Canopy`, frame 1, 1000 ms.
Geometry and anchors are unchanged: ground y148, feet through y147;
main pier centers x136/x306; lamp centers x94/x205/x285 with glass centers
y46/y36/y48. The vault still continues beyond the top and side edges.

Compared `canopy.png` at 1× with `meridian-sunset-v2.png` and the golden
hat/coat PNGs. Preserved cues: amber vaulted glass, botanical brass over
dark iron, and purple glass conduit. Existing leaf fans, lamp cages and
glass facets remain simplified for this scale. Compared with the previous
study, only local lighting and broken column reflections changed.

`arcane.lighting.glow` supplies four low-alpha warm halo bands behind each
opaque lamp and restrained violet spill behind the glass. A separate glow
layer is masked to brass, with short source-facing violet glints at the
horizontal couplings and vertical caps. Sparse warm strokes on the exposed
rolls of both main piers break up their long shadows without outlining them.
The shared modules are unchanged.

Inspected the actual PNG and in-memory 1× composites over dark plum and
muted sunset backgrounds: lamp cages remain crisp, halos are soft, violet
reflection stays local, and column glints remain subordinate to the lamps.
RGBA sampling confirmed halo alpha steps of 12/24/44/64 out of 255.
Limitations: banded pixel falloff rather than blur; glow visibility depends
on the eventual scene background. No environment or additional objects.
Gallery playback is left to the host.

Validation passed:

```sh
/home/emil/github/arcane-steampunk-maple-game/.venv/bin/python /home/emil/github/arcane-steampunk-maple-game/tools/art/art.py --root /tmp/factory-art-kgdn7t6y/studio study docs/art/studies/meridian-canopy/canopy.lua
/home/emil/github/arcane-steampunk-maple-game/.venv/bin/python /home/emil/github/arcane-steampunk-maple-game/tools/art/art.py --root /tmp/factory-art-kgdn7t6y/studio lint
```

Lint result: `art lint passed (4 assets, 12 studies)`.
