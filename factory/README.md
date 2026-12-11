# Software factory

The factory builds the cards on the
[project board](https://github.com/users/Nimlos/projects/1), one pull request per card.

## Start the factory

1. From the repo root, run `make factory up`. It opens the PM session, which watches
   the board.
2. On the board, move a card to **Ready**. Only the owner can do this: the PM skips a
   card that anyone else moved there.

The PM builds the card and merges its pull request. If the card needs you, it moves to
**Needs human**.

The factory runs on macOS and Linux. It runs the code it checks in a sandbox: macOS's
`sandbox-exec`, or `bubblewrap` on Linux (`sudo apt install bubblewrap socat`). On Linux,
the capture step needs a window server: with no display, as over SSH, `make factory up`
starts the PM under `xvfb-run`.

## How the agents interact

The agents never talk to each other directly. The owner approves work on the project
board, the PM starts scripts, and the scripts start each worker and pass its result
along.

### Who talks to whom

Arrow labels read "what goes out / what comes back". Dashed parts aren't built yet.

```mermaid
flowchart TB
    owner(["Owner (you)"])

    subgraph sessions["Your own sessions"]
        directors["Game director<br/>Art director"]
        filecard["File card skill"]
        directors -->|"approved idea"| filecard
    end

    board[("Project board")]
    pm{{"PM session"}}

    subgraph scripts["Factory scripts"]
        boardcmd["board"]
        loop["run implement"]
        devops["run devops"]
    end

    subgraph workers["Sandboxed workers"]
        implementer{{"Implementer<br/>coder now, artist planned"}}
        reviewer{{"Reviewer"}}
        verifier{{"Verifier"}}
        devopsworker{{"DevOps worker<br/>planned"}}
    end

    github[("GitHub PR and main")]

    owner <-->|"makes decisions with"| directors
    filecard -->|"adds card to Backlog"| board
    owner ==>|"moves card to Ready"| board
    owner <-->|"feedback, Needs human"| pm
    pm <-->|"queue, move"| boardcmd
    boardcmd <-->|"checks and moves cards"| board
    pm <-->|"start / READY or stuck"| loop
    pm <-->|"start / MERGED or RECHECK"| devops
    loop <-->|"① issue / DONE or BLOCKED"| implementer
    loop <-->|"② diff / PASS or CHANGES"| reviewer
    loop <-->|"③ build / PASS or FAIL"| verifier
    devops -.->|"conflict or failed checks"| devopsworker
    loop -->|"opens PR"| github
    devops -->|"merges checked head"| github

    classDef planned stroke-dasharray:5 5
    class devopsworker planned
```

### What happens to one card

A card gets three rounds. If it still fails, it goes to **Needs human**.

```mermaid
flowchart LR
    ready(["Card in Ready"]) --> implement{{"Implementer<br/>builds and commits"}}
    implement -->|"DONE"| gate["Gate and capture<br/>(scripts)"]
    gate -->|"PASS"| review{{"Reviewer<br/>reads the diff"}}
    review -->|"PASS"| verify{{"Verifier<br/>tests each criterion"}}
    verify -->|"PASS"| pr["Script opens PR"]
    pr --> merge["DevOps pass<br/>syncs, gates, merges"]
    merge -->|"MERGED"| done(["Done"])

    gate -->|"FAIL"| implement
    review -->|"CHANGES"| implement
    verify -->|"FAIL"| implement
    merge -->|"RECHECK"| gate

    implement -.->|"BLOCKED"| human(["Needs human (you)"])
    review -.-> human
    verify -.-> human
    merge -.-> human
    human -.->|"your feedback"| implement
```
