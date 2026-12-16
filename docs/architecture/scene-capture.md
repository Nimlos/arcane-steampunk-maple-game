# Scene verification at the factory gate

**Proposed for owner review, 16 December 2026**

## Context

On #172, Chromium exited during startup with `shutdown: Operation not permitted`
under the network-off Codex profile. The headless client failed to obtain
approval. HTML packing succeeded. The compositor workspace also omitted
the game HUD. Both behaviours apply to the role across grounds. Two
gallery stills per view missed intermediate poses and the entire pan.

## Decision proposed

Keep the compositor responsible for layout, input validation and an explicit
handoff. Run the existing scene canvas in the offline gallery under the
judge's checks profile after the gate checks the committed head. The
compositor needs neither browser binaries nor approval. Reuse the two
independent review roles. Both must inspect image sequences and record
observations before publication. Owner acceptance remains separate.

Use the same renderer as the offline preview to avoid drift from a second
rasterizer. A browser inside each worker would duplicate capture and
depend on unavailable permissions. A game replay alone requires integration
before the owner can review the composition.

## Coverage and cost

At each stop take the union of clip transitions, including offsets and
speed, through the longest individual period. Include zero, the endpoint
and the existing 500 ms animated sample. Sample travel at 60 Hz. Then
advance one continuous 60 Hz clock out and back, visiting every integer
camera X and allowing at least one full period per leg. This is a scripted
trajectory. It cannot cover every possible phase combination or measure frame pacing.

Fail closed above 60 seconds per loop, 4096 frames, 16 MiB per PNG or
256 MiB per scene. Keep the existing five-minute gallery timeout. Size
larger briefs before release. On Linux the unchanged #172 layout produced
1572 frames (109 MiB in gallery.out) in about 15 seconds. Budget for copies
in the judge and disposable review workspace.

## References and verification

Copy only the approved expedition map and internal/hud/hud.go from the
trusted checkout alongside the existing art references. No path in issue
text can grant a filesystem read. Keep these copies outside import roots.
The inspection tool uses the bar border, empty and fill colours and draw
order from cmd/game/main.go. The strip mask shows the reserved area and
edge. Go checks the half-health world rectangles and fill widths against
hud.Build at spawn, one wounded monster at a time. Review palette changes
with drawBar. A new map needs its own approved map and tested spawn fixture
before using this overlay. Check actual movement, stacking, hits and clipping
in the game after integration.

Run the repository checks. RealGalleryTest exercises animated capture and
handoff inside bubblewrap. The scene and launcher tests cover timing,
parallax, HUD pixels, stale evidence, reference isolation and missing
citations. Follow the [inspection procedure](../../factory/README.md#running-a-compositor-card)
for visual findings. Neither hashes nor filenames establish visual correctness.
