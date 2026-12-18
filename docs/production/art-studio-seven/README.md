# Seven menu and HUD studies · review 1

[Owner review queue](https://github.com/users/Nimlos/projects/2/views/3) · [Concepts and controls](../../ui/README.md) · [Native captures](https://github.com/Nimlos/arcane-steampunk-maple-game/tree/da65e7e726e3e88d5b0958a61eb3b3c354a7aed5/reviews)

The owner authorised visual production ahead of #119. The seven decisions
are independent. No runtime files, palette roles or factory permissions change.
Leave #121–127 blocked pending explicit acceptance and verified delivery.

## Run locally

From the repository root with the project environment and Git history available,
fetch the visual review branch for the original comparison captures. The builder
reads its pinned commit and writes one offline file. In a worktree use the main
checkout's Python environment for verification.

```sh
git fetch origin visual-reviews
sha256sum -c docs/production/art-studio-seven/inputs.sha256
python3 docs/production/art-studio-seven/build.py
.venv/bin/python docs/production/art-studio-seven/verify.py
```

Open `/tmp/art-studio-seven.html` in Chromium. Select a screen, then use
**Show concept** to compare without losing selection. Changing screens resets
the sample state. Choose 1× for native pixels. The two larger views use integer
scaling. The original HUD concept was captured at 1920 × 1080.

## Asset and review notes

Each new study under [art studies](../../art/studies/) includes its Lua,
native PNG and placement notes. All sources belong to this project. The
assembly loads the original interactive HTML, adapts the draw calls and uses
the Settings trim, the Character equipment strip and bundled Liberation Serif.
The original reference bitmaps appear only in the comparison. The ten new
studies use local colours pending review.

| Studio | Consumer | What to check |
| --- | --- | --- |
| #216 Inventory | #121 | Inventory goods and Character gear share the grid. Try both ring comparisons, pin a stack and inspect Junk. The merchant owns bulk sale. |
| #217 Skills | #122 | The action strip has 24 cells. Try six jobs, Palm Wave, Heavy Strike and Bindings. The traveller and two attack strips use First Crossing timing from the UI study. Later jobs share demonstration movement. |
| #218 Journal | #123 | Shared numbered seals follow the slot through tracking, replacement and the Journal HUD preview. Check the giver, location and keep-quest default. |
| #219 HUD | #124 | Console and daylight Reedbank use a fixed combat pose. The example Dewclaw uses 2× scale for clarity. The Settings warning stays visible with effects off. Try the timers, Z and X together and three quest shortcuts. Q opens Journal. |
| #220 Map | #125 | World and region plates start at (10,40) with seven marker types. Inspect either ferry exit and go back. Local views reuse the three full landscape targets with the concept crops. Both city views share Caelbridge. Geography is provisional. |
| #221 Professions | #126 | Check the 33 tools and material icons, active disciplines, station requirements and training. Recipe icons use their own smaller shelves. |
| #222 Social | #127 | Public seals follow roster identities. Blocked and offline rows suppress public emblems. Test the presence preview, switching characters, requests and empty lists. Data stays in the browser. |

The director requested stronger contrast for the creature and controller
prompts, matching portal dots, the brass footer, circular action rims and
more space for Journal and Inventory labels. The corrected 640 × 360
assemblies cleared visual review. The browser check exercises all seven
screens, including animated frames, both modifiers, Journal links, trainer
and privacy states. It cannot certify hardware input or handheld readability.

The generated HTML includes the font licence. Keep the approved art lock
unchanged. After owner acceptance, record the exact revision and any remaining
exceptions before merging assets and verifying the consumer handoff.
