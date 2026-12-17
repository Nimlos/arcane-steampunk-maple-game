# Liora at rest

[Open the portable study](../character-120-caelbridge-idles.html).
The three scripts draw the original named layers from the guard, dual
and staff Pixelaite sources. Each receives menu coordinates and seconds
within a 12-second cycle. The player samples at 60 ticks per second.

Rebuild from the creative worktree root with

```sh
PIXELAITE_PX="$(realpath ../../tools/pixelaite/px/px.lua)" \
  ../../.venv/bin/python docs/production/character/review/motion/build.py
```

The builder reads the approved [menu study](../character-120-caelbridge.html)
for the frame, scenery, reference stills and menu controls. Keep the approved
stills in sync with any revised drawings before rebuilding. The template
requires the builder to insert the motion, menu and indexed drawing data.
The finished page works offline.

For review, compare Rest against Reduced motion for each loadout. Step the
timeline with the arrow keys to inspect both gloves at Weapon lift. Switch
the background to plain to check the moving outline. Resume at Loop end to
watch the transition through zero.
