# Character 03 · Portrait art plan

The [brief](brief.md) records the approved direction. The following
layer choices and review sequence are proposals.

## First comparison

Use the [Character 03 study](../../ui/previews/character-03.html) at
640 × 360. Keep Liora's face, hair, outfit, boots, camera and the
Caelbridge terrace fixed. Change only the hand equipment and the arm
poses it needs. Review with the selection dialog closed.

| Equipped set | What should read at a glance |
|---|---|
| Quayside Blade and Harbour Shield | The shield has a broad, uninterrupted edge. Keep its top below the face and the sword clear of the item plaque. |
| Quayside Blade and Tideknife | Keep the main hand steady. Give the shorter blade clear space against the cape so it reads separately. |
| Aether Staff | Draw one continuous shaft through two distinct grips. Show the link in the off-hand slot. Keep the staff head clear of the nameplate. |

## Owner feedback · Revision 1 · 17 December 2026

Keep the screen composition. Revisit how Liora holds the sword and shield.
For the next comparison, trace the sword from her knuckles through the
guard to the blade tip. Check that the shield follows the other forearm
and that the rim overlaps the holding hand naturally. Keep the rest of the
screen fixed so the owner can judge the pose at 1×.

## Owner feedback · Revision 2 · 17 December 2026

The sword is close. Hold its position for the next comparison. The shield
still looks awkward for Liora’s stance. Trace the far arm from shoulder to
elbow to hand before placing the shield. Test a relaxed carry with the
inner grip visible and the outer face turned away. Check the contact at
the hand and the overlap with the far leg at native scale.

## Owner feedback · Revision 3 · 17 December 2026

The owner preferred the revised shield carry. Use it as the reference for
the next comparison. The shield rests beside the far hip, with the forearm
in front of its inner face and the hand on the grip. Retain the visible
straps and brass rim. The sword remains close to the desired pose, with
final review open.

For the Tideknife comparison, keep the Quayside Blade and near arm fixed.
Check that the smaller weapon reads clearly in the far hand without the
shield behind it.

## Owner feedback · Three loadouts · 17 December 2026

Keep the two-handed Aether Staff pose unchanged. Give both sword loadouts
a ready-for-action stance. The relaxed carry from revision 3 remains a
reference for shield construction and hand placement. The new direction
supersedes the resting sword pose for both combinations.

Compare the two guards at 1×. Check that the adventurer can step into a
strike from either stance. Keep the face clear and feet planted. Check
that the shield protects the torso and the Tideknife reads separately
from the sword. Review the new poses before planning any animation.

## Owner feedback · Ready stance · 17 December 2026

Keep the raised sword. Turn the shield in the opposite direction and flip
the Tideknife so its point faces down. For this comparison, show more of
the shield’s outer face and test a reverse grip with the knife guard below
the fist. Keep the stance and staff pose fixed.

## Owner approval · Revised guards · 17 December 2026

Use the [approved lineup](review/character-120-guard.png) and
[offline comparison](review/character-120-guard.html) as the static pose
reference. This supersedes the earlier resting and inward shield studies.

- Quayside Blade and Harbour Shield — raised sword, forward stance, shield
  turned outward with its decorated face and rim visible.
- Quayside Blade and Tideknife — keep the sword and stance, with the
  knife held in a downward reverse grip.
- Aether Staff — retain the original two-handed pose.

Approval covers the poses only. Verify grips in motion separately. Keep
the review images out of runtime assets.

## Layers and reuse

- Separate the terrace and distant city from the figure. Leave a quiet
  field behind hands and hair. Keep the terrace contact shadow under both boots.
- Draw the far cape and rear hair behind the figure, with near strands and
  the clasp in front. Keep the face and the outfit free of baked equipment.
- Use replaceable forearms and gripping fingers for the three poses. Record
  grip coordinates per pose before separating the item drawings. Test the
  staff in both hands before locking those coordinates.
- Keep the twelve 38 × 38 slot frames, focus labels and plaques above the
  portrait. Test the 35 × 35 hand picker with the same icon sources.
  A linked slot needs a different mark from the empty ring's plus.
- Use the [gameplay skeleton](../../../assets/skeleton.lua) as a reference
  for anchors and upper-left lighting. Its 64 × 64 canvas serves a roughly
  48 px figure. Draw the portrait at menu scale to preserve the illustrated
  face and clothing detail. The flattened study supplies composition only.

