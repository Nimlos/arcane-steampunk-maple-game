# Character 03 · Creative draft 2

Planning for [#120](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/120)
under [#115](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/115).
Keep Character in Backlog behind the [Settings review](https://github.com/Nimlos/arcane-steampunk-maple-game/issues/119).
The existing issue excludes production art. The studio prepares art separately.
The art lock, gameplay rules and board stay unchanged.

## First glance

Open [Character 03](../../ui/previews/character-03.html) at 640 × 360.
Recognise Liora against Caelbridge, find the selected hand and see what
occupies the other hand. Changing equipment should leave the adventurer
recognisable. Keep the swept cape, face and planted stance clear of the
focused slot label. Centre that label directly above the item name for
both equipment columns. Let the brightest interactive edge lead to the selection.

The [approved study](../../ui/README.md) uses a static portrait, six slots
on each side and a separate attributes pane. Follow the [screen behaviour](../../ui/behaviour.md#character)
and [character direction](../../studio-direction.md#characters-and-jobs).
Liora and her loadouts are examples. Personal features persist across job
advancement. The job defines the outfit silhouette.

## Owner decision · 16 December 2026

The finished Character portrait will show equipped items dynamically and
will eventually animate. Build a layered still first so the same character
can change equipment without losing their face, proportions or job silhouette.
Keep the portrait readable at rest. The visible accessory list remains open.

The initial #120 interaction proof can retain the study's static portrait.
Use it to check whether the slots and selected name explain the full change
on their own. Plan the layered portrait and animation as separate work.
See the [art plan](art-direction.md) for the proposed first comparison.

## Owner decision · Visible equipment · 16 December 2026

Option B preserves job identity in the finished portrait. Weapons, shields,
headgear, capes and selected accessories change with equipment. Chest,
gloves, pants and boots retain the job outfit when individual items change.
Keep all twelve slots inspectable. Which accessories appear remains open.

## Owner decision · Regional backdrops · 17 December 2026

The finished portrait reflects the region the character is exploring.
Keep the Caelbridge terrace for the first comparison. A player should
recognise a new region from the scenery while their character and equipment
remain easy to inspect. Unlocking or choosing backgrounds remains open.
The static #120 proof retains its existing scope.

## Owner decision · Expressive idle · 17 December 2026

The finished portrait breathes, blinks and shifts weight. Hair and cape
follow the movement, with an occasional weapon adjustment. Keep inspection
calm over several minutes. Reserve signature poses, magical effects and
weapon flourishes for special moments outside the equipment idle.
The first comparison remains a layered still.

## Owner decision · Equipment icons · 17 December 2026

Use handcrafted pixel art with illustrative shading, highlights and material
detail. Establish a shared icon library for Character, Inventory, shops,
crafting and loot rewards. Keep each item's identity consistent across uses.
The first comparison belongs to Character. Other screens retain their own
production scope.

## Owner decision · Equipment rarity · 17 December 2026

Keep the brass slot frame consistent. Combine subtle colour, restrained
ornament and a distinctive gemstone symbol to show rarity. Reserve the bright
gold slot outline for controller focus. Rarity must remain recognisable
without colour. Tier names, counts and exact treatments remain open.

## Owner decision · Health and mana instruments · 17 December 2026

Use paired glass vessels with brass fittings, subtle bubbles and small
mechanical indicators. Red health and dark-purple mana rise and fall with
their respective values. Keep the numbers clear and steady. The instruments
should feel like everyday Caelbridge machinery, drawing on the same glass
and liquid mana players see aboard the koi ferry.

The owner approved [Instrument study 01](review/character-120-vessels.html)
as the visual reference for both vessels. Approval covers the instruments
and their motion in the browser study. The assembled game screen still
needs review.

## Owner decision · Attribute insignia · 17 December 2026

Give the five attributes the look of handcrafted Meridian Commission
insignia. Use a heavy forged gauntlet for Strength, a delicate brass wing
for Dexterity, a faceted violet arcane crystal for Intelligence, a heart
enclosed in a brass mechanism for Vitality and a four-leaf clover set in
a golden charm for Luck. Keep the names visible alongside the symbols.

The owner approved the [five insignia in study 02](review/character-120-insignia-v2.html)
on 17 December 2026. Preserve the revised gauntlet, crystal and heart
alongside the original brass wing and clover charm.

## Owner decision · Equipment feedback · 17 December 2026

On equip, update the slot immediately with a brief glint and a soft
material-specific sound. Update the portrait only for weapons, shields,
headgear, capes and selected accessories. Chest, gloves, pants and boots
retain the job outfit. Keep the same feedback for every rarity. No special
acquisition poses.

## Owner decision · Static hand poses · 17 December 2026

The [revised guards](review/character-120-guard.png) are the approved
three-pose reference. See the [art plan](art-direction.md) for the grip
details.

## Owner decision · Equipment icon study · 17 December 2026

Use the [approved thirteen icon references](review/character-120-icons-v3.html).
The final set combines the approved blade, eight unchanged drawings from
study 02 and four refinements from study 03. See the [art plan](art-direction.md)
for individual revisions. Sample rarity assignments remain open.

## Art inventory and handoff

The owner approved the [independent assembly](review/character-120-assembly.html)
on 17 December 2026. Use it as the screen reference. The [Art Director
closeout](art-review-2.md) records the source inventory and Settings reuse.
The owner approved [Character palette A](../../art/style-guide.md#character-03-palette-a)
on 17 December 2026. Recheck shared UI fit after Settings approval and
before programming.
Playable and handheld acceptance remain open.
See the [programming handoff](implementation-handoff.md) for the Settings controller review and shared UI checks.

## Playable review

1. Start with Quayside Blade and Harbour Shield. Switch to Tideknife in
   the off hand. Ask which hand changed and which item stayed equipped.
2. Select Aether Staff. Focus the off hand and ask why it is occupied.
   Compare its linked state with the empty Ring 2 slot without relying on colour.
3. Inspect each ring independently. Preview a point, cancel, then repeat
   and apply. Ask what changed and inspect active effects.
4. Repeat on a controller at handheld scale. Record any missed focus,
   item confusion or obscured values. Check the linked symbol and wording
   first if players mistake the second hand for an available slot.

## Owner decision · Assembled Character screen · 17 December 2026

The owner approved the [three idle animations](review/character-120-idles.html)
and the [assembled visual study](review/character-120-assembled.html).
Use the [starting frame](review/character-120-assembled.png) for comparison
at 640 × 360. The surrounding browser controls are review tools.

## Owner decision · Controller navigation · 17 December 2026

Keep directional equipment navigation within the two slot columns. X enters
attribute editing. Preserve unfinished edits across Effects and restore
focus on return. See the [approved controls and proposed recovery details](ux-review-1.md#owner-decision--controller-navigation--17-december-2026).

## Owner decision · Shared hand picker · 17 December 2026

The owner approved the [hand equipment review](review/character-120-hand-equipment.html),
including the centred slot label above the item plaque, picker panel and rows.

In the approved [inspection study](review/character-120-inspect.html),
clicking a slot shows its stats. Clicking it again clears the selection
and leaves the gear equipped. From either hand, choose Change hands to
open the shared picker. Explain linked
occupancy with a chain and text. Preview both hands before confirmation.
Update both together and return focus to the initiating hand. Cancelling
keeps the previous pair and returns to that hand.

## Owner decision · Attribute allocation and cancellation · 17 December 2026

Show the original and proposed values. Left and Right adjust only the
uncommitted points. A applies all changes. X cancels and asks first if
multiple attributes changed. With pending edits, B offers Keep editing
by default, Apply and leave or Discard and leave. Y opens Effects without
losing the draft or focus. See the [UX review](ux-review-1.md) for checks.

## Owner decision · Active effects · 17 December 2026

The owner approved the [Active Effects artwork](review/character-120-effects.html).
Y opens the Effects overlay. Show the icon, name, source, remaining time
or Permanent, and exact benefit or penalty. Identify buffs and debuffs
without colour. Up and Down navigate. On expiry, move focus to the next
available effect. Show “No active effects” when empty. B restores the
invoking slot or row and preserves the draft.

## Owner decision · Studio art first · 17 December 2026

Finish and review the original art in the studio before filing dependent
programming work. Give each artist one asset per session and bring related
results together for review. Art needs no factory card. Technical planning
can proceed alongside the artwork.

Use the [art inventory](art-review-2.md#source-inventory) to track remaining
work. Once the assets are approved and Settings clears review, use the
[technical review](technical-review-1.md) to scope programming cards. Preserve
the four UX decisions and the existing scope of #120. The owner moves cards
to Ready.
