# Player HUD

Status: draft

## Overview

The player can check their health and find their gamepad controls while staying
focused on the route ahead. The pumping-station crossing is the first test of
how much vertical space the HUD can use while keeping the route readable.

## Rules

- **Decided:** For the first HUD trial, reserve a dedicated strip across the
  bottom of the screen and draw the world above it.
- **Trial size:** Start with 54 px for the strip at 640×360. The world viewport
  is then 640×306, at the same pixel scale as before.
- **Decided:** The player's health bar is visible throughout exploration and
  combat. A surviving monster's health bar appears over that monster after the
  first hit and follows it. See [Combat](combat.md#health-bars).
- **Proposal:** Put player health on the left, active actions with gamepad button
  prompts in the center, and menu shortcuts on the right. Try the basic attack,
  a learned skill when available, and a menu prompt in the first playable. Add a
  mana bar for either [level 1 skill](combat.md#mana-and-attack-recovery).
  Show the MP cost in the skill choice and flag insufficient mana on the
  action prompt. Neither skill needs a countdown.

## Art direction brief

Mock up the strip on a 640×360 frame of the pumping-station crossing. Show the
player's health at a glance and include an overhead monster bar on the pipe.
Explore type, icons, meter styles, and spacing. Review the frame at handheld size
and check that the player can still see the pipe and the intended landing area.

## Acceptance criteria

- [ ] Run the expedition at 640×360 with the 54 px HUD. Verify that the world
      and the HUD occupy separate areas and that the player health bar remains
      visible while moving from the yard into the crossing.
- [ ] Approach the pipe and attempt the jump on a gamepad. At the approach and
      during the jump, check that the player can identify the intended landing
      area in the remaining world viewport.
