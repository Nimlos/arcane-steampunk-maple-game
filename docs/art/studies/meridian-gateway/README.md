# Arrival at the Meridian Gateway

Candidate visual target, not a production asset or final traveller identity.
[arrival.lua](arrival.lua) produces [arrival.png](arrival.png), a 1920×360 strip
containing three 640×360 static views. No labels are drawn inside the artwork.

| Tag | Frame / strip x | Duration |
|---|---|---|
| Morning | 1 / 0–639 | 1600 ms |
| Sunset | 2 / 640–1279 | 1600 ms |
| Night | 3 / 1280–1919 | 1600 ms |

Each tag contains one held frame. Select tags separately at 1× in the factory
gallery; there is no animation or runtime lighting. All three views reuse
`scene` and `people`. Camera, architecture, clothes, poses and props stay fixed;
palette substitutions, illuminated windows, lamp beam and shadow lengths vary.

## Visual review

Inspected each view separately at native 640×360, then each in greyscale.
Compared the golden body and coat PNGs and the orange-marsh landing reference
at 1×. Kept their one-pixel outline, directional clusters and sparse brass trim.
The approved study exception uses longer limbs and a smaller head, with a
single eye pixel. The Beginner occupies y234–281 inclusive: exactly 48 px.
The shared skeleton and art lock are untouched. Equipment follows the vision's
job-silhouette principle: expedition cloth, officer uniform, mechanic apron.

| Light | First attention at 1× | Lost / competing edges | Correction and final reading |
|---|---|---|---|
| Morning | Dark train doorway, then the traveller's light chest and stride | Large doorway competes with the small player; far mountain merges into the haze | Quiet backdrop around x184–222 preserves profile and both hands; softer short contact shadows keep the boots distinct. Door remains a strong secondary mass. |
| Sunset | Traveller against warm concourse, with amber roof and platform edges | Brass rails approach the platform lip's value | Rail is confined to x385–501 at y257; route stays continuous at y282. Shadows extend farther right. The low aether fitting remains a small cool accent. |
| Night | Overhead lamp pool and highlighted traveller | Mechanic's daylight skin and sleeves competed in round 1; dark trouser interiors recede | Round 2 dims the mechanic's skin, sleeves, apron and hair with master-palette ambient colours. Traveller retains the strongest figure highlights; mechanic's rolled sleeve, broad apron and bent elbow remain readable in colour and greyscale. Window groups remain a secondary attraction. |

Role and contact checks, also visible without colour:

- Beginner near the left third: bare head, right-facing nose at x214,
  shoulder-lifted cape, two empty hands at x194 and x216, open stride.
  Door ends at x179, clear of the legs. Lead sole x210–221 rests at y281;
  trailing toe x188–190 touches y281 while the heel lifts.
- Officer at x321–342: left-facing peaked cap, compact upright torso, straight
  hem at y267 and ledger held against the right ribs. No competing rail behind
  the ledger. Posture and cap survive greyscale.
- Mechanic at x542–579: rolled sleeve, wide leather apron, braced legs and
  arm bent down at the elbow then back up to the valve. Background remains
  visible inside the bend. Wheel centre (579,248) is clear of the head ending
  at x563. Sleeve and apron separate in greyscale.
- Route: uninterrupted two-pixel lip at y282–283, dark face below. Rivets,
  seams, grille panels and wear remain beneath the lip. Rear viaduct and brass
  rail have visibly separate baselines. No steam or particles cross figures.

First-pass fixes: trailing toe gained its contact pixel at (189,281); night
train highlights were reduced; skyline windows were grouped; roof gussets,
carriage panel seams and a transit seal added controlled industrial detail.
All three views were re-rendered and checked after these edits. Warm night
window colours were then corrected and the final night colour/greyscale views
rechecked. No random generation, gradients, antialiasing or dithering.

Recommend **Morning** as the general visual target: clearest route, roles and
distance, with Sunset as the atmospheric companion. Main trade-off: the master
palette gives morning an ivory/steel cast and keeps distance graphic rather
than richly naturalistic. Night provides stronger staging but loses cloth
interior detail. This is a restrained candidate, not final character approval.

