# Music for play

See the [audio guidelines](README.md) for review IDs, owner decisions and
a brief for one cue.

Start with a question about a moment in play. What comes into view as the
train clears the arch? What will a player want to hear on their twentieth
visit to the same bank? Can they still hear the hit that sent them backwards?

The [studio direction](../studio-direction.md) sets the journey. The
[system drafts](../design/README.md) describe what the player can do. This
guide records the approved musical direction and suggests ways to test
new cues. The [production audio pipeline](../pre-production.md) remains open.

## Regional soundtracks

The owner wants each region to have its own soundtrack. Towns, hunting
grounds and other locations in that region can share its musical identity
through local arrangements. Sound production is deferred during the route pass.

One approach to try later is to keep a recognisable phrase across the
journey while changing who plays it and how much space it gets. For the
Inland sea, the Lake exchange could give the phrase to warm brass over a
busy market rhythm. At [the old waterline](../production/old-waterline/brief.md),
a lone horn could carry it over a rolling bass with room for the waves.
On returning to town, listen for the market rhythm coming back into earshot.

For a listening check, can someone recognise the region with the screen
off and still tell when they have left town? The instruments, transitions
and number of cues remain open.

## Main theme

The owner chose *Keel & Fin* as the main theme on 21 December 2026.
Use the [approved recording](keel-and-fin.md) as the reference for the
sound of the world. The theme lasts 2:12 and has a written ending.

**Brass gives the city weight.** Let the horn sing. Give the trombone
and tuba short replies that suggest something heavy starting to move.
The trumpet takes the call higher as the ferry lifts. Stagger the
players’ breaths so the tune can carry across the change of register.

**The current gives it motion.** A warm electronic bass supports bright,
ringing notes. Listen for accents three, three and two sixteenths apart.
The pulse can keep moving while the horn takes a breath. Start without
percussion. In the approved mix the current carries the rhythm by itself.
For more urgency, try moving the bass, shortening the gaps between notes
or brightening the pulse. If a sharp attack competes with the horn,
soften the start of the synth note before turning up the brass.

**Give each return a meaning.** Two phrases do most of the work. Use the
timestamps below to find them in the recording. The notes are at concert
pitch and can move to a register that suits the new place.

| Listen at | What to follow | How to use it elsewhere |
|---|---|---|
| 0:00 · Departure | The horn falls from D4 to A3, springs up to E4 and brushes F4 before returning to E4. | Keep the fall and spring when the player sets out. At the close of the theme the F becomes F♯, turning the same call toward home. |
| 0:31 · Caelbridge | Two pickup notes, C4 and D4, reach up a sixth to a long B4. A4 and G4 step back down. | Bring back the two steps and the reach when a familiar street comes into view. Give the answer a local rhythm. |
| 1:04 · Open water | The brass rests. The current carries the departure call an octave higher, with space around the notes. | On the far bank, let the sound of aether recall the city even when its machinery is out of sight. |
| 1:36 · Homecoming | The opening horn returns. The trumpet answers with the city's rising sixth. | Save the full exchange for an arrival that deserves both memories. Thin the pulse under the answer. |

For a new area, pick one connection and give the place a tune of its own.
Test the connection with the actual instruments early. The plain piano
comparison was useful for isolating melody, but it left out the interplay
between brass and current that made the theme feel like this world.

## Area loops

### Founders’ Plaza

