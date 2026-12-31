# Attack sounds for a long hunt

Start with a miss. What can you tell about the weapon, the hand that
moved it and the effort behind the swing? Now let it connect. What
pushed back? On the next swing, let the creature hit you too. **Can you
tell who took damage with your eyes shut?**

Run `make reedbank` to [hear the first fight](../production/caelbridge-expedition/playtest.md#hear-the-first-fight).
Swing early with J or X to hear the sleeve. Hold the button as a Dewclaw
comes within reach. Listen for the scrape of its shell on each hit.
The jacket and caught breath belong to the Traveller. Keep those signals
distinct across every job.

## Commission one effect

> Make [one effect] for [job and action]. It should feel [quality].
> Keep [recognisable detail] from [reference and revision].
> At [confirmed event], [material] moves like [motion].
> A miss leaves [sound]. A hit adds [response]. Interruption stops [part].
> Keep [cue] steady and vary [detail]. Rotate [count] takes in [order].
> Match [reference level]. Clear the tail before [next event].
> At [fastest repeat] against [group], keep [warning] clear.
> With the picture hidden, can the listener [identify one outcome]?

Give each independent effect a fresh sound designer session. Keep its
layers, variations and checks together. List the creature reactions it
will play alongside. Ask the Audio Director to review the assembled mix
and the Art Director to check the timing against the visible action.

## Follow the motion through contact

Watch the [animation at game speed](../art/animation-guide.md#combat-and-reactions).
Mark the accepted command, release, possible contact, recoil and first
legal follow-up. Put a finger on the drawing where the target gives way.
Listen through that drawing. A sharp edge can place the blow precisely
and still leave the struggle that follows silent.

1. Start the movement once when the game accepts the action. A rejected
   press gets no swing. Let the sound change as the hand accelerates.
   Try a brief dip in the rush of air to expose the instant of release.
2. Keep any sustained charge separate from release. If the game cancels
   a charge, fade the strain and discard the pending shot. Once a projectile
   exists, follow its fate even if the shooter starts another action.
3. Wait for the [confirmed result](../../internal/sim/attack.go).
   In the [current tuning](../../data/tuning.json), a basic attack starts
   on tick 0 and can connect on ticks 8 through 11. Play the shell only
   on the tick that hits. A fresh swing can start on tick 21 after a miss
   or 24 after a hit. Listen for both returns.
4. Give each outcome a distinct ending. A surviving Dewclaw braces with
   two scrapes against its shell. On defeat the legs fold and the breath
   escapes. If a guard stops the blow, let the guard answer. Pausing on
   the contact pose and resuming should never replay the hit.

## Separate the weapon from the target

Try the same attack in empty air, on one soft target, then on a tougher
one. The hand, tool and aether should still identify the attacker in
all three. Put the change of material on the target. On a stationary
boss, a strained release can convey effort even when the boss never
moves. For a distant shot, keep the launch near the player and place
the response where the shot lands.

Give each event one owner. If the shell already provides the recoil,
listen with it before adding a second body sound to the blade. A
preview can combine both parts for a quick test. Keep them separable
when the game needs to choose a target, a miss or a defeat.

### Shape the contact

Use [Soundi’s game sound design tips](https://soundi.si/en/guide/sfx-design-tips.html)
to test what each part contributes. Mute one part at a time.

- **Attack.** Can you point to the instant of contact? Trim accidental
  silence and listen to the first 10–30 ms. Keep that edge on the
  confirmed hit. Try letting it lead the body by a few milliseconds.
- **Body.** Can you hear what resisted? Carry some weight in the low
  mids so the grip survives on small speakers. If the crack goes dull
  when the body returns, soften the bright edge of the body.
- **Tail.** Can you hear the next action? Let the material settle or
  the air escape, then fade out. Leave room for the scene to supply
  its own echo.

## Give each job a distinct motion

Try these contrasts for the [working job families](../studio-direction.md#characters-and-jobs).
The examples are studies. Use the actual skill rules for each commission.

| Action | Sound to try | What to listen for |
| --- | --- | --- |
| Shadowblade’s quick cut | Let the cuff flick past the wrist and cut the air short. | Two rapid cuts have two clear starts. Striking a shadow and its owner for one hit gives one response. |
| Vanguard’s heavy blade | Let the lift drain away. Broaden the rush as the blade falls and let the steel flex against resistance. | The slower arc is clear even on a miss. The flex belongs to contact. |
| Marksman’s thread | A taut string releases. The whistle narrows as the thread hardens into an arrow. | The thread passes through one creature without a hit sound. Only the struck target reacts. |
| Aethermancer’s glass koi | Let a liquid bead open into a curling, glassy note as the fish leaps. | The hatch can happen in empty air. The listener can still pick out a hit. |
| Machinist’s Snap Shut | Draw two streams of air together. Let trapped air crack and resonate inside the jaws. | An empty close vents. A caught group gives one squeeze. |

Carry a family resemblance between skills, then change the direction
of the force. In the Machinist studies the owner kept the crossing winds
of Trade Places from II and the expanding roar of Gravity Grenade from
III. Keep percussion out of these skills, including clicks, ratchets,
thumps and struck metal. Save the long outward rush for the grenade.

## When a hit feels light

Listen to the weapon alone, then the target alone. Which one tells you what resisted?
Try a yielding surface, a rigid rim or air trapped under pressure.
Listen to [MIT’s examples of mass at equal RMS level](https://mcdermottlab.mit.edu/impact_sounds/index.html)
and then to the examples of damping. Try changing how quickly a resonance
dies away before reaching for more gain.

On a second pass, keep the attack and playback gain fixed. Compare
the original with just the longer response, then just a change of tone,
then both. If the longer versions consistently win, work on how the
target gives way. If the preference changes across speakers, check which
part of the sound survived. If the difference only appears with the
picture, inspect the timing of the recoil. A tie is useful evidence too.

### Snap Shut VI

Study IV gave the catch a sharp crack. The owner preferred the added
bass in V and still found the catch light. The jaws closed in one drawing
and the creature compressed in the next. In V, the average level of
the effect fell 24 dB between those drawings.

We kept the flight, first 25 ms of contact, miss and return fixed. We
compared V with a longer squeeze, a shift from bass towards the low mids
and both changes together. The four takes had the same sample peak and
average signal levels within 0.03 dB RMS over the first 200 ms of contact.

- Extending the squeeze raised the level during visible compression
  (80–160 ms after contact) by about 10 dB.
- Changing the tone raised the 250–500 Hz band relative to 100–220 Hz
  by about 7 dB over the first 200 ms.

RMS measures average signal strength. Listeners can still hear a
difference in loudness between takes with the same RMS. Perceived
weight, comfort on repeat and the owner’s preference remain open in
the blind study `codex-machinist-sound.6`. Find the equivalent moment in
each new attack from its own drawings.

**Next study.** Make five takes of one catch. As the jaws close, give
the trapped air a whip crack. Let compressed aether strain through the
flier’s recoil, then vent in a short breath. Vary the pressure and escaping
air. Keep the empty close unchanged. Use one crack per caught group at
960 ms in this animation preview. In play, follow the confirmed catch.

## Make room for danger

### Rotate related takes

Listen to [Jakub Ambroziak’s round robin demonstration](https://www.instagram.com/p/DhPGrpPIM8P/).
At about 4 seconds the same cut plays four times. At 24 seconds four
different cuts land against the same animation. Listen for the repeated
accent that makes the first fight sound mechanical.

Start with two to five takes of one event. Keep the timing and character
of the cue players rely on. Change the drag of a claw, the pressure after
the snap or the last wisp of air. If they still sound identical, try a
pitch change of a few percent on the release or a level change of about
1 dB. Listen for a false critical hit, a different weapon or a combo
ending. Pull back any variation that suggests a change in the rules.

- **Round robin** repeats a fixed sequence. The [field mixer](../../cmd/game/field_mix.go)
  cycles each combat cue through takes 1, 4, 2, 5 and 3, then returns to 1.
- **Shuffle** plays each take once before drawing a new order. The game
  shuffles movement sounds and prevents repeats across the join. Try
  this if the fixed sequence develops a recognisable rhythm.

Advance the rotation when that sound plays. A miss can advance the
swing and leave the catch alone. Keep audio choices independent of
combat randomness. Record the order so another listener can replay it.

### Leave room in the mix

Choose a reference level for each class of sound. Compare equal-length
sequences at the same pace, distance and gain. Measure loudness in LUFS
over each run to spot outliers, then check individual hits by ear.
Check peak levels after adding all layers, overlapping targets, incoming
damage and the score. Leave headroom on the combined output and recheck
after conversion.

Set a limit on simultaneous voices and say which sound gives way first.
[Blizzard’s sound team](https://news.blizzard.com/en-gb/article/23731236/diablo-iv-quarterly-updateoctober-2021)
describes using variation and limits together in crowded fights.

In the game a [sweep](../../cmd/game/field_events.go) keeps up to two
Dewclaw reactions. A defeat leads, with one quieter survivor if present.
The [mixer](../../cmd/game/field_mix.go) keeps one voice and one short
fading tail per slot. The Traveller’s jacket has its own slot. Other
effects dip during its first 45 ms, then the breath yields to a returning
hit. Try dropping a distant flourish before lowering a nearby warning.

Keep [Reedbank’s music](music-guide.md#reedbank-trail) running through
combat. With an adaptive score, test the busiest combination of parts
and the transition into it. If brass hides a warning, thin the competing
part. Keep the warning on its event even when the musical change waits
for a phrase boundary.

## Run a listening pass

1. **Hide the picture.** Shuffle unlabelled takes at comparable playback
   levels. Replay the same misses, hits and defeats. Record what the
   listener heard before revealing the order. Ask about weight separately
   from preference for a long hunt. Allow a tie or neither.
2. **Compare repeats.** Play one take repeatedly, then rotate the set
   over the same sequence. Include at least two full cycles. Swap the
   order on a second listen. Can you pick out a recurring accent or tell
   where the rotation restarts? Flag any take that sounds like a different
   outcome.
3. **Restore the motion.** Try a late hit, a moving or airborne attack,
   an interruption and the earliest follow-up. Check the action and
   outcome again with sound off.
4. **Crowd the mix.** Add the score and repeat at the fastest legal pace.
   Mix misses and group hits, then take damage just before contact.
   Ask which swings landed and when the Traveller lost health. If the
   next swing disappears, shorten the previous tail. Play through a full
   hunt and note when a bright edge or repeated accent first becomes tiring.
5. **Change speakers.** Try headphones, mono and small speakers at low
   volume. If the weight disappears, test a higher resonance at a matched
   level. Check handheld and docked speakers when available.

The Snap Shut VI trial used eight casts 320 ms apart and a separate sequence
of hits and misses. A jacket cue began one tick before the fifth attempt
connected. Those were overlapping preview clips. In-game timing, voice
limits and physical hardware listening remain untested for Snap.

Record each listening pass before revealing the takes. Add the playback
order afterwards.

> [Revision] · [device] · [volume] · [music setting]
> [Take order] · [pace] · [time played] · [repeat or standout take]
> I heard [number] hits and took damage on [attempt].
> The heaviest was [take]. For a long hunt I would choose [take].
> I first lost track of [cue] at [time]. Try changing [one thing].

For [private review](README.md#check-and-share), send one listening
question. Record the revision, input sequence, device, levels, observed
errors and open checks. Keep sources, credits and render steps with
the takes. For integration, the [current combat effects](../../tools/audio/README.md#combat-takes)
use mono 16-bit PCM at 44.1 kHz. Check clipping in the full mix and
verify contact timing after any conversion.
