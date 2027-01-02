# Beyond the Aetherline

An original 2D side-scrolling RPG about exploring the frontier, finding hunting
grounds and growing strong enough to venture farther. We build the game in Go
with Ebitengine and draw the pixel art in Lua with pixelaite.

**The owner decides what the player should experience.** The studio develops
that idea in a shared brief. The factory builds approved assignments, one pull
request per card. The owner plays the result and decides what to change.

## Walk from the train to the ferry

Run `make game` from the repository root or use the
[Mac launcher](setup/linux-desktop.md#play-the-latest-main-on-the-laptop)
with `arcane_play`. The title appears for two seconds before you
arrive at [Central Station](docs/art/scenes/expedition-station/). Press a key
or controller button to start playing immediately.
Walk right from the train and tap Up under the sunlit arch when the plate
turns gold. [*Under the Canopies*](docs/audio/playback.md) starts as you
step into Founders’ Plaza. Cross the square past the crystal fountain and
take the arch under the koi pennant to the terminal. See the
[round trip and controls](docs/production/caelbridge-expedition/playtest.md).

The [live illustrated HUD](docs/production/caelbridge-expedition/playtest.md#read-the-live-hud)
is on by default. Press **V** to compare the blockout and its text strip.
For the earlier [HUD study](internal/combathud/README.md), run `make pump`
and press **8** at the [pumping station](docs/box-playtest.md).
The [gameplay handoff](docs/production/caelbridge-expedition/README.md)
covers the route code, animation and tests.

For a separate [combat study](spikes/02-combat/README.md), run
`make combat-study`. Compare Heavy Strike and Palm Wave against their
original effects, then steer a returning Brass Disc. Press **T** for a
demonstration or **Tab** for controls.

## Customise your traveller

Open **Character** with **Tab** or **Back**, then press **Down** or click
the portrait. Use Up and Down to pick a feature and Left and Right to
change it. Both body types can wear any hairstyle, face and colours.
Preview the outfits and portrait with **Q / E** or the shoulder buttons.
**Enter / A** applies the draft. **Esc / B** cancels, including after a
reset with **X**. Use `make appearance` to open the editor directly.

The playtest remembers one look locally. Desktop builds use
`beyond-the-aetherline/appearance-v1.json` in the user configuration
folder. The browser build uses local storage for the opened file and
keeps the selection for the session if storage is unavailable. The
appearance preference contains no progression or equipment.

## Try a job

Both trials lend a full rank I kit for a separate hunt on Reedbank Trail.
Your traveller keeps their appearance. The expedition stays paused and
you can try either job as often as you like.

| From Character | Keyboard | Controller | Direct launch |
| --- | --- | --- | --- |
| [Machinist](spikes/snap-shut/README.md) | C | ZL | `make machinist` |
| [Vanguard](spikes/drop-the-keel/README.md) | Space | ZR | `make vanguard` |
| Return from either trial | Tab, then Esc | Back, then right face button | |

### Try the Vanguard

Tap **G** when the warning reaches the white notch. Hold **Down** and
tap **L** on the ground to spend the catch on a double cut. In the
second drill, try **Down + U** with a creature at your back. **E** plays
the demonstration. **K** launches Lift Step and **I** raises Breakwater.

### Try the Machinist

Throw the wheel with **K**. Once it lands, tap **K** again to swap places
or hold **U** to spend it on Grand Assembly. Try both while a pack closes
in. **L** snaps the claw, **I** throws the grenade and **G** recalls a
flying claw to guard. The [studio effects](spikes/snap-shut/sounds/README.md)
are optional. The game includes the Reedbank score and shell responses.

## Take the first contract

Press J beside the Commission clerk in Founders’ Plaza. Press Enter to
advance and choose **Take contract**. Ride the ferry, defeat one Dewclaw
on Reedbank Trail and speak to the pier steward at Glasswater Landing.
Choose **Give report** to finish [A Clean Cut](docs/production/caelbridge-expedition/playtest.md#a-clean-cut).
You can also walk past the desk and explore the whole route.

To jump straight to the first fight, run `make reedbank`. Walk right and
hold J near the first Dewclaw. Listen for the shell scrape on a hit and
the lower cloth sound when it catches you. Adjust music and sound effects
in [Trip settings](docs/production/caelbridge-expedition/playtest.md#hear-the-first-fight).

## Investigate the bellfruit

Speak to the pier steward again after the first report, or run
`make landing` for a fresh practice run at the pier. In
[Under the Rind](docs/production/caelbridge-expedition/playtest.md#under-the-rind),
tap Up at the bitten core on the orchard floor and hunt one dormouse.
Return to the steward with both findings.

## Follow the water to Hollow Sluice

Talk to the pier steward again or run `make current` to start at the last
offer. In [Against the Flow](docs/production/caelbridge-expedition/playtest.md#against-the-flow),
climb the high ledge, tap Up to inspect the water and follow the clue
to the wheel. You can jump past the ram. Report back and ride home.

Tab pauses the trip. From Character, Enter opens the relevant Journal
entry and X opens the route map. Progress lasts for this run.
The [offline browser build](docs/production/caelbridge-expedition/playtest.md#offline-play)
also has an H menu with all eight starts.

## Explore the connected world

In `make game`, tap Up at the fountain in Founders’ Plaza for the city
gates. Follow the road signs to explore all 15 regions. The unfinished
locations have flat grey floors. All 70 grounds and Fern Pools
open from their planned neighbours. Use `make world START=town-05` and
the rightmost exit for a short trip to Ember Fold. See the [walkthrough
and room replacement guide](docs/production/world-map/playable.md).

## Walk to Keelward

At the Caelbridge gates, take the second exit from the left. Follow
the road west to the forge, then walk right beneath the suspended ship.
Press **J** beside Captain Iven and choose **Give signal** with **Enter**.
Continue east to Shipyard Shelves or take the gate by the forge back
to Caelbridge. To start [under the ship](docs/production/keelward/brief.md#first-playable-street),
run `make world START=city-n03`.

## Cross the market in Veyra

Take the Nurseries road at the Caelbridge gates. In Moss Nurseries,
follow the sign for Veyra. Walk right from the arch to meet Edda Wren.
Press **J** and choose **Load the cart** with **Enter**. Keep walking as
the wheels cross onto stone. For a ride, go left past the arch and press
**Up** beside the teacup. To start at the
[lift market](docs/production/veyra/brief.md#first-playable-street),
run `make world START=city-n07`.

## Practise a hunting ground

Run `make hunt` for Old Waterline or `make hunt HUNT=storm-crowns` for
Storm Crowns. See [Set 1](docs/production/world-map/hunts.md#play-in-the-game),
[Set 2](docs/production/world-map/hunts-2.md#play-in-the-game),
[Sets 3 to 5](docs/production/world-map/hunts-3-5.md),
[Set 6](docs/production/world-map/hunts-6.md#play-in-the-game) and
[Set 7](docs/production/world-map/hunts-7.md#play-in-the-game) for the other grounds.
Use the arrow keys to walk, Space to jump and Up at the left entrance to
reach Glasswater Landing. The middle entrance there returns to your
chosen ground. These development runs have no monsters or audio in the
new rooms. Use `make world START=storm-crowns` for the connected route.

## Try Pools in the ferns

Run `make ferns` to start in [Waterfall forest](docs/production/fern-pools/brief.md#game-playtest).
Walk right to the falls or jump along the eight branches. Tap Up at the
left entrance to visit Glasswater Landing. The middle entrance on the
pier leads back. Only this playtest has the passage. The isolated
`make caelbridge` start keeps its original eight rooms.

## Ride the Koi Ferry

Run `make ferry` to start at the ticket clock. Walk right to the glowing
hall and tap Up when the marker turns gold. Explore the saloon while
the [river view](docs/art/scenes/expedition-terminal/) moves past the
windows. When the door opens, walk left and tap Up again to disembark.
You can sail back from Glasswater Landing or take the path to Reedbank.

## Play the illustrated hunts

Run `make reedbank` to start at [Reedbank Trail](docs/art/scenes/expedition-reedbank/).
Hunt three Dewclaws to [learn and bind your first skill](docs/production/caelbridge-expedition/playtest.md#learn-and-bind-a-skill).
Press Tab, then E twice from Character. Choose Heavy Strike or Palm Wave
(Sweep) with Up or Down and press Enter. **Cancel** starts selected.
Press Right then Enter to learn. X opens Bindings outside combat.

Try jumping across the five high banks, or explore the other hunts.
Run `make sluice` to try [Hollow Sluice](docs/art/scenes/expedition-sluice/)
with Heavy Strike. Run `make orchard` to try
[Bellfruit Orchard](docs/art/scenes/expedition-orchard/) with Sweep.
Walk with Left and Right, jump with Space, attack with J and use your
skill with L. Tap Up at a marked exit to change areas. Press V to
compare the original blockout.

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
| [Design a job or specialisation](docs/production/job-design.md) | `$job-designer Develop the Marksman for a first creative review. What makes me want to play another hunt?` |
| [Design a new attack](docs/production/attack-feel.md) | `$combat-design Pitch a thrust that rewards careful spacing. When would I still choose Heavy Strike?` |
| [Check combat and game balance](docs/production/game-balance.md) | `$combat-balance Would adding one HP to ordinary enemies change the best skill or the time to level up?` |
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
- [Pumping station guide](docs/box-playtest.md) lists controls and routes for the grey-box expedition.
- [Contributor instructions](AGENTS.md) cover setup, worktrees, validation and pull requests.
