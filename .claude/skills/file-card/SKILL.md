---
name: file-card
description: Use when putting a new card on the project board for the factory - from /game-direction, /art-direction, or when the owner asks to file an issue, a task, or a card. Runs in the owner's session, in Claude Code or Codex, as the owner's GitHub account.
---

# File a card

A card is a GitHub issue on the project board (project 1, owned by Nimlos). It starts in
Backlog. Only the owner moves it to Ready, and only then does the factory build it.

## Before you file

Apply the [studio workflow](../../../docs/production/README.md). A new factory
card must have a concrete deliverable, one supported implementer, sufficient
decisions and checkable acceptance criteria for one PR. Keep questions, human
playtests and taste reviews in the studio brief or tracking epic. Return an
incomplete proposal to its director. Check existing issues before creating any.

- **One implementer per card.** The implementers are `coder`, `artist` and `compositor`. Work that needs
  both code and art becomes two cards. Link the one that waits to the one it needs, as
  in [Link a card that waits](#link-a-card-that-waits).
- **One artist card per asset.** Split independently placeable layers, props
  and creatures before filing. Keep one subject's poses, frames and inseparable
  parts together. Include the approved original target for new production art
  (`Visual target: slug` on its own line), visual cues, dimensions, anchor,
  output path and a 1× check. Keep drafts in the brief until references and
  shared dimensions are settled and the factory can read the target offline.
- **Separate assembly, owner review and integration.** Give the
  `implementer:compositor` card a single `Scene: slug`, one registered
  `Visual target: slug` and one `Scene input: repo/path.png` line per approved
  PNG. Include camera stops, ground anchors and HUD clearance. Link each
  outstanding asset as a blocker and keep in Backlog until approved and
  available. Record visual approval on the tracking epic for new grounds.
  Withhold integration filing until the owner accepts the assembled revision.
  Preserve existing human reviews and their blockers on older grounds.
- **Show the owner the title and body first.** File only after they say yes.

## The card body

Write the body to a temporary file outside the repo, for example in `$TMPDIR`, with these parts
in order:

```markdown
## Summary
Two or three sentences: what to build and why.

## Design
A link to the design document, or the whole brief. Leave the section out when there is
neither.

## Decisions this card makes
- Add <dependency> <version>.
- Settles: "<the docs/vision.md Proposal or Open line, quoted>".

## Acceptance criteria
- [ ] Something a verifier can check in a build: run the game, look at a render, read a file.
- [ ] One line per check.

## Out of scope
What this card doesn't do.
```

Include the Decisions section when the card adds a dependency or settles an Open or
Proposal item in `docs/vision.md`; leave it out otherwise. The owner's Ready move approves
exactly these decisions, and the reviewer escalates anything else.

## File it

`gh` in an agent's shell acts as a work account unless it runs with the owner's config. Each
command you run starts a fresh shell, so run this whole block as one command: a `gh`
function or variable from an earlier command is gone. Put the title in single quotes. The
block needs network access: if your sandbox blocks it, ask the owner to approve the command.

```sh
gh() { env -u GITHUB_TOKEN -u GH_TOKEN GH_CONFIG_DIR="$HOME/.config/gh-nimlos" gh "$@"; }   # env runs the gh binary, not this function
REPO=Nimlos/arcane-steampunk-maple-game
LABEL=implementer:coder            # or implementer:artist or implementer:compositor
TITLE='<title>'
BODY=<body file>

# 1. Act as the owner, or stop.
[ "$(gh api user --jq .login)" = Nimlos ] || { echo "gh is not Nimlos: stop"; exit 1; }
# 2. Make sure the label exists (factory/bin/board setup creates the same labels).
gh label list --repo "$REPO" --search "$LABEL" --json name --jq '.[].name' | grep -qx "$LABEL" \
  || gh label create "$LABEL" --repo "$REPO" || exit 1
# 3. Create the issue.
URL=$(gh issue create --repo "$REPO" --title "$TITLE" --body-file "$BODY" --label "$LABEL") || exit 1
echo "created $URL"
# 4. Add it to the board.
ITEM=$(gh project item-add 1 --owner Nimlos --url "$URL" --format json --jq .id) || exit 1
# 5. Set Status to Backlog.
PROJECT=$(gh project view 1 --owner Nimlos --format json --jq .id)
FIELD=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .id')
OPTION=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .options[] | select(.name=="Backlog") | .id')
gh project item-edit --id "$ITEM" --project-id "$PROJECT" --field-id "$FIELD" --single-select-option-id "$OPTION" || exit 1
# 6. Read it back. Expect: Backlog
gh project item-list 1 --owner Nimlos --limit 500 --format json --jq ".items[] | select(.content.url==\"$URL\") | .status"
```

A card with no Status shows as "unknown status" in the PM's queue, so steps 5 and 6 aren't
optional.

## Link a card that waits

The factory doesn't read "blocked by" text in a body. It reads GitHub's own issue
dependency, so a card that waits needs that link. Run this as one command, after both
cards exist:

```sh
gh() { env -u GITHUB_TOKEN -u GH_TOKEN GH_CONFIG_DIR="$HOME/.config/gh-nimlos" gh "$@"; }
REPO=Nimlos/arcane-steampunk-maple-game
WAITS=<number of the card that waits>
NEEDS=<number of the card it needs>

[ "$(gh api user --jq .login)" = Nimlos ] || { echo "gh is not Nimlos: stop"; exit 1; }
I=$(gh issue view "$WAITS" --repo "$REPO" --json id --jq .id)
B=$(gh issue view "$NEEDS" --repo "$REPO" --json id --jq .id)
gh api graphql -f query='mutation($i:ID!,$b:ID!){addBlockedBy(input:{issueId:$i,blockingIssueId:$b}){clientMutationId}}' \
  -f i="$I" -f b="$B" || exit 1
# Read it back. Expect the number in NEEDS among the output.
gh api graphql -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){issue(number:$n){blockedBy(first:50){nodes{number}}}}}' \
  -F o=Nimlos -F r=arcane-steampunk-maple-game -F n="$WAITS" --jq '.data.repository.issue.blockedBy.nodes[].number'
```

## If a step fails

- **Before step 3 succeeds:** fix the cause and run the block again.
- **After step 3 succeeds:** the issue exists. Tell the owner its URL. Then run steps 4
  to 6 again in one command that starts with the `gh` function line, step 1, and
  `URL=<the issue URL>`. Never create a second issue for the same card.

## After filing

Tell the owner the issue URL, and that the card waits in Backlog until they move it to
Ready.

## Approved hunting ground batch

The owner's approval of the complete printed plan covers its displayed
titles and bodies together. Apply the same owner identity and Backlog
checks to every card. Resolve existing keys first. For new keys, look up
prior issues and resume partial filing before creating any missing cards.
Use the exact generated titles and bodies. Record returned numbers against
new keys. Link the listed GitHub blockers. Keep existing human review links
and update the epic's links to its children.
Follow the [release procedure](../../../docs/art/plans/README.md). Only
the owner authorizes release. Never move a human review or epic to Ready.