## Reproduction and verification

Round 3 resolves the roof-lamp finding. The shared fixture now hangs from a
bolted roof mount at (185–193,93–95), with a visible stem down to the shade at
y110–118 and diffuser at y119–121. The diffuser is above the carriage roof
(y135), separated by open background, rather than beside the door. Night's
warm beam starts directly beneath it at y122 and widens to x166–228 at y279.
The existing upper-left hair, shoulder and leading-boot highlights agree with
this source; the round 2 mechanic treatment is retained.

Rechecked all three views separately at native 640×360 in colour and greyscale,
and compared the golden body and coat at 1×. Morning and Sunset retain the
attention and role cues in the table above. At Night the taller warm pool
stages the traveller first among the figures; the small diffuser is a secondary
highlight. The lamp's silhouette and roof attachment now read independently
of the train. Officer cap/ledger, mechanic apron/open elbow, traveller profile,
separated hands and planted boot remain legible. The continuous platform lip
is unchanged. The beam is deliberately a flat palette cluster; its hard edge
is the main atmospheric trade-off. Morning remains the recommendation.

Round 3 differences from the carried PNG are confined to x174–204,y93–179 in
Morning and Sunset, and x174–228,y93–277 in Night (inclusive bounds). Pixel
comparisons confirm unchanged doorway, feet, rail joints, skyline, officer
and mechanic in every pass. The fixture moves identically in all three views;
camera and all other scene geometry remain locked. Tags and 1600 ms durations
are unchanged. Full lint and matching deterministic output were rechecked.
Gallery playback/checker execution remain assigned to the factory gate:
`gallery_check.py --help` confirms it launches headless Chromium, which this
workspace's no-browser/no-gallery instruction excludes.

Round 2 addresses the carried night-focus finding with a local palette map in
`people`, enabled only when drawing the night mechanic. Skin uses leather ramp
tones, sleeves use iron/iron_d, and the apron shifts down the leather ramp.
Outline and geometry remain unchanged. Compared final Morning, Sunset and Night
separately at native 640×360 in colour and greyscale, alongside the golden body
and coat at 1×. The traveller's right profile, separated empty hands and planted
lead boot remain clear; officer cap/ledger and mechanic elbow/apron identify the
other roles. The subdued apron loses some interior detail at night, while the
sleeve still separates from it. Morning remains the recommended general target.

Pixel difference against the carried PNG is confined to Night x548–578,
y238–265 inclusive. Morning and Sunset are byte-identical in decoded pixels;
doorway, feet, railing joints, skyline and silhouette outlines are unchanged.
All three views retain a continuous two-pixel platform lip. Re-render and full
lint passed again in round 2 (4 assets, 9 studies).

In this disposable workspace, `<art>` means the exact launcher-supplied Python
art command with its workspace `--root`. Executed:

```text
<art> study docs/art/studies/meridian-gateway/arrival.lua
<art> lint
```

From a normal game checkout, equivalent reproduction is:

```sh
.venv/bin/python tools/art/art.py study docs/art/studies/meridian-gateway/arrival.lua
.venv/bin/python tools/art/art.py lint
```

Result: **art lint passed (4 assets, 9 studies)**, including deterministic render
and PNG matching checks. Pixel checks confirm 1920×360 output, one continuous
lip colour across all 640 pixels in every frame, and outline-coloured lead sole
and rear toe directly above the lip. Shared drawing functions preserve door,
feet, railing joints and skyline coordinates; native-size views were compared.

Gallery playback and `gallery_check.py` verification are **deferred to the
factory gate**, per the instruction not to open a browser or gallery in this
workspace. The checker help was inspected, but no browser check was executed.
The factory should play Morning, Sunset and Night separately at 1×. These
checks are not claimed as passed here.

Local `docs/studio-direction.md` and issue #59/#63 materials were not supplied.
This proposal follows the supplied card and local style/vision references,
using the expressly provisional traveller; it does not select a final identity.
