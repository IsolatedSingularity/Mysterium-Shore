# R4-B corrective continuation, 2026-10-16

**TECHNICAL HOLD.** RNG/state preservation now passes, but first-use movement still reproduces 60.417/56.837 ms lower-entry stalls and gallery stalls above 33.3 ms. The authorized repair and single correction are complete. No Stage Two, export, installation, main merge or R5 work follows. Artistic acceptance remains absent.

Final runtime/test commit: **`1e77a1d80ee1db4ac7466ad0ffede23abd310752`**. This packet is a documentation-only descendant; its publication HEAD is recorded in the final chat. Source hashes accompany every final measurement and the media. See [PERFORMANCE.md](PERFORMANCE.md), [MEDIA.md](MEDIA.md), [REPRODUCE.md](REPRODUCE.md) and `source-identity.json`.

## Authority and scope

Jeff's attached October 16 corrective-completion request authorizes this continuation, superseding the older packet's stop instruction only within its stated bounds. Existing branch `codex/r4-b-atmosphere-20261016`, initial local and live remote HEAD `48ff51d7dd71d06ad2c50d356d54244b72c7eee9`; root/local/remote main `941703f7bee4075e1a87e4822162bc35ccc9bccb`. Initial ancestry: seven ahead, zero behind main. Retain original B `4b18999843cf1aef0eba1be479415f960f42e14f` and prior repair runtime `9e7b0a1e7e1d03daa757066fffeb90b19f406e4d`.

Classification: deterministic startup/performance work. BASELINE: held B, compared with consolidated main and installed-equivalent A/Hydra `62b8e08a73742c7e4c6c0ff1046d95c30bea3875`. PRESERVE: existing art, shared weather ownership, player/world clocks, camera, audio, water/flood/reset, lighthouse/Hydra, stairs/rails/collision, engine/renderer and settings. MODIFY: proven startup RNG defect, measured lighting coverage and focused verification. FORBID: later phases, water-optics/architecture repair, quality removal and unrelated changes. ACCEPTANCE: real graphical startup/state/audio continuity, comparable input-driven routes, disclosed p95/p99/max and no reproducible severe stalls. STOP: unresolved severe stalls after this bounded diagnosis; no Stage Two or install through a failed gate.

Affected sampled zones: south_approach, coastal_spine, hill_branch, chasm_rim, descent_gallery and red_chamber. Contracts C1/C2/C3/C4/C5/C6/C8/C9 remain applicable. No world geometry changes.

## Research consumed and implementation

Read the R4 atmosphere and forest/coastal-site dossiers and both retained B review packets. Their shared-state, causality and preservation requirements prohibit disguising the latency defect with less fog, fewer effects, different art, altered route geometry or a frame cap. Stage Two site/material recommendations remain unimplemented pending viability.

