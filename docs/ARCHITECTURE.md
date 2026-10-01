# Runtime ownership

Start with `ROADMAP.md` for sequence/gates, `WORLD_DESIGN.md` for design intent,
`CONTRACTS.md` for player-facing acceptance, `world_layout.json` for spatial topology
and `../PROJECT_MAP.json` for code/test ownership. `../MASTER_CONTEXT.md` is the
short human reading guide. This document explains runtime boundaries; it is not
another list of tuning values. The independent [R0 review](R0_BASELINE_REVIEW_2026_09_30.md)
records historical research and its then-unresolved runtime-baseline gate.
[R0 execution](R0_EXECUTION_2026_09_30.md) records the fresh backend comparison and
clean-checkout verification. `project.godot` now explicitly selects Jolt Physics.

## Composition and data

`src/core/main.gd` creates the world, player and directors in that order. The
world builds terrain, ocean, props, chasm and lighthouse. Builders own geometry;
directors coordinate cross-system behavior. This is not a strict one-way dependency
graph: the witness reads the player/camera, and basin/encounter nodes own local audio.
`src/core/experience.gd` centralizes only selected ritual/aftermath timings, crown
stretch, relic scale and hill waypoints. Lighthouse, controller, audio and geometry
modules retain other authored constants. Water equations and terrain sampling remain
in their respective domain modules. Do not duplicate those values in the map.

`PROJECT_MAP.json` is an index, not a second runtime configuration. Its paths
are checked by the static validator. Change a setting at its indexed owner.
Avoid new global variables or several copies of one geometry constant.

## Ground and movement

`terrain_builder.gd` adds each land triangle to `ground_surface.gd` as it builds
the rendered/collision mesh. The sampler uses barycentric coordinates inside
those exact triangles. Vegetation roots and the hill trail use this sampler.
The analytical coast profile defines mesh vertices, not arbitrary contact points.

`hill_route.gd` builds real timber tread volumes, posts and stringers. A hidden
continuous collision surface follows the tread tops and joins level landings.
This avoids capsule snagging on individual riser faces. Footstep metadata lives
on physical bodies. The actual rendered rock boundary supplies its own collision.

`descent_route.gd` likewise already separates visible stair treads from continuous
welded support collision. The controller uses `move_and_slide`, slope classification
and floor snap, not an explicit stair-step solver. R3 must preserve ordinary-input
down/up traversal and guard safety rather than replace this arrangement by default.

`chasm_progression.gd` distributes a smoothed z-based approach signal, supplemented
by a local shaft-depth boost. It is not a general Euclidean distance query or a
puzzle-progression system. Keep that distinction explicit before R9 expansion.

The forest keeps its deterministic placement sequence. Only trees in the authored
trail corridor and witness clearing are omitted; omitted entries still consume
their original random values so the rest of the forest does not shuffle.

## Water and ritual

`sea_state.gd` and `red_sea_state.gd` provide surface queries. The ocean physics
clock and shared wave coefficients are also supplied to the shaders. Wave
changes must update CPU height, GPU displacement, bounds and boat/player tests
together. Fine normal detail may be visual only; large vertical displacement may
not be. Underwater effects follow the camera's depth below the sampled surface.

The ritual director owns the timeline and requests water rise, carrier force, crown
pressure and recovery. `main.gd` coordinates fall recovery and debug return; subsystem
reset helpers are deliberately idempotent. The basin reset is currently reached both
through `ritual.reset_effects()` and directly from main. Exactly-once recovery means
one consequential transition, not one invocation of every cleanup helper. The basin
owns geometry/local effects; exploration owns selection and duplicate prevention.
Transient effects clear while session pickups, the one-shot release count and intended
completed-ritual aftermath survive the relevant reset.

