# Combat HUD study (key 8)

The approved [HUD 06 assembly](../../docs/production/art-studio-seven/README.md)
drawn in the game. `assets/` holds byte copies of the approved strips under
`docs/art/studies`; the text is live Liberation Serif Bold.

Controls: up and down pick a tracker row, A opens it in the Journal, B or 8
closes. ZL (Z or LT) and ZR (C or ZR) show the layers, Y toggles the busy
effects and X steps the player effects through 100, 50 and 0%.

## Differences from the assembly

- The player's Palm Wave is drawn under the warning, following the player
  effects setting. The assembly shows none, so the comparison captures set it
  to zero.
- The focused tracker row has a second ivory frame and a plum fill.
- Tracker counts are the Journal's own (1/3, 2/5, 1/2 as seeded), not 2/5, 1/3, 0/1.
- The busy case adds a second debuff, Poisoned.
- An effect in its last 5 seconds has a steady glow, without the pulse.
- Smoothed edges of the plates, time sweeps and portal dots can differ by a
  shade from the browser's.
- Arrows on the goods keycaps are drawn pixels, not font glyphs.
- Live text is rasterised by the game, so glyph edges, outlines and baselines
  differ by a pixel or so from the browser's.
- One row of pixels in each quick good is sampled differently: the browser does
  not round every half-way case the same way.
- The study's on-screen control hints are gone; the controls are listed above.
- On the ZL, ZR and ZL + ZR layers the face sockets show the skills bound in
  the Skills tab, not the assembly's sample cells. An unbound socket is empty.

## Captures

The game capture is `restart-combat-choice`, snapshot `hud-study` (640x360):
the first tracker row focused, the main layer, the quiet effects and player
effects at zero.

No 1280x720 or 1920x1080 scenario has a free snapshot slot, and all 18
scenario files are used, so 2x and 3x are a separate
review test, not game captures. The game presents its 640x360 picture at whole
scales with nearest filtering, so enlarging `hud-study` by 2 or 3 gives the
1280x720 or 1920x1080 picture. `TestReviewScales` replays that capture's
buttons, checks the scales and, with `HUD_REVIEW_DIR` set, writes the plates
without live text as `hud-study-1x.png` to `-3x.png`:

    HUD_REVIEW_DIR=/some/dir go test ./internal/combathud -run TestReviewScales

Compare the capture with `factory/references/hud-06.png`, the assembly's own 640x360
picture, or an enlargement of both. The backdrop, actors, warning, enemy, console and action icons match
it pixel for pixel apart from the differences listed above.

The browser preview `docs/ui/previews/hud-06.html` is the older interaction
reference. Its painted landscape, actors, icons, plain tracker rows and sample
numbers are not the assembly's, so the study differs from it there.
