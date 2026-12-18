# Glasswater · Pumping station

The owner approved the revised scene on 17 December 2026. Open the
[offline comparison](review/glasswater-172-waterline.html) with the tank
and waterline enabled. The first view is the approved version. The
[editable layout](review/approved-layout.json) uses the
same 32 layers and 16 PNG sources at 640 × 360.

## Keep in the scene

- The [Living Bank](../../art/studies/glasswater-station-terrain-tiles/) uses
  BankIvy. Keep the separate swaying bank reeds and the existing pit bounds.
- The [floating reeds](../../art/studies/glasswater-floating-reed-island/)
  are background scenery. Keep the open roots and broken moss silhouettes
  so they remain distinct from the bridge and landings.
- The [pump](../../art/studies/glasswater-pump-mechanism/) drives the
  existing glass riser. The [aether tank](../../art/studies/glasswater-aether-tank/)
  connects to the top collar and rests on the same bank as the pump.
- The [waterline](../../art/studies/glasswater-waterline/) sits above the
  terrain and leaves the gap under the bridge clear. Its upper ripples
  remain visible with the bottom 54 pixels reserved for the HUD.

## Integration

This studio version builds on the #172 layout at `cff2126`. It selects
BankIvy for Map terrain and adds Waterline and Aether tank. Preserve the
existing willow and current registration.

Merge these art inputs before restarting #172. The compositor owns
`docs/art/scenes/glasswater-station/scene.json`. The reference layout
under `review/` records the approved values for comparison. Check parsed
JSON equality from the repository root after assembly.

```sh
python3 - <<'PYTHON'
import json
from pathlib import Path

reference = Path("docs/production/glasswater/review/approved-layout.json")
layout = Path("docs/art/scenes/glasswater-station/scene.json")
if json.loads(reference.read_bytes()) != json.loads(layout.read_bytes()):
    raise SystemExit("Scene differs from the approved Glasswater layout")
PYTHON
```

Keep #163 for final scene review and #146 for gameplay integration.
Check the three camera stops and both pan directions with the actual HUD
when integrated.

The archived comparison has SHA-256
`04b67a3df54e6b1f241942c4c2085f49b081f01f5c2bb99f29431830fed8c564`.

## Willow contact · 18 December 2026

The owner chose to keep the appearance in #172 round 11 at `580641f`,
camera X640, t0. The current runs behind the opaque willow. Its light can
fade or disappear behind the root. Keep both anchors registered throughout
the pan. The separate #163 review of the assembled scene remains required.

At X640 the shared anchor (576,114) is under the willow. Inspect the water
at (561,114) beside the first opaque root pixel at (562,114). These are
willow-local x81 and x82, with the willow starting at screen x480.
Follow the edge at 50% scroll in both directions. Check the surrounding
pixels and animation for a gap or drift wherever the boundary is visible.
Distinguish foreground cover and clipping from a displaced current.
