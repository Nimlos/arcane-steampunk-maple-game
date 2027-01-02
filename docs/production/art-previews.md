# Private Art Studio previews

Open the desktop's review desk in a browser on the tailnet. The desktop
setup below uses `http://<desktop-name>:8765/`. Bookmark it once.

**Needs your review** holds the latest version of each explicit request.
**With the artists** shows work in progress, director checks and requested
changes. Search by title, artist, question, issue number or revision across
all collections. **Library** has reference material and completed work.
**History** retains previous versions. Use Refresh after a handoff.

Open a card, then its full preview in another tab. Compare earlier versions
from the same card. Select a response, add frame or camera details, and
copy the draft into the artist session. Reloading discards drafts. The site
is read-only. Only the owner can approve a specific revision in session.
The index reflects local publications and stage updates. Check the
[studio board](art-studio.md) for official issue status and blockers.

## Browse world art

Choose **World map** on the desk or bookmark `/#world`. Switch the continent
between concept and pixel art. Select a region or search for a place, then
open its card to compare the concept and current pixel scene. The arrows
move between authored camera positions. **Scene viewer** opens the
interactive layout with layer controls. Use `/#world/N02` for Reed delta
or `/#world/reedbank` for Reedbank Trail. These links follow the latest
published atlas. A link from History keeps its original artwork.

