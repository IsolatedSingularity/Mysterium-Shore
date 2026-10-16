# R4A direct repair: REJECTED optical candidate / HOLD

The repair is **not suitable for promotion**. Mechanical checks pass, but repeated camera crossings still show broad dark surface bands. See [the failed ocean crossing](repair-ocean-crossings/360-crossing.png) and [crossing movie](repair-ocean-crossings.mp4). The one bounded artistic correction is exhausted. Stop for Browser and Jeff review. R4B is not dispatched.

![Rejected crossing: broad dark band](repair-ocean-crossings/360-crossing.png)

The normal BAT and installed EXE remain unchanged. A separate diagnostic preview exists at `artifacts/r4a-repair-preview/Launch_R4A_Repair_Preview.bat` in the root checkout. Its executable is deliberately not installed or committed. Closing it and using the normal BAT returns to the existing build. Do not nominate this rejected candidate for normal use.

## Identities and preservation

- Runtime source: `e98969834eff7cdc79e3473d41b346a4099b22f7`, branch `codex/r4a-direct-repair-20261015`.
- Reconstructed installed baseline: `62b8e08`, built from installed integration base `ea8ce4dd687535701927480d1ae5bcb6312d231c` plus the original R4A-only patch. This preserves the actual local integration; it does not merge Browser documentation or cherry-pick a new R3 candidate.
- Original R4A remote: `5936698516fd7645ba7adae09bcf3ec50ddc1805`; original runtime `48ee94c983109c0c79c6450a184e54f1f4e040b7`.
- Refreshed Browser authority: `5c9bc26db110b6e52549701604b35307c63ef828`. Canonical remains `9ff104303091cc69119d3c4fca4bb26f2d6fb4e6`. Neither was merged or reset.
- Root checkout remains `a865f1c` on `codex/aftermath-hydra-v6-duet`, with pre-existing user modifications. Original R4A worktree has generated import/UID status, no additional substantive runtime diff. Other worktrees were inspected read-only and retained; [inventory](storage.json), [final refs](worktrees-final.txt).
- Installed EXE SHA256: `bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2`. Its nominated source remains `artifacts/r4a-integrated-20261015`. Root receipt verification passes. Previous R3 EXE and pre-R4A recovery backup are retained.
- Diagnostic EXE SHA256: `a04e1e84fa9a93a002ef290ca47eec3c283266866fc8c09074fc8837f1942ca9`.
- [Source receipt](source-receipt.json) lists every embedded runtime/configuration input; [preview receipt](preview-receipt.json) records normal BAT/manifest/EXE hashes. No installed runtime file is missing from the repair. Hydra/industrial assets and owners are preserved. Three R3 text files differ only in line endings. Packaged inclusion probes PASS: Hydra has two minds/eight voices and industrial chasm has 17 collision meshes. Logs are retained separately.

## Bounded candidate

Hybrid work. BASELINE: installed R4A's improved ocean direction. PRESERVE: R1/R2 art, R3 geometry/bearings, Hydra, flood clocks/containment, ritual/reset, music, 69-degree FOV, 480x270, coast Bayer and renderer. MODIFY: shared ocean crest/group shape, shallow transmission/crossing composition, redundant water rendering, necessary ocean swim tracking. FORBID: new weather/forest/audio systems, global FPS/physics changes, dependencies, deletion and normal deployment. ACCEPTANCE VIEWS: paired shore/boat/elevated/near-water/red stairs, repeated crossings, input motion. STOP: one candidate plus one correction, reject visible crossing defects.

Ocean uses the original six shared components with ocean-only second-order crest shaping and slow envelopes travelling at half phase speed. The two broad components gain 1.35; red wave constants/equations remain unchanged. CPU, water geometry and shore wet-history sampling use the same new height. An indexed mesh reuses repeated vertices without reducing triangle coverage. Existing terrain-driven surf/run-up/history continue coherently with that height; the eight spray sites are still a limitation, not a completed coast-wide fluid model.

A single double-sided water material replaces split face priorities. Fog integration on water is evaluated at vertices and interpolated; its 16-sample field is unchanged. Invariant fog expressions move outside the loop, submerged non-air samples skip noise. Shifted transmission rays intersect a local surface tangent before measuring depth; foreground rejection remains. Red extinction changes to `(0.10,0.28,0.38)` inverse metres, improving submerged stair transmission while retaining dark deep water. This remains a screen-space/tangent approximation, with no offscreen recovery or local reflected objects.

Ocean postprocessing switches at positive rendered-camera depth, removing the 0.3 m fade. Near-plane clip-depth clamping and consolidated face composition **did not solve the visible crossing bands**. The first candidate's un-fogged underside patches were corrected once; the remaining broad band is explicitly rejected. No subsequent artistic search occurred.

Stronger waves initially failed the unchanged swim clearance requirement: 0.16 m versus >0.20 m. Ocean-only feed-forward of shared wave velocity along the swimmer's trajectory restored 0.39â€“0.89 m clearance. No camera lift, teleport, tick-rate change or red-water movement change was used.

## Evidence and measured performance

