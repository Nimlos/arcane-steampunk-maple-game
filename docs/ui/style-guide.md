# Interface style guide

Use the [approved studies](README.md) to review composition and interaction.
The numbers and colour samples below describe the studies. Refine them through
handheld tests, localisation and accessibility review.

## Composition

Design at 640 × 360. Check whole-number scaling at 1280 × 720 and 1920 × 1080.
In the full-screen menus, reserve roughly the top 30 pixels for navigation
and the bottom 40 for contextual controls. Keep the centre clear of chrome
on the gameplay HUD so landings, enemies and warning shapes stay readable.

Keep the same tab order across screens. L and R move through Character,
Inventory, Skills, Journal, Map, Professions, Social and Settings. Pair the
current tab’s gold text with an underline and small central glint.

For Skills, Journal, Professions, Social and Settings, put categories on
the left, the selectable list in the middle and details or actions on the
right. Keep the detail pane steady when the player moves through entries.
Character, Inventory and Map give the portrait, item grid or atlas more room.
Use fine brass rules under region headings and between groups of information.

## Type and colour

Use a sturdy serif for headings and prominent values. The studies use Georgia
with serif fallback. At native size, headings typically use 16–19 px, rows and
body text 12–14 px, and secondary labels 10–11 px. Check numerals, accented
names, long translations and missing glyphs with the chosen game font.
Give objectives, costs and action prompts room to wrap before shrinking text.

| Role | Example | Second cue |
|---|---|---|
| Deep indigo panel | `#101029` | Brass edge separates the panel from scenery |
| Warm ivory text | `#FFF1D2` | Larger type for important values |
| Secondary text | `#CCBEDF` | Consistent placement below the title |
| Gold focus | `#FFDA87` | Outline and plum fill `#49304B` |
| Mint status | `#84E7D0` | Label, quantity or plus sign |
| Loss or warning | `#FFAD9B` | Minus sign, warning shape or explicit action |

Use brass corners, small diamonds and restrained aether glints. Let the
illustrations carry richer colour. Keep decoration clear of the text baseline.
Use the same skill silhouette in the skill list, bindings and small buff icon.

## Navigation and feedback

- Keep the selected row visible. Remember selection and scroll position per
  category. Show the scrollbar even when everything fits. A full grey thumb
  means the list fits. A gold thumb shows the visible fraction and position
  when it scrolls. Support controller movement, wheel, track clicks and dragging.
- Order job history from oldest to newest without a position counter. Keep
  a region header above the first visible quest in a scrolled group.
- Show currently available actions in the footer. Make focus, disabled controls
  and selected values distinguishable without colour. B backs out of a
  dialog. Return focus to the initiating control when possible.
- Show before and after values for spending points and swapping gear. Give
  reversible actions their own labels. Default to keeping the quest when
  confirming abandonment.
- Use short looping previews with a pause option. Reduced motion should
  preserve the important pose. Keep enemy warnings legible with player
  effects at both extremes.

## Review a build

Start with the [interaction checklist](README.md). Run each flow on a controller
without a pointer. Check empty, single-page and overflowing lists, a long name,
a full tracker and a cancelled edit. Confirm focus stays visible after moving
or removing the last row. Review static and busy combat at native size and on
a handheld. Browser emulation alone cannot establish physical readability,
input comfort or frame time on the target device.
