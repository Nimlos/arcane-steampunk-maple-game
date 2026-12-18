# Settings 01 · QA driver (#205)

An isolated driver replays the [review checklist](review-checklist.md) cases through the production packages. It opens no window, so it is not integrated proof: #119 owns that, and mock frames never stand in for it. #119 runs the same cases, as Steps through the real input path, against the integrated game and compares the Facts.

## What it replays

`internal/settingsqa` drives `settings.Session`, lays out with `menu.SettingsView` and composites with `preview.Render`. Inputs are recorded Steps in semantic buttons and go through `Profile.Mask`, so the Controller and Keyboard profiles both run. Nothing reads a clock or random source.

- `Functional()`: the portable vectors in the [handoff](implementation-handoff.md), repeat timing 0/21/27, cross-category Still, dialogs that start on Cancel, failed Apply then retry, and the held-input boundary after device loss.
- `Capture()`: the baseline and draft, isolation, playback, navigation, recovery and alternatives sets of the capture matrix. The unavailable, empty and wrapped stress-label states need a custom setup, which the Case carries in `Unavailable` and `Categories`. The warning-only pass hashes just the opaque warning pixels of the composite, at 0/0/0 and 100/100/100, and the two must match. The brightest crossing is 100/100/100 at tick 35 (`preview.BrightestTick`).

Each mark yields one output keyed `revision/case/state/phase/xScale/profile`, with its facts, the layout hash and the hash of the preview window enlarged by 1, 2 or 3 (640x360, 1280x720, 1920x1080). Equal runs give equal `Digest()`s.

The recovery sequence confirms Defaults on Accessibility while retaining the Interface edit, then edits Accessibility again before the dirty exit. The three Alternatives marks share the same tick and focused edited plate. Compare the original with the production slider proof rows at 0/5/70/100 in colour and greyscale, the plate layout with and without its diamond, and the 12 and 11.5 px label rasters on a shared baseline with recorded advances and wraps. These checks cover component pixels and layout data. #119 still needs integrated 640×360 captures, rasterised text and visual comparison. No trial is selected here.

## Defects it must catch

| Defect | How it is injected | Check that fails |
|---|---|---|
| Wrong Undo | Undo restores defaults, not the last Apply | `expected-value:*` at `undone-90` |
| Changed warning layer | one opaque warning pixel repainted | `warning-layer` |
| Clipped grip | grip pushed outside its card | `clipped-grip` |
| Held-input leakage | device loss ignored | `expected-value:*` at `no-leak` |

The warning check compares only fully opaque warning pixels, which must equal the art across intensities and ticks. Translucent pixels blend with the scene, so they are counted and reported as expected background changes, never failures.

## Commands

```sh
go run ./cmd/settingsqa verify -rev "$(git rev-parse HEAD)"   # repeat run, then each defect
go run ./cmd/settingsqa replay -rev "$(git rev-parse HEAD)" -out "$TMPDIR/replay.json"
go run ./cmd/settingsqa perf   -rev "$(git rev-parse HEAD)"   # JSON, 60 s of ticks per workload
go run ./cmd/settingsqa commands                              # menu and gameplay scenario commands
```

Record the full SHA, a clean source status, toolchain, OS and device beside the output.

## Performance sampling

`perf` runs four workloads (full animation, rapid edits with scrolling, a modal, Still) for 3600 ticks each after 600 warm-up ticks. It reports `update`, `layout` and `preview-composite` p50/p95/p99, max, samples over 16.67 ms and allocations per tick. It also reports heap and allocations over 30 opens and the headless cold and warm open. These are CPU times on the host. Run baseline and Settings on the same build and device.

Metrics it cannot measure are listed under `Missing` with the reason, never as zero: presented-frame and draw-submission percentiles, missed frames, batches, texture counts and bytes, GPU time. Fill them from the running game and mark them unavailable if absent.