[Installed input replay](installed-input.mp4) / [repair input replay](repair-input.mp4), [ocean crossings](repair-ocean-crossings.mp4), [red rise/cancel/reset](repair-red-crossings.mp4). These run real movement actions and mouse events through the controller; section starts are staged teleports. The boat section starts aboard, then walks/swims away; it is not piloting. They are automated input replay, not claimed human play or one continuous island journey. Staged red high-water and repeated optical bobbing are separately labelled. Movie encoding is excluded from performance measurements. No subjective listening is claimed.

Paired native frames: [installed](installed-views/manifest.json) / [final](repair-final-views/manifest.json). [640x360 diagnostics](repair-360-diagnostic/manifest.json) are labelled and not shipping settings. Native stills preceded the swim-only correction; physics is disabled in those fixed poses, so their producing visual source is unchanged. Sea/weather clock 12 and camera poses/FOV match; motion clocks/trajectories are recorded and not asserted pixel-identical after changed waves.

Godot 4.7.1 `a13da4feb`, GL Compatibility, Radeon 860M, 60 Hz display, VSync off. Viewport GPU/CPU timestamps are available. Repeated 5-second sections cover walking, shore/swim, boat departure and red entry. Actual first-process traversals retain the existing driver cache; no truly cold driver cache was purged. The installed embedded PCK was loaded explicitly by the identical Godot engine for reproducible external harness execution. A clean source traversal is also retained. The first source run overlapped a failed diagnostic process and is excluded from comparison.

| Warm section | Installed p95 ms | Final package p95 ms | Final p99 ms | Final max ms |
|---|---:|---:|---:|---:|
| Walking | 9.472 | 10.314 | 10.665 | 11.543 |
| Shore/swim | 4.309 | 4.140 | 4.518 | 7.924 |
| Boat departure | 2.472 | 2.279 | 2.713 | 6.415 |
| Red entry | 9.467 | 9.417 | 10.222 | 12.363 |

No final repeated section exceeded 16.67 ms. This is a bounded sample, not an island-wide or subjective smoothness pass. Walking did not improve; the shader work is not a general performance fix. GPU time dominated. Hiding the separate fog quad alone produced little consistent benefit, so no global fog reduction was shipped. Fullscreen and windowed repeated p95 values were similar.

The first repair source traversal retained 138.81 ms boat and 134.37 ms red-entry stalls, absent on its repeat and subsequent final-package run. First-use material/shader work is plausible, not proven by a compilation trace. Existing warmup was not replaced with a speculative global preload system. Physics/display cadence can also contribute to perceived jitter; no interpolation or physics settings were changed without comparative evidence. Cold-first-use smoothness remains HOLD.

60/90/120 cap tests gave walking p95 17.33/12.18/10.22 ms. A 60-cap red-entry sample still exceeded 33 ms. Caps limit work submission, but no fan, wattage, GPU utilization percentage or input-to-photon latency was measured. LibreHardwareMonitor's sensor namespace was unavailable. No cap, VSync or refresh change was applied. Full per-frame wall/CPU/GPU/draw data, p99.9, maxima, deadline counts and slowest-1%-mean FPS are in [performance-summary.json](performance-summary.json) and [raw profiles](profiles/final-package-window-0/profile.json).

## Checks, limitations and disposition

PASS: import/parser, ocean GPU 1,536 probes at 1 mm; red GPU 9,600 at 1 mm; five-height boundary/physics; red sea/resurface/reset; water response 3,701 envelope + 124 depth samples; corrected ocean swim/two pickups/dry return; staged crossing/flood/cancel/reset runtime. Postprocess depth mismatch was zero in recorded crossings, which does not certify their pixels. The material-sharing test now checks one double-sided material against physical owner values; no numerical tolerance was weakened.

Failures retained: initial swim-clearance regression, first un-fogged underside renders, output-directory errors in boundary/GPU harnesses (rerun with explicit valid paths), failed external-script launch/contaminated timing, wrong fog-node lookup, and standalone BAT verifier compatibility. The BAT verifier now uses the existing dependency-free SHA256 method. Native package smoke passes. No broad regression suite or human latency/audio/visual acceptance is claimed.

**TECHNICAL:** focused water safety/parity PASS, optical correctness and cold-first-use frame pacing HOLD. **ARTISTIC:** REJECT this candidate at the crossing gate; overall R4A REVISE. No normal installation update and no R4B. Scoped source rollback is the isolated `62b8e08` baseline; retain the rejected source/evidence rather than resetting another checkout. Browser and Jeff review should decide whether to authorize a specifically bounded surface-intersection/ordering repair. Continue in Codex, SAME CHAT; requested model/effort Astra High, actual backend not independently exposed.

Research consumed: latest Browser repair/review documents; original R4 dossier; [Godot 4.7 depth reconstruction](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html), [Compatibility compilation limits](https://docs.godotengine.org/en/4.7/tutorials/performance/pipeline_compilations.html), [render timing API](https://docs.godotengine.org/en/4.7/classes/class_renderingserver.html), [jitter guidance](https://docs.godotengine.org/en/4.7/tutorials/rendering/jitter_stutter.html), and [Finch's geometric wave model](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models). FFT, renderer migration, a fog redesign and guessed warmup were rejected as scope expansion. No new third-party code/assets were admitted.
