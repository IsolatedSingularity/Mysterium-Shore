# R1 lower-taper continuity, 2026-10-11

**R1 TAPER CANDIDATE — AWAITING USER VISUAL REVIEW.**
Codex / GPT-6-family agent, inherited effort / SAME CHAT for visual review.
No model-setting change is claimed. Hybrid, one local silhouette correction.

Starting reviewed HEAD: `3a32d5d4a1dfa67833359b7745f6a6664ac335ec`,
`agent/r1-seventh-rest-awareness`; its prior runtime implementation was `69a1df4`.
Taper implementation: `a91a26fb61297a69d20ea8e27d1635f2add70bfd`, branch `codex/r1-lower-taper`.
The subsequent packet/state commit changes no runtime code.
Canonical remains `agent/roadmap-baseline` at
`94af7e8e3b499b414bb8db82c617b4536ec7fa9c`.

Local playable successor: `C:/Users/hunkb/OneDrive/Documents/Embryo/Shore-R1-Taper`.
Run its `Launch_Mysterium_Shore.bat`. Both original `Shore` and reviewed
`Shore-R1-Review` remain in place on their original branches/HEADs.

## Contract and user decision

The user accepts the seventh candidate's colossal mass, upright dormancy,
progressive awareness, rigid crown, seat clearance and sinking as directions.
This is partial visual acceptance, not R1 PASS or authorization for R2.
Owner: `src/world/lighthouse_system.gd`; zone `lighthouse_landmark`; C4/C6,
with C2/C3 attachment/reset preservation.

BASELINE: exact reviewed owner at `3a32d5d`, loaded beside the candidate in one
Compatibility session. PRESERVE: structural endpoint radii, base dimensions,
overall height, apparent scale, position, all pose/approach/timing code, crown,
seat, sockets, materials/shaders, FOV/camera settings, environment and gameplay.
MODIFY: only foundation radius between nominal heights 33760 and 45760.
FORBID: global slimming, scale/distance or camera compensation, crown changes,
new assets, sinking-speed changes, unrelated cleanup or broad QA.
STOP: one matched packet, then user visual decision. No corrective visual pass ran.

## Confirmed cause and local profile

The unchanged coastal free-look render exposes the foundation-to-first-spine
junction. Its projected outer foundation-ring extrema are approximately
(169.04,123.25) and (310.95,123.50) in the 480x270 rest image. They coincide with
the visible change in edge slope. The previous shallow coast view crops most of
this junction; a 45-degree upward free-look fixture from the same gameplay feet
was fixed before the production edit. No production camera or FOV changed.

The old radial slopes were -5500/45760 = **-0.1201923077** below the junction and
-700/26000 = **-0.0269230769** above, a **4.4642857** ratio. The first two sockets
are recessed by 2%; hiding them in a separately labelled baseline diagnostic
changed **zero pixels** in the rest junction view. Nearby spine slopes are
-600/26000 = -0.0230769231, then -1193/26000 = -0.0458846154. These smaller,
separate articulated transitions are retained. The lower foundation junction is
the confirmed target, not a reason to make the entire rig globally C1.

The original linear profile remains below 33760. A cubic Hermite section spans
33760 to 45260, with the original slope at its lower end and the first-spine
slope at its upper end. The final 500 units continue that upper tangent to the
unchanged junction radius 22500 at height 45760. Foundation radius 28000 and
first-spine endpoint 21800 at height 71760 are unchanged. The analytic profile
is C1 at all three transition boundaries. The actual final mesh chord also
matches the first spine's radial slope within 1e-5 after float32 storage.

Maximum inward change is approximately **194.29 nominal units**, **0.846%** of
the local old radius. Foundation volume changes approximately **-0.2054%**;
this is a geometric volume estimate, not a physical mass simulation. Height and
the maximum/base radius do not change. The curve remains strictly tapering.
The existing 32 angular facets remain; Hermite tessellation uses 32 intervals,
with the original long lower wall and a short straight finish. Foundation mesh
changes from 64 to 2176 triangles, with no new mesh instance or material.

## Native evidence and assessment

- [Five matched gameplay pairs](reviews/r1-taper/comparison.png)
- [Rest/acquisition junction detail](reviews/r1-taper/junction-detail.png), identical
  crops enlarged exactly 2x with nearest-neighbor, not retouched images.
- [Native capture manifest](reviews/r1-taper/manifest.json)
- [Comparison checks](reviews/r1-taper/comparison-checks.json)
- [Focused numerical checks](reviews/r1-taper/focused-checks.json)
- [Baseline socket diagnostic](reviews/r1-taper/probe-manifest.json)

I inspected every full pair and the detail sheet. The local shoulder is softened
subtly; the body retains the same broad, enormous presentation. At 480x270 the
edge movement is small, and dithering makes the change easier to judge in paired
crops. The coast, upward rest and z=90 acquisition views change only the local
foundation presentation. The z=100 acquisition and rim images are pixel-identical;
the lower junction has moved out of those views. They are preservation controls,
not evidence that the taper improved there. No further visual correction is justified
before human review.

