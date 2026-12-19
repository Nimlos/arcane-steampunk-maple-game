# Combat HUD study (key 8)

The approved [HUD 06 assembly](../../docs/production/art-studio-seven/README.md)
drawn in the game. `assets/` holds byte copies of the approved strips under
`docs/art/studies`; the text is live Liberation Serif Bold.

Controls: up and down pick a tracker row, A opens it in the Journal, B or 8
closes. ZL (Z or LT) and ZR (C or ZR) show the layers, Y toggles the busy
effects and X steps the player effects through 100, 50 and 0%.

## Differences from the assembly

- The player's Palm Wave pose is drawn under the warning, following the
  player effects setting. The assembly shows no player effect.
- The focused tracker row has a second ivory frame and a plum fill.
- Tracker counts are the Journal's own (1/3, 2/5, 1/2 as seeded), not 2/5, 1/3, 0/1.
- The busy case adds a second debuff, Poisoned.
- An effect in its last 5 seconds has a steady glow, without the pulse.
- Rounded plates and time sweeps have hard pixel edges, without smoothing.
- Arrows on the goods keycaps are drawn pixels, not font glyphs.
- Text outlines and baselines can differ by a pixel from the browser's.
- The study's on-screen control hints are gone; the controls are listed above.
- On the ZL, ZR and ZL + ZR layers the face sockets show the skills bound in
  the Skills tab, not the assembly's sample cells. An unbound socket is empty.
