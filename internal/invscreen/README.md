# Inventory 02 screen

`Layout` returns the display list of the five-tab grid. `cmd/game` draws it.

## Captures

The #224 assembly shows Gear with the first cell focused. The game captures the
same state at two scales:

- 640x360: `card-259-heavy`, snapshot `inventory-gear-first`;
- 1280x720: `ui-menu-lists`, snapshot `fits`.

All 18 scenario files are used and the only 1920x1080 one, `ui-menu-sizes`, has
no free snapshot slot, so the 3x picture of this state is an enlargement. The
game draws everything, live text and focus included, on its 640x360 screen and
presents it at whole scales with nearest filtering. `TestInventoryReviewScales`:

- checks that the 2x capture is exactly the 1x capture, nearest-scaled;
- checks that the game's own 3x capture, `inventory-long-name`, is
  nearest-scaled and matches the 1x capture pixel for pixel outside the focused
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
