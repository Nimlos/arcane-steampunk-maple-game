# Game audio

[Play the first fight](../production/caelbridge-expedition/playtest.md#hear-the-first-fight)
with `make reedbank`. The usual `make game` entry reaches the same fight by
ferry. All playback files are embedded in the game. No review server, asset
directory or special build tag is needed.

## What plays

| Event | Sound |
| --- | --- |
| Walking, running, jumping or landing | The Traveller’s boots and cape, with grass on Reedbank and in the orchard. The pump also has a brass bridge. |
| Swing | A short sleeve movement, even on a miss. |
| Nearby Dewclaw moving | Occasional claw contacts follow the nearest patrol’s feet within 240 pixels. |
| Confirmed hit | A short recoil from the shell. A tough target has a heavier set of takes. |
| Defeat | The shell settles with a longer breath. A sweep can keep one quieter surviving reaction alongside the fall. |
| Damage to the Traveller | The jacket takes priority for the first 45 ms. A returning hit can still read through the tail. |
| Central Station | The platform, ledger, lift, steam and train follow their scene cues when station sound is enabled. |
| Reedbank Trail | *Where the Reeds Rise* fades up over 45 ticks and loops every 120 seconds. Combat keeps the music running. |

The Dewclaw sounds belong to that species. Other creatures keep their own
visual reactions. Movement and player damage work across the whole route.
The game reads events after simulation advances. A held pose during a menu
or conversation cannot repeat an impact. Sound choices never change combat
or simulation randomness.

## Playback

The [game audio owner](../../cmd/game/game_sound.go) opens one 44.1 kHz
Ebitengine context. The station synthesizes at 24 kHz. At startup the game
converts those clips and the 48 kHz movement recordings once. The
[effects mixer](../../cmd/game/field_mix.go) keeps one voice and one short
interrupted tail per gesture. The 44.1 kHz music decodes as a stereo stream.

Trip settings start with music at 70% and sound effects at 80%, under a 90%
master. The music trim gives a music-to-effects gain ratio of 0.48 at these
levels. A zero slider keeps time silently. Pausing freezes playback. Leaving
Reedbank pauses the loop and returning fades it back in at the saved position.
The pump uses its applied master and effects sliders. `ARCANE_NO_AUDIO=1`
and release screenshots skip the audio context altogether.

## Sources and checks

The [effect generators](../../tools/audio/README.md) rebuild the approved
movement and combat takes offline. The combat WAVs use the second revision
of *Shell & Silk* (`shell-and-silk.2`). The original brass parts in *Where the Reeds Rise* use
CC0 samples from [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e).
See the [music guide](music-guide.md#reedbank-trail) for the arrangement.

The source matches the studio delivery manifest in `docs/audio/masters.json`
from revision `818e444`. It is the approved centre mix `reedbank-trail-music.1`,
`Where-the-Reeds-Rise.wav`, stereo 16-bit PCM at 44,100 Hz, 5,292,000 frames.
Its SHA-256 is `98d0b35d591fc24704bb3e28ac60152c33f97ab698697ea433035ab8b4404ee5`.
The [playback copy](../../cmd/game/sounds/score/reedbank.ogg) is Ogg Vorbis
encoded with libsndfile at quality 0.50, preserving the original channels,
rate and duration. Its SHA-256 is
`4aeee8664b90c6f7d09e4e7a20255c38ae3571bfe08ce70d6053fe72bb1e3119`.

Run `go test ./cmd/game ./internal/menu ./internal/travellerview` with a
display or under `xvfb-run -a`. The tests cover the first fight, multi-target
skills, the loop through two complete passes, station pitch, menu volume,
audio startup, travel and shutdown.

## Listening checks

The reference is the 22 December 2026 combat playtest
`glasswater-sound-playtest.1`. The first 200 ticks of the Reedbank replay
matched its stereo output sample for sample, including player damage one
tick before a defeat. A packaged run outside the checkout made ten trips to
the landing and back with a single music stream on the trail and none at the
landing. Browser checks covered unlocking, pausing, muting each channel and
restoring the mix.

On the target speakers, check the loop join after two minutes, the jacket
against a simultaneous shell reaction, and the lift against the boots with
station ambience on. Mac builds and a simulated controller were checked.
Physical Mac and Switch listening remain open.
