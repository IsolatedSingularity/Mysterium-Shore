# R3 technical closure, 2026-10-12

**REVISE current phase.** Jeff accepted the staircase structure, geometry and rails. The remaining technical blocker is a reproducible left-edge return snag at the road/headland seam. No accepted visible geometry was changed; R4 and every artistic successor remain NOT OPEN.

## Scope and provenance

Starting candidate: `3a50c9b538656b74ef059ffa033d33617406e27d`.
Canonical: `1133bcbca6ab3b2333178669849ccc15a8dd66b0`.
Runtime/check harness checkpoint: `7d2c2bd258aebf2eed989ff7697dfb10876b418d`.
Successor branch: `codex/r3-technical-close`, in the original Shore checkout.
The final evidence commit is a descendant; its exact remote HEAD is reported in the handoff, avoiding a self-referential commit hash.

Deterministic implementation; fresh perceptual verification of unchanged architecture. Zones: chasm_rim, descent_gallery, red_chamber connection. Contracts: C1 traversal, C2 reset/session, C3 ownership, C6 preserved presentation and C9 performance. No art, audio, dependencies, renderer or physics settings changed.

[Scoped user decision](visual_baselines/r3-gallery-approved-20261012/decision.json) records the actual approval and existing packet/media hashes. Historical candidate manifests remain untouched. Their art still depicts unchanged geometry; their staged motion does not certify full traversal. Main/player changed, so historical whole-runtime identity and old technical results are not asserted for this successor. The fresh packet's provenance records current source/media hashes.

## P behavior

Physical non-echo P follows the player signal into `main.gd::_debug_respawn(true)`. It uses exactly R's cancellation/reset owners, then raycasts the existing route entrance floor, applies capsule clearance and faces the first gallery segment. Failed floor resolution retains safe R spawn. Arrival measured `(-5.000735, 0.820001, 140)`; R remains at road spawn. No added HUD instruction, discovery award, completion, forced atmosphere or second recovery machine. Normal position-driven atmosphere resumes after the shared R reset.

The implementation follows [Godot 4.7 physical key semantics](https://docs.godotengine.org/en/4.7/classes/class_inputeventkey.html) and [direct-space ray queries](https://docs.godotengine.org/en/4.7/tutorials/physics/ray-casting.html), retaining the configured single-thread physics setup.

## Measured gate

- Parser/import and static validation pass. Python QA: 77 run, 2 skipped, no failures. Initial sandbox temporary-directory errors were setup failures; a workspace TEMP resolved them without changing tests. The existing 520-line module limit remains enforced.
- Safety: 1,920 floor rays and 484 bearing contacts pass; route, supports, guards, walls, water and drowned-stair preservation hashes match the retained baseline.
- Continuous normal-spawn journeys: center walk, right edge (+1.65 m) sprint and center sprint with up to 32 jump presses per direction pass, including deep submerged entry, swimming return, all flights/landings and road return. No P/R, position assignment or disabled physics in this harness.
- Left edge (-1.65 m) sprint reaches the basin and returns up the gallery, then fails near the entrance. Target `(-3.048434, -0.201758, 142.0872)`; stopped body `(-3.044430, 0.552035, 142.4472)`. Contact: `FracturedHeadlandVolumeCollision`, normal `(0.056915, 0.257816, 0.964516)`. The 0.24 m arrival tolerance and full-width requirement are retained. This is not a fall or a globally trapped return: center/right return works, but the edge contract fails.
- Staged P/R matrix: ordinary, underwater, ritual 0.5/3.5/10/17.5 s, early/late recovery and aftermath. Each checks three requests, ignored echo, grounded destination, movement, cleared transients and preserved discovery/completion counts. Launcher P and underwater R also exercise focused captured mouse look.
- Existing full ritual journey passes completion and 10 s physical-R cancellation, including teardown and recovered locomotion. Completion carries the player 32.75 m with 24 m water rise.
- Actual stationary held-input probe: zero displacement, bob advance and footstep events. The initial guard probe slid 4.54 m and was correctly rejected as a stationary fixture; no runtime feedback change was needed.

Real-clock Godot 4.7.1 / Compatibility OpenGL3 / Jolt, Ryzen AI 7 350, Radeon 860M, WASAPI, 480x270 internal, 69-degree FOV, uncapped, 60 Hz physics. Each view: 240 rendered warmup frames, 1,440 timed frames, no capture readback during measurement. Entry/landing/basin p95: **7.292 / 5.537 / 8.145 ms**; maxima **18.823 / 7.028 / 13.302 ms**. One entry frame exceeded 16.67 ms. All meet the binding 60-fps p95 gate; 144-fps stretch remains nonblocking debt. Desktop measurements are not an exclusive-system benchmark.

## Evidence and disposition

[Fresh packet](reviews/r3-technical-close/provenance.json), [walking/P clip](reviews/r3-technical-close/walking-P.mp4), normal entry/landing/basin views and left-contact view accompany machine results and logs. Captures use the normal BAT launcher, live player physics and natural atmosphere. Clip: 10 s, silent, 15 fps samples from fixed-60 simulation; staged starts and P are explicitly separate from route certification. Agent inspected rendered views and temporal samples; no subjective listening is claimed.

Launcher: repository-root `Launch_Mysterium_Shore.bat`. Press P for chasm entry; R retains ordinary spawn recovery. [Successor art direction](ART_DIRECTION_ADDENDUM_2026_10_12.md) records all four requested objectives without implementing or authorizing them.

**REVISE:** resolve the narrow entrance/headland seam, rerun the failing continuous lane, and review any material visible repair before PASS. Removing headland collision indiscriminately or changing the route tolerance would conceal the defect. Accepted staircase art is frozen; no speculative repair was admitted here. No canonical integration. User-owned untracked files remain untouched.

Handoff: **Codex / Astra Medium / SAME CHAT** (requested continuation configuration, not a claim that runtime exposes active model/effort).
