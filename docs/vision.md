# Game vision

See the [studio direction](studio-direction.md) for the latest full-game decisions and differences from the playtest drafts.

Working title: *Beyond the Aetherline*.

Lines marked **Decided** come from the project owner. Lines marked **Proposal** are
suggestions that still need a decision.

## Pitch

**Decided:** A 2D side-scroller where the player grinds to unlock skills. Players gain
experience from monsters, earn loot from bosses, and follow quests. Classic MapleStory
inspires the gameplay style.

The game borrows the genre and its loops. It uses its own world, classes, monsters,
names, and art.

## Player fantasy

**Decided:** You are a frontier explorer. You venture into unfamiliar places and
sometimes find enemies you aren't strong enough to handle yet. You can head back to
familiar ground, fight monsters to gain levels and unlock skills, then return ready
to push farther into the world. You can also risk crossing a dangerous area. Beyond
it, you might discover a hunting ground that suits your current level.

**Decided:** People respect adventurers as heroes because they push the frontier
forward. They explore dangerous territory and open routes that others can follow.

**Decided.** Each character charts the frontier and keeps an
[Adventurer’s Journal](design/exploration.md). Discoveries reward curiosity.
Players can advance through the game and the Commission without completing
collections.

**Decided.** You can cross several hunting grounds between towns. Some
[routes](production/world-map/journeys.md#wilderness-between-settlements)
have no hidden paths at all. Finding one should still surprise you after
you’ve explored several regions.

**Open:** Could some adventurers later become villains?

## Exploration anti-goal

**Decided:** The game fails the explorer fantasy if players always reach each area
strong enough to clear it on their first visit.

## First playable

**Decided:** One short expedition starts in familiar hunting grounds and leads to a
crossing where the monsters are tough to fight at the starting level. The player can
turn back, reach level 1, and choose Heavy Strike for a single tough monster or a
sweeping melee attack for a group. They can return to the crossing with that skill,
or slip past the monsters on their first visit and discover another hunting ground
suited to their current level.

**Decided:** Stage the movement playtest at a frontier pumping station. The maintenance
yard is familiar hunting ground. An old steam pipe spans a ravine, with a tough
monster roaming the pipe. Beyond it, smaller creatures gather at a sheltered spring.
Revisit the choice of the game's starting area after the playtest.

Watch a player attempt the crossing on a gamepad. Ask where they meant to land and
whether the jump and recovery from a hit felt controllable. Then ask which routes
they saw and why they pressed on or turned back.

## World and art direction

**Decided:** The world's aesthetic is aetherpunk. Koi-shaped ferries carry passengers
and freight through bright blue skies. Dark-purple liquid mana flows through clear
pipes and supplies lift directly. The hull glides steadily, with a slight tilt of
the fins to steer. In steam machinery, arcane stones and runes heat the water.

**Decided:** Wildlife can be wholly organic. People build machines that borrow
from nature, whether a whole silhouette or a movement that suits the job.
The world-art brief lives in the [style guide](art/style-guide.md).

**Proposal:** In steam machinery, use brass, copper and dark iron, with glowing
teal or violet runes and crystals where the water is heated. Steam can carry
a faint arcane tint near its source.

## Core loop

**Decided:**

- Defeat monsters to gain experience.
- Gain levels and choose which job skills to learn or improve.
- Defeat bosses to get loot.
- Complete quests.

## Quests

**Decided:** Each area has a main quest that tells a local story. Finishing it offers
an optional follow-up quest that points to the next area. Players can travel there
while the local story is unfinished and can follow the lead whenever they like.

**Open:** Whether a larger story connects the areas, whether to include side quests
or repeatable tasks, and how quests recognize discoveries made before accepting them.

## System design order

**Decided:** Design movement and world navigation first, then combat, then progression.
Movement determines which encounters an explorer can slip past. Combat establishes
how those enemies fight, and progression determines what changes on a return visit.
See the [systems index](design/README.md).

## Full-game progression

**Decided.** Characters can reach [level 200](design/progression.md#full-game-level-cap).
Ordinary hunting ranges [overlap across regions](production/world-map/levels.md#review-record)
so adventurers can choose where to train. The first playable keeps its own scope.

**Decided.** Players can keep moving into new territory through level 200
and play there at the cap. The [family visits](#jobs) at 30 and 70 are
the exception to the general rule that returning to earlier regions is optional.

## Jobs

**Decided:** A job is the character's starting class or a later specialty. The first
playable has one starting job with a melee basic attack. Future jobs include ranged options.

**Decided.** The first playable gives the character a job at level 0.
In the [full game](studio-direction.md#characters-and-jobs), characters
start classless and choose a permanent job in Caelbridge at 10. They
advance in the same family home at 30 and 70, then in the frontier
at 120. Each job has roughly five to seven skills.
Players choose which skills to unlock and which to raise first. They can reach
the maximum level of every skill in a job during that job.

**Decided:** Each character level-up grants 1 skill point for job skills and
5 attribute points to distribute among Strength, Dexterity, Intelligence,
Vitality and Luck. The [first playable](design/progression.md#attributes)
uses Strength for melee damage and Vitality for maximum health. In the
[full game](studio-direction.md#combat-and-growth), each skill scales
individually.

**Proposal:** Define jobs, skills, and skill trees as data so agents can add a job
without changing the engine.

## Equipment

**Decided:** A character's job defines their outfit and silhouette. Advancing to
a new job changes their look. Two adventurers with the same job should be easy to
recognize as peers and easy to tell apart by their weapons, colours, hair and
accessories. Some equipment can affect stats without changing the character's look.

**Open:** Which accessories show on the character and which colours players can change.

The design lives in
[Layered character system](pre-production.md#layered-character-system).

## Platforms

**Decided:** Nintendo Switch is the main target. PC also runs the game.

Facts that affect this:

- Ebitengine supports Nintendo Switch through a closed-source port. You get it only after
  you sign Nintendo's developer agreement. Apply through the Nintendo Developer Portal.
- A Switch build is not a plain cross-compile. Go does not support Switch officially, and
  Ebitengine handles it with a native compile step.
- Check whether the port covers Switch 2, and which hardware you target.

**Decided:** The game renders at 640x360 and scales up by whole numbers. Characters are
about 48 px tall.

**Proposal:** Build and test on PC. Design for Switch from day one: gamepad-first input,
1280x720 handheld and 1920x1080 docked output, and the Switch performance budget.

## Multiplayer

**Decided:** Plan for multiplayer. The kind of multiplayer is not settled.

**Proposal:** Build the game simulation so it can later run on a server:

- Keep game logic separate from rendering and input.
- Turn player input into commands that the simulation consumes on each tick.
- In single player, run the simulation in the same process.

This keeps local co-op, small online parties, and a shared online world all possible.
Online play on Switch also has Nintendo platform rules to check.

## Not decided yet

- Multiplayer kind and size.
- The open story and quest questions listed under [Quests](#quests).
