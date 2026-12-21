# Traveller movement sounds

Run `ARCANE_TRAVELLER=1 go run ./cmd/game` and press **3** for the flat arena.
Run with the arrow keys and jump with Space. Try landing and jumping again
immediately. The first boot contact should register clearly each time.
Use **2** to try ledge drops. A fall begins silently.

The applied Master volume and Sound effects sliders multiply together.
The default gain is 0.72. Set `ARCANE_MUTE=1` to skip audio device setup on
a silent machine. The release screenshot command does this automatically.

## Palette and timing

| Cue | Trigger | Takes | Length | Peak before sliders |
| --- | --- | ---: | ---: | ---: |
| Walk | First step and stride contacts below 120 px/s | 6 | 150 ms | −16 dBFS |
| Run | First step and stride contacts at or above 120 px/s | 6 | 115 ms | −13 dBFS |
| Jump | First tick rising from the ground | 4 | 198–218 ms | −10 dBFS |
| Land | Ground contact after ordinary flight | 4 | 195 ms | −11 dBFS |
| Hard landing | Impact speed above 110% of launch speed | 4 | 265 ms | −8 dBFS |

The standard tuning runs at 150 px/s. For a sustained walk, set
`player.walk_speed` to 384 in a temporary copy of `data/tuning.json`
and point `ARCANE_TUNING` at that file.

Each half of the 12-pose stride starts with a planted boot. A contact or
landing suppresses another footstep for the next seven ticks. A jump can
always play. Steps, jumps and landings each have one centred voice with
no distance attenuation. A new sound replaces the previous tail in its
own group. Short tails can finish when play pauses. No loops or ducking.
Each cue shuffles its takes independently of the simulation.

The boots use separate heel and forefoot envelopes, with a shorter roll
at a run. See Andy Farnell's [Marching onwards](https://artengine.ca/~catalogue-pd/PDCON-2007-FARNELL.pdf)
on pressure and gait, and [The Wwise Project](https://www.audiokinetic.com/download/documents/WwiseProjectAdventure_en.pdf#page=72)
on varying contacts and clothing. The Traveller's cape carries a brief
rising tone at takeoff. The idea of matching pitch motion to a character's
energy comes from [Romain Gauthier's jump design notes](https://www.thedragonstrap.com/blog/post/201612_SoundDesign1/).
The two offset boot strikes on landing move closer together after a long fall.

## Rebuild

Run `python3 tools/audio/render.py` from the repository root. The generators
use seeded noise and damped oscillators from the Python standard library.
All sounds are original. No third-party recordings or audio tools are needed.
Commit the WAVs in `cmd/game/sounds` with their sources. The game embeds
about 400 KiB of 48 kHz mono 16-bit PCM and decodes to stereo on playback.
