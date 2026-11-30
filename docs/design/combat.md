# Combat

Status: draft

## Overview

The player fights monsters for experience and bosses for loot. Combat builds on
movement because approaching an enemy, getting past it, and turning back all
happen on the same terrain.

## Basic attacks

**Decided:** The first class starts with a melee basic attack. Its reach matters
at the crossing because the player must get close enough to strike. Future classes
can attack at range. The pursuit rule applies whenever either kind of attack hits.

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

## Open question

How can a player recognize that a fight is going badly while there is still time
to retreat?

## Acceptance criteria

- [ ] With the starting class, use the basic attack just beyond melee reach, then
      repeat within reach of the same monster. Only the second attack deals damage.
- [ ] Pass an ordinary monster, then brush against it. Verify that it keeps
      roaming after both encounters. Swing and miss, then land a hit that it
      survives. Verify that it starts chasing only after the attack connects.
- [ ] Clip a monster mid-jump. With the controls released, observe a small shove
      away from it. Repeat the same jump and steer after contact. Verify that the
      landing position changes in the direction of the input.
- [ ] Clip a roaming monster during a jump and move clear on landing. Health drops
      once, even if the player brushes another monster during the protection window.
      After the window ends, touch a monster again and verify that health drops again.
- [ ] On a dangerous crossing, engage a monster, break away while still alive, and
      use the retreat route established in the navigation design.
