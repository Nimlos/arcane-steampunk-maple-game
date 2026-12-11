# Game data

The game builds these files into its binary. Change one, then run the game
again; `ARCANE_TUNING=data/tuning.json go run ./cmd/game` reads it from disk
instead, and stops with an error that names the file when the file is invalid.

## tuning.json

The box playtest's tuning. Every value is a whole number above zero, and an
unknown or missing key is an error. Speeds are in sub-pixels per tick: a pixel is
256 sub-pixels, and the game runs 60 ticks a second.

| Key | Meaning |
|---|---|
| `player.width_px`, `player.height_px` | The player's body, in pixels. |
| `player.walk_speed` | How far the player walks in one tick. |
| `player.jump_speed` | The player's upward speed when a jump starts. Keep it a multiple of `gravity` so a jump lands on the tick it reaches the ground. |
| `player.gravity` | The downward speed an airborne player gains each tick. |