Five gameplay views share exact before/after numeric camera transforms,
FOV/near/far, influence, acquisition, pressure, flood state and crown/optical pose.
The new upward look is the same heading and 69-degree FOV as the coast fixture,
at normal gameplay eye height. Early acquisition uses production influence at
road z=90 and z=100, retaining this fixed camera/FOV for comparison. Those are
controlled phase samples, not a live walking or stationary-behavior test.

Godot 4.7.1 `a13da4feb`, Compatibility/OpenGL3, Radeon 860M, actual
`JoltPhysicsDirectSpaceState3D`; seed 711, fixed 60-fps warmup for 30 frames,
then frozen shader TIME and ambient clocks. Both repeated rest images are
pixel-identical; baseline rest also exactly repeats between diagnostic and final
sessions. There were 14 diagnostic images and 12 final images, two short graphical
capture sessions, plus one final batch-launch smoke session. Raw images/logs/failure evidence remain under
`artifacts/qa/r1-taper/`; the compact review packet is tracked here.

Capture preceded the implementation commit. The manifest retains its original
source record and SHA256 values; runtime/test/harness/project bytes were verified
unchanged at `a91a26fb61297a69d20ea8e27d1635f2add70bfd`. The offline prepare helper was subsequently simplified to
read the exact versioned fixture. Its capture-time snapshot is retained in raw evidence.

## Checks actually run and preservation

- Isolated import/parsing succeeded; only existing OBJ ambient-material import warnings.
- Focused gate passed **22567 checks**: monotonic/local radius bounds, unchanged
  endpoints, finite-difference tangent continuity, final mesh chord, finite and
  nondegenerate outward triangles, valid normals/paint UVs, and manifold edges
  with exactly the original 64 open-end boundary edges.
- **All 35 other meshes have identical surface arrays.** Nine representative
  rest/onset/acquired/deep/finale/aftermath samples have exactly identical spine,
  seat, crown, render, approach and optical transforms to the reviewed source.
  Optical attachment maximum 0.002028 m, below unchanged 0.003 m limit. Sampled
  seat excursion 0, below unchanged 0.05 nominal-unit guard.
- Graphical harness passed actual game reset and completed-red aftermath checks.
- Matching metadata, repeated-frame comparisons and Git whitespace checks passed.
- Actual batch launcher from an unrelated folder passed the silent graphical smoke:
  `SMOKE_PASS player=grounded systems=5 resource_cache=65`, exit 0. No owned engine
  process remained. Packet links/JSON/PNG dimensions, exact changed-file inventory,
  identical pose-function source, and both preserved checkout states were verified.
- The initial focused run found intermediate Vector2 precision loss affecting
  unrelated meshes, plus harness indexing/path assumptions. Restoring scalar
  arithmetic and comparing mesh arrays in matching tree order fixed the failures
  before the candidate render. The timed-out failure log is retained; the finite
  runner killed its owned process. No acceptance tolerance was loosened.

Only the lighthouse runtime owner changed. No pose function, progression,
camera, shader/material, ritual, flood, audio, VFX, asset, launcher or engine
version file changed. The original checkout's user-owned untracked recovery files
and sidecars remain untouched. No exhaustive QA, performance sweep or listening
test ran. This is radial-profile continuity, not a claim of globally smooth
faceted normals or universal collision freedom across the articulated rig.

Remaining: user visual decision, later R1 technical gate, and any separately
authorized stationary-approach investigation. Sinking speed and player-motion-
dependent approach are preserved. R1 remains open; R2 and canonical merge remain
unauthorized.

Implementation reference: Godot 4.7 [SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html),
using the existing triangle/UV/normal-generation path. No new geometry system.

## Exact changed-file inventory

```text
src/world/lighthouse_system.gd
tests/fixtures/lighthouse_taper_views.json
tests/integration/lighthouse_taper_evidence.gd
tests/unit/test_lighthouse_taper.gd
tools/qa/r1_taper_evidence.py
MASTER_CONTEXT.md
docs/roadmap_status.json
docs/R1_LOWER_TAPER_2026_10_11.md
docs/reviews/r1-taper/after-01-coast.png
docs/reviews/r1-taper/after-02-coast-junction.png
docs/reviews/r1-taper/after-03-rim.png
docs/reviews/r1-taper/after-03-road90-acquiring.png
docs/reviews/r1-taper/after-04-road100-acquiring.png
docs/reviews/r1-taper/after-repeat-rest.png
docs/reviews/r1-taper/before-01-coast.png
docs/reviews/r1-taper/before-02-coast-junction.png
docs/reviews/r1-taper/before-03-rim.png
docs/reviews/r1-taper/before-03-road90-acquiring.png
docs/reviews/r1-taper/before-04-road100-acquiring.png
docs/reviews/r1-taper/before-repeat-rest.png
docs/reviews/r1-taper/comparison-checks.json
docs/reviews/r1-taper/comparison.png
docs/reviews/r1-taper/focused-checks.json
docs/reviews/r1-taper/junction-detail.png
docs/reviews/r1-taper/manifest.json
docs/reviews/r1-taper/probe-before-02-coast-junction.png
docs/reviews/r1-taper/probe-before-sockets-hidden-rest.png
docs/reviews/r1-taper/probe-manifest.json
```