## Equipment icons · Approved direction

The owner approved the [combined study](review/character-120-icons-v3.html)
on 17 December 2026. Use the Revision 03 row and the Quayside Blade
reference. Preserve these thirteen drawings as visual references.

| Source | Approved items |
|---|---|
| Blade 02 | Quayside Blade |
| Study 02 | Harbour Shield, Tideknife, Aether Staff, Brass Goggles, Courier Jacket, Quayside Boots, Traveller’s Mantle, Aether Pendant |
| Study 03 | Courier Gloves, Dockside Trousers, Leather Satchel, Violet Ring |

Rarity examples remain provisional. Production assets and release require
separate review.

Build a shared library of handcrafted pixel icons with illustrative material
detail. Keep the item drawing separate from the slot frame, focus treatment,
quantity and state marks so each screen can reuse it.

### One icon per artist session · 17 December 2026

The owner requested another quality pass on [Icon study 01](review/character-120-icons.html).
Keep the original sheet for comparison. Give each artist a fresh session
with just one item. The Art Director assembles reviewed items and checks
consistency across the set.

Start with the Quayside Blade. Compare the original and revised drawing
at 38 px and 35 px in identical frames before enlarging the detail. Check
the steel edge, brass guard, grip and pommel in colour and greyscale.
Keep focus and rarity marks separate. A stronger blade should still read
as a sword with its name hidden. Review all remaining items together after each artist has checked their own work.

### Quayside Blade · Revision 02 · 17 December 2026

The owner preferred [Revision 02](review/character-120-blade-v2.png).
Use it as the quality reference for individual icon studies. Check the
[interactive comparison](review/character-120-blade-v2.html) at both
native sizes. Look for distinct material edges, highlights that describe
the form and clear space between the silhouette and rarity mark.
Keep the steel bevel, wrapped grip and faceted pommel readable in greyscale.
This feedback covers the icon study only.

### Twelve individual redraws · Review history

[Icon study 02](review/character-120-icons-v2.html) brings the twelve
separate artist sessions together. The approved Quayside Blade stays fixed.
Compare the original and revised rows at 38 px, then inspect the pairs at
35 px and 4× detail. Toggle focus, greyscale, names and sample rarity.
The [full sheet](review/character-120-icons-v2.png) records the default view.
These are review drawings. The palette, tier assignments and runtime assets
remain outside this comparison.

### Four icon refinements · Approved 17 December 2026

[Icon study 03](review/character-120-icons-v3.html) compares 06 Courier Gloves,
07 Dockside Trousers, 11 Leather Satchel and 12 Violet Ring against revision
02. The other eight icons are unchanged. Check the thumb and buckle,
fabric folds, handle opening and ring setting at 35 and 38 px.
The [still comparison](review/character-120-icons-v3.png) shows both passes.

### Proposed first comparison

Show Quayside Blade, Harbour Shield, Tideknife and Aether Staff in the
38 × 38 equipment slots and the 35 × 35 hand picker. Check both at 1×.
These are control bounds. Leave room inside them for the frame and focus.
Use the same upper-left light across the set. Give polished metal a narrow
highlight and leather a broader, softer one.

Hide the labels and compare the blade and knife in greyscale. A longer blade
and a distinct guard should identify the sword even when both icons occupy
similar space. Check the linked off hand beside an empty ring slot. Keep
the link and empty marks in the interface layer. Compare the same items
in Inventory before expanding the library.

## Equipment rarity · Approved direction

Keep the brass frame and draw the rarity indicator separately from the
shared item icon. Combine a subtle colour accent, a distinctive gemstone
shape and restrained ornament. Preserve the [focus treatment](../../ui/style-guide.md)
when selection moves. Keep the bright gold outline exclusive to focus.

### Proposed comparison

