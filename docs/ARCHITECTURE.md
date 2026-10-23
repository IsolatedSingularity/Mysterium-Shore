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
puzzle-progression system. Keep that distinction explicit before R11 expansion (current future numbering).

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
Eight rigid sections use forward kinematics driven by a canonical observer in
island/player metres at A=(-240,160,340). For the live player eye P, P-A supplies
horizontal bearing and depression. This is authored attention amplification,
not the fictional lighthouse position. The upper tangent depends on depression
plus smooth ritual pressure; eight section angles distribute that bend with
bounded local changes. Finale bearing is a 70-percent staging bias at full
pressure, retaining live bearing and elevation response. Neither apparent scale,
render compression nor fictional offshore distance enters this pose mapping.

The neck inherits the upper spine frame, with at most six degrees of relative
nod. The rigid crown continues that frame, including its yaw; it never resets to
an unrelated absolute nod. The shared quintic acquisition remains. A separate
optical gimbal at the lantern-room WatchOrigin owns scanning and exact beam aim.
It does not feed its orientation back into the gross body/crown pose.

One affine chain maps a posed rig point `q` into fictional and render worlds:
`p = L + a*q`; `r = C + c*(p-C)`, where L is the fixed fictional base, a is
apparent magnification, C is the render eye, and c is compression. These are
`rig_to_world` and `rig_to_render`. Pose angles never depend on a or c. Exact
beam aim uses the actual render-space WatchOrigin and player eye. This removes
the old inverse-scale wrist solve and its saturation. The finale has an authored
bearing into the opening from the ritual causeway, not a forced centimetre-exact
head-center position. No upper body or base translation stages the finale.

Sections share one render root as siblings. The crown stays rigid; its independent
radial/axial dimensions are baked at build time. Open body ends, recessed 2% stone
joint covers and continuous rest-height material coordinates preserve the ring
repair. The surrounding reef has a separate unmagnified root so it cannot engulf
the playable coast as the tower grows. Both use the same world compression map.

The beam uses a bounding box only for raster coverage. Its Compatibility fragment
shader analytically intersects a finite conical volume, integrates density along
16 samples, and clips at reconstructed opaque scene depth. It shades path length,
not a cone shell. It supports inside/outside views and a warm/red/blood-red palette
with rising energy. This is a bounded local volume approximation without volumetric
shadow maps or global multiple scattering; the nearby surface spotlight remains
a proxy. Vertex projection and CPU culling remain standard scene-transform paths.

The E14-D105 fourth candidate uses magnification 14, compression 0.003, a fixed
approximately 630 km offshore base, foundation radius 29000, eight 32000-long
sections, body radius control 16.4, crown radius 26 and crown axial scale 320000.
Foundation, taper and crown dimensions were examined separately. Two bounded
value-noise scales replace long nested-sine surface streaks; derivative filtering
suppresses unresolved fine detail. The cold paint identity and red escalation remain.
The human-rejected E16 checkpoint is 4728c775. See `R1_FOURTH_PASS_2026_10_01.md`
for the new bracket, measurements and pending human gate. R1 is not accepted.

## Flood representation

`red_sea_state.gd` owns physical flood height. The R2 candidate reads emitted
`ExcavatedThroat` triangles through `chasm_water_boundary.gd` and an immutable float
vertex texture. A fixed water annulus follows triangle-plane intersections at the
wave-displaced height in `chasm_water_boundary.gdshaderinc`; the existing red shader
still owns the single rise displacement and world-space material mapping. No wall,
collision, ritual or player owner changes. The radial `contains` query remains a
coarse gameplay region. See `R2_CHASM_WATER_2026_10_11.md` for seal measurements,
the signed-square synchronization repair and pending visual/technical gates.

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
