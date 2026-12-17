# Glasswater · Pumping station

The owner approved the revised scene on 17 December 2026. Open the
[offline comparison](review/glasswater-172-waterline.html) with the tank
and waterline enabled. The first view is the approved version. The
[editable layout](../../art/scenes/glasswater-station/scene.json) uses the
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
existing willow and current registration. Reconcile this layout with #172
before merging so a later copy of the original layout cannot remove the
approved changes. Keep #163 for final scene review and #146 for gameplay
integration. Check the three camera stops and both pan directions with
the actual HUD when integrated.

The archived comparison has SHA-256
`04b67a3df54e6b1f241942c4c2085f49b081f01f5c2bb99f29431830fed8c564`.
