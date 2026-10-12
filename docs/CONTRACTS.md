# Player-Facing Contracts

These contracts prevent regression without freezing incidental implementation details. Prefer observable player behavior and approved rendered/audio evidence over private-field or exact-node-count assertions.

These are regression requirements and phase-specific acceptance targets, not a claim
that every target is already implemented. R0 establishes the baseline; C4 articulation
and optical origin belong to R1, C5 wall-to-wall geometry to R2, C7 phase 1/2 to R6/R7,
and production binaural integration to R8. Preserve existing behavior while those
gates remain pending. `roadmap_status.json` alone records phase disposition.

## C0 — Baseline and ownership

- Approved Godot version/runtime is explicit and reproducible.
- Static validation succeeds from a clean checkout without hand-created ignored folders.
- `PROJECT_MAP.json` points to real owners/checks.
- `docs/world_layout.json` describes design topology, not duplicate physics geometry.
- Ritual owns phase progression, main coordinates recovery/debug return, ambience owns bus-gain arbitration and red-sea state owns shared flood-height data. Reset helpers may be idempotently invoked by the coordinator; do not create competing transition owners.

## C1 — Traversal

- Every intentional route can be entered, traversed and exited as designed.
- The player does not fall through seams, snag on ordinary joins, tunnel through intended barriers or become trapped on a return route.
- Movement feedback follows real displacement; blocked input does not continue meaningful locomotion bob/footsteps.
- The long chasm descent prioritizes smooth, reliable movement. Visible stairs must read as coherent architecture even if hidden support collision is continuous.
- Accidental easy falls from the gallery are regressions. Explicitly authored exposure is allowed.

## C2 — Interaction and reset

- Interaction range/facing rules are explicit and tested through actual input.
- Session-local discoveries remain session-local across the intended resets.
- Fall recovery, debug return and ritual recovery cannot race.
- Ritual cancellation clears every temporary force, flood state, shake, audio state and presentation effect. Cleanup is idempotent; recovery/completion transitions are exactly once, not every helper call.
- OS mouse capture requires active focused play. Focus loss, minimization, window close and test teardown release it; scripted QA must not retain confinement.

## C3 — Shared world state

- CPU and GPU representations of the same large phenomenon remain synchronized where a mismatch is visible.
- Sea/red-sea clocks and wave coefficients remain coherent with player/boat physics.
- Terrain-derived placements sample the rendered terrain representation or a deliberately equivalent surface.
- Attached lights/props inherit their authored parent transforms.
- Atmosphere transitions respect spatial context such as coast, gallery, basin and future tunnels.

## C4 — Lighthouse and megalophobia

The lighthouse is accepted by rendered behavior, not by nominal kilometre values.

- Lantern/crown geometry remains rigid across all watch and ritual states. Local dimensions do not shrink, squash or shear.
- Height, body thickness, lantern size, distance and apparent scale are independent controls.
- The lantern room itself articulates as the “head”.
- A fresh session begins upright with fixed neutral crown/beam orientation. Existing chasm acquisition smoothly develops the observing gesture; dormant eye motion must not drive the pose.
- Once acquired, gross body and crown orientation respond to meaningful live island-local target bearing/elevation, including at full finale pressure. Exact optical aim alone is insufficient.
- Gross pose is independent of apparent magnification and render compression. Any authored attention space has explicit coordinate ownership.
- The crown seat continues the upper spine without a skinny or independently bending neck; after acquisition the rigid crown tracks the live camera without shear. Reset restores dormancy in a fresh session while completed-ritual persistent-red aftermath remains distinct.
- The full-width seat must stay behind the gallery underside during crown rotation; its mating corbel housing must not allow masonry to intrude through the railing or lantern room.
- An explicit optical `WatchOrigin`/equivalent is the aiming source for the beam.
- CPU attachment and GPU deformation/articulation agree.
- No tested watch/finale state produces tower self-intersection, accidental shaft clipping or culling disappearance.
- Sixth-pass user direction explicitly permits partial crown entry below the chasm rim at ritual climax. The main shaft remains outside the excavation. This exception does not authorize accidental body clipping or flood changes.
- Human-approved reference frames define acceptable megalophobic occupancy. Once approved, objective image guards may ensure later changes remain within a conservative envelope.
- The ritual may intentionally let the lantern/beam dominate a large part of the sky.