The audio director owns bus gain arbitration. Ritual/hill events request changes;
they must not race against weather or score updates by directly writing the same
bus elsewhere. `context_score.gd` owns stereo playback scheduling, crossfades and
bookmarks, not environmental bus ducking. Existing `AudioStreamPlayer3D` emitters
are not an accepted SAF/HRTF integration. Original score files remain immutable
source media. New synthesis
is generated offline by tools, with provenance and a measured in-game recording.

## Lighthouse representation

The principal lighthouse is a focused authored builder in `lighthouse_system.gd`.
A foundation supports eight rigid 25 km spine sections, a neck and a rigid
lantern head. The optical `WatchOrigin` is the lantern-room midpoint; the beam
inherits its full transform. An equal-angle chain distributes curvature with a
22-degree local limit, including the foundation joint. Its chord length is
`L*sin(N*b/2)/sin(b/2)`; bounded bisection solves the bend, then forward kinematics
places every rigid section. Global tangents stay between -12 and 170 degrees.
An unreachable authoring target saturates these limits and reports
`pose_target_error`; the default finale reaches the optical target over the shaft.
The head separately solves its optical offset and aims at the actual watcher.

Sections share the render root as siblings: direct nominal transforms avoid
accumulated float32 error from eight inverse/multiply parent transforms. This is
still scene-owned rigid articulation. Open body ends and recessed, same-stone
joint covers replace coplanar caps and black sockets. Rest-height UVs keep paint
and mortar continuous across sections without removing the weathered material.

Foundation/link height, body radius, lantern axial/radial dimensions, nominal
landmark distance and apparent magnification have separate authoring controls.
Crown stretch is baked into its mesh once. Joint bases remain orthonormal;
only the render root has a constant uniform compression/magnification scale.
Settings are authoring inputs used before `build()`, not live mesh rebuild APIs.

Camera-relative compression is applied once to the scene root. Both lighthouse
shaders now use Godot's normal MODELVIEW projection; the tower reads MODEL_MATRIX
for surface shading. There is no shader arc or finale translation. Mesh bounds
therefore describe the geometry actually drawn without enormous custom AABBs.
`_curve_point` retains nominal coordinates for existing audio/camera consumers,
but samples rigid sections. The surface contact light remains a local proxy.

R1 is ready for human review, not accepted. See `R1_REVISION_2026_10_01.md`.
The fresh frames are candidates until the user approves scale and composition.

## Flood representation

`red_sea_state.gd` owns physical flood height. R2 may replace the current rectangular
render surface with a procedural water-volume surface derived from the existing chasm
cross-section. The current basin surface is a 216x216 plane; the red-state radial
`contains` query is a coarse gameplay region, not a sealed volume. The excavated wall
is a triangulated height/angle mesh, with gallery/collar intrusions. R2 should derive
its section from that actual boundary, not merely sample `rim_radius`. Do not introduce
an unrelated second shaft equation. Physical height,
major GPU displacement, player transport, underwater state and reset remain coherent.

## Rendering and verification

The principal lighthouse uses artistic world coordinates and a compressed render
representation. CPU crown attachment and shader deformation must agree. Distant
aftermath silhouettes have no independent physics, shadow lights or full rigs.

`coastal_fog.gdshader` is a custom 16-sample depth-based bank integral, not Godot
Forward+ volumetric fog. Its NDC depth reconstruction is currently Compatibility-only.
The later R4 comparison must adapt that coordinate-space assumption before judging
renderers. A p95 <=16.67 ms `PERF_PASS` establishes the existing 60-fps minimum,
not achievement of the separate 144-fps / 6.94-ms stretch target.

Keep geometry, normal and lighting coordinate spaces explicit. Do not infer
projected silhouette quality from rigid transforms alone, or lighting quality
from passing source assertions. Check the actual Compatibility renderer.

Tests under `tests/unit` cover equations and contracts. Integration tests exercise
the actual scene/controller. Ordinary-input route tests establish reachability;
teleported probes isolate rendering problems. They answer different questions.
`artifacts/qa` contains disposable captures, recordings and baselines. Verified
results go in a dated QA document, with limitations and failures preserved.
