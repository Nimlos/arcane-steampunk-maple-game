# From reeds to ice

The first ten forms from the continent budget have one private field guide.
Watch the set in 45 seconds with **Play all ten**. Pick a card or clip to
study the warning at normal speed. Use Try dodge to choose when to respond.
Space or the button queues the illustrated response during the 700 ms
warning and commitment. The release sounds even on a miss. Only confirmed
damage adds the jacket sound.

These studies test whether a player can distinguish the threats with and
without audio. The encounters have scripted outcomes. Hit detection,
invulnerability, levels and rewards remain open. No maps have changed.

| Region | Form | Why hunt it here? |
| --- | --- | --- |
| N02 Reed delta | Mudspring | Clear a short leap on the soft mud. |
| N02 | Sluicebell | Jump the stream drawn into a walking intake. |
| N02 | Tuftshot | Use an old flood post to intercept a burr. |
| N08 Waterfall forest | Bank Dewclaw | Spot the chalk hook and read its reach. |
| N01 Barrier islands | Tidecomb | Vault behind a harvester while its teeth are high. |
| N01 | Keelwing | Reach the drying frame before a plunge. |
| N13 Windward cape | Vanehoof | Read a shoulder rush through the moving grass. |
| N13 | Sodwheel | Leave the furrow for a high bank. |
| N03 Glacial inlets | Glintfin | Wait for a breach beside a stone shelf. |
| N03 | Frost Keelwing | Move above the split wake of a low skim. |

Before placement, compare staggered Ordinary Dewclaws on the proposed
[1–3 hunt](../../reed-delta/README.md) with the shorter leap. Check the
same crab at both forest banks before selecting the pale relative. A
form keeps its level wherever it appears. Keep both Keelwings in the
same family and test their different flight paths together.

## Rebuild

Each [roster](roster.json) entry links to the matching ID in the library.
Approach and reach measure the distance between actors at the Traveller’s
strike and the start of the monster’s attack, in native pixels. Travel is
the monster’s extra forward displacement. Delay adds flight time after
release. The shared [frontier viewer](../frontier/README.md) reads the
same seven clips for both facings. [Shore effects](shore.js) add local
terrain, spray, cover, flight height and the Traveller’s existing hit flash.
All portraits used the built-in image generator with the study sprite and
Boughkeeper painting as references. All sprites and scenes use Pixelaite.

Each signature has two matched takes and uses the prior
[monster weight](../../../audio/README.md#monster-weight) reference.
Lapping and splash are shared by the two fish. Other movement and reactions
reuse the game, Boughkeeper, Veilwing and the previous batch. The synthesis
uses [Kenney CC0 textures](../../../../tools/audio/combat/foley/README.md).
The viewer plays one encounter at a time at fixed distance. Check masking
in a crowd before integration.

Run from the worktree root after rendering any changed Lua studies.

```sh
export PIXELAITE_PX="$PWD/../../tools/pixelaite/px/px.lua"
viewer=docs/production/monster-library/frontier
python3 "$viewer/render.py" --shore
../../.venv/bin/python "$viewer/review.py" --shore > /tmp/shore-ten.html
tools/art/review monsters --check
```
