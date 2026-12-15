# Dewclaw · B3

Owner’s preferred design from the [concept trial](../../targets/README.md).

Original Lua study of a small left-facing freshwater contact monster. Deliverables:
[source](dewclaw.lua) and [native strip](dewclaw.png). No game integration.

28 transparent native 64×64 frames, laid left to right in a 1792×64 RGBA PNG.
Root anchor (32,56); final occupied sole row y55. Idle bounds x6–51,
y25–55 (top row y27 on pose 7): 29–31 pixels tall including the fine curl,
beside the approved 48-pixel First Crossing traveller. The low body is unchanged.
One actor layer; no scenery, player, text, attack or effects overlay.
Only the master palette is used. Shared `arcane.curves` constructs the liquid
contour; all creature geometry is original Lua, without tracing or resampling.

## Playback

Ranges are one-based. Durations are encoded in Lua for offline gallery playback.

| Tag | Frames | Pose durations (ms) | Total | Host travel |
| --- | --- | --- | --- | --- |
| Idle | 1–8 | 150 each | 1200 ms | None; loop |
| Walk | 9–16 | 65 each | 520 ms | −2 horizontal pixels per pose, −16 per loop |
| Hurt | 17–22 | 50, 70, 90, 90, 100, 150 | 550 ms | None; play once, then Idle |
| Defeat | 23–28 | 60, 80, 100, 140, 200, 600 | 1180 ms | None; play once and hold final pose |

Idle breathes upward one pixel without moving feet. The droplet tip sways
independently, and the antenna lifts during the inhalation. Walk uses two
alternating leg tripods. Local stance toes advance +2 pixels per pose,
cancelling the host's −2 travel. Poses 1–4 retain world-relative support
x20,30,40; poses 5–8 retain x12,22,32. Swing toes clear the floor by
1–4 pixels. The 8→1 boundary transfers support eight pixels farther left,
continuing the same cadence. The host supplies translation; none is baked in.

Hurt starts on receipt of a player hit from the left: the eyes shut, shell
recoils two pixels right against fixed feet, and the liquid squashes and
lags. Pose 2 briefly braces the lowered pincer on y55. Recovery begins on
pose 4; pose 6 is pixel-identical to Idle pose 1. No impact overlay is needed.
Defeat closes the eyes, lowers the body three pixels, spreads the legs,
rests the claw on the floor, then settles the liquid into its cup. It does
not return to idle or loop. Additional gameplay knockback is outside this study.

## Visual review

Compared the [approved sheet](../../targets/dewclaw-v1.png), actual rendered frames at 1×,
First Crossing traveller and Lantern Moth PNGs, and golden body/coat PNGs.
This revision addresses the carried finding that the previous rounded-base drop
still had a squared, fin-like hook. Compared directly with the previous native
strip, the curl is two pixels taller, its neck is narrower, and a larger open
return separates the tip from the rising belly. Its lit arc follows the curve.
The rounded base, compact glint, claw, eyes, shell and gait are preserved.

- The large open pincer remains a separate leftmost silhouette. Its mouth
  was widened after the first native-size review; stepped teeth replace the
  concept's many fine serrations.
- Two black, highlighted eyes on warm stalks retain the curious expression.
  Hurt and Defeat shorten the stalks and close the eyes.
- A warm crescent cups a purple liquid drop with a recurved tip, broad violet
  underside reflection and small pale glint. The tip trails during scuttling;
  the base remains attached. Two broad shell facets and a small pale chip
  replace the concept's mottling. Locked copper/gold colours are more muted
  than the painted target's orange-red shell; the liquid uses the violet ramp.

At 1× the crab is low and broad with planted, quick movement, contrasting
the Lantern Moth's turquoise wings and airborne rhythm. Outline weight and
warm highlights match the traveller; the purple drop shares its violet family.
No machinery was added to the wild animal.

Checked every tag with motion sheets at 1×. Walk poses 4–5 were also checked
at 4×: near and far legs cross below the belly while the supporting tripod
stays planted. Idle 8→1 holds the silhouette; Walk 8→1 continues the transfer.
Defeat pose 4 initially put the claw one pixel below the floor; raising its
settled drawing corrected this. Final Defeat poses 5–6 were checked at 4×:
the claw and splayed feet rest at y55 and the purple puddle stays in the cup.
Final Hurt pose 6 was compared byte-for-byte with Idle pose 1 and matches.

## Verification

Using the supplied factory `<art>` command:

```text
<art> study docs/art/studies/dewclaw-concept/dewclaw.lua
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Idle --floor 56 --scale 1 --out .tmp/Idle-final.png
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Walk --floor 56 --travel -2 --scale 1 --out .tmp/Walk-final.png
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Hurt --floor 56 --scale 1 --out .tmp/Hurt-final.png
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Defeat --floor 56 --scale 1 --out .tmp/Defeat-final.png
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Walk --floor 56 --travel -2 --scale 4 --out .tmp/Walk4.png
<art> motion docs/art/studies/dewclaw-concept/dewclaw.lua Hurt --floor 56 --scale 4 --out .tmp/Hurt4.png
<art> lint
```

All final motion floor checks pass. Lint passes: 4 assets, 22 studies.
Scratch comparison sheets are review-only. Gallery playback is left to the
factory gate as requested. Flat-ground constant-speed motion is the scope;
slopes, turning and acceleration are not studied.

## Carried finding: liquid silhouette

Revised only the liquid contour and its upper reflections in the shared drawing
function. At Idle pose 1 the belly spans roughly x33–46, y35–44; the
curl reaches y26 and turns left around a widened transparent return. A compact
pale glint on the upper-left belly separates it from the warm shell.
The violet underside reflection curves back into the mass. These preserve
the target’s rounded base, curling tip and liquid sheen; painted swirls and
fine highlights remain simplified to a few native pixel clusters.

Reviewed all four revised tags at 1×, with Walk and Hurt enlarged at 4×. Walk poses
3–4 retain the curved neck and open return at maximum rightward sway; poses 4–5 keep the rounded
base inside the crescent through the support change. Idle 8→1 is seamless.
Hurt pose 2 compresses the liquid above the braced claw; pose 6 matches
Idle pose 1 byte-for-byte. Defeat poses 5–6 hold the shortened droplet
inside the cup with no pixels below y55. The final two poses match.
All 28 native frames remain transparent 64×64, facing left, anchored at
(32,56). Host travel, durations, contacts and recovery are unchanged.
The taller curl gives a 29–31 px silhouette beside the 48 px traveller;
the two-pixel extension is confined to the liquid tip. The target's painted
swirls remain simplified, and the locked violet ramp is less saturated.
Pixel comparison confirms every pixel from y46 downward is unchanged from
the previous study. All 28 frame bounds end at y55; Hurt recovery and Defeat's
final hold are byte-identical to their respective target poses.
No separate effect overlay, scenery or attack was added.
