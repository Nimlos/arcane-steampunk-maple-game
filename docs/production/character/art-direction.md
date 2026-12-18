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

## Studio art pass 1

[Review the native studies together](review/character-120-art-pack.html).
The owner approved the appearance of the native guard, HP and MP vessels
and all 20 icons on 17 December 2026. Preserve the guard's face, cape and
outfit across poses. Use the browser assembly for pose and motion reference.
Keep study colours local to Character under [palette A](#production-palette-a).

| Part | Studio status and next check |
|---|---|
| [Equipment, states and insignia](../../art/studies/character-icons/) | 20 transparent cells verified against the approved drawings. Use Character palette A. |
| [HP](../../art/studies/character-hp/) and [MP](../../art/studies/character-mp/) | Six parts each. Recheck fill and pointer alignment in the final assembly. |
| [Guard](../../art/studies/character-guard/) | Use this still for dual wield and staff. Keep the Tideknife pointed down and both staff grips aligned with the shaft. |
| Setting and movement | Draw the Caelbridge backdrop, terrace and contact shadow separately. Finish pose layers, grip anchors, idle loops and reduced-motion stills. |
| Interface | Check reuse after Settings review. Account for plaques, focus, rarity, allocation, summary and Effects symbols, panels and prompts. |

Review the final assembly at 640 × 360 with each slot label visible in turn.
Record approved sources, dimensions, palettes and anchors before handing off
to programming. Keep the studio work outside the factory queue.

### Guard label check

At native size the assembly's 58 × 17 label rectangles intersect the guard
at Gloves and Pants on the cape, Trinket on the shield and a single pixel
at Necklace. The review offers a fixed lower position on the selected side
at y = 266. Both positions clear this still. Check the other poses and idle
extremes before choosing a placement. This option is for review only.

## Studio art pass 2 · Caelbridge · 17 December 2026

[Open the offline comparison](review/character-120-caelbridge.html).
The three 232 × 232 portraits appear at native size. Choose one to see it
inside the 640 × 360 study. Earlier portrait switches the menu portrait
back to the browser reference. Terrace only and Plain background isolate
the new layers. The surrounding frame, plaques and text are review fixtures.

| Saved scene | Editable still | What to check |
|---|---|---|
| [Guard](../../art/scenes/character-guard/scene.json) | [Guard source](../../art/studies/character-guard/) | Compare the previously approved figure against the new skyline. |
| [Dual wield](../../art/scenes/character-dual/scene.json) | [Dual source](../../art/studies/character-dual/) | Trace the Tideknife from the glove down to the point against the bridge. |
| [Staff](../../art/scenes/character-staff/scene.json) | [Staff source](../../art/studies/character-staff/) | Follow the shaft through both grips. Check that the crystal reads against the rotunda. |

The [Caelbridge flower walk](../../art/studies/character-caelbridge/) starts
at (57, 54). The camera stays fixed. Each figure starts at (72, 76) with
contact shadows behind the soles at (146, 274) and (214, 270). All three
portraits in the comparison matched the gallery exports pixel for pixel.

### Focus labels

The original label rectangles intersect the guard in four slots, dual
wield in five and staff in four. Compare Necklace and Trinket on dual wield,
then Chest and Ring 1 on staff. The fixed lower option keeps the label on
the selected side at y = 266. It clears the figure in all 36 still checks.
Recheck clearance at idle extremes.

### Owner approval · 17 December 2026

The owner approved the dual-wield and staff stills, the Caelbridge terrace
and the fixed lower label. Use the three approved stills as the reduced-motion
poses and as references for the idle loops. The side placement tested here was superseded by the centred label in pass 5.

Runtime integration and handheld acceptance remain open.

## Studio art pass 3 · Layered idle review · 17 December 2026

[Compare the three loops offline](review/character-120-caelbridge-idles.html).
Use 1–3 to change equipment without restarting the 12-second loop. Try the
breath at 1.65 s, blink at 2.85 s, weight shift at 6.35 s and weapon lift at
8.50 s. Watch the shield rim, the downward knife against the bridge and the
staff moving in both gloves. Compare the cape in motion against the fixed
lower labels. Reduced motion uses the approved stills.

The [motion sources](review/motion/) use 22 Pixelaite layers per pose.
The terrace and contact shadows stay fixed. The menu and gauges provide
static context. The owner approved the smoothed idle motion on all three poses.

In offline Chromium, the 720 samples per pose kept both grips aligned,
the lower boots fixed and both label rectangles clear. The first frame
and 12-second endpoint matched each approved foreground pixel for pixel.
Engine performance and handheld readability remain open.

### Owner decision · Idle rendering · 17 December 2026

Use the smoothed figure in the offline review as the visual target. Keep
the terrace, interface and reduced-motion stills at their original sharpness.
Original mode is retained for comparison. Check the dual-wield cape from
3.15 s at quarter speed for travelling horizontal and vertical lines.
Repeat the comparison in the engine at native and handheld sizes before
accepting runtime rendering.

## Studio art pass 4 · Equipment frames · 17 December 2026

[Compare the slots and hand picker](review/character-120-slot-frames.html).
The [native frames](../../art/studies/character-slot/) use 38 × 38 pixels in
the menu and 35 × 35 in the picker. Each holds an unscaled 28 × 28 symbol.
The ordinary frame has a fine brass rim. The focused frame uses one continuous
gold band and a plum interior. Rarity marks remain separate and illustrative.

The review opens on Ring 2 with the staff equipped. Compare the empty plus
with the off-hand chain in greyscale. Toggle Brighter plus to compare the
approved tint with the original. Earlier frames restores the previous frame and symbol together.

Open the picker from either hand. A single gold outline follows that hand
within the selected row. The plum row groups the pair. Equipped stays with
the current pair until confirmation. Check focus after cancellation and
confirmation. The picker layout remains provisional.

### Owner approval · 17 December 2026

Keep both native frame sizes in ordinary and focused states. Use the brighter
empty plus in both sizes, with #A1CBEC on violet and #FFEDAA on plum.
Keep the original symbol mask and the linked-hand chain unchanged. Runtime
integration remains open.

## Studio art pass 5 · Item plaque and hand picker · 17 December 2026

[Open the offline comparison](review/character-120-hand-equipment.html).
The three original Pixelaite drawings keep lettering and equipment separate.

| Drawing | Native placement and review |
|---|---|
| [Item plaque](../../art/studies/character-plaque/) | 146 × 24 at (105, 283). Read the centred slot label directly above the selected name. All 15 English samples fit the 112 × 14 text area at 12 px in the embedded Liberation Serif Bold. |
| [Hand picker](../../art/studies/character-hands/) | 416 × 284 at (112, 38). The equipped pair stays above the list and the preview follows the selection below. |
| [Comparison row](../../art/studies/character-hand-row/) | 382 × 50, starting at (129, 100) and repeating every 55 px. The plum bevel groups both items. Only the invoking hand gets the gold slot outline. |

Open the picker from Main hand and Off hand. Browse to the staff and check
the chain and two-hand explanation in greyscale. Cancel, then repeat and
equip. Both paths should return to the same hand. Earlier artwork compares
the previous plaque, panel and rows with the approved slot frames retained.

The owner approved the item plaque, centred slot label, shared hand picker
and comparison rows in this revision. Use the reviewed layout for both hands.
Runtime integration and handheld checks remain open.

### Owner decision · Centred slot label · 17 December 2026

Keep all twelve slot labels centred above the item plaque. The previous
side placement made Trinket look attached to the off hand. At 640 × 360,
use a 48 × 16 label at (154, 269) with the same horizontal centre as the
plaque at x = 178. The gold slot outline marks the selected equipment.
The label cleared both boots across all three 720-frame loops.

## Studio art pass 6 · Attribute allocation · 17 December 2026

[Open the offline attribute review](review/character-120-attributes.html).
It opens with Strength 12 → 13 pending and two points left. Fresh start
restores the original three points. Try a single edit, several edited
attributes and the zero-point example. Compare in greyscale at menu size.

| Drawing | Native placement and review |
|---|---|
| [Adjustment keys](../../art/studies/character-adjust/) | Place the 17 × 17 minus and plus at x = 494 and 601, four pixels below the row top. A pressed key sinks. A broken rim and thin stroke distinguish a disabled key. |
| [Attribute rows](../../art/studies/character-attribute-row/) | Place five 264 × 24 cells at (360, 130) with a 24 px step. Gold tracks focus. A mint inset and the old → new values mark each draft. |
| [Confirmation panel](../../art/studies/character-confirm/) | Centre the 332 × 218 panel at origin (154, 71). Keep editing starts selected in both dialogs. Pending points and the number of edited attributes appear above the choices. |

A applies the draft. X clears a single changed row immediately and asks
before discarding multiple rows. B with pending points offers Keep editing,
Apply and leave, or Discard and leave. Check that the selected row survives
cancellation and that reopening after Apply uses the latest values.

The owner approved the adjustment keys, preview rows and confirmation
panel in this review. Dialog choices, the pool badge
and footer prompts are browser layout samples. The review uses local data,
fixed combat totals and static portraits. Effects, game integration and
handheld verification remain separate.

## Owner approval · Equipped item inspection · 17 December 2026

The owner approved the [item details popup](review/character-120-inspect.html)
with the [20 × 20 shield and crossed blades](../../art/studies/character-icons/combat.png)
beside Defence and Attack. Keep the equipment visible while viewing bonuses.
The linked off hand shows the staff's bonuses once. The empty ring shows no
bonuses. The numbers are illustrative.

## Studio art pass 7 · Active effects · 17 December 2026

[Open the offline review](review/character-120-effects.html). The list opens
over a pending Strength edit. B restores the row, draft and point pool.
Y opens the same list from equipment or attributes. Try the linked off hand
and both rings. Compare the direction of the arrows in greyscale.

| Drawing | Native placement and review |
|---|---|
| [Panel](../../art/studies/character-effects/) | Place the 456 × 284 plate at (92, 38). Four 422 × 45 rows start at (108, 86) with a 49 px step. A scrollbar at x = 532 tracks overflow. |
| [Status marks](../../art/studies/character-effect-marks/) | The 24 × 24 rising and falling marks accompany written Buff and Debuff labels. Each row also shows the affected stat, signed amount and source. |
| [Duration](../../art/studies/character-duration/) | The 18 × 18 watch gains an exclamation mark at ten seconds or less. Infinity and Permanent identify untimed effects. |

Start the sample timer or use Skip 10 seconds. Expire selected moves to
the next surviving entry, then the previous one at the end. Last effect
allows a check of the transition to No active effects. Unavailable offers
a simulated retry. Switching lists preserves the underlying selection.

The owner approved the panel, buff and debuff marks and all three duration
indicators in this review. Effect names, sources, bonuses and timers remain
illustrative. Gameplay timing, runtime integration and handheld verification
remain open.

## Studio art pass 8 · Independent assembly · 17 December 2026

[Open Character 03](review/character-120-assembly.html). The owner approved
the [closeout plan](art-review-2.md). The owner also approved the assembled
screen, including the portrait surround, identity plaque and Crit star.
Use this revision as the visual reference for the controller proof.

Approved HTML SHA-256 `a03268b1f6568e811c2cad4126948f5fe6d607852b6efc99fbdf331c81039937`

| New drawing | Native placement |
|---|---|
| [Portrait surround](../../art/studies/character-surround/) | (10, 38), 326 × 270. The opening exposes the terrace between the two equipment columns. |
| [Identity plaque](../../art/studies/character-nameplate/) | (112, 31), 138 × 46. The name, level and job are live text. |
| [Crit star](../../art/studies/character-crit/) | (549, 268), 20 × 20. The other summary symbols reuse Attack and Defence from inspection. |

The offline assembly embeds 24 native Character PNGs and the shared
[brass atlas](../../../internal/uiparts/brass-ui.png). Its assetPaths table
maps every image to its source. All 25 files matched byte for byte. It
also uses the approved layered motion and embedded Liberation Serif Bold.
The previous mockup and label repair are absent. The shared panel pieces
supply borders. The 7 px track holds a 5 px thumb with a full grey state
when a short list fits. Tabs, prompts, meter readings, rules and summary
values are drawn in the review. Tabs and shoulder hints are visual only.

Check the sword and hair below the nameplate, Crit beside the live value,
and both columns in motion and at rest. Repeat clicking a ring to clear
selection. B closes its popup with focus retained. A on a hand opens details
and a second A opens the picker. Try X, Right, Y and B to verify the draft.
Review the short Effects list and the last expiry. Final Settings
reuse, runtime integration and handheld sign-off remain open.

## Production palette A

On 17 December 2026 the owner chose [Character palette A](../../art/style-guide.md#character-03-palette-a).
The direct world-palette conversion looked too faded. Preserve the violet
coat against the skyline, the gold shield rim and the cyan staff light.

The pass 8 assembly identified by the SHA-256 above fixes the colours for
the 20 interface sheets, three Liora poses and Caelbridge. Use the same
source colours for the layered idles and reduced-motion stills. Compare
all three loadouts at 640 × 360, including selection and inspection states.
Keep text coverage and translucent shadows as rendering operations.
This approval covers the Character screen only. It leaves gameplay art
and the Settings palette unchanged.