Choose **Wilderness plan** at `/#world/wilderness` for the
[full-game route counts](world-map/journeys.md#world-map-allocation).
Pick a line or filter the list for routes without hidden paths. Open
`/#world/wilderness-09-10` to see both forest crossings counted together.
The location catalogue tracks actual work separately.

Open **Hunt concepts** at `/#world/hunts` to browse the hunting grounds.
For the ten newest playable grounds, open [Set 7](world-map/hunts-7.md) at
`/#world/hunts-7`. Check the first impression before expanding **Intended
feeling and art review**. Choose **Walk the route** for the animated
pixel scene or **Concept & breakdown** for the original study.

For the ten newest playable grounds, open [Set 6](world-map/hunts-6.md) at
`/#world/hunts-6`. Look at each painting before expanding **Intended
feeling and art review**. Choose **Walk the route** for the animated
scene and **Concept & breakdown** for the original proposal.

The set links are `/#world/hunts-1` for the [first ten](world-map/hunts.md),
`/#world/hunts-2` for the [next ten](world-map/hunts-2.md) and
`/#world/hunts-3`, `/#world/hunts-4` and `/#world/hunts-5` for
[the next thirty](world-map/hunts-3-5.md).

Choose a card to compare its painting
with the matching pixel view. The arrows step through all the route's
screens. **Walk the route** opens the playable assembly. Each route
starts at the featured view. **Ledges** shows the collision
tops and the total platform count. **Replay motion** returns to that
view at time zero. **Pause** holds the action. Choose **Guided
walk** for a round trip or use the controls to climb each shelf yourself.
**Scene viewer** opens the layers. **Concept & breakdown** keeps the
earlier sketch. The optional crab preview at [The old waterline](../art/scenes/old-waterline/README.md)
is a separate roster proposal.

**Game playtest** opens the same connected world download for Keelward,
Veyra and Sets 1–7. Open the downloaded file locally and press **H** to
choose a starting point. The map opens at the Traveller’s starting view
on [Keelward’s quay](keelward/brief.md#first-playable-street) at
`/#world/city-n03` and in [Veyra’s lift market](veyra/brief.md#first-playable-street)
at `/#world/city-n07`.
Publish the [browser build](world-map/playable.md#try-a-shorter-walk) with
`--desk-cover` under `world-game` before refreshing the atlas.

Choose **Set 2 first landmarks** to see a single
[landmark](../art/plans/set-2.md) beside the approved painting. Toggle
the background, footing and Traveller. Tap the drawing to move the
Traveller. The inventory groups record the initial estimate.

Open **Waterfall forest** at `/#world/N08` for the
[Plan B study](waterfall-forest/brief.md#two-independent-crossings).
Follow the mist or cliff from either town. Dotted trails lead to optional
places. Choose a pin for its neighbours, roster, audio proposal and
**Studio brief**. Copy the brief into an artist session to review a proposed
place. The static desk does not commission work. **Walkable** opens the
studio route at [H3](fern-pools/brief.md) using **Walk the route**.

The continent uses the [regional loops study](world-map/journeys.md).
The Connections panel distinguishes direct exits from roads and ferries.
It checks both ends of a road or ferry against the connected game.
Individual connections and the precise forest trails are provisional.
The separate Reef ferry connects regions, with docks still open. In
**Reed delta**, the playable room links and patrols come from the
[game route](../../data/routes/caelbridge/route.json). The **Connections**
panel distinguishes these exits from proposals. The footer browses the
regional catalogue independently of travel.

Select a stage below the map to filter the location list. Search by
name, code, kind, region or monster. Each location counts once, at the
furthest stage supported by the current export.

| Stage | What puts a location here |
| --- | --- |
| Planned | A site or location record without linked artwork |
| Concept | Published concept or registered visual target |
| In production | A scene or an explicit `"production": true` while art is underway |
| Walkable | A published route preview |
| Populated | A walkable preview with an assigned `roster` of monster names, repeated once per placement |
| Playable | An expedition room or a ground linked to the published connected game |

These labels describe the material available. Keep owner approvals on
their specific revisions. Settlement artwork such as the Caelbridge
panorama has its own entry alongside the playable rooms in that city.

Run `tools/art/review world` from the trusted studio worktree after a scene,
concept or map changes. This takes a static snapshot using the scene
renderer and Chromium. It publishes only to the private desk. Existing
review decisions stay intact.

Hunting ground concepts use [hunts.json](world-map/hunts.json). Each
entry has a stable location ID and a set number in `batch` which defaults
to 1. List each proposed trail once under `to` and preserve existing Plan B
trails in the forest study. Keep the same ID when adding a pixel scene.

For [Sets 3 to 5](world-map/hunts-3-5.md) use `/#world/hunts-3`,
`/#world/hunts-4` or `/#world/hunts-5`. **Previous** and **Next**
move within a set. Read the question on each card before trying the
platform sketch. [Proposed grounds](world-map/hunt-proposals.json)
appear on the private map and stay out of the game export until reviewed.

Build the standalone Set 2 comparison with
`.venv/bin/python tools/art/landmarks.py /tmp/landmarks.html`.
Publish it under `set-2-landmarks` with a PNG cover before refreshing the
world map. The map pins that snapshot and opens the selected drawing.

Add other locations to [art.json](world-map/art.json) with a stable lowercase
`id`, a `region` from [the continent](../../data/world/continent.json),
a `title` and a `kind`. List order also sets browsing order. Include a
short `code` and a `point` in 1536 × 1024 map coordinates only when a
location has a known position. Otherwise it appears under its region.

- Existing forest pins match by region and code. Use the existing ID
  (for example `n08-h1` or `fern-pools`) to keep shared links stable.
  Settlement entries match the lowercase site ID. Pin positions come
  from the forest study and the continent records.
- Set `target` to a registered visual target slug for a standalone
  concept such as `caelbridge-panorama-v1`.
- Set `review` to the slug of a private concept. The export takes the
  latest published PNG or the embedded PNG in an inventory's
  `<img id="scene">`, falling back to the HTML cover. The review stays
  linked. A desk without that review shows a pending concept.
- Add `scene` with the folder name under [scene layouts](../art/scenes/README.md)
  when the pixel scene exists. Its approved target takes precedence over
  the study. Keep the same location ID. Set `"final": true` only after
  owner signoff on the pixel scene.
- For a connected route, publish its standalone HTML preview first and
  put its slug in `walkthrough`. The next atlas export links **Walk the
  route** to that revision alongside the existing scene viewer. See the
  [H3 example](fern-pools/brief.md).

## Publish from the artist session

From the trusted worktree root on the desktop, run `tools/art/review`. It
uses the main checkout's Python environment. The desktop user owns the
shared export outside Git. Only publish project-owned material that is
safe to show on the tailnet. Never serve a checkout or factory jobs folder.
HTML runs code in the browser. Inspect it first and use a self-contained
export with embedded assets. Factory workers and read-only refiners do
not publish. The supervising studio session handles those handoffs.

For a new review, pick a stable, distinctive slug. Search first so you
reuse the correct entry. Give independent decisions separate slugs.
Include the studio issue when one exists. Give the artist's role or name
and one specific question. Use the existing scene or assembly exporter
for interactive work. Example commands follow.

```sh
tools/art/review publish willow-crossing /tmp/scene.html --cover /tmp/scene.png \
  --issue 163 --title "Willow crossing" --kind Scene --artist "Scene compositor" \
  --stage director --ask "At X 640, does the current stay behind the willow as you pan?"

tools/art/review publish koi-flight docs/art/studies/aether-koi/koi.png --strip \
  --title "Koi flight" --kind Motion --artist "Character artist" \
  --stage owner --ask "Does the tail settle before the loop repeats?"
```

- For a still, pass the PNG directly and omit `--strip`. For a timed
  Pixelaite strip, `--strip` reads trusted Lua and builds a single-item
  player. For HTML, supply a matching PNG cover. Use `--tab inventory`
  to select a screen in an assembly that supports URL fragments.
- Publish with `working`, `director`, `owner` or `library`. Reserve `owner` for
  work ready for the owner's decision. When working under a director, hand
  off pieces for director review and publish one complete owner assembly.
- Open the printed link. Check the actual preview at native scale, its
  controls and the question. Send the revision link and question privately
  in the session. Keep public issue stills and existing approval records
  separate. Never post a private URL or local machine details to GitHub.
- Repeat with the same slug and issue for a revision. The publisher keeps
  older links and deduplicates identical submissions. A retry preserves the
  stage. Use the exact ID printed after the hash to change a stage, e.g.
  `tools/art/review stage willow-crossing.1 owner`. Superseded IDs fail.
- After an explicit decision, confirm the revision, tab and SHA-256 against
  the owner's feedback. Update the local stage to `changes`, `rejected` or
  `approved` as appropriate. Record the decision under the existing
  [delivery workflow](art-studio.md). The base commit identifies the
  worktree starting point. The digest identifies the exported bytes,
  including uncommitted changes. Verify actual inputs separately at delivery.
  No command changes GitHub, the art lock, factory admission or release.

If publication fails, report the error and keep the last working link.
When a sandbox blocks the shared directory, request access for the specific
publisher command. Do not silently substitute a stale preview.

## Install on the Linux desktop

The supplied user service serves the index, manifest and content-addressed
HTML and PNG files. It defaults to loopback. For direct private access,
the following configuration binds to the Tailscale IPv4 address and
Linux `tailscale0` interface. Use the desktop's actual MagicDNS name.
Restrict tailnet access to intended reviewers. Anyone allowed to reach
this port can view all published versions. The browser sees HTTP over
the encrypted Tailscale connection. See [Tailscale HTTPS](https://tailscale.com/docs/how-to/set-up-https-certificates)
for browser limitations. No public Funnel or administrator access is needed.

```sh
set -eu
state="$HOME/.local/share/arcane-art"
install -d -m 700 "$state"
mkdir -p "$HOME/.config/systemd/user"
install -m 600 tools/art/review_server.py "$state/review_server.py"
install -m 644 tools/art/arcane-art.service "$HOME/.config/systemd/user/"
ip="$(tailscale ip -4)"
printf 'ART_BIND=%s\n' "$ip" > "$state/listener"
host="$(tailscale status --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["Self"]["DNSName"].split(".")[0])')"
printf 'http://%s:8765/\n' "$host" > "$state/url"
tools/art/review index
systemctl --user daemon-reload
systemctl --user enable --now arcane-art.service
systemctl --user restart arcane-art.service
curl -fsS "http://$ip:8765/reviews.json" >/dev/null
tools/art/review library
```

Run `tools/art/review library` from trusted main to refresh the searchable
asset collection. It executes gallery Lua. It adds or revises assets and
preserves historical previews. Publish assembled scenes and interactive
studies individually with their own review context. Run
`tools/art/review index` to refresh only the front end. Back up the entire
state directory together to preserve revision links.

The service runs while the desktop user manager is active. Check
`systemctl --user status arcane-art.service` after reboot or sign-in.
If the Tailscale IP changes, update the listener and restart the service.
For a laptop with conflicting DNS, use the desktop's Tailscale IPv4 address.
To stop serving without deleting reviews, run
`systemctl --user disable --now arcane-art.service`.
