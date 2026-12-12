# Basic melee attack — revision 4

[storyboard.png](storyboard.png) is the 640×360 overview.
[attack.lua](attack.lua) renders [attack.png](attack.png): fourteen 640×360 frames,
hit 1–7 then miss 8–14, left to right (8960×360 total). Review at 100%.
Existing hit.lua/hit.png and miss.lua/miss.png are retained previous-round studies,
superseded by this combined strip. No deletions.

## Previous revision and visual review

Owner feedback was only “try again”; no specific correction or full #44 brief
was supplied. This study proposes a grounded one-handed sword cut.

Compared golden body, coat and sword PNGs and the orange-marsh scene at 1×.
The previous contact read like a thrust and recovery resembled idle.
Raised the anticipation wrist from (277,217) to (278,208), lifted the swing,
angled contact downward and shifted contact body weight 3 px farther forward.
Added a distinct low follow-through before recovery. Both outcomes reuse
one actor, sword, target and landscape function in attack.lua.

First render: the farther target overhung the overview panel near (623,270).
Widened panels from 112 to 118 px. Final overview and all fourteen action crops
reviewed at native scale: continuous blade silhouettes, visible hands, connected
shoulder/elbow/wrist and planted boots; no floor penetration.
Auburn hair, violet field coat, linen opening and brass guard remain consistent.
One-pixel outlines, compact top-left highlights and continuous diagonals match
the golden examples. No dither or pillow shading.

Contact spark: (328,232), against the target housing. Housing recoil is 3 px
at contact, 5 px in follow-through; base remains planted. The miss target is
18 px farther away and stays upright. Its left edge is x=342 while the blade
ends near x=333, leaving visible air. Miss has no spark or added hold.

## Proposed timing

| Local frame | Pose | Hit | Miss |
|---|---|---:|---:|
| 1 | Idle review hold | 500 ms | 500 ms |
| 2 | Anticipation | 100 ms | 100 ms |
| 3 | Swing | 40 ms | 40 ms |
| 4 | Contact / empty extension | 80 ms | 30 ms |
| 5 | Follow-through | 60 ms | 60 ms |
| 6 | Recovery | 120 ms | 120 ms |
| 7 | Ready review hold | 500 ms | 500 ms |

Attack totals: 400 ms hit / 350 ms miss, excluding idle and ready holds.
Hit adds 50 ms at contact. Lua encodes durations and outcome tags; PNGs are static.
Impact satisfaction and timing still need playback/gameplay validation.

## Reproduction

Use the exact supplied art runner as <art>:

    <art> study docs/art/studies/basic-melee-attack/storyboard.lua
    <art> study docs/art/studies/basic-melee-attack/attack.lua
    <art> lint

Final result: art lint passed (4 assets, 8 studies).
Fresh renders match their Lua sources under deterministic whole-workspace lint.

## Acceptance evidence

| Criterion | Evidence |
|---|---|
| 640×360 / roughly 48 px | Overview 640×360; each strip frame 640×360; idle hair-to-sole extent 48 px |
| Aetherpunk direction | Side elevation, master palette, brass fittings, glass reservoir with dark-purple liquid and meniscus, top-left light |
| Consistent appearance | Shared actor and sword functions for all fourteen frames; fixed costume and head geometry |
| Weapon, grip, body | High wind-up, overhead swing, downward contact, low follow-through, recovery; hand over grip, weight over front boot |
| Hit / miss distinction | Same player motion; 18 px target-spacing change; hit-only spark, recoil and 50 ms hold |
| Timing | Table above and matching Lua durations |
| Sources / PNGs | storyboard.lua + storyboard.png; attack.lua + attack.png |
| Deterministic lint | Whole-workspace lint passes: 4 assets, 8 studies |

Study only. No game integration, production assets, balancing or art-lock edits.

## Round 4 critique before edits

At 1×, overview panel 5 (512–629,70–168) omits recovery; it shows
follow-through instead. Replace that panel with pose 6 in both outcomes.
The wind-up blade around (258,201) in the full viewport lights its lower
edge because the highlight rotates with the weapon. Choose the bright
edge using the rotated blade normal and the fixed top-left light.
The carried checks.md failure concerns fetching Git objects, not art lint;
this disposable art task cannot resolve that launcher-side failure.

## Round 4 result

Rendered storyboard.lua and attack.lua with the supplied runner and inspected
the overview plus all fourteen action poses as unscaled crops of attack.png.
The overview now includes the five requested stages: idle, anticipation, swing,
contact and recovery. Follow-through and ready remain in the full strip.
Recovery uses pose 6 at 120 ms with the target returned upright. The wind-up
blade highlight now follows the top-left world light rather than its local edge.
Shared head, coat, hand and boot geometry remains consistent; the contact spark
touches the brass housing and the miss leaves visible air. No new visual rule
violations found in this pass. Timing remains proposed, not playback-validated.

Executed successfully: `<art> study docs/art/studies/basic-melee-attack/storyboard.lua`,
`<art> study docs/art/studies/basic-melee-attack/attack.lua`, and `<art> lint`,
where `<art>` is the exact runner supplied for this workspace.
Final deterministic result: **art lint passed (4 assets, 8 studies)**.
The external fetch failure remains unverified; no Git operations were performed.
