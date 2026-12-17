# Compositor inspection after capture

17 December 2026 · Implemented on the compositor-evidence branch · Live qualification outstanding

## Context

Glasswater #172 rounds 4 and 5 passed the [scene capture gate](scene-capture.md).
Both had the same layout at cff2126 and the same 1,572 indexed frames.
Both reviewer processes exited normally in under 25 seconds after three image
calls. They reported incomplete inspection. The coordinator accepted those
verdicts and the disposable contact sheets disappeared. No quota denial,
timeout or Chromium failure explains these two exits.

## Decision

Keep the offline renderer, unchanged capture schedule, independent roles and
owner approval. Split exhaustive inspection into ordered, recoverable calls.
A longer single turn still loses unfinished work. Sampling fewer frames
could miss a one-frame separation. Geometry checks alone cannot prove
illumination, occlusion, seam visibility or artistic fidelity.

1. The checks sandbox renders every original PNG. The gallery reads those
   PNGs again against the ordered schedule and emits lossless native sheets.
   Use at most two columns and two rows. A partial sheet leaves transparent
   cells. Never combine stops or directions on one sheet. The ordered index
   identifies each source. A second hashed manifest identifies sheet ranges,
   profile, timelines, grid and output digests.
2. The launcher checks both manifests, all frames, cell ranges, expected
   schedule, required variants and hashes. The trusted profile selects
   overlay and detail crops. Browser and image processing remain in the
   gallery sandbox. No issue-supplied path selects a fixture.
3. Each role gets its own sequence of ephemeral sessions. A call receives
   the approved original and up to six numbered sheets with all variants.
   Include the preceding sheet at internal boundaries and the outward
   endpoint at the return. The inspection contract requires a cited finding
   for every sheet. A partial or malformed response splits the range. A
   single sheet gets two attempts. Owner questions and defect verdicts stop
   the sequence. A quota event follows the existing provider pause path.
4. The coordinator saves verified packet responses atomically outside the
   worker workspace. It rechecks current evidence before resuming within a
   round. The identity covers head, base, patch, images, original, profiles,
   references, tools, role instructions, model and effort. Changed evidence
   starts a new identity. A fresh round starts without prior visual credit.
5. The final session for each role receives its own observations, native
   stop stills, timeline and full source inventory. It must reconcile wraps,
   turnaround, return, contact and HUD across the sequence. Retain the
   original target comparison and endpoint citations. Never share review
   findings with verification. PASS still requires both roles on the
   unchanged gated head. Delivery and structured citations cannot establish
   that a model actually saw or understood a defect.

## Cost and consequences

At 640 × 360 the four-cell grid is 1280 × 720. Glasswater has 396 sheet
positions with raw, spawn HUD and detail variants. The root crop follows
50% parallax and the pipe follows 100%. The overlay models separate
half-health spawn bars at camera Y62, plus reserved rows 306–359.
The visible join should land at (576,114) at X640. At X304 the pipe bar
covers [396,436) × [153,158). Keep moving patrols, stacking and runtime
clipping in #146. The owner judges artistic differences in #163.

A role has one configured worker time allowance across subprocesses, 192
calls, 6 million reported input tokens and 250,000 reported output tokens
per evidence identity. Check counters before each call. These provisional
ceilings need pilot measurements. A final call may cross a token ceiling.
Calls include retries and synthesis. No model tier or network permission
changes. Repeated attachments increase cost. Limit generated PNGs to 16 MiB
each and sheets to 768 MiB per scene beyond the existing raw capture limit.
Allow room for the judge copy and retained gallery output across rounds.

## Verification

Run the repository checks. See factory/tests/test_scene_review.py for
interruption, checkpoint separation, splitting, provider pause, integrity
and budget cases. See factory/tests/test_loop.py for the recovery gate and
tools/art/tests/test_scene_packets.py for cell fidelity and geometry.

On copies of both historical Glasswater rounds the native sheet build took
17.1 and 17.3 seconds locally and added 150,596,568 PNG bytes per set.
All 3,144 raw cells matched their original decoded RGBA pixels.
The 12/24/48-frame partitions required 135/69/37 calls before synthesis.
Simulated workers covered 69 packets per role on each copy. On the second
copy each role resumed after ten packets without duplicate completed calls.
A separate sandboxed Meridian Gateway capture produced 3,361 frames, 841
sheets and 141 packets using its own timing with no expedition overlay.
These tests establish delivery mechanics only.

Before live rollout, benchmark actual configured models on isolated evidence
with publication disabled. Check native attachment fidelity, latency, peak
context where available, calls, cost, retries, memory and storage. Exercise
both roles with clean footage and correctly hashed defect variants, including
an interior-only gap, a bad wrap, contact drift, bar intrusion and a defect
across a packet boundary. Require detection with exact citations, two clean
complete passes per role including one interruption, then a different ground.
Reject false passes and any unresolved coverage. Retune packet size within
the same full-frame contract if reliability or cost is unacceptable.

## Round 6 protocol correction · 17 December 2026

