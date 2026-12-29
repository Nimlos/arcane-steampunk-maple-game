# How should an attack feel?

Research notes for designing and reviewing combat skills, 29 December 2026.
The examples are experiments. The [combat rules](../design/combat.md) and
[full-game direction](../studio-direction.md#combat-and-growth) still govern play.

**[Second round · When does a skill feel like it connected?](attack-study/README.md)**
compares player studies with 164 simulated approaches. Step through the
[Palm Wave hit and miss](attack-study/palm-wave.html) to see how movement
can carry an effect over a creature after the attack has resolved.

Start a skill pitch with **what the player will do differently**. A hunter
facing two Dewclaws might wait for them to line up, step closer to isolate
one, or jump to attack on the way down. Each choice suggests a different
shape and rhythm for the attack. Try describing the choice without a
damage number. Then decide how the player will recognise a good attempt.

## What to read and what to try

### 1. Give the player a reason to choose the move

In [Motion Twin’s interview about designing 50 weapons](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive),
a weapon can change how players approach a target by rewarding a specific
position or a risky situation. The team also describes adjusting individual
poses to change perceived weight.

**Try it here.** Give the move a situation where it shines and one where
another move wins. Palm Strike can catch a group, but every surviving
target will pursue you. A precise strike lets you leave a neighbour alone.
Ask the player to pick a move before approaching the group and explain why.

### 2. Separate response, contact and recovery

[The 12 principles of animation in video games](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games)
explains the tension between anticipation and responsiveness.
[Raymond Schlitter’s illustrated side-view melee guide](https://www.slynyrd.com/blog/2018/9/8/pixelblog-9-melee-attacks)
shows how a quick arc and a longer follow-through suggest weight.
[Dan Fornace on silhouettes](https://www.gamedeveloper.com/design/why-one-developer-says-fighting-game-devs-need-to-think-about-silhouettes)
explains why the pose also matters to the person watching the attack.

**Try it here.** Show the first pose as soon as the game accepts the press.
Use a distinct shoulder or torso position to show where the blow will go.
Compare two Heavy Strike follow-throughs at the same damage and input
timing. Can a player tell which feels heavier at 640×360 with skill effects
turned off? Can they still read when they can act again?

### 3. Watch the victim

[PlatinumGames’ Figuring Out Damage Motion](https://www.platinumgames.com/official-blog/article/6647)
compares a repeated enemy reaction with reactions matched to the attack.
Watch the enemy through both examples. [Masahiro Sakurai’s Hit Marks](https://www.youtube.com/watch?v=B-P4ysHSjCg)
addresses feedback when characters occupy little of the screen.

**Try it here.** Cover the attacker in a replay. Can the viewer tell which
creature took the hit and from which side? Compare a shell tipping back
under a heavy blow with a short sideways twitch under a sweep. Keep the
feet, collision, stagger time and pursuit identical for this comparison.
A killing blow must still read after the target disappears.

### 4. Give sound and effects the same rhythm

[An-Tim Nguyen’s GDC slides, especially slides 19–22](https://media.gdcvault.com/GDC%2B2022/Speaker%2BSlides/VFXasagamedesignlanguage_Nguyen_An-Tim.pdf#page=19)
suggest sketching an effect with your voice to communicate its timing.
[The Ragnarök audio team](https://www.asoundeffect.com/god-of-war-ragnarok-game-audio/)
discusses preserving a recognisable sound for returning attacks.
[Riot’s clarity guide](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/)
explains how to give urgent events priority when abilities overlap.

**Try it here.** Say the move aloud. A short intake followed by a hard
clack suggests one concentrated strike. A rushing exhale suggests a sweep.
Keep the intake or rush on a miss. Let the struck material supply the clack.
For a group, show each struck target and listen for one coherent beat.
Make sure damage to the Traveller still cuts through it. Compare with
[the current mix](../audio/playback.md#what-plays).

### 5. Spend the biggest effects where they matter

In [The effects of juiciness in an action RPG](https://www.sciencedirect.com/science/article/pii/S1875952118300879),
3,018 players experienced one of four feedback settings. The medium and
high settings outperformed both extremes on reported experience and time
played. The study compared packages of effects in one game. It cannot
choose a pause length or effects percentage for ours.

[Lin and colleagues](https://arxiv.org/pdf/2208.06155) used player reviews
and comparisons across games to identify promising factors including
hitstop, sound and camera behaviour. Treat those associations as test
ideas. [Sakurai’s Eight Hit Stop Techniques](https://www.youtube.com/watch?v=tycbMSjDDLg)
offers examples of varying a brief freeze on impact. The
[Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/avoid-or-provide-option-to-disable-any-difference-between-controller-movement-and-camera-movement/)
recommend avoiding or allowing players to disable camera shake.

**Try it here.** Establish a clear hit with a stationary camera first.
If testing hitstop, compare against zero with the same inputs. Define
which actors, timers and inputs pause. Use at most one pause per sweep
so larger groups do not make the controls feel slower. Check what happens
when another creature is about to hit the player. A pose held longer
inside the existing recovery is a separate, cheaper experiment.

For a quick hands-on exercise, the [Virginia Tech Game Dev Club demo](https://game-dev-club-at-vt.itch.io/game-feel)
lets you move, jump and shoot while stepping through changes with the
arrow keys. Try predicting which change will affect your next input.

## A comparison we can run now

At revision `bd5344d`, the [tuning](../../data/tuning.json) and
[swing resolution](../../internal/sim/attack.go) give these playtest
values. Tick 0 is the accepted press. There are 60 ticks per second.
Reach starts at the front of the Traveller’s body. Damage is before bonuses.

| Move | Can first connect on ticks | New swing after hit / miss | Reach | Base damage | MP |
| --- | --- | --- | --- | --- | --- |
| Basic attack | 8–11, once | 24 / 21 | 32 px | 10 to one | 0 |
| Heavy Strike | 8 | 24 / 21 | 32 px | 20 to one | 8 |
| Palm Strike (Palm Wave in the UI, Sweep in code) | 8 | 24 / 21 | 64 px | 10 to each | 6 |

The difference between tick 24 and tick 21 is 50 ms of extra time
before another attack after a hit. It does not imply a world freeze.
Both learned moves spend MP once on start, including a miss.

**First test.** Approach one target so it first overlaps the 32 px attack
on tick 9. Basic can connect then. Heavy has already missed. Repeat with
overlap on tick 8 as a control. Ask when the player thought contact
happened. If the boundary feels unfair, compare a clearer end to the
strike pose with a separate trial of a wider contact window. The latter
changes gameplay. Keep damage and recovery fixed in either trial.

**Test the group read.** Use the [playtest starts](caelbridge-expedition/playtest.md)
`make orchard` for Palm Wave and `make sluice` for Heavy Strike. Tap Y on
a controller or L on a keyboard. For a matched comparison, start two
`make reedbank` runs and learn a different skill in each. Keep attributes
and target positions alike. Include a bystander outside reach. Ask which
creatures will chase before they start moving.

**Test repetition.** Compare first impressions with a few minutes of
ordinary hunting. Alternate which version people play first. Try the
available 100%, 50% and 0% skill effects settings and a separate muted
pass. Record missed warnings, unexpected whiffs, early follow-up presses
and sounds that become tiring. Ask which move the player would keep using
and why. Follow the [animation review guide](../art/animation-guide.md#review-a-candidate)
to inspect the disputed moments. Replays can establish timing. A player
on a controller has to judge comfort.

## A brief for the next skill

| Question | Worked example — Rivet Lance, a proposal |
| --- | --- |
| What does the player do differently? | Keep a dangerous foe near the tip of a straight thrust. A close hit still works, and careful spacing earns a stronger hit. |
| When would another skill win? | Use Heavy Strike when crowded up close. Use Palm Strike to catch a group. The lance only hits the first foe. |
| What makes the press readable? | The elbow draws back and a brass sleeve slides open. A narrow extension shows the line of attack. |
| How can the player learn the sweet spot? | A bright collar marks the outer section. Only a confirmed tip hit snaps the collar shut with a second click. A close hit gives ordinary recoil. A miss vents air. |
| What can go wrong? | An easy, safe bonus could displace Heavy Strike. A vague tip boundary could make successes feel random. Compare near and far hits on large and small targets. |
| What would convince us? | After a few attempts, players deliberately adjust their distance and can predict the result with sound muted. They still choose another attack when a foe closes in. |

For a new brief, also record the movement allowed during each phase, the
first and last contact ticks, the first legal follow-up, resource cost,
behaviour on rejection and the effect of landing mid-swing. Leave values
open until there is a specific comparison to make.