*Under the Canopies* brings the 0:31 city tune into
[the square](../art/targets/README.md#founders-plaza). At 96 BPM the horn
plays C–D inside bar one and shortens the high B. At 0:20 the trumpet calls
B–D–B across the market. At 0:40 the brass steps away for four bars and
the synth echoes the call at the fountain. The city tune returns over
quicker figures at 1:00. Listen from 1:34 as D7 leads back to G.

For another busy street, try giving a short local call to two different
voices. Can a player recognise the place on arrival, then browse and talk
without hearing a fresh fanfare on each pass?

### Reedbank Trail

*Where the Reeds Rise* opens with a tune for the
[broad bank](../art/targets/README.md#reedbank-trail-atmosphere).
The horn falls A–G–E, breathes and springs to B over a bass that keeps
moving. The B natural gives D Dorian its lift. B♭ darkens the grotto
and willow. The departure call D–A–E–F–E enters at 0:17 as a reply.

At 0:34 the bass lengthens its steps. A glassy high voice flutters at
0:51. At 1:25 the trumpet starts the bank tune an eighth note earlier.
Listen from 1:54 for the horn leaving the last bar to the current and
returning on the first. These changes suggest landmarks along either
route. Keep the loop running through misses, monster pursuit and contact
damage. Test the busiest passage under repeated hits.

### Check the loop renders

Both studies use 4/4 and stereo 16-bit PCM at 44.1 kHz. Sum `brass.wav`
and `current.wav` at unity from frame zero and compare with the master.
Carry room reflections across the join. These are measurements of the
listening masters. Game levels and formats remain open.

| Cue | Bars and tempo | Duration | End frame, exclusive | Integrated loudness | Approx. true peak |
|---|---|---|---|---|---|
| Plaza | 40 at 96 BPM | 1:40 | 4,410,000 | −20.24 LUFS | −7.67 dBTP |
| Trail | 56 at 112 BPM | 2:00 | 5,292,000 | −20.32 LUFS | −6.67 dBTP |

On the local `first-sound-study` branch at `fca1c34a4e402886395cc9eaeea5ae6196b4774e`,
see `spikes/02-main-theme/caelbridge/` and `spikes/02-main-theme/reedbank/`.
Each directory has rebuild steps and a `review-1.sha256` manifest for
the master, both stems and the reviewed player.

## Walk the route

Play the map with music off. If the scene is still on paper, mark the
landmarks on the concept and label the timing estimates. Try the shortest
route, stop to look around and turn back. Note what the player can see,
what they have to hear and what they already know on a return visit.

Write a short brief for one cue. For the [opening journey](../studio-direction.md#caelbridge)
it might read as follows.

> The traveller can walk through the carriage while the train crosses the
> Grand Aetherbridge. Begin with curiosity. Let the music open out with the
> first wide view of the city. Keep the conductor and the passing ferry
> audible. Find out who controls the timing of the view before scoring it
> to the second.

## Find the tune

1. **Sing the shape.** Write one short phrase and an answer. Mark the pickup,
   the note that carries the most weight and the place to breathe. Try moving
   the accent or delaying the answer before adding another instrument.
2. **Compare like with like.** To isolate a melody change, play the
   previous and revised phrases on the same plain instrument at similar
   loudness. Preserve the individual rhythms. Hide titles and intended
   emotions on the first pass.
3. **Listen away from the score.** After a break, ask which part a listener
   can hum or tap and what they pictured. Play the phrase in another
   register. Record whether they recognised its rhythm, its rise and fall
   or only the sound of the instrument. A favourite and a remembered tune
   can be different choices.
4. **Give the phrase a job.** Decide what its return should bring to mind.
   Save a complete statement for a moment that earns it. A two-note answer,
   a familiar rhythm or a shared instrument can connect quieter scenes.

## Give each place a voice

Put wonder first, then the pull of adventure, with warmth underneath.
Build a sense of home through places the player returns to. Give the first
station and the first hunting ground as much care as a late boss.

| Scale | What can carry across scenes | Example to try |
|---|---|---|
| World | A characteristic sound and the memory attached to it | Let a high synth note ring out of the pulse where liquid aether flows. Leave a gap for the actual sound of the current. |
| Region | A family of instruments, rhythm or way of ending phrases | In Caelbridge, let warm brass trade phrases with the current. Let the rhythm loosen as infrastructure thins. |
| Location | A tune with its own shape and pace | Give the plaza a conversational answer between two players. Leave longer gaps on the wetland bank for water, reeds and wildlife. |

Start the arrangement with the line the listener should follow. Write a
bass movement that leads somewhere, then an answering part that can finish
in the gaps. Give a wind player a breath, a bow a change of pressure and a
machine a heavier and lighter stroke. Try withdrawing the pulse before a
reveal. Compare at the same playback level to check whether the change in
scale survives without a volume jump.

Study references for the problems their composers solved. Write original
melodies, parts and sounds. Keep the source, creator and permitted use of
every recording or sample with the editable score.

## Follow the player's timing

Mark where the cue enters, what can sustain, which event permits the next
phrase, where it may change and how it ends. Choose the simplest form that
covers the routes you observed.

| Situation | Musical response to try | Stress test |
|---|---|---|
| Scheduled journey | If the view always occurs on schedule, time a written swell to it. If the view can wait, play the solo once and let a quieter accompaniment continue until the reveal. | Walk both ways, linger and arrive early. Check the first view against the musical arrival. |
| [First discovery](../design/exploration.md) | Let the confirmed discovery invite a short musical answer. Give ordinary re-entry a quieter opening. | Cross back and forth and reconnect. Check that the music neither repeats a reward nor reveals an undiscovered exit. |
| Ordinary hunting | Keep a steady sense of place through misses, short fights and retreat. Vary when the lead returns. | Train in the yard, slip past the patrol and fight a group. Listen for an intro restarting on every contact. |
| Sustained danger | Try a more insistent bass figure at a phrase boundary. Let the immediate enemy warning sound on the event itself. | Leave before the change, re-engage and end the encounter early. Cancel a pending rise if the danger has passed. |
| Defeat or travel | Decide what fades, what may finish and where the destination takes over. | Restart during a transition. Check for an old tail, a second copy of the music or a queued victory cue. |

**Change the order of phrases** when a player might stay for a long time.
Try a tune, a quiet passage and a variation. Play every allowed join,
including repeats. Check the outgoing bass note against the next chord,
the length of the upbeat and the space left by the last reverb tail.

**Change the instruments** when the same passage must carry different
levels of activity. Export synchronised parts (stems) from one origin,
including initial silence. Listen to the smallest combination, then add
each part and compare the sum with the reference mix. A melody that
vanishes halfway through a held note may need a later exit.

Check the rendered frame count against the tempo map. For Reedbank,
56 bars × 4 beats per bar ÷ 112 beats per minute gives two minutes.
At 44.1 kHz that gives 120 × 44,100 = 5,292,000 sample frames.
Listen across several wraps for a click, a missing beat or a doubled
attack. Include pickups and ringing tails when testing the join.
Check the master and the decoded audio for clipping. Compensate
for encoder delay and start both parts on the same clock.

## Review a candidate

1. **Compare the same route.** Play it with effects alone, then with the
   candidate at a fixed listening level. Try a short visit, a long hunt
   and a rapid return. Record the first timestamp where a repeated entrance,
   bright accent or repeating pulse pulls attention away from play.
2. **Protect information.** Replay a miss, a confirmed hit and a hit on the
   traveller during a group attack. Check dialogue and warnings over the
   busiest phrase. Thin the competing part first. If needed, lower the music
   briefly and listen for distracting changes in volume on repeated hits.
   Preserve the [visible action and result](../art/animation-guide.md) with
   audio muted. Game input and damage never wait for the beat.
3. **Change the playback conditions.** Check headphones, small speakers,
   mono and a quiet listening level. Compare the intended handheld and
   docked outputs when available. Record what you actually tested. A browser
   preview leaves in-game timing and hardware performance open.

For integration, supply a reference mix, tempo map, sample rate, channels,
measured loudness and peak with units, loop start and exclusive end in
sample frames, legal transitions and any stem offsets. Record which
assets stream, their measured memory cost and any untested target. Label
a piece with a written ending as such. Follow the [private listening
workflow](README.md#check-and-share) for owner review.

## Further reading

- [Bear McCreary on recurring themes](https://blog.playstation.com/2018/05/08/the-themes-of-god-of-war/)
  follows a short musical figure through different emotions.
  [Yasunori Nishiki on Octopath Traveler](https://vgmonline.net/yasunori-nishiki-interview-eight-questions-about-octopath-traveler/)
  describes preserving a clear melody and linking regions through instruments.
- [Masayoshi Soken on field music](https://vgmonline.net/masayoshisokeninterview4/)
  starts with a walk through the game.
  [Nexon's anniversary concert interview, in Korean](https://www.inven.co.kr/webzine/news/?news=198727&site=mapleblitzx)
  discusses shared memories of early areas and arranging music written to repeat.
- [Tomori Kudo on Emil Chronicle Online](https://www.squareenixmusic.com/features/interviews/ace.shtml)
  addresses listening for hours.
  [Koji Kondo on Hyrule Field](https://iwataasks.nintendo.com/interviews/3ds/zelda-ocarina-of-time/0/1/)
  describes writing compatible endings for interchangeable phrases.
- [Austin Wintory on Journey](https://awintory.medium.com/from-journey-to-erica-214355002896)
  separates a solo from the music that continues as the player lingers.
  [Darren Korb on Hades](https://lawson.media/shows/gameplay/episodes/hades-game-music-sound-design-darren-korb-supergiant-games)
  explains how instrumental layers and sections respond to encounters.
- [The Final Fantasy VII Remake sound team](https://www.asoundeffect.com/final-fantasy-7-remake-sound/)
  discusses balancing entire chapters and keeping multiple composers' work consistent.
