# Settings 01 · Candidate and review checklist

[Production plan](production-plan.md) · [Approved technical detail](technical-review-1.md) · [Art specimens](review.html)

**Current evidence** — The owner approved the [assembled Interface artwork](art-review-2.md) at `27fff2e` on 17 December 2026. This covers the offline art preview. All candidate outcomes below are pending. Keep screenshots, recordings, builds and raw measurements outside the repo.

## M0 · Producer confirms inputs

- [ ] Refresh #115, #119, related PRs, branch hashes, job state, blockers and capacity. Confirm one integration owner and a review path that retains #119.
- [ ] Verify approved packet, role authorisation, offline registered references, font licence and module availability. Record source revisions and permitted use. Preserve shared atlas and simulation.
- [ ] Record all simulations. Only the effect controls, preview behaviour, draft, recovery and fixture interactions are demonstrated. No claim about live platform settings or real combat.

## M1 · Art and Technical Direction inspect native samples

- [ ] Approve actor mapping or hold for a replacement decision. Show all gestures and foot contact at native size. Verify plate, trim, wave, orbit and danger bounds and regeneration hashes.
- [ ] Compare Liberation Serif Bold 12 and 11.5 on one baseline. The measured 109.55 px standard label fits 159 px. The 176.20 px stress label wraps at either size. Preserve value line, accents, digits, apostrophes and descenders. Check all tab separators, long Accessibility, 11 px badges and active ZR keycap. Compare Noto only if readability fails.
- [ ] Inspect single active outline and quiet retained category. Pair no diamond with edited-category diamond. Pair the original slider with a recess separator, brass end ticks and both at 0/5/70/100. Compare a continuous edge if needed. Record native focused, resting and disabled contrast including greyscale. UX targets 4.5:1 text and 3:1 essential edges. Original grip/fill and track/focus pairs measure 1.99 and 1.68. Keep trials open for owner judgement.

## M2 · QA verifies the integrated candidate

Record full candidate SHA, clean source status, toolchain, input profile, scenario, tick, scale, OS, device and output hashes. Run repository checks, existing menu scenarios, #76 gameplay regression and HUD and station comparisons. Keep Gate pause and held-command suppression. Verify other seven tabs remain unchanged. Record failures against their owning assignment and rerun affected checks after fixes.

### Controller, keyboard and pointer

- [ ] First entry Interface → Your effects. Two Left then A applies 90. Two more Left then X restores 90. Second X disabled. Manual return to baseline clears Edited and mutes both actions. Apply keeps focus.
- [ ] Five Downs to Chat. Test offsets on re-entry, empty, unavailable reason, fitting, scrolling and wrapped rows, track clicks, wheel and drag. B returns to category, Down and A enter Accessibility. Right re-enters remembered row. No movement beyond list ends.
- [ ] Five-point taps clamp at 0/100. First repeat after 21 ticks then every six. Fresh Left/Right selects Off/On. Only unordered choices wrap. Test diagonals, opposite directions, held A/B, simultaneous close and confirm, neutral release, reconnect and controller loss.
- [ ] Rows show B Category, arrows Adjust, Y Defaults, A Apply, X Undo. Categories show B Back and A Select first, duplicate Apply muted. Test arrows, Enter, Escape/Backspace, Q/E, Tab and proposed X/Y/Space for collisions. Check Nintendo face positions physically before certifying glyphs.
- [ ] Apply spans categories. Y affects one and confirms if edited. X confirms multiple dirty categories. Both default Cancel. Test B, L/R and close on clean and edited exits. Keep editing and B restore invoking focus. Apply and leave retries after simulated failure. Discard restores baseline. Confirm destination and blocked underlying input.
- [ ] Use actual ZR. Pause shows Play. Either reduction shows Still without ZR. Exercise both activation and removal orders, Defaults and Undo. Hold identical frames, adjust while frozen, restore manual preference and resume from displayed pose.

### Timing and illustration

At 60 Hz use t = tick modulo 108 and g = floor(t × 1000 / (48 × 60)). Gesture atlas index is 139 + g through g = 14. Wave indices 0–13 only. Then use Idle floor(t × 1000 / (95 × 60)) modulo 24. At tick 21 (350 ms), Pause and Still hold zero-based atlas 146 and wave 7. Compare runtime 147 at 350 ms and sample ticks 43–45 around 720–750 ms, plus 107 → 0. Keep the 750 ms shared clock and events untouched.

