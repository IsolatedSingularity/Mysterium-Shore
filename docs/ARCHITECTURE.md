# Runtime ownership

Start with `ROADMAP.md` for sequence/gates, `WORLD_DESIGN.md` for design intent,
`CONTRACTS.md` for player-facing acceptance, `world_layout.json` for spatial topology
and `../PROJECT_MAP.json` for code/test ownership. `../MASTER_CONTEXT.md` is the
short human reading guide. This document explains runtime boundaries; it is not
another list of tuning values.

## Composition and data

`src/core/main.gd` creates the world, player and directors in that order. The
world builds terrain, ocean, props, chasm and lighthouse. Builders own geometry;
directors own cross-system behavior. `src/core/experience.gd` contains authored
timings, dimensions and route waypoints with units. Water equations and terrain
sampling remain in their respective domain modules.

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

The forest keeps its deterministic placement sequence. Only trees in the authored
trail corridor and witness clearing are omitted; omitted entries still consume
their original random values so the rest of the forest does not shuffle.

## Water and ritual

`sea_state.gd` and `red_sea_state.gd` provide surface queries. The ocean physics
clock and shared wave coefficients are also supplied to the shaders. Wave
changes must update CPU height, GPU displacement, bounds and boat/player tests
together. Fine normal detail may be visual only; large vertical displacement may
not be. Underwater effects follow the camera's depth below the sampled surface.

The ritual director owns phase progression, water rise, carrier force, crown
pressure and recovery. The basin owns its geometry and local effects. Exploration
owns interaction selection and duplicate prevention. Reset must clear all
temporary forces and effects while preserving the intended session aftermath.

The audio director owns bus gain arbitration. Ritual/hill events request changes;
they must not race against weather or score updates by directly writing the same
bus elsewhere. Original score files remain immutable source media. New synthesis
is generated offline by tools, with provenance and a measured in-game recording.

## Lighthouse representation

The current principal lighthouse uses nominal artistic coordinates plus camera-relative
render compression. The roadmap preserves that useful separation but does not preserve
the current single-arc deformation as a design requirement. R1 replaces it with an
articulated observer: independently controlled body thickness/height/distance, rigid
lantern/head, explicit optical watch origin and staged megalophobic screen occupancy.
The crown must never be accepted merely because a beam-direction dot product passes.

## Flood representation

`red_sea_state.gd` owns physical flood height. R2 may replace the current rectangular
render surface with a procedural water-volume surface derived from the existing chasm
cross-section. Do not introduce an unrelated second shaft equation. Physical height,
major GPU displacement, player transport, underwater state and reset remain coherent.

## Rendering and verification

The principal lighthouse uses artistic world coordinates and a compressed render
representation. CPU crown attachment and shader deformation must agree. Distant
aftermath silhouettes have no independent physics, shadow lights or full rigs.

Keep geometry, normal and lighting coordinate spaces explicit. Do not infer
projected silhouette quality from rigid transforms alone, or lighting quality
from passing source assertions. Check the actual Compatibility renderer.

Tests under `tests/unit` cover equations and contracts. Integration tests exercise
the actual scene/controller. Ordinary-input route tests establish reachability;
teleported probes isolate rendering problems. They answer different questions.
`artifacts/qa` contains disposable captures, recordings and baselines. Verified
results go in a dated QA document, with limitations and failures preserved.
