# Movement and world navigation

Status: draft

## Overview

Monsters roam the side-scrolling map. At a dangerous crossing, the explorer can watch
a monster move, time a jump, and try to land on the ground beyond it. Turning back
to train is also an option. The hunting ground on the far side may suit the
explorer's current level.

## Open question

What happens if the player clips a monster during a jump?

## Acceptance criteria

- [ ] Starting at a level where the enemies on a route are too strong to clear,
      demonstrate both paths in separate runs: retreat to familiar ground, and
      cross the route to reach monsters the same character can handle.
- [ ] At the starting level, time a jump over a roaming monster at the crossing.
      Land on the far side and continue along the map while the monster is still alive.