A passing direction-dot test alone does not establish megalophobia or visual correctness.

## C5 — Flood and water

- The water-response candidate preserves the 37 s ritual and 24 m rise while
  previewing faster water-driven ascent. Camera optics agree with the shared
  surface at render time, independently of body-contact/audio depth smoothing.

- The resting red chamber is already deep enough to dive to its sediment bed.
  Stairs enter the water and provide a reachable dry return; no raised causeway,
  island or hidden shelf supplies access to the buried ritual relic.
- The relic binding remains reachable using normal swimming/diving and E.
  Swimming and lift tutorial hints appear once briefly and fade; actual ceiling
  obstruction and interaction feedback remain truthful and distinct.

- The red flood visually fills the **actual chasm volume wall-to-wall**, not merely a rectangular plane.
- At sampled flood heights, the visible perimeter meets the intended chamber wall without obvious dry wedges, square corners outside the chamber or external spill.
- Physical water height and rendered major displacement remain synchronized.
- Flooding carries the player according to the ritual contract while retaining free look and cancellation.
- Material coordinates, normals, reflections and underwater presentation remain stable while the surface rises.
- Reset restores the pre-flood state exactly.

A scalar “water rose 24 m” test is necessary but not sufficient.

## C6 — Presentation

- User direction on 2026-10-12 fixes gameplay FOV at 69 degrees through chasm,
  ritual, recovery and aftermath, without compensating landmark geometry changes.
- Bounded actual-camera-depth dithering in the chasm retains the coast's 0.80
  amplitude, stationary Bayer matrix, tonal steps and 480x270 viewport. Depth
  treatment cannot depend on walking time. This candidate requires visual review.

Automated visual QA is a guard, not an art critic.

Fresh captures should verify correct dimensions, non-empty/non-black output, expected landmark presence where objective and a fresh-run manifest. Human review remains authoritative for composition, horror effectiveness, apparent scale, fog, water, material quality and animation quality.

Never treat an old capture as current evidence.

## C7 — Creature motion

Phase 1:
- Witness movement is bounded and intentional: constrained head/limb correction, contortion, weight shift or unseen repositioning.
- Procedural motion must respect joint limits and avoid random-noise flailing, self-intersection and obvious foot skating.
- It remains an encounter, not a chase.

Phase 2 is separately gated:
- locomotion/chase occurs only after a deliberate trigger,
- procedural feet/limbs are designed for selected authored routes,
- navigation does not thrash or require solving arbitrary terrain.

## C8 — Audio

- Automated QA proves required events contribute signal in expected windows, routing/state transitions are correct and the mix remains bounded.
- Subjective sound quality remains a listening judgment.
- Genuine spatial-audio acceptance requires perceptual localization, not just left/right RMS differences.
- A future SAF/HRTF integration begins with one hero source before broader adoption.

## C9 — Performance

Performance claims are hardware- and viewpoint-specific. Measure representative road, shore, lighthouse-watch, chasm, flood and aftermath views separately.

The existing 144 fps stretch target corresponds to p95 frame time <= 6.94 ms on the target machine. A renderer migration or major visual system should not silently relax that target; any exception must be explicit.

The existing benchmark emits `PERF_PASS` at p95 <=16.67 ms (60-fps minimum).
That result alone does not establish the 144-fps target above. Record both explicitly.

## Change protocol

For a non-trivial phase:
1. Read `docs/ROADMAP.md`, `docs/WORLD_DESIGN.md`, `docs/world_layout.json` and the owning files.
2. State the phase's smallest player-visible acceptance criterion before implementation.
3. Research established Godot/graphics/audio techniques instead of guessing.
4. Make the smallest coherent change.
5. Run cheap static/unit checks first, then the relevant route/render/audio/performance evidence.
6. Record what actually ran and distinguish objective measurement from human judgment.
7. Close with PASS, REVISE or explicit nonblocking DEFER.

Do not rewrite the entire test suite in one pass. Migrate brittle assertions toward these contracts when touching their owning area.
