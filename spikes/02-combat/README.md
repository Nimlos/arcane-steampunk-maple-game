# Three reference attacks on the Glasswater bridge

Can a player tell who took the hit and choose what to do next, even with
several creatures nearby? This study puts a single blow, an instant sweep
and a steerable return throw against the same opponents. It uses the game’s
movement, animation, contact damage, mana and field sounds. The disc and
the two trial effects are confined to this build. The expedition still
offers Heavy Strike and Palm Wave.

## Try it in a minute

Run `make combat-study` from the repository root. Start at full speed.
Press **H** to hide the verdict and the names of the two edge cases.

1. **Heavy Strike.** Press **L** in *Lineup*. Which creature will chase?
   Press **B**, then **T** to repeat with the original effect. Try **C**
   for *Duel*. Does the hit have weight against a shell that survives it?
2. **Palm Wave.** Select *Trial* with **B** if needed, cycle to *Lineup*
   with **C** and choose **2**. Tap **L**.
   Count the hits before revealing the verdict. Try both edge cases with
   **T**. Pause with **P**, press **T** for tick 0 and step with **.** to
   ticks 8 and 18. **B** changes the drawing on that exact tick.
3. **Brass Disc.** Choose **3** and cycle to *Crossing* with **C**.
   Stand still and press **L**. Now press **T** to jump back after the
   throw. Try to repeat that redirect yourself. Advance once to *Low pair*
   and play the same jump. Can you hit the smaller shell behind you?

### Controls

| Action | Keyboard | Controller |
| --- | --- | --- |
| Select attack and reset | 1, 2, 3 or Q / E | Left / right bumper |
| Walk, jump | Left / right or A / D, Space | Stick or D-pad horizontally, bottom face |
| Repeat basic, use skill | Hold J, tap L | Hold left face, tap top face |
| Next setup, reset current | C, R | Right face, Start / + |
| Replay from a fresh start | T | D-pad up |
| Original / trial overlay for the two existing skills | B | D-pad down |
| Pause or resume, step one tick | P, period | ZL, ZR |
| Open or close guide | Tab or Esc | Back / − |
| Personal effects 100%, 50%, 0% | F | Guide open, D-pad up |
| Toggle sound or result text | M or H | Guide open, D-pad down or right face |
| Show collision boxes | V | Keyboard only |

Movement, jumping or attacking takes over from the demonstration. Changing
the move or setup gives a fresh world. Tap **R** for full health and mana.
The guide pauses play. Frame stepping is silent. For a machine without an
audio device run `ARCANE_NO_AUDIO=1 make combat-study`.

The six drills hold patrols still until struck and put wounded enemies’
health bars in the rail. In *Just in* and *Just out* the lone target is
pinned in place. The demonstration runs forward for 21 ticks. It leaves
2.5 px of overlap or exactly touching edges at each attack’s limit.
**Free hunt** uses Glasswater’s ordinary patrols, terrain and field bars.
All rounds start at level 1 with no equipment or attribute bonuses.

## What to look for

Tick 0 is an accepted press. There are 60 ticks per second. The sleeve
sound and preparation start immediately. A skill spends MP once, even
on a miss. An early press is discarded, including when held. The ready
prompt describes the next tick. Basic attacks can repeat while held.

| Attack | What moves | Result of one standing tap in Lineup |
| --- | --- | --- |
| [Heavy Strike](../../docs/art/studies/strike-pressure/README.md) · 8 MP | Two catches close around the fist. The break stays where the nearest target was hit. A miss leaves just the uppercut. | 20 damage to one. Three bystanders remain unharmed. |
| [Palm Wave](../../docs/art/studies/palm-pressure/README.md) · 6 MP | The pulse opens across its reach on the check, then fades there as the Traveller runs on. Each confirmed target flashes. | 10 damage each to the first three. The fourth stays still. |
| [Brass Disc](../../docs/art/studies/brass-disc/README.md) · 6 MP on trial | The wheel can hit on both passes. Its path back follows the moving Traveller. The fading trail is harmless. | 8 out and 12 back per target. All four survive. A shove on tick 39 delays the catch to tick 51. |

Heavy and Palm check once on **tick 8**, about 133 ms from the press.
Reach extends 32 and 64 px beyond the body respectively. Both accept the
next fresh press on tick 24 after contact or 21 after a miss. Basic can
first connect on ticks 8–11. The comparison changes only the two overlays.
Damage, timing, hit flashes, recoil and sound stay the same. The question
for Heavy is whether the concentrated burst adds weight at that cadence.

