# How to design a monster

Start with what the explorer will notice and what they can do about it.
Try this in a studio session with `$enemy-design`.

> Help me design a monster for a wet stone crossing. I want players to
> spot a chance to slip past it. Start with the library. Concept only.

A location is optional. If you start with a creature idea, describe one
encounter that would make it worth remembering.

## 1. Find the closest match

Search the [Monster Library](tools.md#browse-and-share) by habitat, then
by the behaviour, movement and combat role the encounter needs. Inspect
the closest form beside the Traveller. Check its status and known level.
A level filter hides forms whose level is still open.

| What would have to change? | Recommendation |
|---|---|
| Only the group size, spacing or patrol route | Reuse the form. Test the placement in the ground. |
| Players should recognise a relative with a different strength, adaptation or warning gesture | Propose a distinct form. Keep a familiar feature and show the difference at 1×. |
| The creature needs its own ecology and recognisable identity | Explain the gap and propose an original species. |

If reuse works, take the candidate to [roster review](README.md#select-a-hunting-ground-roster).
A draft can demonstrate an idea while its production work remains open.
If you need a new form, describe the difference in a sentence. For
example, both [Dewclaws](dewclaw.json) carry a violet droplet, but the
Tough form has a tall hook where the Ordinary form has a small bead.

## 2. Give it a life outside combat

What would it be doing if the Traveller never arrived? Pick a need or
purpose and show how it shapes the body, movement and sound. A machine's
job can serve the same purpose as an animal's feeding habits.

Choose a [distribution](../../design/monsters.md#rules). Name one place
it belongs and a reason it might be absent from a nearby place. For a
corrupted form, show the connection to its surroundings. The
[Leaf-tailed Dormouse](leaf-tailed-dormouse.json) carries the same fork
on its cheek and tail that the player can find in the bitten fruit.

Sketch the original side view in words before asking for concept art.
Use the [style guide](../../art/style-guide.md#danger-and-corruption)
to distinguish natural strength, healthy mana and corruption. Describe
what the player could still recognise if the silhouette were solid black.

## 3. Walk through one encounter

| Moment | Design question |
|---|---|
| Approach | Which two or three features reveal its identity, size and danger beside the 48 px Traveller? |
| Pass or touch | Where can the player land or retreat? What happens on contact? |
| Strike | What changes on a miss, a surviving hit and a defeat? |
| Respond | What can the player see or hear before committing? When is it safe to act again? |
| Return | What will a player recognise elsewhere? Which sounds will repeat during a long hunt? |

Use the [combat defaults](../../design/combat.md#monster-pursuit) unless
an exception is agreed. For each active attack or ability, pair its
warning with the player's possible response, the moment it takes effect
and the recovery. Identify the game event that triggers each sound.
For bosses, put the fight sequence and arena in a dedicated encounter brief.

**One form has one fixed level everywhere.** Leave an undecided level
open. Rank describes the challenge at that level. Choose rarity and
corruption separately.

## Worked example · River Ram

For the crossing above, compare the [Tough Dewclaw](dewclaw.json) and
[River Ram](river-ram.json). Both pause to turn. If the important clue is
the weight of an animal settling onto its hooves, try the existing Ram study.

The healthy Ram has Tough rank. It patrols on foot, fights up close
and pursues the player after surviving a hit. Its curled
horns and pale fleece should stand out against the water. It lowers its
head and pauses as it turns. A charge sound here would teach the player
to retreat just as the crossing opens.

Watch a first-time player at 640 × 360 with sound off. Do they jump
during the pause or back away? Once audio is available, repeat with sound.
If the answer changes, check the sound cue before changing the patrol.
The Ram's portrait is still a draft. Its level and dedicated sounds remain open.

## 4. Plan sound with the Audio Director

Bring in `$audio-director` at concept. Describe what a returning hunter
recognises with eyes closed. Put the family sound in the species notes,
differences in the form notes and local ambience in the area brief.
For example, the [Boughkeeper](../boughkeeper/README.md#sound-plan)
carries its brass clicks everywhere. The creaking branch belongs to D1.

Use [weight, body and detail](../../audio/README.md#monster-weight) to
describe the gesture. What moves, what material do we hear and what
detail tells the player to act? Check the result on small speakers.

For each cue, name the visible action, the event that starts or cancels
the sound and the player's response. Include deliberate silence and
reuse. Check triggers with the Game Designer and Technical Director.
Keep proposals in notes until the events and recordings exist.
On a crowded return visit, which sounds should give way first?

## Capture the decision

Use this short brief in conversation. Transfer agreed details into the
form's [design sheet](README.md#design-sheet) and keep local placement
in the area brief.

- **Player choice** — What does the explorer notice and decide?
- **Library match** — Which form came closest? What, if anything, is missing?
- **Identity** — Species, form, habitat, range and distinguishing features.
- **Encounter** — Fixed level, rank, condition, behaviour, movement and role.
- **Cues** — Gesture, sound or silence, triggering event and player response.
- **Sound plan** — Species signature, form variation, local cues, mix priority and a repeated listening check.
- **Test** — What should a player be able to predict before contact?
- **Decision** — What is agreed, what remains open and which choice comes next?

When production is commissioned, follow the [eleven stages](README.md#produce-a-form).
Review original concept art, finished animation and synchronised sound
separately. Verify the integrated encounter before marking a form game-ready.
