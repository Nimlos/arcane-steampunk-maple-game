---
name: art-studio
description: Track Arcane Steampunk artwork on Nimlos project 2, inspect art backlog and programming blockers, start approved studio work, prepare assembled visual reviews and verify delivered assets.
---

# Art Studio

Use [studio production](../../../docs/production/art-studio.md) and the [board](https://github.com/users/Nimlos/projects/2/views/1). Use the existing owner login for private project reads without switching the machine's active factory account. From the repo root run:

```sh
GH_TOKEN="$(gh auth token --user Nimlos)" python3 .agents/skills/art-studio/scripts/studio.py backlog
```

- `backlog` lists open art by stage. `review` lists Owner Review. `waiting` checks the other project's actual open dependencies on art issues. `all` includes delivered work. For a live check of factory admission also run `factory/bin/producer art-audit`. Report unreadable data, never substitute historical notes for current state.
- For “start Inventory” find the studio issue by subject, read its live brief, original images, source study and approved constraints. Check that the owner authorised the studio scope. A programming hold can coexist with explicit studio-only authority. Never infer permission to implement gameplay or release work.
- Use the Art Director for inventory, one fresh artist per independent asset, native assembly, detailed critique and corrections. Keep the approved baseline immutable. Verify reuse against the actual inputs. Present one interactive assembly, native stills and material differences per screen. Keep unapproved inputs in studies. Use the existing visual-reviews procedure for publication.
- To move a specific open issue, use `move 216 "Director Review"` as a preview. After authorisation add `--apply`. The command only moves work among Art Direction, In Production, Director Review and Owner Review. It checks project identity, role, current status and the owner login, and never writes to the factory. Re-read after publication since GitHub can auto-add edited issues to project 1. Remove only a confirmed duplicate membership under the owner's migration authority.
- Reserve Approved for explicit owner acceptance of the exact assembly. Verify the merged PR, rendered hashes and consumer links before Delivered. Follow the studio guide for those two manual transitions. Never release a programming card or change a protected palette as a side effect of review.