In the [Palm Wave measurement](../../docs/production/attack-study/README.md#what-changed-with-the-playable-pulse)
the original effect crossed the creature after 42 of 74 moving misses.
The trial did so after zero. On 88 of 90 actual hits the pulse overlapped
the creature on tick 8. **Try the pulse with players first.** Keep it if
they call fewer false hits without overlooking more real hits or losing
sight of a warning. Pixel overlap alone cannot answer that question.

### Steering the disc

The [trial throw](../../internal/sim/disc.go) borrows Palm’s wind-up.
It releases on tick 8 without dealing melee damage. The 16 × 16 px disc
drops from hand height to 16 px above the launch footing and travels
7 px per tick. On open ground its centre reaches 160 px from the release
position on tick 28. The return advances up to 8 px per tick on the longer
axis toward the Traveller. Continuous overlap at the turn counts once.
Solid terrain turns the disc early or cuts off a return. A fall or defeat
clears the throw.

Basic can start on tick 21 while the disc is out. A new throw needs a
fresh press after the disc is gone and the current swing has recovered.
The wheel, the hooked return shape and the target flashes stay visible
with personal effects off. Listen for cloth at the turn and a brass tap
on catch. Only confirmed hits get shell sounds.

| Setup and input | Outbound | Return | Catch |
| --- | --- | --- | ---: |
| Crossing, stand still | Front on 18 | Same target on 32 | 48 |
| Crossing, jump left on 14 | Front on 18 | Large rear target on 55 | 62 |
| Low pair, same jump | Front on 18 | Passes above the small rear target | 62 |
| Low pair, jump left on 9 | Front on 18 | Small rear target on 57 | 62 |

Each jump holds left for 42 ticks. To try the earlier one precisely, pause,
press **T**, step to tick 8, then hold left and jump as you step once.
Release jump, keep moving left until tick 50, then let go. Both passes
can start a chase. Plan a landing before watching the catch.

We sampled 15 jump starts from ticks 8–22 and 12 run lengths from 32–54
ticks in steps of two. The front target starts 106 px ahead and the rear
one 60 px behind. Each count below includes a front hit going out and a
rear hit coming back. Movement ends at the earlier of the scheduled stop
and the catch. We leave the controls alone for another 12 ticks.

| Rear target | Hit both out of 180 | Also took no damage through catch | Still untouched 12 ticks later |
| --- | ---: | ---: | ---: |
| Tough | 170 | 139 | 80 |
| Ordinary | 28 | 28 | 7 |

At the earlier 10 px return speed only 63 throws against the tough rear
target hit both without contact by catch. We chose 8 for this trial to
give the player more time to cross. The small target shows how quickly
that opportunity shrinks.

The rehearsal positions flatter the disc. Repeating those inputs with
the front shell at 90, 106 and 122 px and the rear one 44–84 px behind
in 8 px steps gave 3,240 throws per size. With the tough shell, 1,086
hit both and avoided contact through catch. Only 681 stayed safe for
another 12 ticks. With the small shell the counts fell to 360 and 177.
These counts describe the sampled commands. Players can keep moving,
jump again or start a basic attack.

**Keep the disc experimental.** It can deliver 80 total damage in
Lineup for the same price as Palm’s 30. Check the value of an immediate
stagger, time exposed to pursuit and the cost of a failed return before
offering it as a skill choice.

## Use these references for a new skill

1. **Name the choice.** Give an encounter where the new move wins and
   one where the hunter should stay with a familiar move.
2. **Trace one press.** Record the first response, cost, active area,
   actual targets, surviving threats and earliest follow-up after a hit
   and a miss. Include a moving edge case and a bystander.
3. **Ask before showing the answer.** At 640 × 360 ask who was hit,
   who can still hurt the player and when they can act. Record false
   hits, overlooked hits and unwanted casts separately. Then ask which
   version feels better. Alternate the order across players.
4. **Try a normal hunt.** Change one thing at a time. Repeat with sound
   muted and with personal effects off. After five minutes with normal
   mana, note what people choose to keep using and any hand fatigue.

## Reproduce the checks

```sh
go test -count=1 -tags combatstudy -v ./spikes/02-combat ./internal/sim -run 'Test(Crossing|Disc|Steering|Lineup|HeavyPicks|Edges|Refused|FreeHunt)'
go test -count=1 -tags combatstudy ./...
go run docs/production/attack-study/measure.go
```

On headless Linux prefix the second command with `xvfb-run -a`.
The [round tests](round_test.go) cover the timing table and compare the
ordinary hunt with the base simulation. The [feedback tests](../../cmd/game/combat_study_test.go)
check the two existing attacks and the disc across all seven setups and
simulate five minutes per attack with and without sound events. They do
not measure fatigue, preference, device latency or Switch performance.
