# Approved interface concepts

The owner approved this first full-game concept pass on 15 December 2026.
Open [the gallery](index.html) locally in a browser. Use Back to return.
GitHub displays the HTML source. No server, sign-in or build is needed.
Keep the relative paths intact when copying the gallery.

- [UI style guide](style-guide.md) covers the common layout, input and review checks.
- [Screen behaviour](behaviour.md) records the decisions, examples and open questions for designers and implementers.
- [Studio direction](../studio-direction.md) supplies the broader game rules.
  The [pumping-station HUD trial](../design/player-hud.md) retains its separate scope.

| Study | Review this interaction |
|---|---|
| [Gameplay HUD 06](previews/hud-06.html) | Hold Z, X and both together. Check the three vertical quest numbers and the busy effects view. |
| [Character 03](previews/character-03.html) | Inspect both hands. Try a two-handed item, then cancel an attribute edit. |
| [Inventory 02](previews/inventory-02.html) | Compare a ring against each slot with Y. Check the Junk stack value. |
| [Skills 03](previews/skills-03.html) | Select six jobs. Scroll to the last job, then try bindings and cancel a point spend. |
| [Quest Journal 03](previews/journal-03.html) | Replace tracker slot 2. Open it from the HUD. Compare Untrack with Abandon. |
| [World Map 01](previews/map-01.html) | Zoom out and in, then inspect the return ferry at Glasswater Landing. |
| [Professions 03](previews/professions-03.html) | Craft the tonic, then press X and Y to meet the trainer. Learn a recipe. |
| [Social 02](previews/social-02.html) | Switch characters in Friend’s view. Try Y in Friends and search for Sora. |
| [Settings 01](previews/settings-01.html) | Set all three intensity sliders to zero. Check the warning, then undo. |

## Using the archive

Each page is an independent browser study with local sample state. Follow the
controls below its canvas. Other tabs show context and may be decorative.
The separate Journal study supersedes the earlier HUD log experiment.
Reference the revision and the relevant behaviour section in a future card.
Use a new revision for later visual changes so reviewers can compare decisions.

To package the committed gallery from the repository root for offline review,
run the following command and extract the ZIP on the review machine.
Open `docs/ui/index.html` inside the extracted folder.

```sh
git archive --format=zip --output=/tmp/arcane-ui.zip HEAD docs/ui \
  docs/art/targets/caelbridge-panorama-v1.png \
  docs/art/targets/glasswater-landing-v2.png \
  docs/art/targets/reedbank-trail-panorama-v1.png \
  docs/art/studies/first-crossing-motion/traveller.png \
  docs/art/studies/first-crossing-motion/heavy-aether.png \
  docs/art/studies/first-crossing-motion/palm-wave.png
```

## Artwork and scope

The archive externalises repeated PNGs from the approved offline studies.
The [character backdrop](previews/images/character.png), [Reedbank HUD scene](previews/images/reedbank.png)
and [atlas sheet](previews/images/atlas.png) are project concept illustrations.
The [tracked HUD](previews/images/hud-tracked.png) is the native-size still used by
several of those studies. The map also uses the approved [area targets](../art/targets/README.md).
The combat demonstrations use the studio’s [First Crossing sheets](../art/studies/first-crossing-motion/).

Use these visuals for internal design and implementation reference.
Keep them outside the production asset pipeline and [art lock](../art/style-guide.md).
Production UI should draw from game state, original deterministic assets and
licensed fonts. The flattened artwork, browser fonts and simulated state are
specific to these studies.

## Shared brass parts in the game

`internal/uiparts` cuts the panel frame, scrollbar track, both thumbs and the six
HP/MP globes from the approved [brass UI study](../art/studies/brass-ui/README.md)
and the menu draws them unscaled. Rows keep the 18-pixel focus style (plum fill,
double gold outline), because the study's 36-pixel row cannot stretch vertically.
Globes show three levels only: empty at zero, full at the maximum, half between.
The Professions tab's Meters category shows all six. The HUD strip is unchanged.
