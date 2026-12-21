# HUD and menu behaviour

These owner-approved concepts describe the full game. Use the
[interactive studies](README.md) and [shared UI guide](style-guide.md) together.
The examples provide test situations. Names, numerical balance, map geometry,
fees, capacities and keyboard shortcuts remain provisional unless stated here.
A displayed control alone does not establish a new gameplay rule.

## Gameplay HUD

Anchor health and mana globes to the bottom left and right edges. Keep compact
action icons between them, above the experience strip. Show the current
controller layer and update icons while modifiers are held. Put the minimap
in the upper left and small timed effects in the upper right. Use miniature
skill icons with time remaining and distinguish harmful effects. Check the
busy case with multiple buffs and a debuff.

Show portals as identical dots. Let the atlas explain destinations. Below the
minimap, stack up to three numbered quest rows vertically with brief progress
counts. Open the corresponding Journal entry for details. Keep quest text
out of the combat area. The [first playable HUD](../design/player-hud.md)
has its own 54 px strip trial. These concepts do not change that trial.

## Character

Keep six slots on either side of the character and name the focused slot.

| Left | Right |
|---|---|
| Head | Cape |
| Chest | Necklace |
| Gloves | Trinket |
| Pants | Ring 1 |
| Boots | Ring 2 |
| Main hand | Off hand |

Keep both hands visible. Show a shield or second compatible item independently.
A two-handed item links the off hand and occupies both slots. Show why the
second slot is occupied. Job advancement defines the silhouette. Equipment
changes need to respect the [character direction](../studio-direction.md#characters-and-jobs).
The prototype uses preset combinations and a static portrait.

Inspect equipment and active effects. Preview spending points on Strength,
Dexterity, Intelligence, Vitality and Luck. Apply commits the draft. Cancel
restores the previous allocation. Job compatibility and stat formulas belong
to the corresponding system designs.

## Inventory

Use separate tabs and capacities for Gear, Consumables, Materials, Quest Items
and Junk. Remember each selection. Show quantities, item details, requirements,
rarity and relevant comparisons. Let players compare a ring with either slot,
including an empty slot. Support favourites and sorting. Characters carry
their own inventory and money. The town bank is shared across the account.

Reserve Junk for items whose sole purpose is sale. Show **Safe to sell**,
unit price and stack value. Merchant bulk selling skips favourites. The study
shows the classification and prices. Verify bulk selling in the merchant flow
when that system exists.

## Skills and bindings

Show earlier jobs in advancement order. Keep passives separate from bindable
skills. Show cost, current rank, next effect and points remaining. The two
starting skills have no cooldown. For the two
[starting skills](../design/combat.md#mana-and-attack-recovery), show the MP
cost and make insufficient mana clear.
Confirm learning or upgrading. Each job should demonstrate its skills on a
consistent example character for that job in a common environment, independent
of the player’s cosmetics. Later jobs currently reuse sample animations.

Allow binding changes outside combat. Preview occupied slots and make swaps
clear. Test the return from a modifier layer to the basic controls. The HUD
and bindings studies show Main, ZL, ZR and ZL + ZR, with B reserved for jump.
The [combat direction](../studio-direction.md#combat-and-growth) describes
two sets of four active skills. Resolve the final slot count, modifier access
and dedicated actions together before implementing the input layout.

Playtest trial (#306): the live Skills tab binds the one learned starter to any
of the nine labels (ZL, ZR or both, with the top, left or right face button),
and the strip shows the assignment. Bottom stays jump. The top face button and
keyboard L keep working. Editing is blocked during a swing, hit recovery or
pursuit by a living enemy. A chord needs a fresh face press after a modifier
change, a closed menu, focus loss or a reconnect. A restart clears the
assignment; a fall keeps it. This does not settle the full-game layout.

## Quest Journal

Group Active, Available and Completed entries by region. In discovered
regions, ordinary available quests show a title, NPC and general location.
Meet the NPC to hear the request. Hide undiscovered regions and secret quests
until found. Keep navigation manual. Active entries give the story, objective,
progress and rewards. Completed entries summarise the outcome and rewards.

Assign active quests to numbered HUD positions. Replacing or untracking keeps
progress. **Abandon** is a separate action. Explain the reset, any affected
tracker slot and where to restart. Default to **Keep quest**. Confirming
clears only that slot, resets progress and returns the quest to Available.
Restart at the original NPC. Test abandoning the last active quest and verify
the remaining tracker numbers still open the correct entries.

The [discovery journal](../design/exploration.md) records exploration knowledge.
Its relationship to the quest navigation remains open.

## World Map

Use an illustrated atlas with brass trim, animated routes and aether highlights.
World shows continents and major connections. Region shows settlements, transit,
hunting grounds and suggested levels. Local shows exits, NPCs and landmarks.
Inspect a portal to see the destination and preview the far side. Browsing
must leave the character in place. Check the sequence from Caelbridge to the
koi ferry, safe Glasswater Landing and Reedbank Trail. The atlas sheet
illustrates a possible geography. Keep secrets such as a hidden vein off the
default route display.

## Professions

Everyone can gather. Keep a field guide and independent profession progression.
Choose two crafting specialisations per character. The six example disciplines
are Alchemist, Crystallier, Artificer, Runewright, Threadweaver and Aethersmith.
Show active and inactive disciplines. Changing one through a trainer costs
in-game currency and locks that slot for 24 hours. Preserve levels, experience
and learned recipes. The other slot keeps its own timer.

List only learned recipes. Levelling may qualify a player for training.
It must neither grant nor reveal the recipe. Trainers in town and out in the
world can teach different recipes. Keep known recipes visible when short on
materials or away from a station. Show owned and required amounts, output
and the reason crafting is unavailable. Basic recipes work in the field.
Advanced recipes need an appropriate station. Test a level gain before and
after a trainer visit, then switch away and back.

## Social

Share friendships, messaging and blocks across the account. Show the current
character to friends when online. Allow appearing offline across the account
and hiding an individual character. Check the friend’s view after switching
characters. Suppress private character details while hidden. Party members
still see the character playing alongside them.

Support requests by account handle or exact character name, from a nearby
player, or through party, guild and chat entries. Confirm the account and
show pending requests with withdrawal. The study simulates search and sent
requests locally. Receiving and accepting requests, networking and social
interactions from the world need separate implementation.

Keep Friends, Party, Party Finder, Guild and Blocked together. Show party
membership and sharing rules, listings by activity, guild roster, ranks and
announcements. Use the [shared-world rules](../studio-direction.md#sharing-the-world)
when wiring these views to real data.

## Settings

Group Display, Audio, Controls, Gameplay, Interface and Accessibility.
Preview changes before applying them. Undo restores the last applied state.
Defaults resets the current category. Start skill effect intensity at **100%
for self, 70% for party and 30% for other players**. Keep enemy warnings
independent of all three controls, including when every slider is zero.

Check a paused preview, reduced flashing and reduced motion. The browser
study illustrates the remaining controls. Runtime persistence, platform
options, remapping and accessibility behaviour need testing in the game.