**Decision.** Keep source-frame citations mandatory. Supply the precise
line prefix for each assigned sheet from its first indexed cell. Do not
substitute filenames into returned findings. The reviewer must supply the
citation and observations. A malformed INSPECTED response gets one specific
diagnostic and another inspection before subdivision. Each rejected attempt
records the reason and response outside the worker. Genuine questions and
defects retain the existing terminal path. Both roles use independent Terra
medium sessions. Their prompts, reports and checkpoint trees remain separate.

### Evidence

Round 6 at cff2126 gated on 85aa128. In the preserved job, compare
review.run.log, review.md and inspection/compositor-review/8d63092d2d97…
under factory/jobs/172/round-6. All four reconstructed prompt digests and
all attachment digests matched delivery-0001 through delivery-0004.
The skill requested an exact PNG basename and listed the sheet attachments
before their source cells. All 11 rows cited a supplied raw sheet. The
first row cited sheet-glasswater-station-x0-0000-raw.png while the validator
searched for a frame such as scene-glasswater-station-x0-t0.png.
The four responses are reproduced in factory/tests/fixtures/compositor-round6.txt.

On the original validator, all four failed. Changing just the citation in
memory made all four pass the old syntax checks. No altered report was
stored or credited. The successful provider exits delivered reports. The
coordinator rejected them, split six sheets to three to one, then exhausted
the single-sheet retry. No checkpoint was written. Calls consumed 55.70 s,
139,572 cumulative input tokens and 1,640 output tokens. Limits were not hit.
The first call also logged a sandbox exit 101 before Python ran because the
configured workspace .tmp was absent. Create it for every packet. An isolated
real reviewer command subsequently resolved that directory with exit 0.
The citation and scratch-directory defects apply to all packet-based scenes.

### Qualification

The opt-in harness factory/tests/qualify_scene.py calls the production plan,
packet prompt, inspection loop, validator, budget, launcher, CLI and checkpoint
reader. It has no publication path. Use a fresh private /tmp/protocol-172-*
directory with copies of frames/gallery.out, frames/capture.md, checks.md,
implement.md, issue.md, feedback-4.md, glasswater-yard-v1.png and the gated
docs/art/scenes/glasswater-station/scene.json. Run once per role and restart
in a new process with the same arguments plus --resume. These calls use
provider capacity. Never place qualification checkpoints in a job.

```sh
python3 -B factory/tests/qualify_scene.py "$fixture" compositor-review
python3 -B factory/tests/qualify_scene.py "$fixture" compositor-review --resume
python3 -B factory/tests/qualify_scene.py "$fixture" compositor-verify
python3 -B factory/tests/qualify_scene.py "$fixture" compositor-verify --resume
```

The original low-effort Luna verifier twice exhausted the first packet
after subdivision, citing ambiguous image scale and offscreen crops. This
was a separate qualification finding. Round 6 never reached verification.
The native grid is 2 × 2 at 640 × 360 per cell. At X0 both detail crops are
outside the viewport. The prompt now explains transparent padding and lists
visible rows per crop. Luna still declined. Switching only compositor
verification to Terra medium kept the independent role boundary but reduced
model diversity. Artist verification stays unchanged.

Each final role stopped after the X0 checkpoint, restarted, and checked X304,
the last outward packet and the first return packet including turnaround
context. The sample covered 89 distinct frames, with matching HUD variants
and details, across 23 sheet positions. Both roles cited the X304 bar and
the X640 join. These are protocol observations, never a scene verdict.

| Role | Calls | Seconds | Input including cache | Output | Accepted rows |
|---|---:|---:|---:|---:|---:|
| Review | 4 | 73.44 | 208,254 | 2,592 | 23 |
| Verify | 4 | 69.95 | 226,351 | 2,548 | 23 |

No subdivision or response retry occurred in the final sample. Using the
two stop and two pan means for 15 stop and 54 pan packets predicts about
23.0 / 21.6 minutes, 3.95 / 4.44 million input and 49k / 47k output tokens
for review / verify before retries and synthesis. This fits the provisional
per-role limits above. Typical internal packets add a preceding context
sheet. Tool use, context, synthesis and retries could consume the margin.
At 69 packets and one synthesis, averaging 85,714 input tokens per call
would consume the entire input allowance. The 141-packet Meridian case
would have about 42,254 tokens per call and needs its own sizing trial.
A full live pass, seeded visual defect detection and full cost remain
unmeasured. Structural validation cannot certify truthful visual attention.

### Recovery after owner authorisation

After merge, sync the trusted main checkout, then restart the factory so it
loads the new code and configuration. Give the PM exactly
`#172: retry compositor review only` as fresh feedback. Resume the existing
Needs human card through the PM. Confirm compositor-review-only in loop.json,
the previous head cff2126 and patch 4c91e07, unchanged motion digest
16fb0e3e99eb…, and separate new role checkpoints. Stop on evidence drift.
Do not copy qualification records or change prior rounds. Keep #163 for
owner acceptance and #146 for gameplay integration.
