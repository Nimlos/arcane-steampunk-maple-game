# Floating reed island

The original Lua study renders a transparent **80×80** scenery sprite.
Place the root crown at **(40,40)**, measured from the top left. For each
repeat, draw at `(placement_x - 40, placement_y - 40)` behind patrols.
Hold **Static** frame 1 (**1000 ms**) indefinitely. Suggested parallax
is **0.75× camera X** with a fixed vertical position on the scenery plane.
The island has no collision.

## Scenery review

The islands near (340,98) and (565,114) in `glasswater-yard-v1.png`
inspired the fine suspended roots and luminous center. The former dark
peat shelf at x13–66, y35–45 made the island look like a landing spot.
Six moss tufts now dip toward the center and taper into thin shoots at
the sides. Water shows through the roots just below the tufts. Five
golden plumes lean farther to the right than to the left. A pale filament
leads into the violet droplet at x37–43, y46–57.

Reviewed at 1× and 4× beside the golden body and previous island on
pale blue (#79b8ed) and deep blue (#195a85). The roots recede on the
darker background while the droplet keeps its upper-left glint.
The locked palette gives the moss an ochre and teal cast.

## Verification

Run the art runner's `study` command on `floating-reed-island.lua` to
regenerate the adjacent PNG. Two successive renders matched byte for
byte. Visible pixels occupy x13–65 and y8–64 inclusive.
