# Basic melee attack

Study for card #50. Start with `storyboard.png`: 640×360, native-size poses,
hit on the upper row and miss on the lower row. The same violet field coat,
auburn hair, linen opening, dark trousers, leather boots and brass-guarded
iron sword identify the starting melee job throughout. This is a proposed
job silhouette, not a new approved production outfit.

## Deliverables and playback

| Source | Render | Layout |
|---|---|---|
| `storyboard.lua` | `storyboard.png` | One 640×360 comparison sheet, five poses per row |
| `hit.lua` | `hit.png` | Six 640×360 frames, left to right; PNG is 3840×360 |
| `miss.lua` | `miss.png` | Six 640×360 frames, left to right; PNG is 3840×360 |

View the PNGs at 100%, without fit-to-window downscaling. In either strip,
frame N occupies x = (N−1)×640 through N×640−1, y = 0 through 359.
Each source is self-contained, returns a Pixelaite sprite and loads only the
master palette. Frames composite in layer creation order. The full viewports
use a fixed camera and ground at y=253; the player anchor is (284,252).
Editorial labels occupy separate top and bottom strips.

### Proposed timing

| Frame | Pose | Hit | Miss | Purpose |
|---|---|---:|---:|---|
| 1 | Idle | 500 ms | 500 ms | Review hold before input; excluded from attack duration |
| 2 | Anticipation | 100 ms | 100 ms | Weight drops 2 px; sword draws back above the shoulder |
| 3 | Swing | 50 ms | 50 ms | Short overhead arc and a clear upper-right blade position |
| 4 | Contact / empty extension | 90 ms | 40 ms | Hit adds a proposed 50 ms contact hold to the same 40 ms extension |
| 5 | Recovery | 160 ms | 160 ms | Blade lowers safely; weight comes back toward the hips |
| 6 | Ready | 500 ms | 500 ms | Exact return to the idle scene; review hold only |

Attack durations are **400 ms hit / 350 ms miss**, from anticipation through
recovery. Complete review sequences last 1400 ms and 1350 ms. Durations are
encoded with `s:duration`; PNG strips themselves are static and do not play
the timing. These are animation proposals, not combat balance values.

The hit target is centered at x=336 before impact. Its upper housing recoils
3 px at contact and recovery while the base stays planted. The miss target
is centered at x=354 throughout: 18 px farther away. The extended blade ends
at x=331 and the miss target begins at x=342, leaving 10 clear pixels.
Player pose geometry and weapon rotation are identical between the sequences.
Only a hit produces the compact brass/cream spark, target recoil and extra hold.

## Reproduce and lint

Run these from the workspace root, substituting the exact supplied art runner
invocation for `<art>`:

```text
<art> study docs/art/studies/basic-melee-attack/storyboard.lua
<art> study docs/art/studies/basic-melee-attack/hit.lua
<art> study docs/art/studies/basic-melee-attack/miss.lua
<art> lint
```

Final result: `art lint passed (4 assets, 7 studies)`. This includes the
workspace's existing assets and concept studies. Study lint verifies source/PNG
agreement and identical renders under two different random seeds. An additional
PNG color check found **zero off-palette colors** in all three delivered renders.
Dimensions checked: 640×360, 3840×360, 3840×360 respectively.

## Drawing review

Iteration 1, `storyboard.png`, reviewed at 1× against the golden body, coat
and sword, plus the orange marsh and golem gameplay-scale concepts:

- Anticipation blade reaches the panel boundary at (140, 101) and (140, 241).
  Move the vignette actor anchor three pixels right; preserve all pose geometry.
- Recovery tip crosses the floor around (568, 160) and (568, 300).
  Lift the recovery wrist and reduce its downward angle so the whole blade
  stays above the walkable top.
- The 1 px outline, compact shade clusters, violet/brass costume and
  top-left lighting fit the golden examples. The head is closer to the
  guide's quarter-height proportion than the larger draft golden head.
- The small contact burst leaves the grip and body visible. Miss shows the
  same extension without a burst; its target remains upright.

Iteration 2 and final full-viewport review at 1×:

- Anticipation now has a clear panel inset at approximately (143,101).
  Recovery ends near (578,151), above the top-row floor at y=156; the lower
  row repeats the same correction. No sword is cut off or buried in the floor.
- The full hit frames show the same anatomy through anticipation, swing,
  contact, recovery and ready. Near shoulder, elbow, wrist and hilt stay
  connected. Knuckles overlay the leather grip, behind the brass guard.
- At gameplay contact, the small spark around (326,227) meets the target's
  left housing. Recoil reads against its stationary pedestal. At the same
  location in the miss, the blade has a clear air gap and no burst.
- Golden body/coat/sword comparison: 1 px dark outline, auburn/skin ramps,
  violet coat highlights on the upper-left shoulder, substantial dark boots,
  brass guard and light iron edge remain consistent. No noisy surface dither
  or shading wrapped around the body. The few separated pixels are deliberate
  glints or contact chips. Weapon diagonals use continuous pixel steps.
- The approved ferry's visible purple-liquid plumbing informs the pump's
  reservoir at (131,159) through (155,219): a curved meniscus, left glass
  glint, metal collars and a connected copper outlet. The practice target
  repeats this at a smaller scale. The marsh and golem scenes establish the
  side elevation, quiet distant shapes and small player scale.
- PNG comparison confirms identical player-region pixels between hit and
  miss for all six frames, and identical gameplay scene pixels for idle and
  ready in both sequences. Idle hair-to-sole height is 48 px; the crouch
  lowers the head without shrinking the head or torso.
- Remaining limitation: this is a key-pose storyboard. The proposed timing
  and satisfaction of the strike still need an animated/gameplay review;
  there are no in-between drawings, camera shake or sound cues in this study.

## Acceptance evidence

| Criterion | Evidence |
|---|---|
| 640×360, roughly 48 px adventurer | Overview is 640×360; each strip frame is 640×360; idle silhouette is 48 px |
| Approved aetherpunk direction | Side elevation, master palette, brass/copper fittings, visible purple liquid mana, top-left light |
| Consistent appearance | Shared drawing geometry; fixed hair, coat, boots, sword and palette; matched hit/miss player pixels |
| Weapon movement, grip and body | Five distinct key poses; connected shoulder/elbow/wrist; hand over hilt; clear plant and weight shift |
| Hit versus miss | Controlled 18 px spacing difference; hit spark, 3 px housing recoil and 50 ms extra hold; miss has clear air |
| Frame timings | Six-frame timing table and matching Lua durations; 400/350 ms attack totals |
| Reproducible sources and PNGs | Three self-contained Lua/PNG pairs listed above; no randomness or external file reads |
| Deterministic lint | Whole-workspace lint passes; fresh renders match saved PNGs under both lint seeds |

## Scope and assumptions

The supplied workspace includes the #50 card, style guide, job appearance
decision and golden references. It does not include #44's full attack brief
or carried owner feedback. The baseline proposed here is one grounded,
one-handed sword cut, without a projectile or a large magical attack effect.
The practice target has brass fittings and a clear reservoir of dark-purple
liquid mana; its foot remains planted as its upper housing recoils.

No game integration, production assets, combat balancing or art-lock changes.
