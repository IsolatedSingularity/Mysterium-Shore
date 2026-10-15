# Occlusion diagnosis and ownership

This is source inspection plus re-analysis of retained renderer evidence, not a new game run. Source copies under `evidence/source/` are byte-identical snapshots of the actual local collector worktree; their hashes are in `copied-evidence.json`. All paths below refer to that source unless explicitly marked canonical.

## Why the attempts failed

**Original sixth landing.** Eye `(0.222382,-40.485,266.7861)` looks steeply down toward the gallery at `(-5.020176,-86,281.8533)`. The portal ray hits `DescentRoute/RailsGratingsAndCables` only 1.048 m from the eye; the housing ray hits the same owner at 1.415 m. The crown ray hits the collar at depth 46 m, 7.668 m away. All seven main landmark rays first hit protected R3. The recorded all-services-hidden image remains blocked. The gallery appears only after the forbidden additional hiding of protected R3. This is a near-field route/collar problem, not a lighting or texture problem.

**A: sixth-landing tangent.** Moving sideways exchanges that obstruction for excavation/support conflict: 22 displaced bearing hits, maximum 30.29 m; 25 route-margin samples overlap. Seven main landmark rays still encounter R3 at the middle approach. Reject on safety before art.

**B: later north.** No displaced bearing hits, but 19 route samples enter the 2.5 m expanded assembly envelope and three protected-triangle AABBs overlap it. These are conservative broadphase results, not three proven triangle intersections. Reject without moving the route or weakening clearance.

**C: later east.** Historical conservative assembly/swept-geometry overlap and bearing checks are zero. The radial facade is oblique. Turning only its yaw toward the t=0.78 eye improves orientation but leaves foreground layers crossing the opening. At t=0.75, all seven main rays first hit installation geometry. At t=0.78 the housing is reached, but a bracket-like batch blocks the portal and left shoulder. At t=0.81 the crown and right shoulder remain blocked. At t=0.84 the targeted still needs a 43.225-degree upward glance, still loses the right shoulder and crane, and crops the composition through foreground services.

![Unchanged historical approach comparison](evidence/siting/approach-comparison.png)

The four target-facing stills are already more favorable than an unprompted walk. The 12.533 s comparison contains 188 frames at 15 fps, down-walk only. Its source also simulates an unfilmed return; it is not a filmed two-way route. All 188 decoded comparison frames were inspected in twelve chronological sheets, `evidence/walk-all-01.png` through `12.png`, with full-size stills for detail. This is complete frame coverage, not a claim of subjective real-time video playback or audio listening. The video has no audio. The deliberate glance occupies about three seconds and improves the opening's exposure, but does not establish a continuous monumental load path. The camera bases differ in the last 19 A/B frames; identical body traces do not make those pixels exactly comparable.

## Camera-space evidence, not a visibility percentage

The raw [landmark table](landmark-rays.csv) preserves all 36 named rays, projected coordinates and first hits. The nine C landmarks occupy an approximately 112 by 113 pixel bounding envelope at t=0.81 in 480x270. That is about 9.8% of the screen's rectangular area, **not** visible facade coverage. Empty space, self-occlusion and foreground blockers occupy part of it. A `NONE` ray may point through a hole or miss the finite target surface; it cannot certify a visible machine.

For a vertical FOV of 69 degrees, `f_y = 270 / (2 tan(34.5 degrees))`, approximately 196 pixels. A 1 m detail at 50 m camera depth projects to about 3.9 pixels. Bolts, thin crane rigging and texture grain cannot carry the large-scale composition. Large openings, genuinely deep reveals, connected load paths and human-scale rails need separate readable bands.

![Measured plan](plan.svg)

![Measured sightline sections](sections.svg)

The plan collapses all elevations; it is not collision proof. The section plots use each ray's horizontal distance rather than pretending all rays share one cutting plane. Grey collar bands show elevation constraints only. No new excavation has been geometrically certified.

## Precise owner and alteration matrix

