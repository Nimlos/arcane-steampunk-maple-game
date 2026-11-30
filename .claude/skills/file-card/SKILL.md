---
name: file-card
description: Use when putting a new card on the project board for the factory - from /game-direction, /art-direction, or when the owner asks to file an issue, a task, or a card. Runs in the owner's session, as the owner's GitHub account.
---

# File a card

A card is a GitHub issue on the project board (project 1, owned by Nimlos). It starts in
Backlog. Only the owner moves it to Ready, and only then does the factory build it.

## Before you file

- **One implementer per card.** The implementers are `coder` and `artist`. Work that needs
  both code and art becomes two cards. The one that waits gets a `Blocked by #<n>` line.
- **Show the owner the title and body first.** File only after they say yes.

## The card body

Write the body to a file in the scratchpad, with these parts in order:

```markdown
## Summary
Two or three sentences: what to build and why.

## Design
A link to the design document or brief. Leave the section out when there is none.

## Acceptance criteria
- [ ] Something a verifier can check in a build: run the game, look at a render, read a file.
- [ ] One line per check.

## Out of scope
What this card doesn't do.

Blocked by #<n>      (only when another card must merge first)
```

## File it

Run these in order. `gh` in Claude's shell acts as a work account unless it runs with the
owner's config, so every call goes through the function on the first line.

```sh
gh() { env -u GITHUB_TOKEN GH_CONFIG_DIR=/Users/emil/.config/gh-nimlos gh "$@"; }   # env runs the gh binary, not this function
REPO=Nimlos/arcane-steampunk-maple-game
LABEL=implementer:coder   # or implementer:artist

# 1. Act as the owner. Stop unless this prints Nimlos.
gh api user --jq .login
# 2. Make sure the label exists (factory/bin/board setup creates the same labels).
gh label list --repo "$REPO" --search "$LABEL" --json name --jq '.[].name' | grep -qx "$LABEL" \
  || gh label create "$LABEL" --repo "$REPO"
# 3. Create the issue.
URL=$(gh issue create --repo "$REPO" --title "<title>" --body-file "<body file>" --label "$LABEL")
# 4. Add it to the board.
ITEM=$(gh project item-add 1 --owner Nimlos --url "$URL" --format json --jq .id)
# 5. Set Status to Backlog.
PROJECT=$(gh project view 1 --owner Nimlos --format json --jq .id)
FIELD=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .id')
OPTION=$(gh project field-list 1 --owner Nimlos --format json --jq '.fields[] | select(.name=="Status") | .options[] | select(.name=="Backlog") | .id')
gh project item-edit --id "$ITEM" --project-id "$PROJECT" --field-id "$FIELD" --single-select-option-id "$OPTION"
# 6. Read it back. Expect: Backlog
gh project item-list 1 --owner Nimlos --limit 500 --format json --jq ".items[] | select(.content.url==\"$URL\") | .status"
```

A card with no Status shows as "unknown status" in the PM's queue, so steps 5 and 6 aren't
optional.

## If a step fails

- **Before step 3 succeeds:** fix the cause and rerun from step 1.
- **After step 3 succeeds:** the issue exists. Tell the owner its URL. Then rerun steps 4
  to 6 on that `URL`. Never create a second issue for the same card.

## After filing

Tell the owner the issue URL, and that the card waits in Backlog until they move it to
Ready.
