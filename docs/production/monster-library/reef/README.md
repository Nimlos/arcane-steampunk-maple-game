# Beyond the lagoon

These five studies finish the proposed roster of 102 non-boss forms
across 61 species. Together with [Lagoon Reedfin and Seagrip](../mist/roster.json)
they give the [Reef shallows](../../world-map/levels.md) seven candidates.
Sailjaw is Tough and the other four new forms are Ordinary. Levels,
placements, stats, rewards and combat tuning remain open.

| Form | Look for | Response |
| --- | --- | --- |
| Dusk Seagrip | Four arms brace as the striped arm uncoils | Back out of the sweep. |
| Kelp Tidecomb | The paddle drum lifts and locks | Jump the rolling bundle. |
| Pearlfan | A white pearl appears between the pink fronds | Shelter behind the post. |
| Buoybell | The clapper rises above the glass | Leave the pressure ring. |
| Sailjaw | The golden fin rises and the snout dips | Vault onto the dry shelf behind the shark. |

Use **Play all five** for a 23-second tour. **Try dodge** accepts Space
during the warning. **Compare tells** shows Dusk Seagrip or Kelp Tidecomb
beside its original form. The movement, decisions and hits are scripted
for review. The [roster](roster.json) sets the forward distances in
pixels and projectile travel times in milliseconds.

Each [reef scene](../../../art/studies/reef-routes/routes.lua) has a common
floor at row 266. All five sprite studies have 110 frames, with the
attack releasing on pose eight at 700 ms. Each has two 1.2-second attack
takes using the [shared mixer](../frontier/render.py), the Boughkeeper
reference and [CC0 textures](../../../../tools/audio/combat/foley/README.md).
Movement and reaction cues are shared. Four simultaneous Pearl Casts at
full gain can clip. Check group gain and masking on speakers before
placing several enemies together.

Rebuild from a worktree after rendering any edited Lua studies.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
python3 "$viewer/render.py" --reef
../../.venv/bin/python "$viewer/review.py" --reef > /tmp/reef-five.html
tools/art/review monsters --check
```
