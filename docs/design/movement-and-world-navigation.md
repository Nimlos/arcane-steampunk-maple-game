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

**Decided.** Connected side-scrolling maps have exits built into their
surroundings, such as a path beneath a willow, a cave mouth or a bridge.
A subtle cue identifies the entrance. Tap Up at the exit to change maps.
Walking through or getting knocked into it never triggers travel on its own.

**Minimap.** Track the character on the current map. Show ordinary terrain,
platforms and exits on first entry. Use the same blue dot for every visible
exit, regardless of danger, destination or type. Reveal secret paths and
entrances only after this character finds them. Discovered secret exits use
the same dot. Leave monsters and gathering nodes off the minimap. Players
can switch between compact, expanded and hidden views.

**World map.** Start each character with a Meridian Commission chart of
established settlements, major geography and known transport routes.
A charted route still requires station discovery before use. Reveal individual
hunting grounds and their connections through exploration. Show the area
name, a short description, known connections and monster level range for a
discovered hunting ground. Preserve unknown destinations and secrets until
discovery. See [Discovery and the Adventurer’s Journal](exploration.md).

**Open.** Settle the precise HUD placement, artwork, controls for changing
map views and exit prompt wording during interface design.

## Reef ferry

**Decided.** Take the scheduled ferry from the Basalt shore to the
Reef shallows on the [optional Reef route](../production/world-map/levels.md#reef-ferry).
Discover the departure dock to board on the first visit. Neither a prior
visit to the reef nor a tidal crossing is required. Show the departure
countdown under the [travel rules](../studio-direction.md#recognition-and-discovery).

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
- [ ] Start a fresh character. Check that the Commission chart shows major
      settlements and routes while the unexplored hunting ground stays hidden.
      Visit it and verify its details and the connection back.
- [ ] With a character who has never visited the reef, discover the
      Basalt shore dock and check the departure countdown. Board the
      scheduled ferry and reach the reef without crossing on foot.
- [ ] In a map with several exit types, compare their identical blue dots.
      Discover a secret path and exit, re-enter and check that they persist.
      Check another character on the same account has neither discovery.
- [ ] Cycle through compact, expanded and hidden views. Verify that neither
      nearby monsters nor a hidden ore vein appears as a minimap marker.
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
