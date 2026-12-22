# Combat HUD study (key 8)

Run `make pump` and press **8** to open the approved
[HUD 06 assembly](../../docs/production/art-studio-seven/README.md).
The [winged console](../../docs/art/studies/hud-06-console/README.md) has
painted liquid levels and a fixed 67% XP fill in this study.
Run `make game` for the [live Caelbridge console](../../docs/production/caelbridge-expedition/playtest.md#read-the-live-hud).
It shares the brass frame and draws health, mana and XP from the current run.
Press V in Caelbridge to compare the blockout’s text strip.

`assets/` holds byte copies of the approved strips under `docs/art/studies`.
The game draws the text in Liberation Serif Bold.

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
scenario files are used, so there is no separate 2x or 3x capture run. The game
draws everything, live text included, on its 640x360 screen and presents it at
whole scales with nearest filtering. `TestReviewScales` checks those scales and
enlarges the 1x game capture into `hud-study-1x.png` to `-3x.png`:

    HUD_CAPTURE=/frames/restart-combat-choice/hud-study.png HUD_REVIEW_DIR=/some/dir \
      go test ./internal/combathud -run TestReviewScales -count=1

Both paths must be absolute.

Compare the capture with `factory/references/hud-06.png`, the assembly's own 640x360
picture, or an enlargement of both. The backdrop, actors, warning, enemy, console and action icons match
it pixel for pixel apart from the differences listed above.

The browser preview `docs/ui/previews/hud-06.html` is the older interaction
reference. Its painted landscape, actors, icons, plain tracker rows and sample
numbers are not the assembly's, so the study differs from it there.
