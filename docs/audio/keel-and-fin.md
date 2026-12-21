# Keel & Fin · Approved main theme

On 21 December 2026 the owner approved the 2:12 performance of *Keel & Fin*
as the main theme for Arcane Steampunk. The reference is the centre mix
of `main-theme.3` on the [private review desk](../production/art-previews.md).
The [music guide](music-guide.md#main-theme) describes how to develop
its two melodies and its brass and current sound.

## What stays fixed

Keep the approved arrangement, balance and ending intact. The score has
64 bars of 4/4 at 120 BPM. The first downbeat comes at 0.25 seconds.
Two horns, trumpet, tenor trombone and tuba play over a synthesised pulse,
bass and sustained harmony. There is no percussion part.

Treat any new mix, loop or regional arrangement as a separate version.
See the [audio guidelines](README.md) for individual area decisions.
The browser’s repeat control replays the whole performance, including
the final release. In-game playback remains open.

## Identifying the performance

The owner heard the two synchronised listening copies in a self-contained
player. The stereo master is the unity sum of the two lossless parts
starting at sample frame zero. All three WAVs have 5,821,200 frames of
16-bit PCM at 44,100 Hz. The master measures −19.16 LUFS integrated and
approximately −3.36 dBTP at fourfold oversampling.

| Reference | SHA-256 |
|---|---|
| Reviewed player | `06dedc00370503d67b35f66e32798236e03ab05a0ff2948849a8fdcba64ace5d` |
| Keel-and-Fin.wav | `db1fe9c9b77f604df083aea173ad0684911cb5c69c18cad9a421dac0111ecb42` |
| brass.wav | `8e411f2195ae8a428d73cf31d807176b109f6917e65f44eed02bb4b5f3e053b3` |
| current.wav | `b69eba8f89a8ae12c8d1bc2b135403d775d200595d1d8a5a0dc7a6d99e453b51` |

The local `first-sound-study` branch preserves the editable score,
recording manifest and renderer in `spikes/02-main-theme/keel-and-fin` at revision
`0c2e004f57887bf92a228c87a98c2ac975c73960`. That revision captures
the inputs used for the export after the preview was made. Compare the
hashes above when checking a rebuild. A change to the player alone can
change its digest without changing the three WAVs.
