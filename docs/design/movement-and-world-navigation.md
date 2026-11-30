# Movement and world navigation

Status: draft

## Overview

Monsters roam the side-scrolling map. At a dangerous crossing, the explorer can watch
a monster move, time a jump, and try to land on the ground beyond it. Turning back
to train is also an option. The hunting ground on the far side may suit the
explorer's current level.

If the jump clips an ordinary roaming monster, the player takes
[contact damage](combat.md#contact-damage).

## Acceptance criteria

- [ ] Starting at a level where the enemies on a route are too strong to clear,
      demonstrate both paths in separate runs: retreat to familiar ground, and
      cross the route to reach monsters the same character can handle.
- [ ] At the starting level, jump cleanly over an ordinary roaming monster at the
      crossing. Land with the same health and continue past the living monster.
      Repeat from the same approach and clip the monster mid-jump. This time the
      player's health drops on contact.
