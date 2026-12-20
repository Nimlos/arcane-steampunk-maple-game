# Skills 03 screen

`Layout` returns the display list of the Skills tab; `cmd/game` draws it.

## Controls

| Action | Controller | Keyboard |
|---|---|---|
| Skill | Up, Down | Arrows |
| Job (wraps) | ZL, ZR | C, Space |
| Upgrade (Cancel is focused first) | A | Enter |
| Bindings; assign; clear slot | X; A; Y | X; Enter; Y |
| Pause the preview | Y | Y |
| Character | B | Esc |
| Review: six or two jobs, resetting spends and bindings | none | F7 |

## Captures

All 18 scenario files are used, and the 2x and 3x files have no free snapshot
slot. The game's captures are at 640x360:

- `card-259-palm`: `skills-palm-{startup,action,recovery}` and
  `skills-two-jobs`, the assembly's state;
- `card-259-heavy`: `skills-heavy-{startup,action,recovery}`;
- `melee-defeat`: the six-job scroll, spends and the refused passive;
- `melee-moving`: the swapped bindings.

`TestSkillsReviewScales` writes `skills-two-jobs-{1x,2x,3x}.png` and
`skills-beside-assembly-{1x,2x,3x}.png` (game left, assembly right), nearest
scaled from the native capture. All paths must be absolute:

    SKILLS_FRAMES=/round/frames SKILLS_REFERENCE=/refs/skills-03-1x.png \
      SKILLS_REVIEW_DIR=/some/dir \
      go test ./internal/menu -run TestSkillsReviewScales -count=1 -v

## Differences from the assembly

Compared at two jobs, Palm Wave focused, preview paused 340 ms in.

| Element | Assembly | Game |
|---|---|---|
| Navigation | L and R | Q and E, the keyboard prompts |
| Level | Lv. 12 | Lv. 8, as Character shows |
| Job prompt | Q / E | ZL / ZR (C / Space): L and R change tab |
| Spend dialog | A confirms | Cancel is focused first; Left or Right, then A |
| Bindings dialog notes | One line | Two lines: the swap note and `B stays on Jump.` |
| Skill points mark | Outlined star | The trim's diamond |
| Text, rounded corners, circles | Browser anti-aliasing | Pixel edges; text may sit 1px apart |

Later jobs have no approved poses of their own. They share idle and run poses,
with drawn sparkles and a ward ring, as the interaction study does.