| Owner / construction | Role and dependency | Proposed treatment / safety boundary |
|---|---|---|
| `descent_route.gd`, `build()`, `ContinuousGallery`, `GallerySupport`, `RailsGratingsAndCables` | All 16 flights, visible treads/stringers/guards, hidden smooth colliding deck, wall-side feeder tray; metal batch mixes rails and cables | Freeze every vertex/transform/collider. Never hide a material batch or separate “cables” by node name. No alteration proposed. |
| `descent_route.gd::_build_lining()`, `ConcreteCollars` | Colliding collars at depths 4..9.5, 46..51.5, 94..99.5; sampled from `excavated_point()` | Freeze. Cavity edits can change these even without editing this file. |
| `descent_route.gd::_wall_attachment()` / `_frame()` | Actual facing/collar triangle contacts, 484 upper/lower rays in retained evidence | Freeze contact locations, backing triangles and supporting geometry. No whole-shaft radius changes. |
| `abyss_system.gd::excavated_point()`, `ExcavatedFacing`, throat collision, water adapter | Shared excavation affects rendered lining, route bearings and containment; ritual breakoff owns upper panels | No change now. Next sample may only reproduce the measured C recess and must rerun original bearing/water gates before rendering; no extrapolation beyond its bounds. |
| `industrial_chasm.gd::_collector(70,2)`, `CollectorTier02/Services2` | Material 2 combines odd pipe runs, flange rings, bracket plates/beams, tray rails/rungs and cabinet faces | **Not an art-only whitelist.** t=.78 portal hit `(56.722641,-77.902634,139.354416)`; left shoulder `(61.673798,-77.239998,134.236588)`; t=.81 crown `(59.036877,-76.953987,136.694412)`. Azimuths about .785 rad coincide with j=12 mounting station at d=77. Pipe runs here occupy d=70..74.6. This is strong source/position evidence for brackets, not a per-triangle semantic ID. Preserve batch and bracket geometry. |
| `industrial_chasm.gd::_pressure_bay(1.22,1)`, `PressureBay01/Services1` | Main penstock rack; run 0 angle 1.162 rad, radius 1.7 m; also smaller services. No production collider, but machinery continuity and support relationships matter | Right-shoulder hits around `(68,-71.5,164.7)` are consistent with this main pipe's near surface. Keep as dominant foreground backbone. Do not shorten or move it to reveal a shoulder. |
| `PressureBay00/Concrete` and `/Services1` | Civil pylons and pressure lines block the earlier t=.75 approach | Retain. Treat .75 as a deliberately partial foreshadowing view, not an excuse to remove a pylon. Main reveal must work at .78 and .81 while moving. |
| `industrial_chasm.gd::_flange()` bolt instances and face trim from `_collector()` | Visual detail, no collision or calls to `_mount()` / `sources.append()` of its own | Only demonstrably isolated bolt/face-detail triangles could be omitted/re-authored without changing bearings/colliders. Current evidence does **not** show that doing so fixes the reveal. No such change is necessary to the preferred design. |
| `_collector()` thin 0.08 m cable bundles | Visual service continuity; separate from protected R3 feeder; no physics collider | Conditional future reroute within the same support span only after semantic separation and endpoint/clearance checks. Keep trays, brackets and fixtures. Source inspection alone cannot prove the new route safe. Not part of the initial preferred sample. |
| `_fixture()`, `sources`, `src/audio/industrial_acoustics.gd` | Practical lights plus audio sources placed at real equipment; source ordering drives sound assignment | Preserve all existing lights/emitter positions/order. Deleting a bay can remove/reindex sound sources even though its meshes do not collide. |
| `collector_gallery.gd`, original GLB | Unaccepted local collector, three shadowed omnis, no player route or audio ownership | Replace only in a separately authorized hero sample; do not present the original as approved or alter the installed runtime. |

The apparent simplicity of “hide services” is misleading twice: it fails at the original protected landing, and at C it risks removing structural members from a mixed batch. The correct next experiment is composition around retained occluders, with semantic geometry visibility measurements before any art-only rerouting is considered.
