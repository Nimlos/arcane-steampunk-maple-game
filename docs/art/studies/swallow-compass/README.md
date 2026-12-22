# The Traveller and the swallow compass

**Character direction study** · [Pixelaite source](traveller.lua) · [Transparent strip](traveller.png)

An apprentice is setting out with a rolled chart and a brass compass.
She holds the instrument still, checks her bearing and smiles. The needle
unfolds into a swallow. She clips the case to her belt and gives chase.

I would build this Traveller around **expressive, illustrated pixel art**.
The first thing to catch the eye is the swept yellow cape. The second is
the space between her face and that little light. The design works if a
player can tell what she wants before anyone explains how the compass works.

## What I took from the pixel art research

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

## Reading the study

The private preview includes the initial ImageGen illustration, a close-up
at dusk and the same sprite in two animated game scenes. I drew the sprite
directly in Lua with a study-local palette. Its pixels come entirely from
the source here. The soft glow around the bird belongs to the close-up.

At 1× in [Central Station](../../scenes/expedition-station/), the larger
face and wider stride set her apart from the conductor. The first pose
is 53 pixels tall. The difference in head size is the biggest change to
judge alongside the existing cast. At [Glasswater](../../scenes/glasswater-station/)
the sprite faces left. A pale leading edge and deep teal underside keep
the needle visible against moving water.

This proposal leaves the current player, equipment anchors, game palette
and art lock unchanged.

## Playback

The strip holds 129 right-facing 64 × 64 cells, left to right. The anchor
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

The close-up and station use three strides for a 320 px journey. The
lake uses two strides to stay on the 240 px route between the rock and
the tank end of the bank. During each full stride the supporting toe stays
fixed for five frames and both boots clear the floor for three.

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
for tag in Bearing Depart Arrive; do
  art_study motion "$study" "$tag" --floor 56 --out "$out/$tag.png"
done
art_study motion "$study" Follow --floor 56 --travel 5 --out "$out/Follow.png"
art_study lint
```
