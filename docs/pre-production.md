# Pre-production checklist

This document lists what to decide, research, and prove before you write game code.
The goal is a software factory: a repeatable pipeline where agents turn written specs
into code and deterministic art, and a human reviews the results.

Each section has the facts found so far, the open questions, and a proposed default.
A proposed default is a starting point, not a decision. Replace it when you decide.

Status legend: `[ ]` open, `[~]` in progress, `[x]` decided.

## 1. Game vision

You have the vision. Write it down here first, because every other section depends on it.
Agents build what the spec says, so a vague spec produces a generic game.

The decisions so far live in [`vision.md`](vision.md).

- [x] **One-sentence pitch.** A 2D side-scroller where you fight monsters to gain levels
      and unlock skills, hunt bosses for loot, and follow local stories.
- [x] **Inspiration.** Classic MapleStory's gameplay style. Keep the world, names, and art original.
- [x] **Genre and camera.** 2D side view with an arcane and steampunk setting.
- [x] **Core loop.** Fight monsters for experience, gain levels to learn or improve skills, hunt
      bosses for loot, and complete quests.
- [x] **Area quests.** Each area's main quest offers an optional lead to the next area
      on completion. Players can explore ahead. See [Quests](vision.md#quests).
- [x] **Player fantasy.** A [frontier explorer](vision.md#player-fantasy) can turn back
      to train or risk crossing a difficult area to find suitable hunting grounds beyond it.
- [x] **Adventurers in society.** People respect [adventurers](vision.md#player-fantasy)
      as heroes for opening new routes across the frontier.
- [~] **Single player or multiplayer.** Plan for multiplayer. The kind is open, so build the
      simulation so it can later run on a server.
- [x] **Target platforms.** Nintendo Switch first, PC for development and play.
- [ ] **Switch access.** Apply to the Nintendo Developer Portal. The Ebitengine Switch port is
      closed source and needs Nintendo's developer agreement. Check Switch 2 support.
- [x] **Jobs.** The first playable's one job starts with a melee basic attack.
      Future jobs include ranged options. See [Jobs](vision.md#jobs) for advancement and skills.
- [x] **Equipment on the character.** The job sets the outfit and silhouette.
      Weapons, colours, hair and accessories distinguish [individuals](vision.md#equipment).
      See [Layered character system](#layered-character-system).
- [x] **Initial system design order.** Movement and world navigation, then combat,
      then progression. See the [systems index](design/README.md).
- [x] **Scope for a first playable.** One [short expedition](vision.md#first-playable)
      at a frontier pumping station tests how movement feels on a gamepad and whether
      players see a reason to turn back and train or risk the crossing.
- [x] **Exploration anti-goal.** Players should sometimes discover an area before they
      are strong enough to clear it. See the [vision](vision.md#exploration-anti-goal).
- [x] **Route variety.** Vary the number and mix of hunting grounds
      [between settlements](production/world-map/journeys.md#wilderness-between-settlements).
      Leave some routes entirely free of hidden paths.

Keep the game original. Draw on genres and mechanics freely, but use your own world,
names, characters, and art rather than copying a specific existing game.

### Next design steps

- [ ] **Combat numbers (next).** How many hits defeat a normal monster and the tough one,
      and how many hits the player can take. See [Combat](design/combat.md).
- [ ] **First monsters.** What the tough monster on the pipe and the smaller creatures at
      the spring are.
- [ ] **Progression numbers.** The experience needed for level 1, and what each attribute
      point gives. See [Progression](design/progression.md).
- [~] **Exits and maps.** Exit controls and discovery rules are decided. Test map
      presentation and prompts at handheld scale. See
      [Movement and world navigation](design/movement-and-world-navigation.md).
- [ ] **Player HUD layout.** Settle the proposal in [Player HUD](design/player-hud.md).
- [ ] **Gamelint plan.** Update the plan and its cards to match the design.

## 2. Art pipeline with pixelaite

### What pixelaite is today

[pixelaite](https://github.com/forsmark/pixelaite) (MIT license) is art as code:
an agent writes a script, renders it, reads a critique sheet, and edits the script.

| Aspect | Pixel art | Watercolor |
|---|---|---|
| Script | `assets/<name>/sprite.lua` (Lua 5.4 through `lupa`) | `assets/<name>/paint.js` (p5.brush) |
| Runtime | Python 3 | Python 3, Node.js, headless Chrome |
| Output | `frame1.png` ... `frameN.png`, `anim.gif`, `preview.png`, `lint.txt` | Image, frames, preview |
| Determinism | Same script gives the same pixels | Same pixels on the same machine; Chrome versions can differ |
| Animation | Frames, per-frame durations, tags | `meta.frames`, `meta.duration`, `ctx.t` |
| Export | Optional `.aseprite` (needs Aseprite) | None |

Measured cost: about $0.55 per pixel sprite and $1 to $1.75 per watercolor still plus loop,
with one strong model and a render cap of 3 to 4 renders.

### Gaps between pixelaite and a game

- [ ] **No sprite sheet or atlas output.** Pixelaite writes one PNG per frame. Ebitengine
      draws fastest from a packed sheet with sub-images. You need a pack step.
- [ ] **No machine-readable metadata.** The game needs frame rectangles, durations, animation
      tags, an anchor point (the feet), and hitboxes. Pixelaite keeps durations and tags
      inside the Lua script but does not export them as JSON.
- [ ] **No shared palette or style lock.** Each asset gets its own palette. A game needs one
      palette and one light direction across every asset, or sprites look like they came
      from different games.
- [ ] **No tiles.** The pipeline targets characters and props. Tilesets need seamless edges
      and autotile rules (corners, slopes, edges).
- [ ] **Python inside a Go repo.** The factory needs Python and `lupa` installed for art builds.

### Questions

- [x] **Deterministic pixel art (owner decision, 14 December 2026).** Keep Lua
      and Pixelaite. Build reusable drawing and lighting helpers in the game
      repository alongside the existing Pixelaite submodule. See the
      [shared Lua tools](../assets/arcane/README.md).
- [ ] **Which medium:** pixel art only, or watercolor for some things (menus, portraits,
      loading screens). Proposed default: pixel art for everything in the game world,
      because it is fully deterministic. Consider watercolor later for illustrations only.
- [x] **Native resolution.** 640x360, scaled by whole numbers: 2x for Switch handheld
      (1280x720), 3x for docked (1920x1080), 4x for 1440p, and 6x for 4K. Higher output
      resolutions cost nothing. A higher native resolution means redrawing all art.
- [ ] **Other aspect ratios.** For 16:10 screens (Steam Deck) or ultrawide monitors, decide
      between black bars and showing more of the map. Showing more of the map changes
      what players see and can be unfair in multiplayer.
- [ ] **Tile size.** 16 or 32 px. Decide before the first tileset.
- [ ] **Master palette.** Pick one palette (steampunk brass and copper, arcane teal and
      violet) and make the lint step reject colors outside it.
- [ ] **Metadata format.** Proposed default: one JSON file per sheet with frames, tags,
      durations, anchor, and hitboxes, loaded by a small Go package.
- [ ] **Commit renders or rebuild them.** Pixelaite does not commit renders. For a game,
      proposed default: commit the packed sheets so the Go build does not need Python,
      and have CI check that a rebuild produces the same bytes.
- [x] **Layered characters.** Layer visible gear and personal details over the job outfit.
      See [Layered character system](#layered-character-system).
- [ ] **Art budget.** About $0.55 per sprite adds up across hundreds of frames and assets.
      Estimate the asset count for the first playable.

### Layered character system

**Decided:** The job defines the outfit and silhouette. Combine the base body,
job outfit and visible layers at runtime. Only equipment that changes the
character's appearance needs art. See [Equipment](vision.md#equipment).

#### How it fits together

1. **Base body.** One body, split into parts that can sit in front of or behind gear:
   back arm, body, head, and front arm. Skin tone, face, and hair are layers too.
2. **Animation set.** A fixed list of body animations that each visible item must
   support. For example: stand, walk, jump, climb (ladder and rope), crouch, attack
   (swing, stab, shoot, cast), take damage, and sit.
3. **Anchors.** Each body frame defines named points such as `head`, `neck`, `navel`,
   `hand_front`, and `hand_back`. Gear is drawn relative to these points, never to
   absolute pixels.
4. **Layer order.** Each frame lists the draw order of body parts and gear slots. A sword
   can sit behind the body in one frame and in front of it in the next.
5. **Visible slots.** Show the weapon and selected accessories while keeping the
   job's silhouette recognizable. The accessory list is open.

#### Two kinds of gear

- **Rigid gear** moves with one anchor and keeps its shape: hats, face accessories, and
  most weapons. Draw it once, rotated at most into a few angles. It is cheap.
- **Fitted gear** bends with the body: tops, bottoms, gloves, shoes, and capes. It needs
  a drawing for every body frame. It costs the most, so keep the animation set small.

#### Pixelaite changes this needs

- [ ] A shared Lua module for the body skeleton: frames, anchors, and layer order.
      Every gear script imports it, so gear always lines up with the body.
- [ ] A preview that shows the gear on the body, in every frame, so the agent critiques
      the fit and not the item alone.
- [ ] A lint rule that flags gear pixels outside the expected area for its slot.
- [ ] Export of gear layers per frame, plus anchors and layer order, as JSON.
- [ ] **Recolors.** A palette swap turns one drawing into several tiers (iron, brass,
      runed brass). It multiplies variety at almost no art cost.

#### Runtime questions

- [ ] **Compositing cost.** Drawing ten or more layers per character every frame adds up
      with many players and monsters on screen, especially on Switch. Proposed default:
      composite each frame when the appearance changes, cache the result, and draw the
      cached image.
- [ ] **Facing direction.** Flip horizontally for left-facing, and accept that asymmetric
      details (a holster on one hip) swap sides. Drawing both directions doubles the art.
- [ ] **Weapon types and classes.** The weapon type picks the attack animation. Decide the
      weapon types early, because each one adds attack animations to the body.
- [ ] **Multiplayer.** Which job, appearance and visible equipment data must clients
      share to draw the same character?

#### Questions to settle first

- [x] Character height: about 48 px. Pixelaite has only been tested on 20 to 30 px sprites,
      so spike 1 also checks how it does at this size.
- [ ] The exact animation list and the frame count per animation.
- [ ] The slot list, and which slots hide others (a helmet that hides hair).
- [ ] Whether body types or sizes vary. Each extra body multiplies all fitted gear.

## 3. Engine: Go and Ebitengine

[Ebitengine](https://ebitengine.org/) is a 2D engine. It gives you a game loop, image
drawing, input, audio, and shaders. It does not give you tilemaps, physics, UI, or scenes.
You choose or build those.

- [ ] **Versions.** Pin a Go version and a stable Ebitengine v2 release in `go.mod`.
- [ ] **Screen and scaling.** Use `Layout` to render at the native resolution and scale up by
      whole numbers, so pixels stay crisp.
- [ ] **Tick rate.** Ebitengine runs `Update` at a fixed 60 ticks per second by default.
      Keep all game logic in ticks, not wall-clock time, so replays and tests are deterministic.
- [ ] **Collision and movement.** A side-scroller needs platforms, one-way platforms, slopes,
      ladders, and knockback. Options: write your own AABB collision (full control over feel),
      or use a library such as `resolv`. Proposed default: your own, because movement feel
      is central to the genre.
- [ ] **Maps.** Options: author levels in [Tiled](https://www.mapeditor.org/) and load them
      with a Go loader, or generate them from code and seeds. Decide who authors maps:
      you, agents, or both.
- [ ] **Entity structure.** Plain structs and interfaces, or an ECS library such as `donburi`.
      Proposed default: plain structs until the entity count makes that painful.
- [ ] **UI.** Inventory, skill bars, and dialogs. Options: `ebitenui` or a small custom UI.
- [ ] **Text and fonts.** Use `text/v2` with a pixel font. Check the font license.
- [ ] **Shaders.** Ebitengine uses Kage shaders. They suit arcane glow, steam distortion,
      and day-night lighting. Decide whether effects are shaders or sprite animations.
- [ ] **Audio.** Pixelaite has no audio side. Decide the source for music and sound effects:
      licensed packs, a generator such as an sfxr-style tool (deterministic from a seed),
      or commissioned work.
- [ ] **Save data.** Format and location, and how to version it as the game changes.

## 4. The software factory

The factory is the set of specs, skills, tools, and checks that let agents build the game
in small, reviewable steps.

- [ ] **Spec format.** One markdown spec per feature: the goal, acceptance criteria, and
      what is out of scope. Agents plan and build from these.
- [ ] **Project instructions.** A `CLAUDE.md` with the repo layout, commands, coding style,
      and the rules agents must follow.
- [ ] **Skills.** Proposed set, built one at a time as each becomes needed:
  - `sprite`: brief, pixelaite loop, palette check, pack, and metadata export.
  - `tileset`: the same loop with seamless-edge checks.
  - `feature`: spec, plan, test, build, and review for Go code.
  - `content`: add an item, enemy, or skill as data, with validation.
- [ ] **Data-driven content.** Items, enemies, skills, and drop tables in data files
      (YAML or JSON) with a schema, so agents add content without touching engine code.
- [ ] **One command per task.** For example `make assets`, `make run`, `make test`, and
      `make check`. Agents and CI run the same commands you do.
- [ ] **Tests that agents can trust.**
  - Unit tests for game logic, run headless.
  - Simulation tests: feed recorded input for N ticks and compare the end state.
  - Golden-image tests: render a scene to an image and compare it with a stored one.
  - Asset determinism: rebuild every sprite and compare hashes.
- [ ] **Continuous integration.** GitHub Actions running `make check` on every pull request.
- [ ] **Review gate.** Decide what a human must approve: every pull request, every new
      asset, or only specs.

### Game flow rules

**Goal:** Rules that define a working, well-flowing game, written so a subagent can check
a spec, a map, or a build against them.

**Decided:** The rules fall into three tiers, from fully deterministic to taste:

1. **Gameplay correctness: deterministic checks, like a linter.** Pass or fail, no judgment.
   Examples:
   - Every place on a map is reachable with all movement skills unlocked.
   - Every enemy can take damage and can deal damage.
2. **Look and motion of enemies, classes, and NPCs: assisted, not deterministic.** A skill
   generates the art and animation, or helps with it. This builds on the pixelaite loop
   and spike 1. Comes later.
3. **Fun: judgment.** Skills that help evaluate it are being looked into. Parked for now.

Tier 1 comes first:

- [ ] Choose where the rules live and how they run (see the approaches discussion).
- [ ] Write the first rule catalog: movement and reachability, combat, progression,
      and data references.
- [ ] Each rule gets an ID, a one-line statement, the data it reads, and a fix hint, so a
      subagent can act on a failure without asking.

## 5. Determinism

Determinism runs through both halves of the project. Decide the rules once.

- [ ] Every random source takes an explicit seed: sprites, level generation, loot, and AI.
- [ ] Game logic uses a seeded RNG that you own, never the global one.
- [ ] Logic runs on ticks. Rendering may interpolate but never feeds back into logic.
- [ ] Decide whether floating point is acceptable in logic, or whether to use fixed-point
      or integer positions. Integer positions also match pixel art well.
- [ ] Record the seed and input of a play session so you can replay a bug.

## 6. Repository layout (proposal)

```text
.
├── CLAUDE.md               # Agent instructions for this repo
├── Makefile                # assets, run, test, check
├── go.mod
├── cmd/game/               # main package
├── internal/               # engine glue, game logic, scenes
├── assets/
│   ├── src/<name>/         # sprite.lua and brief.md (the source of truth)
│   └── build/              # packed sheets and JSON metadata, committed
├── data/                   # items, enemies, skills as data files
├── docs/
│   ├── pre-production.md   # This file
│   ├── vision.md           # The game vision from section 1
│   └── specs/              # One spec per feature
├── tools/
│   ├── pixelaite/          # Submodule (fork)
│   └── pack/               # Frames to sheet plus JSON
└── .claude/skills/         # Factory skills
```

## 7. Legal and licensing

- [ ] Pixelaite and p5.brush are MIT. Keep their license files and credit them.
- [ ] Check the license of every font, sound, and music file you add.
- [ ] Decide the license for this repo and for the game assets, which can differ.

## 8. Spikes before the real game

Run these small throwaway builds to prove the riskiest parts. Each one answers a question.

1. **Layered character on screen.** Make a base body with stand and walk animations, plus
   one hat, one top, and one weapon, in pixelaite. Draw the character in an Ebitengine
   window and swap gear at runtime with a button.
   Answers: do the anchors and layer order work, and how much glue does the pipeline need?
2. **Movement feel.** A gray box on platforms with jump, one-way platforms, and a ladder.
   Answers: does the movement feel right before any art exists?
3. **Style test.** Three assets (character, enemy, tile) with the shared palette, side by side
   in one scene. Answers: do generated assets look like one game?
4. **Agent round trip.** Write a tiny spec ("add a double jump"), let an agent build it through
   the factory, and review the result. Answers: is the spec format good enough?

## 9. Suggested order

1. Write the vision (section 1) in `docs/vision.md`.
2. Decide resolution, tile size, and palette (section 2).
3. Run spikes 1 and 2.
4. Set up the repo skeleton, `Makefile`, `CLAUDE.md`, and CI.
5. Run spikes 3 and 4.
6. Write the spec for the first playable and start building.
