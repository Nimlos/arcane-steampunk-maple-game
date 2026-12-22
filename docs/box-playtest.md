# Box playtest: play and restart the expedition

The grey-box pumping station has three areas from left to right: the yard, where
the player starts, the pipe, where the tough monster patrols, and the spring. There
are two ways to reach the spring, and the game doesn't point to either one. You can
restart at any time without relaunching the game.

Start this playtest with `make pump` or `ARCANE_EXPEDITION=pump arcane_play`
on the Mac. A normal launch starts in [Caelbridge](production/caelbridge-expedition/playtest.md).
For manual headless captures of the files in `scenarios/`, pass
`-env ARCANE_EXPEDITION=pump` to the capture host before `--`.

## Controls

| Action | Keyboard | Gamepad |
|---|---|---|
| Walk | Left and right arrows | Left stick or d-pad |
| Jump | Space | A (bottom face button) |
| Basic attack | J | X (left face button) |
| Learned skill | L | Y (top face button) |
| Open the skill choice at level 1 | Enter | Start (press) |
| Choose an option, learn it, or close the choice | Left and right arrows, Enter, Escape | Left and right, A, B |
| Switch rooms during play | 1, 2, 3 | LB and RB |
| Cycle the look: grey box, traveller, traveller over the collision box (drawing only) | V | none |
| Restart the current room | Hold R for one second | Hold Start for one second |
| Open or close the UI study's menu (pauses the world) | Tab | Back |
| Open the [illustrated HUD study](../internal/combathud/README.md) | 8 | — |
| Move in the menu, change tab | Arrows, Q and E | D-pad or left stick, LB and RB |
| Open an entry's dialog, back out | Enter, Escape | A, B |

The Skills tab uses the current run. The separate HUD study shows sample
meter levels. Release any buttons held when closing the menu before using
them in the game.

## Routes

**Level 0: slip past the tough monster.** Walk right from the yard and jump the
block and the yard's monsters. Wait at the foot of the pipe until the tough monster
walks toward you, then jump onto the pipe and over the monster while it comes
closer. Keep walking right and drop into the spring. No attack, skill, or level is
needed.

**Level 1: train, then fight.** Turn back from the pipe and defeat three ordinary
monsters in the yard with the basic attack. That reaches level 1 (10 XP each, 30
needed), and a skill point shows in the strip. Press Start or Enter, choose a skill,
and learn it with A or Enter. The basic attack stays on X or J.

**MP and the skills.** The strip shows your MP as `MP n/max` beside the attack
prompt. Each skill has no cooldown: Heavy Strike costs 8 MP and Palm Wave (Sweep)
costs 6 MP, shown on the choice screen, and the cost is spent once when the swing
starts, hit or miss. The skill slot reads READY when a press starts it, WAIT while
the swing is still recovering, and NEED n MP (dimmed) when you can't pay yet; MP
recovers on its own. The basic attack always works, even at 0 MP. The same
applies in the practice arena, in all three routes, and after a restart, which
refills MP.

- **Heavy Strike:** stand on the yard's ground just short of the pipe's end. The tough
  monster can't reach you there, but you can hit it when it comes to the end of its
  patrol. Use Heavy Strike when the strip says READY and the basic attack in between
  until the monster is defeated. Then cross the pipe to the spring.
- **Sweep:** cross the pipe as at level 0, then use the sweep when two of the spring's
  monsters stand within its wider reach.

## Glasswater look

In the traveller looks (`V`) the expedition draws the approved Glasswater scene. See
[glasswater-expedition.md](glasswater-expedition.md).

## Restart

Hold R, or Start on a gamepad, for one second (60 ticks). A meter fills at the top
right of the world while you hold it. If you let go early, nothing happens. On the
60th tick you are back in the yard at level 0 with full health, no XP, no points, and
only the basic attack. Every monster is back at its marker with full health. No swing,
hit, protection, chase, respawn timer, or skill choice carries over into the
new run. The game reuses the map and tuning it loaded, including the `ARCANE_MAP` and
`ARCANE_TUNING` overrides. Let go of the button before you restart again. Pressing
Start also opens the skill choice at level 1, and holding it still restarts.

The first time in a run that you stand in the spring, the banner "YOU REACHED THE
SPRING" shows for two seconds. The game doesn't pause. If you go back to the yard and
return, the banner doesn't show again. After a restart, it shows again on your next
arrival.

## Tested revision

The ticks in the table below come from commit `73d8bfb` (card #282), which has no
skill cooldowns, with that commit's `data/tuning.json` and
`data/maps/box-expedition.tmj`. The restart hold (60 ticks) and the spring banner
(120 ticks) are provisional constants in `internal/sim/restart.go`.

`go test ./internal/replay -run Routes -v` plays all three routes in one session,
with real commands and a restart between each pair. It reports these ticks:

| Route | Result |
|---|---|
| Level 0 | Stands in the spring on tick 369. The tough monster never touches the player, and the player never swings. |
| Heavy Strike | Approaches the pipe, retreats, trains to level 1, learns Heavy Strike, and hits the tough monster 4 times with it before defeating it. Stands in the spring on tick 3323. |
| Sweep | Trains, learns the sweep, crosses, and hits 2 spring monsters with one sweep by tick 1170. |

Historical note: card #79 first tested these routes at commit `2b1f1b8`, based on
`main` at `7cf6b3e`, when the skills still had cooldowns. The table doesn't show that
commit's ticks.

The routes use no debug removal, injected XP, teleport, or forced monster position.
If a route fails, the test names the route and the failing tick. The owner judges
the feel and how players find the routes in #87.