Use the same ring in two sample treatments to isolate the rarity cue.
Move focus between them at 1× and repeat in greyscale. Ask which ring is
selected and which treatment signals higher rarity. Compare against an
empty ring and the linked off hand to check that neither reads as a gem.
Check the mark beside Inventory quantities and the written rarity in
[item details](../../ui/behaviour.md#inventory). Keep samples provisional
until the tier system is defined.

## Health and mana instruments · Approved direction

Use the [koi ferry cabin](../../../assets/concept/sky-fish-interior/render.png)
and [world material guide](../../art/style-guide.md) for glass, liquid and
metal. Give the dark-purple mana a curved surface and a small glint. Keep
the red health vessel recognisable alongside it. Both use brass fittings,
subtle bubbles and a small mechanical indicator. Preserve the adjacent HP
and MP labels and values.

### Proposed first comparison

Try a small brass float marker that travels along the outside edge of each
glass vessel at the liquid line. Keep it away from the numerals. Separate
the fixed housing and glass highlight from the clipped fill, bubbles and
marker so the readings can change independently.

At 640 × 360, compare empty, nearly empty, half and full. Reverse the HP
and MP levels and check which is lower in greyscale. At zero, leave no
residual liquid or bubbles. Freeze decorative motion for a reduced-motion
comparison while keeping the readings current. Check that the selected
equipment slot still draws the eye before either instrument.

## Attribute insignia · Approved subjects

Use the five subjects in the [creative brief](brief.md).
The following drawing cues are proposed for the first native-size study.

| Attribute | Preserve at small scale |
|---|---|
| Strength | A broad forged fist with a stepped knuckle edge and a heavy cuff. |
| Dexterity | A swept brass wing with gaps between the feather tips. |
| Intelligence | A pointed violet crystal with one bright facet and a dark base. |
| Vitality | Two heart lobes and a clear notch inside an open brass mechanism. |
| Luck | Four distinct clover leaves with a small gold charm loop. |

Character 03 spaces rows 24 px apart. Try 20 × 20 icons centred on the
existing rows at y 142, 166, 190, 214 and 238. Check all five together
at 1×. With labels temporarily covered and colour removed, check that
the heart and clover remain distinct. Restore the names and preview a
point change. Keep the new value and focused control easy to find.

### Insignia study 01 · Review history

The [interactive comparison](review/character-120-insignia.html) combines
five independently drawn 20 × 20 symbols with the approved equipment icons,
shield pose and still gauges. The [full sheet](review/character-120-insignia.png)
pairs native originals and revisions beneath a 6× view. Try Greyscale and
Hide names together, then restore names and spend the three sample points.
Check focus and changed values. The point preview is local to this study.

### Insignia study 02 · Approved 17 December 2026

The owner approved all five 20 × 20 visual references. Use study 02 for
Strength, Intelligence and Vitality. Keep the study 01 drawings for Dexterity
and Luck as shown in the combined study. Approval covers the insignia only.

[Compare the three revisions](review/character-120-insignia-v2.html) or
[view the still](review/character-120-insignia-v2.png). Check the crossing
thumb on Strength, the cut faces on Intelligence and the brass pivots on
Vitality. Dexterity and Luck retain their study 01 drawings.

## Equipment feedback · Subtle feedback approved

Proposed staging: place the glint on the changed slot so it works for
every item. Preserve the focus outline and rarity symbol. Trigger the
material sound once per confirmed equip, including a two-handed change.
Browsing and cancelling leave the portrait and slots unchanged.

For the layered portrait review, switch from shield to knife, then change
gloves. The first swap should change the off hand. The second should
leave the job outfit intact. Repeat with sound muted and check that the
updated slot is clear. Keep the static #120 proof separate.

### Instrument study 01 · Approved 17 December 2026

The owner approved both vessel designs and their visual motion in this study.
Retain the ruby heart on the health gauge and the diamond fittings and
exposed pipework on the mana gauge. Keep the two brass pointers aligned
with their respective liquid levels.

[Offline controls](review/character-120-vessels.html) and
[paired stills](review/character-120-vessels.png) compare the two artists’
instruments over the approved pose study. The background retains the earlier
equipment icons. Start at HP 90/120 and MP 48/80. Try swapping the levels,
setting one point, then emptying both. A small highlight helps distinguish
the final few points from empty glass. The numeric values and brass pointers
track the actual readings. Reduced motion stops the bubbles and glints.
These controls are browser fixtures, separate from runtime integration.

## Regional backdrops · Approved direction

Start with Caelbridge. For a later regional comparison, keep the same
loadout, pose, scale, foot positions and slot focus. Change the scenery
behind the figure, including the footing where appropriate. Keep the
contact shadow aligned and the area behind the hands quiet.

At 1×, hide the location name and ask what landmark identifies the region.
Then ask which item is in the off hand. If the scenery obscures the item,
move the landmark or reduce local contrast before changing the character.
Check existing regional art for framing and lighting before proposing reuse.

## Review sequence

Compare all three stills at 1×. Cover the slot icons and ask which item
changed. Then cover the portrait and ask which hand is occupied and why.
Check both focus labels, both ring states and the lower corners of the cape.
If players miss the knife, adjust the silhouette before adding highlights.

## Expressive idle · Approved direction

Start with breathing, blinking and gentle hair and cape motion. Add weight
shifts and occasional weapon adjustments once the stills read clearly.
Keep flourishes and magical effects out of the inspection loop.

Review each hand combination at 1×.

- Watch both feet against the contact shadow during a weight shift. Keep
  the stance grounded and let the cape settle after the body moves.
- Inspect the weapon adjustment at both extremes. Keep the staff seated in
  both hands, the shield below the face and the knife distinct from the cape.
- Spend several minutes switching focus between hands and rings. Check
  whether repeated motion distracts from the label or obscures an item.
  Compare a frozen resting pose for reduced motion.

## Visible equipment · Option B approved

Weapons, shields, headgear, capes and selected accessories change on the
portrait. Keep chest, gloves, pants and boots part of the job outfit.
Changing those four slots still updates the equipment panel.

After the hand comparison, we propose testing Brass Goggles against
the hairline and the Traveller’s Mantle against the shield and job silhouette.
Then compare the Aether Pendant and Leather Satchel individually at 1×.
Check the pendant against the collar and the satchel against the resting
hand. Keep ring selection independent in the interface. Accessory visibility
still needs an owner decision. This plan commissions no production assets.

## Sword and shield idle · Study 01 · Owner feedback 17 December 2026

The owner liked the feel of this loop. Use its pace and movement range
as the starting point for the other two poses. For dual wield, watch
the downward knife tip against the leg during the weight shift. For the
staff, keep both grips fixed to the shaft throughout the breath. Review
both adaptations separately from the sword-and-shield study.

[Play the 12-second study](review/character-120-idle.html) or
[inspect the guard adjustment](review/character-120-idle.png).
Compare the breath at 1.65 s, blink at 2.85 s, weight shift at 6.35 s
and guard adjustment at 8.50 s. Watch the grip, planted soles and
cape edge at native size. Reduced motion returns to the approved still.

This browser study combines jointed sections of the portrait with drawn
arms, weapons and secondary motion. The terrace behind the figure is
partially reconstructed. Fine detail softens slightly during movement
at 2×. Production layers and in-engine playback remain open.

## Three idle poses · Study 02 · Approved 17 December 2026

The owner approved all three idle animations. Preserve the dual-wield
wrist movement and the staff’s coordinated two-handed adjustment alongside
the sword-and-shield timing. Use the reduced-motion stills for comparison.

[Compare the synchronized loops](review/character-120-idles.html) or
[inspect the guard adjustments](review/character-120-idles.png). Select
a portrait to keep the same phase in the full menu and 2× detail.
Compare the reverse knife grip and leg clearance through the weight shift.
Both staff gloves rotate with the shaft. Check the crystal pulse against
the focus outline. Reduced motion returns all three poses to their stills.

The sword-and-shield timing is unchanged. Browser checks sampled the
boots at 0.1 s intervals and compared loop endpoints. Reconstructed
terrace details behind the weapons look softer at 2×. These studies
do not establish engine performance or handheld acceptance.

## Character assembly 01 · Visual approval 17 December 2026

The owner approved the combined appearance of the portrait, equipment,
resource instruments and attributes in this browser study. Use this
revision as the visual reference for UX review. Rarity assignments remain
illustrative. This approval does not release work to the factory.

[Open the offline review](review/character-120-assembled.html) or
[inspect the starting frame](review/character-120-assembled.png).
Compare all three loadouts. Inspect the linked hand and empty ring, then
preview a point while the gauges and portrait are moving. Cancel and
repeat with Apply. Repeat in reduced motion.

The surrounding controls are review tools. The in-game footer is a
visual reference. Audio, effects inspection, controller navigation and
in-engine acceptance remain outside this browser study.
