/*
 * The Arcane Steampunk studio: how one owner and a team of AI agents design, build,
 * check, and merge the game.
 *
 * Source of truth for the factory: docs/superpowers/specs/2026-11-27-factory-roles-design.md
 * and docs/superpowers/specs/2026-11-30-game-direction-design.md. When they change, change
 * this file too.
 *
 * Tags:
 *   Planned  designed, not built yet (dashed border)
 *   Legacy   still runnable, deleted once the coder carries a card to Done (faded)
 *
 * To view it, see docs/architecture/README.md.
 */
workspace "Arcane Steampunk studio" "How one owner and a team of AI agents design, build, check, and merge the game." {

    !identifiers flat

    model {
        owner = person "Owner" "Nimlos. Sets the vision and the look with the directors, approves every card by moving it to Ready, and answers Needs human."

        group "GitHub" {
            githubRepo = softwareSystem "GitHub repository" "Nimlos/arcane-steampunk-maple-game: issues, main, factory/<issue>-<slug> branches, and pull requests." "External"
            projectBoard = softwareSystem "Project board" "Project 1. Status: Backlog, Ready, In progress, Merging, Needs human, Done. Fields: Step, Round, Priority, Size. The single source of truth for where work stands." "External"
        }

        group "Agent runtimes" {
            claudeCode = softwareSystem "Claude Code" "Runs the owner's sessions, the PM session, and headless workers (claude -p) in its sandbox." "External"
            codex = softwareSystem "Codex CLI" "Runs owner sessions and independent artist and compositor roles with restricted tool access." "External"
        }

        pixelaite = softwareSystem "pixelaite" "Art as code: px.lua drawing, rendering, and critique. The tools/pixelaite submodule." "External"
        ebitengine = softwareSystem "Ebitengine" "Go 2D game engine. Targets Nintendo Switch and PC." "External"

        studio = softwareSystem "Arcane Steampunk studio" "This repo as a studio: direction skills, the software factory, the art pipeline, and the game." {

            group "Direction: the owner's session" {
                gameDirection = container "Game director" "Owns docs/vision.md, the game flow rules, and docs/design/ with the owner. Proposes with reasons; the owner decides." "Skill: /game-direction" "Skill"
                artDirection = container "Art director" "Owns the art lock with the owner: style guide, palette, skeleton, golden set, and concept sheets. Briefs new art." "Skill: /art-direction" "Skill"
                artSkills = container "Art skills" "sprite, character-design, background-generator, and foreground-generator. Draw art with pixelaite's render and critique loop." "Skills" "Skill"
                fileCard = container "File card" "Writes an issue with a summary, a design link, and acceptance criteria, then adds it to Backlog as the owner. One implementer per card." "Skill: file-card" "Skill"
                po = container "PO" "Turns the owner's goals into one-implementer issues with blocked-by links. Replaces the legacy intake and spec-writer." "Skill" "Skill,Planned"
            }

            group "Factory control" {
                pm = container "PM session" "One interactive session. Reads the queue, starts runs in the background, moves cards, and tells the owner what needs them. Never writes code and never touches GitHub directly." "Skill: /pm, started by factory/bin/pm" "Agent"

                scripts = container "Factory scripts" "board, run, and gate. The only holders of the factory GitHub login. They enforce the trust rules in code, whatever model runs a step." "Python: factory/bin, factory/lib/factorykit" {
                    boardCmd = component "board" "The board's only writer. Checks the evidence for every move and prints the PM's queue." "factorykit/board.py"
                    rules = component "Board rules" "Pure functions: which moves are allowed and what the PM does with each card." "factorykit/rules.py"
                    loop = component "Implementer loop" "run implement: implement, gate, review, and verify, up to max_rounds. On PASS, records evidence and opens the PR." "factorykit/loop.py"
                    devops = component "DevOps pass" "run devops: syncs a Merging card's branch, gates it, and merges only the checked head." "factorykit/devops.py"
                    gate = component "Gate" "Runs the main checkout's checks.sh in a worktree, so a branch can't change the checks that judge it. Fails any diff that touches forbidden_paths." "factory/bin/gate"
                    capture = component "Capture" "Replays the branch's game scenarios and plays its changed studies and drawn assets in the offline gallery at 1x, both sandboxed, and writes capture.md for the verifier." "factorykit/capture.py"
                    workerLauncher = component "Worker launcher" "Starts each worker as a sandboxed headless process with the runtime, model, and effort that config names for its role." "factorykit/workers.py and artist.py"
                    ghClient = component "GitHub client" "Issues, board fields, pushes, and pull requests, as the factory account." "factorykit/github.py"
                    gitFacts = component "Git facts" "Heads, clean trees, patch ids, and changed paths." "factorykit/gitx.py"
                    configLoader = component "Config loader" "Loads and validates factory/config.json." "factorykit/config.py"
                }

                legacy = container "Legacy pipeline" "/factory run: intake, spec, build, gate, review, and approve on issues labeled factory, with state in job.json." "Skill and subagents: .claude/agents, factory/bin/job" "Legacy"
            }

            group "Headless workers" {
                implementer = container "Implementer" "Builds one card in one discipline, coder, artist or compositor, and addresses review and verification findings. The launcher commits art and layout outputs locally. Workers never push or move Status." "Skill: factory/skills/<coder|artist|compositor>" "Agent,Worker"
                reviewer = container "Reviewer" "Reads the diff against the issue, the conventions, and the discipline's checklist. Writes PASS, CHANGES, or NEEDS-HUMAN. Never edits the work." "Skill: factory/skills/<discipline>/review" "Agent,Worker"
                verifier = container "Verifier" "Runs the work: the game headless, screenshots, and art renders, against each acceptance criterion. Writes PASS, FAIL, or NEEDS-HUMAN." "Skill: factory/skills/<discipline>/verify" "Agent,Worker"
                devopsWorker = container "DevOps worker" "Runs only when a merge needs judgment: resolves conflicts and triages failures. Drafts release notes on request." "Skill: factory/skills/devops" "Agent,Worker,Planned"
            }

            group "Factory state" {
                config = container "Factory config" "factory/config.json and factory/runtime/*.json: roles, model tiers, concurrency, max rounds, forbidden paths, prices, and sandbox rules." "JSON" "Data"
                cardFolders = container "Card folders" "factory/jobs/<issue>/: issue snapshot, run.lock, round-N verdicts, evidence.json, feedback, and runs.jsonl. Gitignored." "Files" "Data"
                worktrees = container "Worktrees" ".worktrees/<issue>-<slug>: one checkout per card, on branch factory/<issue>-<slug>." "Git worktrees" "Data"
                checks = container "Check suite" "factory/checks.sh: gofmt, go vet, go build, and go test for every module; Python parse, the art runner's tests, and the art lint. No model judges it." "Bash"
            }

            group "Game and art" {
                designDocs = container "Design documents" "docs/vision.md, docs/pre-production.md, and one docs/design/<system>.md per game system." "Markdown" "Data"
                artLock = container "Art lock" "docs/art/style-guide.md, assets/palette.lua, skeleton.lua, kinds.json, golden/, and concept/. Changes only through /art-direction, with the owner." "Lua, JSON, PNG" "Data"
                assets = container "Assets" "assets/sprites/ and assets/gear/: sprite.lua, asset.json, and the committed render.png." "Lua, PNG" "Data"
                artRunner = container "Art runner" "tools/art/art.py: render, lint, preview sheets, and watercolor concept sheets. gallery.py exports the offline gallery; gallery_check.py plays it in Chromium." "Python"
                game = container "Game" "The side-scrolling grind RPG. Today it is spikes/, throwaway builds that each answer one question." "Go, Ebitengine"
            }
        }

        # The owner
        owner -> gameDirection "Decides the vision and the game systems with"
        owner -> artDirection "Decides the look with"
        owner -> artSkills "Asks for art studies from"
        owner -> projectBoard "Moves approved cards to Ready; benches or answers Needs human cards"
        owner -> pm "Asks for status, gives feedback, and asks for releases"
        owner -> claudeCode "Works in"
        owner -> codex "Works in"

        # Direction
        gameDirection -> designDocs "Writes"
        gameDirection -> fileCard "Files design cards with"
        artDirection -> artLock "Writes"
        artDirection -> artSkills "Draws golden and concept art with"
        artDirection -> fileCard "Files art cards with"
        artSkills -> artLock "Follows"
        artSkills -> assets "Writes"
        artSkills -> artRunner "Renders and lints with"
        po -> designDocs "Reads"
        po -> fileCard "Files cards with"
        fileCard -> githubRepo "Opens issues in, as the owner"
        fileCard -> projectBoard "Adds cards to Backlog, as the owner"

        # Factory control, container level. Defined before the component relationships,
        # so these descriptions are the ones the container view shows.
        pm -> claudeCode "Runs in"
        pm -> scripts "Runs board queue and board move; starts run implement and run devops in the background"
        scripts -> projectBoard "Checks the owner's Ready move; writes Status, Step, and Round, as the factory account"
        scripts -> githubRepo "Snapshots issues, pushes branches, and opens and merges PRs, as the factory account"
        scripts -> config "Reads"
        scripts -> cardFolders "Writes snapshots, locks, verdicts, and evidence"
        scripts -> worktrees "Creates and syncs"
        scripts -> checks "Runs in each worktree"
        scripts -> implementer "Starts one per round"
        scripts -> reviewer "Starts after a passing gate"
        scripts -> verifier "Starts after a passing review"
        scripts -> devopsWorker "Starts when a merge needs judgment" "" "Planned"
        scripts -> claudeCode "Starts workers with claude -p"
        scripts -> codex "Runs art and composition jobs with independent Codex review and verification"
        legacy -> githubRepo "Builds issues labeled factory"
        legacy -> claudeCode "Runs subagents in"

        # Workers
        implementer -> cardFolders "Reads the issue snapshot and findings; writes implement.md"
        implementer -> worktrees "Supplies local changes to"
        implementer -> designDocs "Builds from"
        implementer -> game "Writes code for (coder)"
        implementer -> assets "Draws (artist)"
        implementer -> artRunner "Renders with (artist)"
        reviewer -> worktrees "Reads the diff in"
        reviewer -> cardFolders "Writes review.md"
        reviewer -> artLock "Judges art against"
        verifier -> worktrees "Runs the work in"
        verifier -> game "Runs headless and captures frames"
        verifier -> artRunner "Renders and checks preview sheets with"
        verifier -> cardFolders "Writes verify.md"
        devopsWorker -> worktrees "Resolves conflicts in"
        devopsWorker -> cardFolders "Writes devops-<k>.md"

        # Checks, art, and the game
        checks -> game "Runs gofmt, go vet, go build, and go test on"
        checks -> artRunner "Runs the tests and the art lint of"
        artRunner -> pixelaite "Renders with"
        artRunner -> assets "Renders and lints"
        assets -> artLock "Loads the palette and skeleton from"
        game -> assets "Uses rendered art from"
        game -> ebitengine "Is built on"

        # Inside the factory scripts
        pm -> boardCmd "board queue, board move"
        pm -> loop "run implement <issue>"
        pm -> devops "run devops <issue>"
        boardCmd -> rules "Asks which moves are allowed"
        boardCmd -> ghClient "Reads status events and edit times; writes Status"
        boardCmd -> cardFolders "Snapshots the issue; checks the evidence for each move"
        boardCmd -> configLoader "Reads concurrency and the owner's login"
        loop -> workerLauncher "Starts each step's worker"
        loop -> gate "Runs after every implement step"
        loop -> capture "Runs after the gate passes"
        capture -> artRunner "Plays changed art with gallery_check.py in Chromium, under the checks sandbox profile"
        capture -> gitFacts "Reads changed paths"
        loop -> gitFacts "Reads the head, base, and patch id"
        loop -> ghClient "Updates Step and Round; pushes and opens the PR"
        loop -> cardFolders "Writes round-<N>/ and evidence.json"
        loop -> worktrees "Creates or reuses"
        devops -> gitFacts "Merges main in and compares the patch id"
        devops -> gate "Gates the synced head"
        devops -> workerLauncher "Starts a DevOps worker when the pass needs judgment" "" "Planned"
        devops -> ghClient "Merges with --match-head-commit"
        devops -> cardFolders "Writes devops-<k>.md"
        gate -> checks "Runs"
        gate -> gitFacts "Reads changed paths"
        gate -> configLoader "Reads forbidden_paths"
        workerLauncher -> configLoader "Reads the role's runtime, model, and effort"
        workerLauncher -> implementer "Starts"
        workerLauncher -> reviewer "Starts"
        workerLauncher -> verifier "Starts"
        workerLauncher -> devopsWorker "Starts" "" "Planned"
        workerLauncher -> claudeCode "claude -p, sandboxed"
        workerLauncher -> codex "codex exec in a fresh art workspace with offline tools"
        ghClient -> projectBoard "GraphQL, as the factory account"
        ghClient -> githubRepo "gh and git push, as the factory account"
        configLoader -> config "Reads"

        deploymentEnvironment "Owner's machine" {
            mac = deploymentNode "Owner's Mac" "" "macOS" {
                ghFactory = infrastructureNode "Factory gh login" "~/.config/gh-factory. Only the factory scripts read it." "gh config" "Secret"
                ghOwner = infrastructureNode "Owner gh login" "The owner's own gh config. File card uses it." "gh config" "Secret"

                deploymentNode "Owner's sessions" "" "Claude Code or Codex" {
                    containerInstance gameDirection
                    containerInstance artDirection
                    containerInstance artSkills
                    fileCardInstance = containerInstance fileCard
                }
                deploymentNode "PM session" "Permission rules allow board and run; deny gh and git push." "Claude Code, factory/runtime/claude-pm.json" {
                    containerInstance pm
                }
                deploymentNode "Main checkout" "" "git" {
                    scriptsInstance = containerInstance scripts
                    containerInstance config
                    containerInstance cardFolders
                    containerInstance checks
                    containerInstance designDocs
                    containerInstance artLock
                    containerInstance assets
                    containerInstance artRunner
                }
                deploymentNode "Worker sandbox" "No GitHub credentials. Claude tools can use the Go proxy. Codex tools work offline in disposable copies." "Claude Code and Codex CLI" "Sandbox" {
                    containerInstance implementer
                    containerInstance reviewer
                    containerInstance verifier
                    containerInstance devopsWorker
                    containerInstance worktrees
                }
            }
            deploymentNode "GitHub" "" "github.com" {
                softwareSystemInstance githubRepo
                softwareSystemInstance projectBoard
            }

            scriptsInstance -> ghFactory "Acts as the factory account with"
            fileCardInstance -> ghOwner "Acts as the owner with"
        }
    }

    views {
        systemContext studio "Context" "The owner, the studio, and the outside systems it uses." {
            include *
            autoLayout lr
        }

        container studio "Containers" "Every part of the studio: direction, factory, workers, state, and the game." {
            include *
            exclude legacy
            autoLayout lr
        }

        container studio "Factory" "The factory alone: the PM, the scripts, the workers, and their state." {
            include pm scripts implementer reviewer verifier devopsWorker config cardFolders worktrees checks githubRepo projectBoard owner codex claudeCode artRunner artLock
            autoLayout lr
        }

        container studio "Direction" "How the owner's sessions turn ideas into design documents, the art lock, and cards." {
            include owner gameDirection artDirection artSkills fileCard po designDocs artLock assets artRunner githubRepo projectBoard pixelaite
            autoLayout lr
        }

        component scripts "Scripts" "Inside the factory scripts: who holds the GitHub login, who starts workers, who checks evidence." {
            include *
            autoLayout lr
        }

        dynamic studio "CardLifecycle" "A card from idea to merge." {
            owner -> gameDirection "Agrees on a system design"
            gameDirection -> designDocs "Writes docs/design/<system>.md"
            gameDirection -> fileCard "Files a card for it"
            fileCard -> projectBoard "Adds the card to Backlog"
            owner -> projectBoard "Moves the card to Ready: the trust boundary"
            pm -> scripts "board queue finds it; board move In progress"
            scripts -> projectBoard "Checks the owner made the Ready move and the body is unedited"
            pm -> scripts "run implement <issue>, in the background"
            scripts -> implementer "Round 1: builds and commits"
            scripts -> reviewer "Reviews the diff"
            scripts -> verifier "Verifies each acceptance criterion"
            scripts -> githubRepo "Pushes the branch and opens the PR"
            pm -> scripts "board move Merging; run devops <issue>"
            scripts -> githubRepo "Merges the checked head"
            pm -> scripts "board move Done"
            scripts -> projectBoard "Sets Status to Done"
            autoLayout lr
        }

        dynamic scripts "ImplementerLoop" "One round of run implement. CHANGES or FAIL starts another round, up to max_rounds; NEEDS-HUMAN stops the loop. A usage or rate limit stops it with WAITING, the round unfinished, until the PM resumes it." {
            pm -> loop "run implement <issue>"
            loop -> worktrees "Creates or reuses the card's worktree"
            loop -> workerLauncher "Starts the implementer"
            workerLauncher -> implementer "Builds the card and commits locally"
            loop -> gate "Gates the new head"
            gate -> checks "Runs checks.sh in the worktree"
            loop -> workerLauncher "On PASS, starts the reviewer"
            workerLauncher -> reviewer "PASS, CHANGES, or NEEDS-HUMAN"
            loop -> workerLauncher "On PASS, starts the verifier"
            workerLauncher -> verifier "PASS, FAIL, or NEEDS-HUMAN"
            loop -> gitFacts "Reads the head, base, and patch id"
            loop -> cardFolders "Writes evidence.json"
            loop -> ghClient "Pushes and opens the PR"
            ghClient -> githubRepo "Closes #<issue>, as the factory account"
            autoLayout lr
        }

        dynamic scripts "ArtistLoop" "One round for implementer:artist. A failed gate, CHANGES or FAIL sends findings back to the artist. A usage or rate limit pauses the round, and every card on that provider, until the PM resumes it. NEEDS-HUMAN stops the run." {
            pm -> loop "run implement <issue> after the owner moves the card to Ready"
            loop -> worktrees "Prepares the card worktree"
            loop -> workerLauncher "Selects artist from the label"
            workerLauncher -> codex "Attaches the selected approved concept when present, then draws and renders in a disposable copy"
            workerLauncher -> implementer "Imports only allowed art files on DONE, or keeps them as unverified work on BLOCKED, and commits locally"
            loop -> gate "Checks the new head"
            gate -> checks "Runs checks including art lint"
            loop -> capture "After the gate passes, captures the head"
            capture -> artRunner "Plays every clip of the changed studies and assets in the offline gallery at 1x"
            loop -> workerLauncher "After gate and capture pass, selects artist-review"
            workerLauncher -> codex "Fresh visual comparison against the selected concept, brief and art lock"
            loop -> workerLauncher "After PASS, selects artist-verify"
            workerLauncher -> codex "Checks the actual images, seeded render evidence and gallery playback against each criterion"
            loop -> cardFolders "Records both verdicts for the gated head"
            loop -> ghClient "On PASS, pushes and opens the PR"
            autoLayout lr
        }

        dynamic scripts "CompositorLoop" "One round for implementer:compositor after asset approval. A separate owner review blocks game integration." {
            pm -> loop "Starts the Ready card once the asset blockers clear"
            loop -> workerLauncher "Selects compositor from the label"
            workerLauncher -> codex "Supplies the original approved target, inventory and scene format"
            workerLauncher -> implementer "Imports only the assigned scene.json on DONE"
            loop -> gate "Checks the new head"
            loop -> capture "Captures camera stops on the gated head"
            capture -> artRunner "Packs existing PNG layers and samples animation in the offline renderer"
            loop -> workerLauncher "Selects compositor-review"
            workerLauncher -> codex "Compares captured views to the approved original"
            loop -> workerLauncher "Selects compositor-verify"
            workerLauncher -> codex "Checks anchors, timing, input files and camera evidence"
            loop -> cardFolders "Records both verdicts"
            loop -> ghClient "On PASS, pushes and opens the PR"
            autoLayout lr
        }

        dynamic scripts "DevOpsPass" "One run devops pass on a Merging card. Prints MERGED, WAITING, RECHECK, or NEEDS-HUMAN." {
            pm -> devops "run devops <issue>"
            devops -> gitFacts "Merges main in; is the patch id unchanged?"
            devops -> gate "Gates the synced head"
            devops -> workerLauncher "Only on a conflict or failure: starts a DevOps worker"
            workerLauncher -> devopsWorker "Resolves or triages locally"
            devops -> ghClient "Merges with --match-head-commit"
            ghClient -> githubRepo "GitHub refuses if the head moved"
            autoLayout lr
        }

        deployment studio "Owner's machine" "Trust" "Where each part runs, and which parts can reach a GitHub login." {
            include *
            autoLayout lr
        }

        styles {
            element "Element" {
                color #1f1a14
                stroke #6b5a45
                fontSize 22
            }
            element "Person" {
                shape Person
                background #c9873a
                color #ffffff
            }
            element "Software System" {
                background #b5754a
                color #ffffff
            }
            element "External" {
                background #8a8f94
                color #ffffff
            }
            element "Container" {
                background #e8d5b0
            }
            element "Skill" {
                shape RoundedBox
                background #d9c4f0
            }
            element "Agent" {
                shape Robot
                background #c6dcef
            }
            element "Data" {
                shape Folder
                background #efe6d2
            }
            element "Component" {
                background #f4ead8
            }
            element "Secret" {
                shape Cylinder
                background #e8b4a8
            }
            element "Sandbox" {
                background #eef3f7
            }
            element "Planned" {
                border dashed
            }
            element "Legacy" {
                opacity 50
                border dotted
            }
            relationship "Relationship" {
                color #6b5a45
            }
            relationship "Planned" {
                style dashed
                color #9a8f80
            }
        }
    }
}
