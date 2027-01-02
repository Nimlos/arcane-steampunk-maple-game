# Veyra · The tea lift

[Visual target](../../targets/veyra-v3.png) · [Pixelaite source](tray.lua) · [Transparent strip](tray.png)

Place this 96 × 64 lift at (912, 212) with full camera scroll. Draw
it over the street and both shaft posts, behind the Traveller. The
guides sit at world x916 and x1003. The walking edge spans local
columns 0–95 on row 44. The trolley takes the first 20 columns and
meets the two serving counters at world y234 and y106.

Hold frame 0 until boarding. The [game](../../../../internal/expedition/tea.go)
moves the whole lift. Play `TeaTray` once for 42 frames of 100 ms each,
counting from zero.

- On frames 0–15 the chipped cup rides up with its handle facing the stall.
- On frames 16–25 the lift rests at y128. The old saucer slides left.
  A steaming cup arrives with its handle facing the rider and slides onto
  the counter.
- On frames 26–41 the empty trolley descends. Another chipped cup
  rolls on at street level. Frame 41 matches the idle pose.
