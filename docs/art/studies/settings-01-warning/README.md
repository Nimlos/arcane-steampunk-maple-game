# Settings 01 landing warning · #200

![Warning layer at native size](warning.png)

[Compare the assembled preview at 1×](../../../production/settings/review/settings-01-assembly.html).
On the [valley plate](../settings-01-plate/plate.png), the amber perimeter
stays continuous in colour and greyscale. Shortening the outer tips of each
chevron by one pixel keeps the marks clear of the lower edge near x 96 and
166. Two rows of red separate the exclamation stem from its dot.

## Placement

Use the full 246 × 122 frame from (0,0) with zero insets. Place pivot (0,0)
at screen (371,80). Hold frame 1 of `Static` indefinitely (1000 ms nominal).
Draw last in the rounded preview at full opacity, independent of lane effects.

* The ellipse at (131,109) has radii 49 and 9. Its `#A01935` centre uses
  alpha 186/255. The opaque `#FFCB81` rim ends at y 118, leaving three
  transparent rows.
* Five opaque `#FFF3B7` chevrons cross y 111 at x 99, 115, 131, 147 and 163.
  The same colour outlines the 16 × 19 badge at (123,83) and draws its
  exclamation mark over opaque `#9B192A`.

## Source and verification

[Original Pixelaite drawing](warning.lua) for this project using the
[Settings roles](../../style-guide.md#settings-01-ui-palette-b).
The [native target](../../targets/settings-01-interface-v1.png) guided
placement only. No imported artwork or font glyphs.

From a session worktree under `.worktrees/`, regenerate and check the file.

```sh
../../.venv/bin/python ../../tools/art/art.py --root "$PWD" study docs/art/studies/settings-01-warning/warning.lua
sha256sum docs/art/studies/settings-01-warning/warning.png
```

Two renders matched SHA-256 `a4ff5adde53f6f50d7a448d4b8925b90837b296ff01d1732ec9017539b7bb839`.
Checked canvas size, the four RGBA values, transparent padding, mark positions
and lower rim coverage across all 99 columns.
