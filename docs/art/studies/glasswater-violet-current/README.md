# Glasswater violet current — round 5

## Round 5 standalone completion

Feedback-3 approves #154 artwork and requests standalone checks only. Water alignment with #153, physical willow attachment, and patrol/health-bar clearance are deferred to **#172**, not blockers for this card. Earlier scene-verification notes below remain historical limits, not pending work for #154.

Preserved the approved Lua and PNG without drawing changes. Inspected the attached `glasswater-yard-v1.png`, the actual rerendered PNG, and golden body at 1×. The winding near core at local (452,38), broad translucent violet halo, and broken horizontal reflected glints survive. The extended distant connector remains more uniform and the reflections sparser than the target's lake texture; these approved simplifications are unchanged from round 4. Frame 1 (`static`, 1000 ms, held indefinitely) is the only pose; no animated transition or host travel applies.

Ran the supplied runner's `study docs/art/studies/glasswater-violet-current/violet-current.lua` twice. Compared the outputs as bytes: identical. SHA-256 also matches the approved PNG recorded below. Ran the supplied runner's global `lint`: **passed (4 assets, 25 studies)**. Rechecked transparent native size **960×260**, alpha bounds x=331–908/y=2–74, and local anchor (896,14) RGBA (251,232,255,237). Placement remains top-left (0,100), horizontal parallax 50%; source offsets 0/152/320 and their coordinate mapping are documented below for the compositor. No scene assembly or new scene-clearance claim was made.

## Round 4 review

Latest owner feedback: “152, 153 and 154 is approved now have done reviews”. This supersedes the earlier backlog feedback. Preserved the approved Lua and PNG unchanged; no drawing revision was requested. This round completes the art card on that approval, with the scene-verification limits below recorded rather than a pending owner question.

Reinspected the attached original, transparent PNG, golden body and all three blue-field viewport crops at 1×. The winding near turn, translucent halo and horizontal glints remain readable. The long connector is simpler and more uniform than the original lake texture. At source offsets 0/152/320 the near turn at local (452,38) appears at screen (452,138)/(300,138)/(132,138). The static frame keeps the endpoint at local (896,14), screen (576,114) in the final viewport; there is no loop drift. This checks coordinate registration only, not physical contact with the missing willow.

Reran the supplied `study docs/art/studies/glasswater-violet-current/violet-current.lua` command twice; both outputs were byte-identical to the existing PNG. Global `lint` passed (4 assets, 25 studies). Native size, alpha bounds, endpoint pixel and SHA-256 below were rechecked and remain unchanged. Patrol clearance and actual #153 alignment were not independently reverified: those scene inputs are absent. No new art or scene assembly was created.

Deliverables: `violet-current.lua`, `violet-current.png`, and this README. One transparent environmental effect, native **960×260**, built with original Lua geometry and the shared `arcane.curves` and `arcane.lighting` helpers. Master palette remains unchanged; study-local RGBA entries supply translucent light.

## Placement and timing

Top-left origin **(0,100)** at camera X=0; horizontal parallax **50%**. Screen X = local X − camera X × 0.5. Supplied coordinates already describe camera Y=62; no second Y subtraction. Matching the actual #153 origin remains unverified because its layer is absent.

Tag **`static`**, frame 1, **1000 ms**, held indefinitely. No host travel or timed overlay. Core and halo stay at local **(896,14)** through every repeat; the anchor pixel is RGBA (251,232,255,237).

| Camera X | Source offset | Visible source X | Willow screen coordinate |
| --- | --- | --- | --- |
| 0 | 0 | 0–639 | (896,114), outside viewport |
| 304 | 152 | 152–791 | (744,114), outside viewport |
| 640 | 320 | 320–959 | (576,114) |

Inspected all three 640×360 crops at 1× on a blue water field. Alpha bounds are local x=331–908, y=2–74, hence screen y=102–174. The core turn remains near local (452,38). The HUD at y=306–359 stays clear. The willow coordinate is reached without motion drift, but physical attachment requires the actual willow image.

## Visual review

Compared the actual `glasswater-yard-v1.png`, previous round PNG, final transparent PNG, and blue-field crops at 1×. Also inspected the golden body for gameplay scale.

Preserved the winding core around local x=345–455, its pale intermittent crest, and horizontal reflected glints. Round 2 widens the near halo from a 6 px radius to a 13 px outer radius, with stronger inner translucency. At local x=342–460/y=23–68, the glow now spreads visibly onto the blue water. Broken side ripples replace continuous parallel banks; the narrow main filament remains continuous. Added varied reflections around x=331–482/y=33–74, with short bright crests and longer dim washes. Water remains visible between bands and through the bloom.

The distant connector retains a smaller halo to avoid top clipping, with broken horizontal washes beneath it. The original target has denser, finer lake texture; this study simplifies that texture into deliberate reflection clusters and extends the current to the specified offscreen willow. No concept pixels were embedded, traced or resampled. The stationary first frame is the only pose: the pale near turn and fixed willow join were inspected, with no transition or contact animation to validate.

## Verification

Used the supplied art runner with `study docs/art/studies/glasswater-violet-current/violet-current.lua`. After inspection, rerendered twice and compared each output to the saved final PNG with `cmp`: both byte-identical.

SHA-256: `6d14ddc720cf4e124b4f5e6680a1c572e09d5a27109a242e1e1c11aa4882f6ea`.

Global `lint` passed: **4 assets, 25 studies**. Scratch blue-field crops and the previous PNG are comparison evidence only, not deliverables or scene assembly.

## Scene-verification limits

The workspace still contains no #153 layer, pipe patrol positions, or health-bar bounds. The supplied concept depicts scenery but cannot establish production patrol extents. Thus all three offset calculations and HUD clearance are checked; patrol/bar overlap, the physical willow join, and the actual #153 origin cannot be certified. No ungrounded repositioning was made.

The latest owner approval closes this round without an additional decision. It does not supply the missing scene geometry or turn the coordinate checks into independent evidence of patrol clearance. Future scene integration can verify those overlaps with #153 and the patrol/health-bar bounds.