Check rounded radius-5 clip at (371,80), 246 × 122. Inspect sentinel pixels, corners and lane spill. Compare one reused masked surface only if corner covers fail. Actors at local (1,50), (82,50), (163,50) land at global x 404/485/566, y 186. Scale only premultiplied skill effects per lane. Orbit centres x 411/492/573 at y 161. Check 30% traces, 70% fronts and brightest party overlap. Keep 58 × 18 nameplates opaque at y 96. Draw warning last with reset options. Compare isolated danger pixels exactly across intensities. Judge translucent fill over changing backgrounds separately. Inspect rim, five chevrons and badge at zero and full. Compare quieter plate or an under-stroke if needed.

### Capture matrix

Capture every row at **640 × 360, 1280 × 720 and 1920 × 1080** by scaling the complete native frame once with nearest sampling. Pair corresponding study and candidate at equal scale, phase and focus. For new states without a study equivalent annotate the intended difference. Include an unobstructed native frame and label every deviation with its player impact.

| Set | Frames required at each scale |
|---|---|
| Baseline and draft | 100/70/30 Applied on Your effects, 90/70/30 Edited, 0/0/0 before Apply, 100/100/100 |
| Isolation | 100/0/0, 0/100/0, 0/0/100, warning-only pass and brightest crossing |
| Playback | Playing at tick 21, paused, reduced motion alone, reduced flashing alone, both, held pairs and resume |
| Navigation | Chat, remembered offset, clean category with edits elsewhere, unavailable, empty, wrapped stress label |
| Recovery | Defaults confirmation, multi-category Undo, dirty exit, failed Apply, cancelled return and restored 90 |
| Alternatives | M1 pairs, matching focus, greyscale and original alongside any visible departure |

### Performance record

Target 60 Hz, 16.67 ms whole frame. Compare the baseline menu and Settings on the same build and device. Record cold open to first complete frame, warm reopen, allocations, heap and texture changes across 30 opens. After warm-up sample 60 seconds each of full animation, rapid edits with scrolling, modal and Still. Report update, draw submission and presented-frame p50/p95/p99 separately, plus missed frames, batches, spikes and retained growth. Mark unavailable counters explicitly. Draw submission does not measure GPU time. Xvfb cannot establish Switch performance.

Budget references for raw RGBA8 are 900 KiB cabinet, 117.2 KiB plate, 672 KiB waves and 2.5 MiB existing shared actor sheet. Count any proof mapping overhead and optional 117.2 KiB mask surface separately from driver, padding, glyph cache and CPU copies. Check prewarmed digits, resource reuse, bounded caches and no per-frame decoding, image creation or readback. Technical Direction investigates missed frames and growth before sign-off.

## M3 · Producer prepares one review package

- [ ] Export the precise candidate SHA separately for an unmerged review. The [standard Mac build](../../macos-build.md) fetches main. Use it only when the hashes match. Verify arm64 and amd64 Mach-O architecture, arm64 signature, notices and launch on the review Mac. Record any untested platform.
- [ ] Include playable Mac build, short real controller recording, comparison index, fixture list, deviations, QA report and performance logs from that same revision. Record capture hardware and gamepad. If the SHA changes, refresh the package and identify superseded evidence.
- [ ] Owner compares Interface beside the study. Record decisions on type, slider edges, diamond, actor, danger and overall visual fidelity. Return unresolved defects to their owners. No production expansion until explicit approval.

## M4 · Physical controller session and disposition

Use the pumping station for the Settings comparison. Run `make pump`
or `ARCANE_EXPEDITION=pump arcane_play` on a Mac with the launcher.
Caelbridge has a separate Trip settings page.

Producer confirms device, build and capture. Owner plays. UX guides tasks without coaching the button path. Ask the player to locate focus, lower one effect, identify the draft state, turn off all three effects, point to danger, pause, scroll to Chat and recover the last applied values. Repeat after re-entry. Record misreads, accidental edits, grip comfort, motion comfort, focus loss and warning recognition. A named substitute leaves Switch evidence open.

| Independent record | Recorder and evidence | Current result |
|---|---|---|
| Functional | QA · SHA, checks, scenarios, capture index, performance exceptions | Pending |
| Visual | Owner with Art and Creative · matched comparisons, chosen trials, differences and decision | Pending |
| Physical | Producer with owner and UX · device, input, findings, unresolved target gaps | Pending |

When authorised, Producer records actual findings against #119 before merge and expansion. Keep the original question and evidence. No automatic retry or inferred acceptance. Reconfirm which revision was reviewed and seek explicit owner direction for further category production and separately for #120–127.