Exact [Godot 4.7.1 particle implementation](https://github.com/godotengine/godot/blob/4.7.1-stable/scene/3d/gpu_particles_3d.cpp) calls `Math::rand()` in the constructor, including construction performed by duplication. A fixed seed assigned afterward cannot undo that global draw. `restart(true)` retains the existing particle seed. The [Compatibility particle storage](https://github.com/godotengine/godot/blob/4.7.1-stable/drivers/gles3/storage/particles_storage.cpp) distinguishes buffer allocation, pre-roll and restart. The repair reuses the two newly built, paused startup emitters, then restores their transform, process mode, pre-roll, emission ratio and emitting state and restarts their never-played startup simulation with the original seed. It does not construct temporary GPUParticles3D nodes. Existing temporary impact MultiMeshes remain. Cancellation and failure use the same restoration path.

The global-call audit found footstep pitch and volume in `src/player/player_controller.gd`; sample selection has its own RNG. Neither is changed. Rejected approaches: reseeding global RNG to startup, moving all gameplay randomness to new generators, an arbitrary world snapshot framework, and removing production visual effects.

[Godot 4.7 stutter guidance](https://docs.godotengine.org/en/4.7/tutorials/rendering/jitter_stutter.html) explains why actual effect draws matter for Compatibility; [GPU optimization](https://docs.godotengine.org/en/4.7/tutorials/performance/gpu_optimization.html) informs isolating rendering work rather than inferring a GPU bottleneck from FPS. The exact [GLES3 shader-cache implementation](https://github.com/godotengine/godot/blob/4.7.1-stable/drivers/gles3/shader_gles3.cpp) supports treating disk-cache sensitivity as evidence, not proof of which driver/compiler/upload call blocks. No renderer migration or shader rewrite was attempted.

## RNG and audio evidence boundary

The original, unchanged graphical test first failed solely on global RNG; the same test passed after particle reuse. The strengthened successor additionally compares emitter identities/settings and an RNG sequence advanced 17 draws before warmup. Original exact sampled-world-state and 50 ms audio-position tolerances remain unchanged.

An initial new audio assertion compared paused `is_playing()` with resumed `is_playing()` and failed on four correctly resumed streams. That test-setup failure is retained. The [4.7.1 audio implementation](https://github.com/godotengine/godot/blob/4.7.1-stable/scene/audio/audio_stream_player_internal.cpp) queries AudioServer activity; pause can change that result. The corrected assertion checks original playback identity/position, restored pause flags and subsequent playback advancement. This is runtime continuity evidence, not subjective audition. GPU particle age and shader TIME are not certified as pixel-identical; this startup-only repair preserves configured pre-roll and seed, not arbitrary live particle-buffer state.

## Performance method and limits

Retained trace timestamps locate the old 183/245 ms lower descent events at about 275.9/276.6 seconds, the 95.5 ms gallery event at 281.2 seconds, and the 380/115 ms dry-return events at 433.5/439.8 seconds. A new targeted harness traverses the actual route geometry around those coordinates using controller input and continuously enabled physics. It relocates only between diagnostic windows. Two visits separate first exposure from warm repetition. Daylight/weather clocks use common landmarks; these short windows do not reconstruct all state accumulated during the full route.

All timing runs are serial, 1280x720 windowed, 480x270 internal, 69-degree FOV, Godot 4.7.1 GL Compatibility/Jolt, Radeon 860M, uncapped/VSync off and intended weather. No movie encoding, imports or cache deletion during measurements. Existing driver caches remain intact. Cache-disabled runs temporarily disable only Godot's shader disk cache and retain the override with each diagnostic; they are not representative clean-driver-cache certification.

Wall timing and pre-draw-to-post-draw intervals separate rendering spans from other work. Engine process/physics/CPU/GPU monitors are asynchronous, sometimes zero during their initial interval, and are not summed or used as synchronous attribution. Observer cost is retained. Initial short-baseline first-frame timing included deferred integrated-gallery construction; it is setup-contaminated evidence. The corrected harness waits at spawn for deferred construction before recording interactive windows. The existing continuous harness labels its initial settling interval separately as `startup`; both inclusive and interactive-only summaries are retained.

One diagnostic hid only `BeaconSurfaceLight` after warmup. It removed the lower-entry spike but retained a 384.264 ms dry-return render span, rejecting the beacon as the sole cause. It is reduced-quality diagnostic evidence, never a production candidate. Source inspection showed frozen startup never enables the acquired beacon and uses a different sun orientation from gameplay. The single follow-up correction draws five measured problem views with the existing beacon and gameplay sun orientation behind the cover, then restores both lights on success/cancel/failure. No authored gameplay light, shadow, shader, atmosphere, geometry, audio, asset, dependency or project setting changed. First visible proof is cover removal into input-driven movement, not artistic quality.

## Completed checks and decisive results

Final rendered zero-advance and 17-prior-draw RNG cases pass exact sampled state, original audio playback IDs and unchanged 50 ms position tolerance, particle/light identity/settings, restored pause state and subsequent playback advancement. Cancellation during particles and lighting passes; the injected watchdog restores state and exits 2 as expected. Parser/import, final targeted-harness parse, graphical production smoke, headless startup, intended/conservative weather/shelter, water response/reset, integrated water and Hydra checks passed. Final suite logs contain no unexpected engine errors. See `evidence/checks.json` and per-run outputs; cancellation JSON has empty failure lists.

| Comparable run | Baseline p95 / max ms | Candidate p95 / max ms |
|---|---:|---:|
| Final normal-cache short windows | 9.180 / 22.825 | 9.341 / 22.827 |
| Godot-cache-disabled short windows | 9.263 / 218.830 | 9.459 / 60.417 |
| Candidate diagnostic repeat | same baseline | 9.428 / 56.837 |
| Continuous normal-cache route | 8.446 / 124.751 | 9.052 / 30.919 |

The continuous candidate uses particle reuse **before** the five-view correction; both routes complete 27,604 physics ticks. Final source has short-route verification, not a repeated full sweep. Main also stalls near lower entry; this does not prove every old B stall was inherited. Sampled p95 meets 60 fps, not the separate 144 fps stretch target. Residual spikes occur during movement inside windows, mostly inside draw spans. Exact compiler/upload/scheduling attribution remains unproven. PERFORMANCE.md retains p99, individual outliers, construction separation, setup-contaminated initial runs and source boundaries.

Not run: final-source full traversal sweep, broad regression/optics QA, clean driver-cache test, native GL trace, Stage Two acceptance views, subjective listening, export or installed-launch test. The startup movie is fixed-step presentation evidence, not real-time pacing certification. Native frames show an unaccepted sharp boundary in the right-hand sky/fog region; cause is not established here.

## Preservation and unresolved work

Final rehash: all 224 cleanup-protected files and both historical archives match. The existing baseline snapshot's 554 files match the `941703f` Git archive exactly or by explicitly normalized text newlines. All 214 pre-existing dirty/untracked task files and their recovery copies match. All **19 currently present worktrees** remain, including the historical 18. Root HEAD/status, prior packets, installed executable/receipts/launcher and matching EXE/BAT rollback copies are unchanged. The installed-build verifier passes. Horror Audio data/repository received no writes or cleanup; the 224-file manifest is the rehashed scope, not a newly claimed whole-repository audit.

No export or review installation occurred. Original binary-producing identity remains `5936698516fd7645ba7adae09bcf3ec50ddc1805`. Installed EXE SHA256: `bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2`. Launcher BAT SHA256: `d1e7275140195a4c4ec41b53234d26949c5f5dcb23eaf2e91aa8706ae1c9238a`. Verified rollback is under root `artifacts/main-consolidation-20261016/recovery/installed` and `recovery/root-files/Launch_Mysterium_Shore.bat`; full hashes are in `evidence/protection.json`.

No storm/fog/wetness/drainage/puddle/lightweight-motion refinement has been delivered in this continuation. Existing B shortcomings remain: no eligible puddle depression delivered, incomplete visible drainage/wet metal, incomplete localized wetness and intermittent lighthouse reveals. Stage Two visual acceptance views and weather-context subjective listening are not complete. No artistic acceptance follows from startup tests.

Separate mandatory full-R4 closure debt remains boat underside visibility, ocean crossing/waterline artifacts, residual red-water optical legibility and stair/wall flicker. Nihei art remains rejected and deferred until after R6/design review. R5-A and elevator design remain closed. **TECHNICAL HOLD. No R4 PASS or next-phase authorization.**
