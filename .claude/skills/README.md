# Project skills

Claude Code loads every skill in this folder for anyone working in this repo.

## Project skills

Written for this project.

| Skill | Use it for |
|---|---|
| `art-direction` | Working with the owner on the art lock: the style guide, palette, concept sheets, and golden set; briefing art and filing art issues |
| `art-refinement` | [Polishing new art and redrawing existing sprites](art-refinement/SKILL.md) with the Traveller and monster animation references at 1× |
| `game-direction` | Working with the owner on what the game is: the vision, the systems and their design documents, scope, and filing design cards |
| `level-designer` | [Planning or reviewing a side-view layout](level-designer/SKILL.md) with [three interactive comparisons](../../docs/production/level-layout/review.html) of landings, hunting routes and crossings |
| `job-designer` | [Designing a job, skill kit or advancement](job-designer/SKILL.md) with [class design research and five family comparisons](../../docs/production/job-design.md) |
| `combat-design` | [Designing or reviewing a player attack](combat-design/SKILL.md) with [three playable references](../../spikes/02-combat/README.md), from controller input and impact to repeated hunting |
| `combat-balance` | [Comparing combat, progression and rewards](combat-balance/SKILL.md) with playable tests, a drop calculator and [research on game balance](../../docs/production/game-balance.md) |
| `enemy-design` | [Designing a monster](../../docs/production/monster-library/design.md) with the owner, checking reuse and previewing requested poses |
| `sprite` | Drawing any pixel art asset with pixelaite's loop, checked against the art lock |
| `background-generator` | Drawing a layered aetherpunk background from an area name or description |
| `foreground-generator` | Drawing platforms, houses, and scenery at player depth from an area or object brief |
| `character-design` | Designing and previewing player characters and NPCs from a role or outfit brief |
| `factory` | Running the software factory on GitHub issues (`/factory run`) |
| `file-card` | Putting a new card on the project board in Backlog, shared by `art-direction` and `game-direction` |

## Ebitengine skills

Copied from the official Ebitengine repo, [`hajimehoshi/ebiten/skills`](https://github.com/hajimehoshi/ebiten/tree/e4c6b0b5804bc74b9b55c4f04aad4193a8a63035/skills),
at commit `e4c6b0b` (2026-11-25). Apache-2.0, like the rest of Ebitengine.

| Skill | Use it for |
|---|---|
| `run-ebitengine-app-headless` | Running the game with no window: scripted input, frame capture, golden images, audio checks |
| `avoiding-blurry-ebitengine-rendering` | Scaling, filters, and text at 640x360 with integer scaling |
| `efficient-ebitengine-rendering` | Draw batching, atlases, offscreen passes |
| `writing-kage-shaders` | Kage shaders, such as rune glow or steam effects |

The text is unchanged except for links. Links that pointed at files elsewhere in the
Ebitengine repo now point at the same files on GitHub at the pinned commit.

`run-ebitengine-app-headless` needs `exp/vmhost`, which ships in Ebitengine v2.10.6. Its
driver was written against commit `7de1780bd`. `exp/vmhost` is experimental, so if the
driver fails to build, compare it with the skill's upstream copy.

To update, copy the four folders from a newer commit, repeat the link rewrite, and
change the commit above.
