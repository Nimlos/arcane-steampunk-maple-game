# Arcane Steampunk

An original 2D side-scrolling RPG about exploring the frontier, finding hunting
grounds and growing strong enough to venture farther. We build the game in Go
with Ebitengine and draw the pixel art in Lua with pixelaite.

**The owner decides what the player should experience.** The studio develops
that idea in a shared brief. The factory builds approved assignments, one pull
request per card. The owner plays the result and decides what to change.

## Where to start

Use these prompts in Codex. Start every new area with the Creative Director
and bring in the Audio Director while shaping the concept. For an existing
project, start with the Producer.

| What you want to do | Prompt |
| --- | --- |
| See what needs your attention today | `$producer briefing` |
| Choose the next design question | `$producer design` |
| Explore a location | `$creative-director Let's design a hunting ground beyond Glasswater.` |
| Plan how a place sounds | `$audio-director Walk through the route in docs/production/<slug>/brief.md and propose what players hear.` |
| Make a music cue or sound effect | `$audio-director` or `$sound-designer` with the [audio guidelines](docs/audio/README.md) |
| Decide a rule that affects the whole game | `$game-direction` |
| Review progress on one ground | `$producer ground <slug>` |
| Investigate stopped work | `$producer blockers` |
| Choose the next batch to build | `$producer next` |

The Producer runs when prompted. Keep a dedicated session for production
planning and separate sessions for design. Pass the brief path to each lead
so they can pick up the work without the previous chat.

## From idea to playable build

The example below follows a hunting ground through the whole process. For a
smaller change, use the same steps that apply. For example, a menu change can
go from an agreed interaction with `$ux-designer` to a coder card with controller
checks, then straight to a playtest. It needs no hunting ground epic.

### 1. Explore the idea with the Creative Director

Agree on what players should notice, do and feel. For a hunting ground, start
with a view from the gameplay camera and a sheet for each new creature. Save
the approved references, constraints and open questions in
`docs/production/<slug>/brief.md`. Replace `<slug>` with a short name such as
`canal-steps`. Keep open questions in the brief.

The Creative Director shares the [area brief](docs/production/README.md#design-a-new-area)
with `$audio-director` as soon as the rough route is clear. Agree on the
sounds that identify the place and the signals players need to hear, even
on a busy return visit.

Check the [game vision](docs/vision.md), [studio decisions](docs/studio-direction.md)
and [system designs](docs/design/README.md). Use `$game-direction` for changes
to game systems and the [art direction workflow](.claude/skills/art-direction/SKILL.md)
for changes to the shared art style.

### 2. Commission the work and plan it together

When you decide to build the ground, authorize the Producer to create or reuse
**one tracking epic**. It links the brief, child issues, visual approval and
playtest results. It stays out of Ready. The Producer reconciles it during
briefings and updates it with your authorization.

| Lead | What to settle | What comes out of the session |
| --- | --- | --- |
| `$game-designer` | Encounters, attacks, damage, rewards and respawns | Gameplay rules and observable outcomes |
| `$level-designer` | Routes, jumps, exits, spawns and patrols | Scaled layout and camera stops |
| `$art-director` | Scale, lighting, animation and shared attachment points | [Asset inventory and assembly plan](docs/art/plans/README.md) |
| `$audio-director` | Music, ambience, sound effects and transitions along the route | Audio section of the brief, cue triggers and listening checks |
| `$technical-director plan <slug>` | Existing systems to reuse, new code, dependencies and tests | [Implementation plan](docs/production/README.md) and proposed coder cards |

Art, audio, gameplay and level design can proceed in parallel. The Technical Director
checks that the plans agree. For example, the monster's feet should meet the
platform, its patrol should stay on it, and its visible hit reaction should
match a confirmed hit in the simulation.

### 3. Decide what becomes a card

**Can one worker build it, verify it and deliver it in one PR?** If a decision
is missing, keep the question in the brief and continue independent work.

| Example | Where it belongs |
| --- | --- |
| Which landing should be safe? | Level design session |
| Draw and animate the creature | Artist card |
| Place approved layers and define camera motion | Compositor card, blocked by its input assets |
| Implement the patrol and test its boundaries | Coder card |
| Does the creature stand out against moving water? | Owner review on the epic |
| Connect the accepted scene to the playable map | Coder card after visual approval |

Review the proposed titles, briefs, acceptance checks and dependencies together.
**Approval to file** lets the directors use `$file-card` to put the agreed
assignments in Backlog. **Approval to build** moves the reviewed cards to Ready
under the owner's GitHub account. The Producer can preview a batch with
`$producer approve`. A live release requires an explicit instruction for that
batch. GitHub's blocking relationships enforce execution order.

### 4. Let the factory run

Start the coordinator with `make factory up` in the main checkout. It watches
Ready, waits for blockers and capacity, then runs implementation, checks,
review, verification and merge. Independent gameplay work can run while the
artists produce assets.

If a card reaches **Needs human**, ask `$producer blockers` to investigate.
The Producer explains what stopped and recommends a response. Give explicit
feedback through `$pm` or `factory/bin/pm --chat`. If the brief needs editing,
finish the edit before moving it back to Ready. See the [factory guide](factory/README.md)
for setup, permissions and recovery.

### 5. Review the scene, integrate it and play

Inspect the assembled scene at native scale. Pan to both camera limits and
check motion, landing visibility and monster readability. Record the exact
scene revision you accept. The Technical Director can then propose the
integration card. Recheck approval if the scene changes.

After integration, run `make game` from an up-to-date checkout. Try the route
on controller and record the build, what you tried, what happened and whether
you accept it. Return unresolved design questions to the brief. Turn a specific,
approved fix into a new factory assignment.

## Further reading

- [Production guide and offline example](docs/production/README.md) covers the plans and approval records.
- [Studio diagrams](docs/architecture/README.md) trace planning, factory execution and owner review in Structurizr.
- [Playtest guide](docs/box-playtest.md) lists controls and routes for the current grey-box expedition.
- [Contributor instructions](AGENTS.md) cover setup, worktrees, validation and pull requests.
