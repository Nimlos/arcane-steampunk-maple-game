# Traveller movement sounds

Run `ARCANE_TRAVELLER=1 make pump` and press **3** for the flat arena.
Run with the arrow keys and jump with Space. Try landing and jumping again
immediately. The first boot contact should register clearly each time.
Use **2** to try ledge drops. A fall begins silently.

The applied Master volume and Sound effects sliders multiply together.
The default gain is 0.72. Set `ARCANE_NO_AUDIO=1` to skip audio device setup on
a silent machine. The release screenshot command does this automatically.

## Palette and timing

| Cue | Trigger | Takes | Length | Peak before sliders |
| --- | --- | ---: | ---: | ---: |
| Walk | First step and stride contacts below 120 px/s | 6 | 150 ms | −16 dBFS |
| Run | First step and stride contacts at or above 120 px/s | 6 | 115 ms | −13 dBFS |
| Jump | First tick rising from the ground | 4 | 145–160 ms | −12 dBFS |
| Land | Ground contact after ordinary flight | 4 | 195 ms | −11 dBFS |
| Hard landing | Impact speed above 110% of launch speed | 4 | 265 ms | −8 dBFS |

The standard tuning runs at 150 px/s. For a sustained walk, set
`player.walk_speed` to 384 in a temporary copy of `data/tuning.json`
and point `ARCANE_TUNING` at that file.

Each half of the 12-pose stride starts with a planted boot. A contact or
landing suppresses another footstep for the next seven ticks. A jump can
always play. Steps, jumps and landings each have one centred voice with
no distance attenuation. A new sound fades its predecessor over 8 ms.
Pausing freezes the stream. Each cue shuffles its takes independently of
the simulation. The [game mix](../../docs/audio/playback.md) scales the
boot and ground layers together by 0.56 before the effects volume.

The boots use separate heel and forefoot envelopes, with a shorter roll
at a run. See Andy Farnell's [Marching onwards](https://artengine.ca/~catalogue-pd/PDCON-2007-FARNELL.pdf)
on pressure and gait, and [The Wwise Project](https://www.audiokinetic.com/download/documents/WwiseProjectAdventure_en.pdf#page=72)
on varying contacts and clothing. At takeoff the leather sole scrapes
free and the cape rustles briefly as the hem lifts.
The two offset boot strikes on landing move closer together after a long fall.

## Ground contact

The maintenance yard and unmapped ground keep the original mix. The
Traveller carries the same boots and cape across Glasswater. One additional
voice plays the material underfoot on a step, takeoff or landing. Contacts
shuffle separately from the boots. A new surface sound replaces the previous
surface tail. The volume sliders apply to both layers.

| Support | Boot gain | Added sound | Takes | Length | Peak before gains |
| --- | ---: | --- | ---: | ---: | ---: |
| Pipe bridge | 45% | Hollow brass knock and short ring | 6 | 125 ms | −14 dBFS |
| Spring bank | 30% | Delayed brush of grass blades | 6 | 125 ms | −14 dBFS |

Scale the added sound to 60% for walking, 90% for running, 80% for
takeoff, 100% for landing and 120% for a hard landing. The last bridge
tile extends into the spring area. Follow the supporting tiles there,
including when the centre of the player hangs over the edge. Jumping uses
the ground just left. Landing uses the new support. The mapping in
`cmd/game/field_events.go` is specific to the current expedition areas.

### Listening review

The owner preferred the shorter jump in `traveller-movement-sounds.2`
and asked for different ground sounds beyond the first area. The owner
could not reliably distinguish the surfaces in `glasswater-underfoot.1`.
Revision 2 reduces the shared sole impact and gives the pipe a clearer
ring and the grass a later swish. The yard recording is unchanged.

Start with the three shuffled clips in `glasswater-underfoot.2`, then
reveal the surfaces. The labelled mix uses the same commands in copies of the
expedition with monsters removed and the spawn moved. At 0, 2.15 and
4.30 seconds compare the yard, brass and grass. At 6.45 seconds listen
for the switch from brass at takeoff to grass at impact. The lower bank
triggers the harder landing. Check whether the change reads with the screen
hidden. The captured mix peaks at −13.8 dBFS with the default sliders.
A mono level check against the crowded combat study in `glasswater-sound.1`
peaked at −2.3 dBFS. Physical handheld listening remains open.

## Rebuild

Run `python3 tools/audio/render.py` from the repository root. The generators
use seeded noise and damped oscillators from the Python standard library.
The movement sounds use no third-party recordings.
Commit the WAVs in `cmd/game/sounds` with their sources. The game embeds
about 520 KiB of 48 kHz mono 16-bit PCM for movement and converts it to 44.1 kHz at startup.

## Combat takes

Run `python3 tools/audio/combat/render.py` to regenerate the 40 combat WAVs
under `cmd/game/sounds/shell`. Pass `--out <directory>` to render a comparison
without touching the game. The Python standard library is enough. Each
gesture has five fixed takes. The shell uses the bundled [CC0 texture
excerpts](combat/foley/README.md). Keep them with the source files.

Run `go test ./cmd/game -run 'TestEmbeddedEffectTakes|TestReedbankSound'`
to check the reviewed combat files and the first encounter. See
[game audio](../../docs/audio/playback.md) for the playback rules and music source.
