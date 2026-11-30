# Genre notes: side-scrolling grind RPG

These are proposals to bring to the owner, not decisions. Each idea says why it tends to
work and when to drop it. Check every idea against `docs/vision.md` first: a **Decided**
line there always wins.

The game is a 2D side-scroller on Switch and PC, rendered at 640x360, where the player
grinds monsters for experience, bosses for loot, and quests for progress.

## Moment-to-moment feel

- **Forgiving jumps.** A jump pressed a few frames after leaving a ledge, or a few frames
  before landing, still counts. Why: a missed jump feels like the player's mistake, not the
  game's. Drop it when: precise platforming is the challenge, which it isn't in a grind RPG.
- **Shaped jumps.** Holding the button jumps higher, tapping hops, and the fall is faster
  than the rise. Why: the player controls every arc and lands in time to act. Drop it when:
  jumps are meant to be fixed and readable for every class.
- **Weight on landing.** Each jump and landing has a sound and a brief squash, with dust on
  a hard landing. Why: the character feels heavy without any text. Drop it when: the art
  style keeps bodies rigid on purpose.
- **Camera leads the way.** The camera shows more of the side the player faces and stays
  still through ordinary jumps. Why: the next monster is seen in time, and the screen
  doesn't bob. Drop it when: a map is a single screen.
- **Fair hit boxes.** Only the body takes hits, never a cape, hat, or weapon. With visible
  gear, the hit box must not grow with what the player wears. Why: a near miss looks like
  one. Drop it when: never, while gear changes the silhouette.
- **Attacks start at once.** An attack starts the frame it's pressed. A dodge or jump can
  cancel the end of a swing, never its start. Why: the player hits what they meant, and a
  mistake can still be escaped. Drop it when: a class is built around slow, heavy commits.
- **Packs, and one total.** Monsters come in groups, a skill that hits several of them
  shows each hit, and a combo counter or total shows how strong it was. Why: the player
  feels strong against many. Drop it when: an area is built around single tough enemies.

## Progression

- **Level-up moment.** Experience fills from every kill and quest, extra experience carries
  into the next level, and a level-up has its own sound and a glow on the character. Why:
  progress is felt often, and nothing earned is wasted. Drop it when: never, in this game's
  core loop.
- **Short and long goals overlap.** The next level, the next quest, and the next skill come
  into reach at staggered times, so one always lands soon. Why: there's always a reason to
  play one more fight. Drop it when: never; tune the spacing instead.
- **Growth shows as fewer hits.** An upgrade means a monster falls in one hit fewer, and a
  group the player fled from becomes one sweep. Why: growth shows in the fight, not only on
  the stats screen. Drop it when: numbers stop changing, which a grind RPG avoids.
- **The first skill choice comes early.** Each level gives a point, the first real choice
  comes in the first minutes, and early points can be reset. Why: the build feels like the
  player's own from the start, and an early mistake isn't permanent. Drop it when: class
  advancement is the only choice point.

## Loot and gear

- **Rarity you can see and hear.** A drop glows in its rarity's color, and a rare drop has
  its own sound and a beam. Why: a good find is noticed at once, across the screen. Drop it
  when: drops are rare enough that every one is special.
- **Quick compare.** Pointing at gear shows what it changes against what the player wears,
  with arrows for better or worse. Why: a pickup is a quick choice, not homework. Drop it
  when: gear has no stats, only looks.
- **Gear shows on the character.** Already **Decided** in the vision: every piece changes
  how the character looks. Worn gear is how the player shows off a good find in town.
- **Loot bursts.** A defeated monster bursts into coins and drops that scatter and settle,
  and coins fly to the player. Why: the reward is seen as it happens. Drop it when: loot
  only comes from chests at the end of an area.
- **Bad-luck protection.** A rare drop gets more likely with each kill that misses it.
  Why: a long dry streak doesn't make the grind feel hopeless. Drop it when: drop rates are
  generous enough that streaks are short.

## The world

- **A busy hub town.** A town with shops, a forge, quest givers, and other characters
  moving about. Why: the world feels lived in, and the town is where gear gets shown off.
  Drop it when: the owner wants a lonely world.
- **Fields around the town.** Hunting grounds of rising danger lead out from the town, each
  with its own monsters and its own level range. Why: where the player grinds tells them
  how strong they are. Drop it when: the world is a series of levels instead of a map.
- **Bosses as the loot source.** Already **Decided**: bosses drop the loot. Proposal: each
  boss guards the gear tier of its area, with phases the player learns over repeat fights.
- **Instant retry near a boss.** Death returns the player to a checkpoint close to the
  fight, with a small cost such as lost experience. Why: a hard fight gets tried again, and
  death still matters. Drop it when: the owner wants harsher stakes.
- **Rested bonus.** Time away from the game builds a small bonus to experience. Why: a
  player who comes back after a break catches up a little. Drop it when: the owner wants
  every session to earn the same.

## Goals

- **A quest board.** A few short quests from a board or a quest giver: defeat, gather, or
  deliver, with a marker on the map and a tracker on screen. Why: there's always a next
  thing nearby, and a finished quest is a natural place to stop. Drop it when: the owner
  wants players to set their own goals.
- **Quest kinds.** The vision leaves quest structure **Open**: story quests, side quests,
  repeatable tasks, or all three. Bring these as options, with a recommendation, never as a
  decision.

## Later, once there's a playable

- More areas, quest chains, and dungeons.
- An economy that stays in balance over a long game.
- Crafting that rerolls gear stats.
- Multiplayer: trading, parties, and a shared town need a server. The vision says to plan
  for multiplayer without settling its kind.

## Credit

These ideas draw on the MMO, action RPG, and platformer genre notes in
[Claude Code Game Studios](https://github.com/donchitos/claude-code-game-studios) (MIT
license, Copyright (c) 2026 Donchitos), rewritten for this game.
