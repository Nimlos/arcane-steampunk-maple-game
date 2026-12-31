# Audio guidelines

**Brass and current** give Arcane Steampunk its sound. Brass carries
the weight of the machinery and the excitement of setting out. The
current is the electronic pulse of aether. Listen for it in the bass,
the ringing notes between breaths and the high voice above the reeds.

Give each music cue or sound effect a **fresh agent session**. Keep
its layers, variations and checks together. If a request bundles independent
sounds, flag it and propose the split before starting. Use separate cards
for independent factory assignments. A lead can review them together.
See [the project instructions](../../AGENTS.md).

See [game audio](playback.md) for the released Founders’ Plaza and
Reedbank loops, their sources, the combat mix and playback controls.
For repeated combat effects, use the [attack sound guide](attack-sound-guide.md)
when briefing the designer and reviewing the mix.

## Design the sound of an area

Join the Creative Director during concept design for every new area. Use
the [shared area brief](../production/README.md#design-a-new-area) to plan
music, ambience and sound effects together. Reuse and deliberate silence
are valid choices. Once the owner commissions a sound, take its moment in
the route and its listening check into [one cue brief](#brief-one-cue).

## Choose a reference

Search the [private review desk](../production/art-previews.md) by title
or revision ID. Check the exact revision in History if a newer one appears.
For music, start with the centre mix, then isolate **Brass** and **Current**
to hear how one carries the other through a pause.

| Use | Recording and revision | Owner feedback |
|---|---|---|
| Sound of the world | [Keel & Fin](keel-and-fin.md) · `main-theme.3` | Approved main theme. Preserve the centre mix and written ending. |
| A city worth lingering in | [Under the Canopies](music-guide.md#founders-plaza) · `caelbridge-plaza-music.1` | Approved Founders’ Plaza loop on 22 December 2026. |
| A long hunt with a hint of danger | [Where the Reeds Rise](music-guide.md#reedbank-trail) · `reedbank-trail-music.1` | Approved Reedbank Trail loop. |
| Recognising terrain by ear | [Glasswater underfoot](#movement-and-surfaces) · `glasswater-underfoot.2` | The owner identified firm ground, brass and grass in a blind test (3/3). |

The [published masters](../../assets/audio/music/) preserve the original
centre mixes of *Keel & Fin* and *Where the Reeds Rise*. Both use the
brass samples from [VSCO 2 Community Edition](https://github.com/sgossner/VSCO-2-CE/tree/440300901dfe9275fd84e0b7763af1f8443ae62e)
listed as CC0 in the studio recording manifest. The editable scores,
instrument parts and review players remain in the studio archive.
See the [music guide](music-guide.md) for render details.

## Verify the December music delivery

The [master manifest](masters.json) identifies the stereo mixes by review
revision, SHA-256 and exact length. Verify the published masters from the
repository root.

```sh
python3 tools/audio/check_masters.py assets/audio/music
```

Use `python3 tools/audio/check_masters.py --studio /path/to/masters` for
a directory containing all three WAVs. The studio archive also holds
the separate parts and private listening pages. File checks establish
identity. Gameplay playback and hardware listening remain open.

- Preserve the complete ending of *Keel & Fin*. Choose its in-game moment
  separately. Do not turn the tail into an ambient loop.
- *Where the Reeds Rise* runs from frame 0 through frame 5,291,999 at
  44,100 Hz. In the Reedbank area, keep the same clock through combat.
- Keep the approved *Under the Canopies* master in the studio archive pending publication.

The game's station player uses a 24,000 Hz context. When preparing runtime
audio, use one output clock and account for sample rate conversion. Check
duration and the loop join after conversion. Never use the master frame
count as an offset into a resampled stream.

## Brief one cue

> Make one [loop, piece with an ending or effect] for [place or event].
> While [action], the player should feel or recognise [one thing]. Carry over
> [quality of a reference]. Give this cue its own [motif or sound].
> It starts [when], repeats or stops [how] and leaves [signal] audible.
> On the second pass, can the listener [specific listening test]?

## Shape the sound

**Music.** Start without percussion. The owner preferred the brass and
current on their own. Let breath and phrasing shape the brass while
a moving bass and ringing synth supply the pulse.
Write a local tune. Vary pace, register, harmony and the spaces between
answers to suit the route. Study what a reference achieves. Never copy
another work’s tune, arrangement or recording.

**Sound effects.** Start from the event the game confirms. For example,
a swing can miss. Play the impact only when it connects. Give the sound
a recognisable attack, then shape its body and tail for the material and
distance. Set variation, interruption and simultaneous voice limits. Try
the fastest repeat and several targets at once. Can the player still tell
a landed hit from taking damage? Keep that distinction visible with sound off.

**Repeated attacks.** In the brief, describe when contact happens, what
pushes back and how soon the sound must clear. Start with two to five
related takes. Keep contact on the same event, vary the strain or release and
[rotate the takes](attack-sound-guide.md#rotate-related-takes) without
immediate repeats. Compare one take repeated with the rotation at the
same level and pace. Listen quietly on small speakers. Can you hear the
weight of each hit, the next swing and the Traveller taking damage?

**Example to try.** For a ferry latch, let a short metal click carry the
weight of the catch. Follow it with a quiet, rising aether tone as the
mechanism powers up. If the musical pulse hides the click at low volume,
shift the click’s pitch. If the tail masks the next action, shorten it.

### Monster weight

In `boughkeeper-weight.1` the owner preferred **B** at matched loudness.
Use its [Pruning Strike](../production/boughkeeper/weight/strike.py)
to hear the difference a moving casing makes beneath the blade click.

- **Weight** comes from whatever moves the most mass. Let a frame recoil,
  a wing displace air or a foot load the ground. Reserve the player's
  damage sound for a confirmed hit. A missed attack can still move air
  or hit a mechanical stop.
- **Body** reveals the material. Try a short recording of grain, friction
  or a hollow impact under the synthesis. Keep the source and licence.
  Support deep movement with audible lower mids, especially on laptops.
  For a large creature try listening around 190–400 Hz. A small insect
  or a distant warning can stay light.
- **Detail** tells the player when to act. Preserve the onset of the cry,
  spring or catch. Let the brightest layer decay before it masks the next
  movement. Keep the species distinct from local foliage and gravel.

When revising an effect, keep the same take, animation, background and
trigger times on both passes. Match loudness over each whole gesture.
The [comparison renderer](../production/boughkeeper/weight/match.py)
uses ungated K-weighted energy for short sounds. Check on small speakers
and in a repeated fight. Listen for a recognisable warning and a clear
difference between a miss, an interruption and damage.

## Movement and surfaces

Keep the Traveller’s boots, clothing and sense of weight consistent across
areas. Build a shared library of contact sounds by material. Reuse them
where the same material appears again. A brass pipe through grassland
can ring like the bridge at Glasswater.

Choose the sound at each foot contact. When the Traveller jumps from
a pipe to a grassy bank, play brass at takeoff and grass at landing.
Try the crossing in both directions. Walking off a ledge skips the push-off.

Give each material a distinct texture and timing at a comparable listening
level. At Glasswater, firm ground has a dry boot strike, brass rings briefly
after impact and grass swishes as the blades bend. If the same boot strike
masks every surface, lower it to let the material come through.

**Blind listening check.** Record the same steps and jump on each surface
at the same pace and volume settings. Shuffle the clips on the private
review desk. Hide names, pictures and waveforms until the listener has
guessed. Reveal the materials, record which were confused and replay a
crossing in the full mix. In `glasswater-underfoot.1` the owner struggled
to tell the surfaces apart. Revision 2 kept the yard unchanged and brought
out the brass ring and grass swish. Physical handheld listening remains open.

## Check and share

1. Test the sound alone and against the busiest available mix. Follow the
   [playback checks](music-guide.md#review-a-candidate). Keep editable
   sources, sample credits and licences, render steps and revision together.
2. Use **only the private static review desk** for owner listening. Follow
   the [publishing instructions](../production/art-previews.md#publish-from-the-artist-session)
   with a self-contained HTML player and matching PNG cover. Check play,
   pause, seek and replay on the published revision, including a narrow
   screen. For loops offer **Hear the join** and check a full second pass.
3. Share the revision link privately with one listening question. Keep
   private URLs out of Git and GitHub. Record the revision ID, feedback,
   any timestamp and untested conditions. After explicit owner approval,
   verify the revision, tab and SHA-256 against the reviewed export before
   marking it approved. Keep that version intact when making a new arrangement.

Browser listening leaves game playback and the
[production audio pipeline](../pre-production.md#3-engine-go-and-ebitengine) open.
