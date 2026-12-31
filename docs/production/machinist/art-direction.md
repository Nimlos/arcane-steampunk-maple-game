# Machinist · Floating plates

**Owner approval · 29 December 2026 · V2 concept**

![Machinist in the red Winch jacket controlling a suspended claw, with the three-part wheel repeated on the crab](../../art/targets/machinist-kit-v2.png)

[Image provenance and prompts](concept-v2.md) · [First sheet](../../art/targets/machinist-kit-v1.png) · [Playable comparison](../../../spikes/snap-shut/README.md) · [Motion keys](../../art/studies/machinist/README.md)

The owner approved the [final V2 sheet](../../art/targets/machinist-kit-v2.png)
from `bf1145b` as the [visual target](../../art/targets/README.md#machinist-kit--floating-plates).
It combines the recovered glove-controlled claw and Winch jacket with
the illustrated crab. The first playable translation covers Ready and
Snap Shut for the existing Reedbank Traveller. The owner liked the
floating claw in `49e110d` and requested another pass on the artwork.
The live sound remains unchanged.

```text
Visual target: machinist-kit-v2
```

## Art Director recommendation

Use the second sheet for the materials and machinery. Use the recovered
ready stance and cast for the gesture and the spacing. The Machinist opens
a hand beneath the claw. Three brass plates surround the violet spindle
behind the shoulder. When Grand Assembly spends the wheel, those same
three plates frame the diamond at the heart of the crab.

At an apparent figure height of 48 px, the red shoulder, pale sleeve
and gap between hand and claw survive. The engraving and individual
beads are hard to see. This check used scaled illustrations. A playable
sprite still needs a separate review over the moving water.

- Keep at least two clear pixels between glove and claw at rest. Test a
  brief glint from the glove on release. Keep the space open between
  glints so the beads never form a cable.
- Keep the violet spindle visible between three isolated plates.
  Check the same gaps against the crab's dark breastplate.
- Keep the pointed grenade low and behind the caster. The enlarged
  flower shows its opening pose. It is the same grenade.
- Keep each adventurer's face, hair and build. The illustration shows
  one wearer. The original motions cover both.

## First playable comparison

Start with Ready stance and Snap Shut on Reedbank. Compare both recovered
adventurers with the same 48 px figure in the current playtest. Use the
original glove gesture and floating spacing over the live stride. Keep
the open palm visible when the throw reverses direction. Check the two
targets at closure with the message covered. Preserve the one-tap contact
on update 3 or 12 and the existing 19 updates of recovery.

Check the recovered jacket, plates, acting and flight sources first.
The earlier estimate of ten assignments is withdrawn. The swap and
grenade already have motion studies. Review those separately before
estimating new effects.

The [Reedbank pass](../../art/studies/machinist/README.md) replaces the
wrist winch in `119ccbb`. The shoulder wheel uses the three plates for
both hover and flight. The grenade uses the recovered pointed drawing
at rest. Its deployed animation and the crab retain the earlier artwork.
The second adventurer remains a motion reference. At 640 × 360 the two
shells read separately at contact. Check the lower jaw against the grass
on close taps during owner review.

## Second playable comparison · 29 December

The [six-skill assembly](../../art/studies/machinist/README.md#six-skill-assembly)
uses broader red shoulders, cream cuffs, a copper ponytail and deeper hooked
jaws with inset brass. Compare the idle silhouette with `49e110d` before
judging the smaller details. The revised grenade opens copper petals.
The crab repeats the three wheel plates around a violet diamond. Compare
the bright remote summon with the darker shell behind the player at the
boots. Check the two skill rewards separately at 640 × 360. The copper
tooth signals a refund and the fan of green glass absorbs a hit.

The earlier listening player and trial used different audio paths in the
same desktop Chromium check. The player ran at 48 kHz and the trial at
44.1 kHz. The trial also edits the recordings and mixes in combat sounds.
The source of the owner's listening difference remains open.

## Recovered direction · 21–24 December

The editable studies are in the local `adventurers-codex` worktree
at `938740c` **plus uncommitted files**. A checkout of the commit alone
omits the selections and the animation. In that worktree, start with
`docs/production/adventurers-codex/brief.md`. Its sibling study folders
contain the review notes and builders. The corresponding Lua and PNG
pairs live in `docs/art/studies/adventurers-codex/`.

| Review desk revision | What to bring into the comparison |
| --- | --- |
| `codex-machinist-look.1` | The original cargo winch painting in `skills/machinist-winch-v2.png` shows a shoulder wheel and jaws suspended above the leading hand. |
| `codex-machinist-outfits.1` | Selection B, the short vermilion Winch jacket, folded cream sleeves and high indigo waist. Keep each adventurer recognisable. |
| `codex-machinist-machinery.1` | Selection B, Floating plates. Leave air between the three brass plates around the violet spindle and between glove and jaws. Keep the pointed grenade. |
| `codex-machinist-motion.2` | Use Ready stance and Snap Shut to check glove control. The approved revised swap sends violet to the traveller and gold to the wheel. The approved grenade contracts into a dark core before one gold burst. |
| `codex-machinist-sound.12` | Approved repeated catch with five takes, rushing air and both moving whistles. Exclude the hum and percussion. Trade Places uses study II and Gravity Grenade uses III. |

The recovered motion builder reproduced the reviewed HTML byte for byte
(SHA-256 `469146d9100a33b79819e5562f618ebed3d83522955f3051534a29b29ae02998`).
The offline comparison passed all 240 poses. Sound XII embeds the exact
same Reedbank scene and both Snap Shut strips as Motion II. Check `acting.lua`,
`flight.lua`, `exchange.lua` and `implosion.lua` in `machinist-motion`
before counting new work. These are staged sequences. Keep the live
one-tap timing and moving targets separate from their 80 ms exposures.

Compare the listening reference at `17ca7fa`, documented in
`tools/audio/studies/snap-shut-vii/review/README.md`, with the
[trial edits](../../../spikes/snap-shut/prepare_audio.py). Reedbank
revisions 1–5 use the same 19 effects, including 517–700 ms of flight
on ranged taps only and 950–1540 ms of each catch. The owner approved
the original listening mix. Review the live mix separately.

The [listening comparison](../../../spikes/snap-shut/README.md#compare-the-sound-edits)
plays both edits through Web Audio at 48 kHz. Revised fits the full air
and whistle movement into the short throw and keeps the catch endings.
Use Previous for the earlier edits and revision 5 for the earlier player.

## Original v1 proposal · archived for comparison

![First sheet with the cabled wrist winch and spoked wheel](../../art/targets/machinist-kit-v1.png)

[Original prompt](concept-v1.md)

The following notes describe an earlier proposal based on the playable
trial at `119ccbb`. The wrist reel, cable and six-spoke wheel belong
to that version. This inventory predates recovery of the Codex sources.

### What should survive at 1×

The player learns the shape of the tool on the wrist. The same curved
brass hook closes on a shell and returns at full size on the crab. When
a wheel is spent on Grand Assembly, its six spokes should be recognisable
around the new diamond heart.

Keep the Traveller's face and grounding. Pick out the raised teal lens,
ochre jacket and short indigo split mantle. Shorten the painted hem to
keep the rear boot visible. Omit small buckles, etched lines and spare
straps. Use the existing wheel's broken brass highlight under upper-left
light. Inside the glass, draw a dark plum pool with a curved surface and
one sharp glint. Mint marks protection. The sheet proposes a costume
and tools for this trial. It leaves character customisation open.

### Provisional artist assignments

The proposed set contains **12 distinct assets**. Four need adaptation,
six need new art and two already work. Give each of the ten changes to
one artist with all its poses. Save editable Lua and matching transparent
PNG under [studies](../../art/studies). Dimensions are per cel in pixels.
Anchors are local to the cel. New sizes are first-pass proposals.

| Study | Action | Drawing and placement |
| --- | --- | --- |
| 1. `machinist/operator` | Adapt | 64 × 64, feet (32,56). Keep the 48 px profile, gait, round winch and hinged guard together. The nine outlet pixels in [operator.go](../../../internal/machinist/operator.go) must stay lit. |
| 2. `machinist-jaw` | Adapt | Mirror a 16 × 28 crescent at (8,14). Let the dark sliding shoe meet the existing overhead rail. Keep the 48 × 16 gap open around the shells. |
| 3. `machinist-impact` | Reuse | Six 40 × 40 frames at (20,20), two updates each, once on every caught shell. Leave misses quiet. |
| 4. `machinist-wheel` | Reuse | Eight 32 × 32 frames at (16,16). Keep the rim light steady as the spokes turn. Use this hub to guide the crab artist. |
| 5. `machinist-swap` | New | Place the same open flash at both ends of a successful swap for 12 updates. 40 × 56 at (20,52). Leave the figure and wheel visible. |
| 6. `machinist-shock` | New | 104 × 24 at (52,20). Spread the ground strike 48 px each way over 14 updates when the discarded wheel takes a hit. |
| 7. `machinist-pod` | Adapt | 32 × 32 at (16,24). Fit the glass and three copper petals into four lob and four opening poses. Keep the pod visible in front of boots. |
| 8. `machinist-current` | New | Mirror a 96 × 24 strip about (0,16) at the grenade. Move particles inward, leaving room for the pod. Contract with the 12-update burst. |
| 9. `machinist-crab` | Adapt | 208 × 96 at (104,88). Animate six legs, broad shell, wheel and both pincers as one machine. Show full reach on the first frame when damage lands. Eight poses of three updates each. |
| 10. `machinist-tooth` | New | 8 × 8 at (4,4). Catch light two pixels behind the wrist outlet once per positive Copper Dividend refund, even on a pair. |
| 11. `machinist-bubble` | New | 64 × 64 at (32,32) centered 24 px above the feet. Echo the guard's mint arc around the 28 px radius, keeping the face and wrist clear. |
| 12. `machinist-fracture` | New | Same placement as the bubble. Let a broken highlight outlive the shield on absorption. A shield timing out fades cleanly. |

### Assembly and review

The renderer owns cable curvature, rail span, pivot, arrow, countdowns,
radius and placement. Keep the crab behind the actor and shells. Put the
jaws behind the shells, with the contact flashes in front. Keep the
[simulation](../../../internal/sim/snap.go), [tuning](../../../internal/machinist/trial/tuning.json),
camera and controls fixed. The press, scenery, monsters and HUD stay as
in the comparison build. Review skill icons separately.

1. **Start with the cuff, guard and jaws.** Use the current impact. Compare
   Nearest and Catch both in motion. Check the socket through a jump, a
   backward throw and a guard recall. On updates 3 and 12 respectively,
   can a viewer count the caught shells with the text covered?
2. **Follow the Escape replay.** Distinguish the two swap flashes at 54
   from the wheel shock at 66. Follow the grenade burst at 102 through
   the double catch at 125. Check a blocked swap and an early detonation.
3. **Check the full kit.** Compare summoning at the boots with spending
   a distant wheel. Watch for a single refund on the pair. Compare guard,
   shield absorption and undisturbed expiry.

Compare each assembly at native size with the original illustration and
the playable baseline. Return a missed seam to its artist. Record the
owner's concept decision separately from the playable review.
