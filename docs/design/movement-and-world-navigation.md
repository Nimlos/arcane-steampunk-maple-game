# Movement and world navigation

Status: draft

## Overview

Monsters roam the side-scrolling map. At a dangerous crossing, the explorer can watch
a monster move, time a jump, and try to land on the ground beyond it. Turning back
to train is also an option. The hunting ground on the far side may suit the
explorer's current level.

If the jump clips an ordinary roaming monster, the player takes
[contact damage](combat.md#contact-damage).

## Map exits and orientation

**Decided:** The world consists of connected side-scrolling maps. A recognizable
exit, such as a portal, signals that using it will take the player out of the
current map. To use an exit, tap Up on the gamepad while at the exit.
The world map shows how maps connect. The minimap shows the player's
position within the current map and tracks them as they move.

**Open:** The appearance of exits, the world map, and the minimap.

## Jump controls

**Decided:** Pressing jump on the gamepad gives the explorer a full jump. A quick
tap and a long hold produce the same jump arc under the same conditions.

## Acceptance criteria

- [ ] Identify an exit before using it. Walk through it, then let a monster knock
      you into it. In both cases,
      keep Up released and verify that the current map stays active.
- [ ] At the exit, tap Up once. Verify that the player reaches the adjoining map
      and that the world map shows the connection between the two maps.
- [ ] Move within a map and check that the minimap marker follows the player. Use
      an exit and verify that the minimap shows the arrival position on the new map.
- [ ] From the same spot on level ground, tap the gamepad jump button on one
      attempt and hold it until landing on another. Keep the movement stick neutral.
      Verify that both jumps reach the same peak height and spend the same time airborne.
- [ ] Starting at a level where the enemies on a route are too strong to clear,
      demonstrate both paths in separate runs: retreat to familiar ground, and
      cross the route to reach monsters the same character can handle.
- [ ] At the starting level, jump cleanly over an ordinary roaming monster at the
      crossing. Land with the same health and continue past the living monster.
      Repeat from the same approach and clip the monster mid-jump. This time the
      player's health drops on contact.
