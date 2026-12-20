# Journal 03 screen

`Layout` returns the display list of the screen. `cmd/game` draws it.

## Controls

Up and Down choose a quest; Left and Right, or ZL and ZR (C and Space), the
category. On an active quest A tracks or untracks it and Y asks to abandon it.
X shows the tracker on the HUD study, where B returns here. B returns to the
HUD row that opened the entry, or else to Character. L and R change tab. F7
loads the review sample: four of the sample quests under way, none tracked.

## Captures

`melee-moving` holds the `journal-*` snapshots at 640x360, and
`restart-combat-choice` the `hud-journal-*` ones opened from a HUD row.
`journal-available` matches the assembly's focus and state: Available, the first
quest selected, three slots filled. No snapshot shows Completed: every scenario already holds 16. The menu test
`TestJournalScreenCompletedView` checks it. All paths must be absolute:

    JOURNAL_FRAMES=/round/frames JOURNAL_REFERENCE=/refs/journal-03-1x.png \
      JOURNAL_REVIEW_DIR=/some/dir \
      go test ./internal/menu -run TestJournalReviewScales -count=1 -v

## Differences from the assembly

| Element | Assembly | Game |
|---|---|---|
| Quests | Ten sample errands in two regions | The Journal's sample quests; the capture's Available list holds the one abandoned |
| Scrollbar | Gold | Grey unless the list overflows |
| Note | "Meet them in person to hear their request." | An abandoned quest says to speak with them again, as the interaction preview does |
| Category prompt | Q / E | ZL / ZR (C / Space): Q and E change tab, as on every screen |
| HUD seals | Clicking a filled seal opens its quest | They only show the slots; the HUD rows open their quests |
| Navigation | L and R | Q and E, the keyboard prompts |
| After abandoning | The interaction preview switches to Available with that quest selected, last in its region | The game stays on Active, on the next quest, as the tracker work continues there |
