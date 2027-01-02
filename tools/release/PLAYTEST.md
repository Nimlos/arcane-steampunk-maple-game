# Beyond the Aetherline — Desktop playtest

Extract the ZIP first. On Windows, launch Arcane.exe. On macOS, launch Arcane from the extracted folder in Terminal with `./Arcane`. Choose arm64 for Apple Silicon or amd64 for Intel.

## Start at Central Station

If you see the train, walk right and tap Up under the sunlit arch when the floor plate turns gold. In Founders’ Plaza, speak to the Commission clerk for an optional contract or continue past the fountain to the ferry. Use Up to board and again at the left door after docking.

Head right from Glasswater Landing to Reedbank Trail. Defeat three Dewclaws to earn your first skill point. Try Heavy Strike on one enemy or Palm Wave (Sweep) on a group. Hold R or Start for one second to restart the trip. Closing the game clears progress.

## Pumping station

Older builds may open in the yard. To choose this playtest on a build that starts at Central Station, run one of these commands from the extracted folder.

| Platform | Command |
| --- | --- |
| macOS Terminal | `ARCANE_EXPEDITION=pump ./Arcane` |
| Windows Command Prompt | `cmd /c "set ARCANE_EXPEDITION=pump&& Arcane.exe"` |

Press 1 for the expedition, 2 for the jump course or 3 for the arena. On controller use LB and RB. Inactive rooms pause. Hold R or Start for one second to restart the current room. In the arena you start with a skill point. Reset the arena to try the other skill.

## Controls

| Action | Keyboard | Standard controller |
| --- | --- | --- |
| Move | Left / Right | D-pad or left stick |
| Jump | Space | A |
| Travel or inspect in Caelbridge | Tap Up | Tap Up |
| Talk in town or attack in a hunt | J | X |
| Open skill choice | Enter | Tap Start |
| Select | Left / Right | D-pad |
| Learn / cancel | Enter / Escape | A / B |
| Use skill | L | Y |

Tab or Back opens the menu. Q and E or LB and RB change tabs while gameplay is paused. Select an entry with Enter or A, cancel with Escape or B, and close with Tab or Back. Confirm the same area resumes without a jump or attack.

## Spend attribute points

After leveling up, open Character. In Caelbridge, press Y on the profile to reach Attributes. The pumping station opens directly on the Character screen. Press X to edit, use Up and Down to choose a stat, and use Right and Left to adjust your points. Confirm with Enter or A to apply the changes.

Each Strength point adds one point of physical damage. Each Vitality point adds five maximum HP without healing you. Dexterity, Intelligence and Luck record your investment but have no combat effect yet.

## Known limitations

Some gameplay elements still use placeholder geometry. The Windows build has no publisher signature and the Mac builds are not notarized. OS security settings may block launch. Please check movement, room changes, skill selection and restart with a physical controller if you have one.

Please report the version, room, platform, input device and steps for any unexpected behavior.

## If the game closes unexpectedly

Find the newest `crash-*.txt` from the failed run.

- **Windows** — Press **Windows + R**, paste `%LOCALAPPDATA%\beyond-the-aetherline\crashes` and press **Enter**.
- **macOS** — In Finder, press **Shift + Command + G** and enter `~/Library/Caches/beyond-the-aetherline/crashes`.
- **Linux** — Open `~/.cache/beyond-the-aetherline/crashes` or look under `$XDG_CACHE_HOME` if set.

If the game couldn't write there, look for `beyond-the-aetherline/crashes` in your temporary folder (`%TEMP%` on Windows). Review the file for personal information such as names in file paths. Send it privately to the playtest organizer with what you were doing just before the crash.

Nothing is uploaded automatically. A normal exit removes that run's file. A crash before logging starts, a system freeze or a restart can leave an incomplete report or no file. Please mention that in your report.
