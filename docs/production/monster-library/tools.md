# Maintain the Monster Library

From a trusted checkout or worktree, use the [art environment](../../../AGENTS.md#set-up-a-fresh-checkout).
The review tool uses the main checkout's Python and Pixelaite.

| Command | Result |
|---|---|
| `tools/art/review monsters --check` | Validate the records, playtest references, sheets, timing and sound bindings. Writes nothing. |
| `tools/art/review monsters --out /tmp/monsters.html` | Build a standalone copy to open locally. Replaces the file only after a successful build. |
| `tools/art/review monsters` | Rebuild and publish the library on the [private review desk](../art-previews.md). Chromium captures the cover. |

The full `tools/art/review library` refresh includes the Monster Library.
Each refresh reads the current sources. The desk serves a snapshot until
the next refresh. Run the focused command after a reviewed library change.
Keep exports outside Git. Only publish material suitable for the private desk.
Use separate pinned approval requests for specific visual and audio decisions.

## Browse and share

Open `/#monster-library` on the desk for the latest catalogue. Filter by
species or encounter need. A level range excludes unassigned forms.
Select a card to read its profile. Copy the **Permanent link** for a
studio brief. It follows `/#monster-library/<form-id>` to the latest
revision. For signoff use the exact revision printed by the publisher.
Local files use `#profile/<form-id>` within that snapshot.

In **Animation studio**, select a clip, step through poses and inspect
the contact area at 1×. Enable **Sync sound** for a linked clip, or
audition a single effect under **Listen**. In **Comparison**, check forms
together beside the 48 px Traveller. The shared floor is a scale reference.
Check the integrated route, actual collision and sound mix separately.

## Edit records

Start with [Dewclaw](dewclaw.json) for two forms or [Lantern Moth](lantern-moth.json)
for a study. Each top-level JSON file here defines a species.

- Use stable lowercase IDs with digits and hyphens. Keep each species ID
  unique and each form ID unique across the full catalogue. Change display
  names freely. Retain archived records and their IDs.
- The species supplies `name`, `habitats`, `distribution` and shared `notes`.
  Each member of `forms` supplies its identity, one numeric `level` or
  `null` pending a decision, `rank`, `status`, `corruption`, arrays for
  `behaviours`, `roles` and `movement`, and its own notes. Form notes
  replace shared sections by heading. Override the habitat or range for
  more specific requirements. Keep provisional assignments explicit.
- Follow the [design sheet](README.md#design-sheet). Use notes for ecology,
  cues, abilities, rewards, audio events, decisions and playtest evidence.
  Record approval dates and public-safe revision identifiers. Keep private
  desk URLs out of this public repository.
- Set `concept` to a project PNG and `source` to the Pixelaite Lua. Both
  can be `null` early on. Use a matching study PNG or the registered
  `sprite.lua` and `render.png` pair. Supply `anchor` as [x, y] in the cell
  and optional `lift` above the common floor in pixels. Supply `contact`
  as [width, height] for a centred body above the anchor. Describe other
  collision shapes explicitly and extend the preview before relying on them.
- Use named animation tags, with `_left` and `_right` for directional
  clips. One-sided studies can use unsuffixed names. The viewer reads
  frame timing from Lua. The two approved [motion revisions](../../art/motion/)
  use the game's 60 Hz clock. Their [clip layout](../../../tools/art/monster_motion.json)
  follows [the drawing selector](../../../internal/creatureview/drawing.go)
  in strip order, left then right. Keep the original ordinary patrol.
  Pursuit shows a representative stride in place.
- Map lowercase clip names in `sounds` to project WAV files. Each example
  plays once at clip start, including on loop restart. The two Dewclaws
  preview one take per event. Patrol frequency, random variations and mix
  priorities remain part of the [game audio](../../audio/playback.md).
- Use `stats` for named values. Existing playtest forms instead reference
  a `tuning` key in [game tuning](../../../data/tuning.json) for statistics
  and contact dimensions. These keys describe shared playtest parameters.
  They do not determine artwork, sound, rank or level.
- Record each ground once in `placements`. The current playtest adapter
  checks a route's map path, actor name and tuning kind, or a pumping
  station map path, area and kind. Include all existing placements when
  adding another. For an unplaced study use an empty array. Keep proposed
  sites in notes. When introducing another map format, extend
  [the loader](../../../tools/art/monster_records.py) and its tests.
  The studio catalogue does not write runtime maps or change combat.

Before release, run the [repository checks](../../../AGENTS.md#validate).
The validator checks structural requirements. The leads verify the
[eleven stages](README.md#produce-a-form), review evidence and coverage
for the form's actual abilities before the Creative Director changes status.
