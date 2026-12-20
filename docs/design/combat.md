# Combat

Status: draft

## Overview

The player fights monsters for experience and bosses for loot. Combat builds on
movement because approaching an enemy, getting past it, and turning back all
happen on the same terrain.

## Basic attacks

**Decided:** The first job starts with a melee basic attack. Its reach matters
at the crossing because the player must get close enough to strike. Future jobs
can attack at range. The pursuit rule applies whenever either kind of attack hits.

## Mana and attack recovery

**Decided.** Heavy Strike and Palm Strike cost mana (MP) per use and have
no cooldown. Once the swing recovers, a fresh press can start the next
swing if the player has enough MP. A rejected press spends nothing.

**Playtest assumption.** Palm Strike refers to the group skill shown as
Palm Wave in Skills and Sweep in the expedition. The basic attack stays
free. Try charging once when the swing starts, even on a miss or when
the sweep hits several monsters.

**Open.** Tune each skill's MP cost, the starting pool and mana recovery in
`data/tuning.json`. Ordinary hunting should be sustainable without frequent
potions. See [Combat and growth](../studio-direction.md#combat-and-growth).

## Monster pursuit

**Decided:** By default, monsters roam until the player lands an attack on them.
A surviving monster then chases the player who hit it. Passing close by or
taking contact damage leaves the monster roaming.

## Contact damage

**Decided:** Touching an ordinary roaming monster costs the player health. This
includes clipping the monster during a jump. The hit shoves the player a short
distance away from the monster. In the air, the player can still steer where
they land. After a contact hit, the player is
briefly protected from further contact damage, long enough to land and move clear.

## Health bars

**Decided:** The player's health bar stays visible throughout exploration and
combat.

**Decided:** When the player first hits a monster that survives, a health bar
appears above that monster and follows it as it moves.

At the pumping station, ask whether the player could read both bars in time to
decide whether to keep fighting or retreat.

## Acceptance criteria

- [ ] With the starting job, use the basic attack just beyond melee reach, then
      repeat within reach of the same monster. Only the second attack deals damage.
- [ ] Try each learned skill with enough MP for two uses. Hit, then press
      again on the first tick the swing recovers. Repeat after a miss.
      Both follow-ups start immediately. Verify one charge per swing,
      including when the sweep hits two monsters.
- [ ] Try each skill with one MP less than its cost. Verify no swing or
      charge. With exactly the cost, use it once, then land a basic attack
      at zero MP. Restore enough MP and use the skill again after recovery.
- [ ] Pass an ordinary monster, then brush against it. Verify that it keeps
      roaming after both encounters. Swing and miss, then land a hit that it
      survives. Verify that it starts chasing only after the attack connects.
- [ ] Clip a monster mid-jump. With the controls released, observe a small shove
      away from it. Repeat the same jump and steer after contact. Verify that the
      landing position changes in the direction of the input.
- [ ] Clip a roaming monster during a jump and move clear on landing. Health drops
      once, even if the player brushes another monster during the protection window.
      After the window ends, touch a monster again and verify that health drops again.
- [ ] Check that the player's health bar is visible on safe ground and stays
      visible on approaching a roaming monster. Take a contact hit and verify
      that the player's bar drops and the monster has no visible bar. Land a hit
      that the monster survives. Verify that its bar appears overhead with the
      health remaining after the hit and follows it as it moves.
- [ ] On a dangerous crossing, engage a monster, break away while still alive, and
      use the retreat route established in the navigation design.
