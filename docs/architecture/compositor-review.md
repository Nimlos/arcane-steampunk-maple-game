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
