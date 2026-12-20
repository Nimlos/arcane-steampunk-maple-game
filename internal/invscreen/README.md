# Inventory 02 screen

`Layout` returns the display list of the five-tab grid. `cmd/game` draws it.

## Captures

The #224 assembly shows Gear with the first cell focused. The matching game
capture is `ui-menu-lists`, snapshot `fits` (1280x720).

All 18 scenario files are used and no 640x360 or 1920x1080 scenario has a free
snapshot slot, so that state has no capture run of its own at 1x or 3x. The game
draws everything, live text and focus included, on its 640x360 screen and then
presents it at whole scales with nearest filtering. `TestInventoryReviewScales`
therefore:

- checks that `fits` is exactly nearest-scaled and recovers its native frame;
- checks that the game's own 1x capture (`hud-attack-ordinary`,
  `inventory-ring-1-empty`) and 3x capture (`ui-menu-sizes`,
  `inventory-long-name`) match that frame pixel for pixel outside the focused
  row, the detail pane and the device prompts;
- writes `inventory-gear-first-{1x,2x,3x}.png`, and
  `inventory-beside-assembly-{1x,2x,3x}.png` with the game on the left and the
  assembly on the right.

All paths must be absolute:

    INVENTORY_FRAMES=/round/frames INVENTORY_REFERENCE=/refs/inventory-02-1x.png \
      INVENTORY_REVIEW_DIR=/some/dir \
      go test ./internal/menu -run TestInventoryReviewScales -count=1 -v

## Differences from the assembly

Compared at Gear, first cell focused.

| Element | Assembly | Game |
|---|---|---|
| Navigation | L and R | Q and E, the keyboard prompts; text sits about 1px lower |
| Category tabs | Gear to Junk with icons | The same icons and labels, within 1px |
| Focus | Gold frame, arrow and soft glow | Gold frame and a smaller arrow, no glow |
| Goods | 13 sample items | The game's 5 Gear stacks, so the first is Riveted Goggles |
| Empty slots | Four-point sparkle | Plain cross |
| Capacity | 24 slots | 20 slots, so the last row has two cells |
| Money | 1,240 | None: the game has no money |
| Title | Mistweave Mantle, Rare, Cape | Riveted Goggles, Common, Head |
| Requirement | Level 6, Any job | Level 1: the game has no job limits |
| Target slot | "Equipped" | The slot's name, so Ring 1 and Ring 2 are told apart |
| Stats | Defence and Dexterity | Attack and Defence, the stats the game's gear has |
| Note | Tradable | "Already equipped.", the item's note or the other ring |
| Favourite marker | Outlined star | Small outlined ring; a marked item shows the approved star |
| Footer | A, X, ZL ZR and B in pills, B is Gear | Enter, X, C Space and Esc in boxes, B is Character |

Goods without an approved drawing show their initials.
