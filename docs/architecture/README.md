# Studio architecture

`workspace.dsl` is a [Structurizr](https://structurizr.com) workspace that shows how
the studio works: the owner's direction sessions, the software factory, its headless
workers, and the art pipeline and game they produce.

It follows the factory roles design
(`docs/superpowers/specs/2026-11-27-factory-roles-design.md`) and the game direction
design (`docs/superpowers/specs/2026-11-30-game-direction-design.md`). When either
changes, update the workspace in the same commit.

## Follow a hunting ground

Read the numbered interactions in **GroundPlanning**, **GroundProduction**
and **GroundAcceptance**, in that order. Parallel steps can proceed independently.
The [studio workflow](../production/README.md) and [art plan](../art/plans/README.md)
describe the corresponding files and commands. Keep these views in sync with them.

The Producer reconciles the epic on demand. Only executable assignments enter
the factory queue. Approval to file them and permission to move them to Ready
are separate decisions. Follow **CardLifecycle** for each assignment and
**NeedsHuman** for a stop. A merged composition still needs the owner's
visual approval before the Technical Director submits scene integration.

## Views

| View | Shows |
|---|---|
| Context | The owner, the studio, GitHub, and the agent runtimes |
| Containers | Every part of the studio |
| Factory | The coordinator, the PM, the factory scripts, the workers, and their state |
| Direction | How the studio shares briefs and prepares implementation work |
| Scripts | The modules inside `factory/bin` and `factory/lib/factorykit` |
| GroundPlanning | Area concept and sound direction, commissioning, one epic and parallel art, gameplay and level design |
| GroundProduction | Approved batches, linked blockers and factory dispatch |
| GroundAcceptance | Visual approval, integration, controller playtest and epic update |
| CardLifecycle | One executable task from filing to merge |
| NeedsHuman | Producer triage, explicit PM feedback and coordinator resumption |
| ImplementerLoop | One round of `factory/bin/run implement` |
| ArtistLoop | Codex artist, gallery playback in capture, visual review and independent verification |
| CompositorLoop | Codex layout assembly, camera captures, visual review and independent verification |
| DevOpsPass | One `factory/bin/run devops` pass |
| Trust | Where each part runs, and which parts can reach a GitHub login |

Elements tagged **Planned** have a dashed border: they are designed but not built yet.
The legacy `/factory run` pipeline is in the model but left out of the views, because
step 3 of the factory roles design deletes it.

## View it

To browse the diagrams locally, run Structurizr Lite and open http://localhost:8080:

```sh
docker run -it --rm -p 8080:8080 \
  -v "$PWD/docs/architecture:/usr/local/structurizr" structurizr/lite
```

To check the file without a browser, run the Structurizr CLI:

```sh
docker run --rm -v "$PWD/docs/architecture:/usr/local/structurizr" \
  structurizr/cli validate -w /usr/local/structurizr/workspace.dsl
```
