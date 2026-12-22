# Swallow Compass Traveller

**Archived on 22 December 2026.** After comparing both designs in Caelbridge,
we kept the [First Crossing Traveller](../first-crossing-motion/) and the
[Spring run](../traveller-motion/). This study preserves the alternate design.

[129-frame concept](https://github.com/Nimlos/arcane-steampunk-maple-game/tree/2eefbe1bbfd18f9782e8b22a37328dd46305b15a/docs/art/studies/swallow-compass) · [200-frame Pixelaite source](traveller.lua) · [Transparent strip](traveller.png)

## The idea

An apprentice is setting out with a rolled chart and a brass compass.
She holds the instrument still, checks her bearing and smiles. The needle
unfolds into a swallow. She clips the case to her belt and gives chase.

The study explored **expressive, illustrated pixel art**.
The first thing to catch the eye is the swept yellow cape. The second is
the space between her face and that little light. The design works if a
player can tell what she wants before anyone explains how the compass works.

## Pixel art references

| Approach | What I saw | Decision for this sprite |
| --- | --- | --- |
| Graphic silhouettes in [Hyper Light Drifter](https://www.heartmachine.com/hyper-light-drifter) | A small patch of warm colour keeps the player visible across a much cooler landscape. | Give the saffron cape a broad, forked silhouette. Keep its vermilion lining inside the folds. |
| Compact RPG characters in [Eastward](https://eastwardgame.com/media/) | A few strong shapes carry the face and costume through busy streets. | Put the brightest costume details at the temple, hand and belt. Leave the trouser legs quiet. |
| Illustrated acting in [D-Pad Studio’s account of Owlboy](https://www.gamedeveloper.com/art/using-graphics-to-express-character-and-theme-in-i-owlboy-i-) | Posture and expression can carry a silent character’s personality. | Draw two profiles. Her eyes follow the bird, her chin dips to the glass and the grin returns as she runs. |
| Mechanical animation in the [Metal Slug developer interviews](https://shmuplations.com/metalslug/) | The way a person handles equipment can make the machinery feel real. | Spend frames on a single hinge, the pressure of the hand under the case and the transfer of weight to a belt clip. |

The cloth starts with broad areas of colour, following [Pedro Medeiros on pixel clusters](https://saint11.art/pixel_art_articles/article2/).
I used [selective outlines](https://www.derekyu.com/makegames/pixelart.html)
to keep the sunlit edges of the hair and cape bright. Dark ink separates
the soles, cheek and fingers from the shapes behind them.

## Why aetherpunk

I used the interpretation of [aetherpunk as ordinary technology powered by magic](https://www.littlebrownhousepro.com/nicholas-s-casale-blogs/what-is-magipunk).
The optimistic inventors in [The Making of Kaladesh](https://magic.wizards.com/en/news/magic-story/making-kaladesh-2016-11-09)
suggested a mood of discovery. For a beginner, I wanted a familiar tool
she could carry on her first trip. The brass bowl, glass and central pivot
of a [pocket compass at Royal Museums Greenwich](https://www.rmg.co.uk/collections/objects/rmgc-object-42437)
gave me the physical details. I gave this one a hinged lid and a needle
that can leave the dial. The tiny wing in her hair and the cut of the cape
repeat the shape of the swallow.

## Concept review

The concept review paired an ImageGen illustration with a close-up
at dusk and two staged walks. The character is drawn in Lua with a local
palette. All her pixels come from this source. The soft glow around the
bird belongs to the close-up.

At 1× in [Central Station](../../scenes/expedition-station/), the larger
face and wider stride set her apart from the conductor. The first pose
is 53 pixels tall. Her larger head was the most noticeable change
beside the existing cast. At [Glasswater](../../scenes/glasswater-station/)
the sprite faces left. A pale leading edge and deep teal underside keep
the needle visible against moving water.

## View the animation

Run `make -s gallery > /tmp/arcane-gallery.html` at the repository root.
Open the file in a browser and choose **Traveller** under **Studies / Swallow
compass**. Start with **Bearing** to watch the needle unfold or **Follow**
to see one running stride. Select **1× pixels** to check the silhouette
at game size.

## Playback

The strip holds 200 right-facing 64 × 64 cells, left to right. The anchor
is (32, 56). Row 55 is the last grounded row. Frame numbers are one-based
and pixel positions are zero-based. The host supplies horizontal motion.

| Tag | Frames | Duration | Movement |
| --- | --- | --- | --- |
| `Bearing` | 1–72 | 4,320 ms | Stand still. Loop or go to `Depart`. The needle touches the glass on frame 25 and unfolds again from frame 49. |
| `Depart` | 73–89 | 801 ms | Close the lid, clip the case to the belt, compress and push off. Enter `Follow` at +39 px. |
| `Follow` | 90–105 | 533 ms | Advance 5 px per frame, 80 px per stride. Loop a whole stride or go to `Arrive` on the next plant. |
| `Arrive` | 106–129 | 1,122 ms | Brake, settle, unclip the case and open it. Return to `Bearing` at +41 px from the start of this tag. |

Apply these cumulative horizontal offsets within each transition. Negate
them when facing left.

* `Depart` starts with eight zeros, then 1, 2, 5, 9, 14, 19, 24, 29, 34.
* `Arrive` starts at 0, 5, 10, 15, 20, 25, 29, 33, 36, 38, 40, then stays
  at 41 for its final thirteen frames.

The concept review used three strides for the 320 px journey in the
close-up and station scenes. The lake scene used two strides for the
240 px route along the bank. During each full stride the supporting toe stays
fixed for five frames and both boots clear the floor for three.

## In-game trial

Frames 1–129 retain the concept’s pixels and timing. The trial added 71
frames for dialogue, jumping, combat and recoil. The Traveller clips the
case to her belt while listening or in motion.
The swallow waits over her cape during conversation so the conductor's
face stays clear. It dives back into the dial as she winds up the uppercut
and flies out again as she lowers her fist.

| Tag | Frames | Duration | Movement |
| --- | --- | --- | --- |
| `Listen` | 130 | 100 ms | Hold while talking. |
| `Jump` | 131–136 | 350 ms | Reach for the bird as the back foot tucks up. |
| `Fall` | 137–141 | 333 ms | Extend the front leg. Hold the last pose on a long drop. |
| `Land` | 142–146 | 550 ms | Plant both feet. The last 300 ms hold is for review. |
| `BasicAttack` | 147–158 | 500 ms | Open-palm strike on pose 5 at 150 ms. |
| `Hurt` | 159–168 | 500 ms | Recoil from a hit on the right. |
| `HeavyStrike` | 169–184 | 800 ms | Uppercut on pose 7 at 300 ms. |
| `PalmWave` | 185–200 | 750 ms | Release the wave on pose 8 at 300 ms. |

The game supplies the jump arc, knockback and contact effects. The new
action tags match the per-pose timings of [First Crossing](../first-crossing-motion/).
The last toe of the rear boot holds x24 through the palm strikes. In the
uppercut, the front toe stays at x49 while the rear foot lifts.

### What the playtest showed

The comparison used nine clips from the [Caelbridge expedition](https://github.com/Nimlos/arcane-steampunk-maple-game/tree/04efc2b15ca0ca5b096fc4c7a6b4809376517a08)
at 640 × 360. Both versions received the same inputs on the same ticks.
The trial changed the player drawing at the existing foot anchor. The
game supplied the camera, movement, timing, contact and effects.

The run advanced one frame per five pixels. Movement began immediately,
so the trial used the push-off from `Depart` and the stationary end of
`Arrive`. It held `Listen` during conversations and while standing within
reach of a speaker. Both designs shared the same jump arc and attack
timing. Live actions could interrupt the clips listed above.

- At Central Station, the compass obscured the conductor’s face at close
  range. Keeping it on the belt and moving the swallow above the cape
  left both faces visible.
- The saffron cape stood out against open water at Reedbank. The swallow
  was harder to follow against the ferry’s bright trim.
- The open palm passed above the smallest Dewclaws even when a hit
  registered.

## Reproduce the review sheets

Run from the study worktree root with the main checkout's environment.
The motion sheets show the transitions in place. Use the offsets above
to check those contacts against a moving floor.

```sh
main="$(git rev-parse --path-format=absolute --git-common-dir)/.."
export PIXELAITE_PX="$main/tools/pixelaite/px/px.lua"
study=docs/art/studies/swallow-compass/traveller.lua
out="$(mktemp -d)"
art_study() { "$main/.venv/bin/python" "$main/tools/art/art.py" --root "$PWD" "$@"; }
art_study study "$study"
for tag in Bearing Depart Arrive Listen Jump Fall Land BasicAttack Hurt HeavyStrike PalmWave; do
  art_study motion "$study" "$tag" --floor 56 --out "$out/$tag.png"
done
art_study motion "$study" Follow --floor 56 --travel 5 --out "$out/Follow.png"
fx=docs/art/studies/first-crossing-motion
art_study motion "$study" BasicAttack --overlay "$fx/traveller.lua" Impact --start 5 --out "$out/Impact.png"
art_study motion "$study" HeavyStrike --overlay "$fx/heavy-aether.lua" Charge --offset -16 -16 --out "$out/Charge.png"
art_study motion "$study" HeavyStrike --overlay "$fx/heavy-aether.lua" Burst --offset -16 -16 --start 7 --out "$out/Burst.png"
art_study motion "$study" PalmWave --overlay "$fx/palm-wave.lua" PalmWave --offset -24 -16 --out "$out/Wave.png"
art_study lint
```
