# R0 independent baseline review — 2026-09-30

**Historical review disposition: REVISE R0; R1 was not authorized.**
The later [R0 execution report](R0_EXECUTION_2026_09_30.md) closes these blockers
with fresh local evidence. The original review findings below remain historical.
This report records the review
and research, not a new feature plan. `roadmap_status.json` is the phase gate;
`ROADMAP.md` continues to own the sequence.

## Scope and synchronization

Reviewed `agent/roadmap-baseline` at
`d86d82520fe754f97fb72897b20abbf6614aba96`, against the runtime source baseline
`main` at `4f90f243607d10ecb6ddc440db85a9edf0fcb78d`. Both live refs matched at
review entry. The comparison is two commits ahead, zero behind, with the runtime
baseline as merge base. Those commits reconcile guidance, topology, contracts and
validation; they do not change runtime source. The intermediate contract commit
is `09612ad30cae7e1b989ffefad6fad7f9e2a09abd`.

The nine requested entry documents were read in order, followed by the thirteen
named runtime owners, the approach director, key lighthouse/beam/fog shaders and
owning unit/integration test sources. No binary corpus, ignored cache or bulk
history was read. The stale world-design branch was not merged.

This environment has connector access to the committed repository, but no local
checkout or approved Godot executable. Direct Git access failed DNS resolution.
Local edits/tests used exact, blob-checked text copies, **not a clean clone**.
The user's desktop worktree cannot be inspected here. The commit carrying this
report identifies the final patch; no self-referential final SHA is embedded.

## Blocking prerequisites

**R0-B1 — backend identity and verification.** `project.godot` has no explicit
3D physics engine selection. The intended Jolt baseline cannot be inferred from
the engine version or new-project defaults. Confirm the effective backend with
the exact approved binary and any overrides, establish pre/post-change collision
evidence, and only then pin the intended setting. This patch leaves all runtime
configuration and gameplay tuning unchanged.

**R0-B2 — fresh checkout/runtime evidence.** Full static validation against real
assets, exact 4.7.1 import/parser checks, Compatibility shader sanity, the four
existing Godot unit tests and smoke have not run in this environment. Passing
Python tests and historical September QA reports cannot close this prerequisite.

These are verification blockers, not a request to redesign the lighthouse, flood
or stairs. Their known limitations belong to their already assigned phases.

## Architecture corrections grounded in source

The composition root still builds the world, player and directors. However,
`experience.gd` holds selected timings/dimensions and hill waypoints, not all
authored tuning. Domain modules retain their own geometry/state. The former
claim that world builders never access player/audio behavior was too strong:
the witness and passenger are behavioral nodes, and ritual/reset coordination
crosses those boundaries. The project map now indexes player, progression and
static QA ownership and missing targeted tests instead of implying strict layering.

`shore_ritual.gd` owns the ritual timeline and temporary requests; `main.gd`
coordinates fall/debug/recovery transitions. Both can reach basin cleanup.
Cancellation must produce one consequential transition with **idempotent helper
cleanup**, not require every reset helper to be called exactly once. Session
pickups and the intended aftermath remain distinct from temporary flood/shake
state. No reset implementation changed.

`ambience_director.gd` owns bus gain arbitration and the limiter;
`context_score.gd` owns selection, crossfades, playhead bookmarks and repeat gaps.
Its four imported pieces are stereo music, not HRTF emitters. The current
approach signal is z-based with a local shaft-depth boost, not general Euclidean
distance from the chasm. Preserve it now; revisit its scope before R9 expansion.

The topology describes a coherent single-island route graph. Its existing
`world_layout.json` is unchanged: runtime geometry is still authoritative. The
validator now checks each declared route step, excludes future/nontraversable
zones from current routes, and allows legitimate out-and-back sequences. This
proves consistency of declarations, not physical reachability.

## Research and consequences for later phases

The sources below are primary engine/creator documentation checked during this
review. **Engine facts** and **recommendations** are intentionally separate.
Versioned 4.7 documentation is API evidence, not proof that a particular local
4.7.1 executable was executed or that its build identity is correct.

### 1. Physics baseline

**Engine facts.** The [4.7 ProjectSettings reference](https://docs.godotengine.org/en/4.7/classes/class_projectsettings.html#class-projectsettings-property-physics-3d-physics-engine)
says `DEFAULT` currently selects GodotPhysics3D, while projects created starting
in 4.6 default to Jolt. These statements concern different cases. The
[Jolt guide](https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html)
documents the built-in backend, explicit `Jolt Physics` selection, restart and
collision differences. In particular, margins and internal-edge handling are
not a promise that arbitrary seams between separate bodies disappear.

**Recommendation.** Record binary path, full version/build string and checksum,
repository SHA, effective renderer/backend, physics tick rate, interpolation,
threading and relevant overrides. The launcher already checks `4.7.1.stable.`
for both bundled and PATH binaries; the older audit's missing-launcher-check
finding is stale. That version guard does not identify the effective backend.
Do not silently turn an implicit GodotPhysics baseline into Jolt and call it a
behavior-preserving pin. Do not adjust collision margins, gravity or movement
speeds to make a backend comparison pass.

### 2. Large coordinates and the lighthouse proxy

**Engine facts.** [Large-world documentation](https://docs.godotengine.org/en/4.7/tutorials/physics/large_world_coordinates.html)
distinguishes ordinary single-precision vector coordinates from double-precision
builds and explains their costs and shader limitations. A GDScript scalar float
does not make every Vector3 calculation double precision.

**Source finding and recommendation.** The current tower uses huge nominal
coordinates and camera-relative render compression by 0.015. Positive uniform
scaling about the eye preserves perspective directions mathematically; it does
not preserve physical depth relative to uncompressed geometry, remove all
nominal-coordinate roundoff, or certify culling. Retain the near-origin playable
island and this logical/render separation for R1. Test off-axis and moving-camera
views, depth ordering, bounds and optical attachment. There is no evidence here
justifying an engine migration, double-precision rebuild or larger physical ocean.

### 3. Articulation and procedural motion

**Engine facts.** [Transform3D](https://docs.godotengine.org/en/4.7/classes/class_transform3d.html)
and [Basis](https://docs.godotengine.org/en/4.7/classes/class_basis.html) support
explicit rigid transforms; nonuniform scaling in a rotated hierarchy can create
shear. [SkeletonModifier3D](https://docs.godotengine.org/en/4.7/classes/class_skeletonmodifier3d.html)
provides post-animation pose modification. The 4.7 references expose
[LookAtModifier3D](https://docs.godotengine.org/en/4.7/classes/class_lookatmodifier3d.html),
[IKModifier3D](https://docs.godotengine.org/en/4.7/classes/class_ikmodifier3d.html)
and [TwoBoneIK3D](https://docs.godotengine.org/en/4.7/classes/class_twoboneik3d.html);
[SkeletonIK3D](https://docs.godotengine.org/en/4.7/classes/class_skeletonik3d.html)
is deprecated.

**Recommendation.** R1 can start with a small rigid Node3D hierarchy rather than
a skinned tower. Crucially, the present tower shader reconstructs world positions
and bypasses `MODEL_MATRIX`; merely adding parent joints will not articulate its
rendered geometry. The beam shader does use the model transform. R1 must define
one shared pose/space contract for the tower, rigid crown, optical WatchOrigin,
beam, bounds and compression. Separate dimensions from pose; do not let parent
scale flatten the lantern.

R6 should admit a bounded skeleton and intentional delayed correction/weight
shift, using constrained modifiers where useful. The current procedural witness
has no accepted skeletal motion language. Pole-target foot placement and full
locomotion remain R7, not prerequisites for subtle encounter motion.

### 4. Compatibility versus Forward+

**Engine facts.** The [4.7 renderer matrix](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)
provides depth/height fog, reflection probes and screen/depth-texture access in
Compatibility. Engine volumetric fog and SSR are Forward+ features. The
[Environment reference](https://docs.godotengine.org/en/4.7/classes/class_environment.html)
notes SSR's screen-space limitations: it cannot reflect surfaces hidden behind
other objects. Neither renderer automatically supplies a watertight water volume.

**Source finding and recommendation.** Existing fog is a custom 16-sample
three-dimensional density integration, not Environment volumetric fog.
`coastal_fog.gdshader` hard-codes Compatibility depth reconstruction.
[Advanced post-processing](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html)
requires accounting for the different normalized depth conventions. R4 must
handle this before comparing renderers, otherwise the experiment compares a
broken shader against a working one. Use the same cameras, world/weather state,
270p/360p resolution and material intent, and record the actual renderer/driver.

The existing performance failure threshold is p95 16.67 ms (60 fps minimum).
It does not establish the 144 fps stretch target, approximately 6.94 ms. R4 needs
hardware-specific measured evidence and reviewed benefit, not a configuration
switch or a headless benchmark.

### 5. Smooth stairs

**Engine facts.** [CharacterBody3D](https://docs.godotengine.org/en/4.7/classes/class_characterbody3d.html)
floor snapping maintains floor contact under documented conditions; it is not
an automatic step-up height solver. [PhysicsServer3D](https://docs.godotengine.org/en/4.7/classes/class_physicsserver3d.html)
provides `body_test_motion` for explicit swept-motion queries.

**Recommendation.** The current gallery already separates visible industrial
treads from continuous welded support collision. Preserve that sensible approach.
R3 should first improve joins/guards and test down/up center and edge lanes,
turns, sprint and relevant jump cases. Only introduce an up/forward/down sweep
solver if evidence requires physical stair stepping, with headroom and landing
qualification. Increasing snap/margin blindly can hide one snag while creating
floating or unsafe traversal elsewhere.

### 6. Geometry-derived flood volume

**Engine facts.** [SurfaceTool](https://docs.godotengine.org/en/4.7/tutorials/3d/procedural_geometry/surfacetool.html)
builds procedural meshes without an added dependency.
[Geometry2D](https://docs.godotengine.org/en/4.7/classes/class_geometry2d.html)
supports polygon operations and triangulation; boolean results may include outer
contours and holes. A triangle fan or unconstrained Delaunay triangulation does
not automatically respect a concave or holed chamber boundary.

**Source finding and recommendation.** The current 216-by-216 PlaneMesh and
coarse radial water-region query are not the actual wall cross-section. R2 should
share the excavated wall's piecewise triangle representation or slice those
triangles at the water level, not add an unrelated radius function. Account for
collars and other solid intrusions; the flood range crosses a collar. Weld slice
segments with an explicit tolerance, handle coplanar/vertex cases, classify loops
and holes, and triangulate only valid water regions. Share that boundary with
containment/underwater logic. A sealed surface and submerged boundary can provide
the required volume impression without a fluid simulation dependency.

Test intermediate heights and changing boundaries, not only start/end. Include
wave crests at walls, outside spill, major CPU/GPU displacement, material
coordinates, camera crossings, player lift/free look and cancellation. Preserve
`ShoreRedSeaState` as the physical flood-state owner and the ritual as timeline
owner. No flood implementation was made here.

### 7. Asset admission

**Creator facts.** [Kenney](https://kenney.nl/support),
[Quaternius Universal Base Characters](https://quaternius.com/packs/universalbasecharacters.html)
and [Poly Haven's license page](https://polyhaven.com/license) provide useful
CC0 asset sources. License scope belongs to the actual asset/package, not every
preview, logo or item elsewhere on a site. [CC0](https://creativecommons.org/publicdomain/zero/1.0/)
does not clear unrelated trademark, privacy or publicity rights.

**Recommendation.** Before admission record creator, exact source/package,
license text, acquisition date, source checksum, modifications and import
settings. Check axes, scale, material cost, skeleton weights/retargeting and
collision on the approved runtime. Preserve originals and existing attribution;
compatible attribution licenses require their obligations to be carried forward.
Prefer admitted ordinary props/humanoids over crude substitutes, while keeping
impossible architecture procedural. No new asset or license decision occurred
in R0; export notices/contents still need their release-stage audit.

### 8. Narrow Horror-Audio boundary

**Repository finding.** Horror-Audio's current checkpoint records a blind spatial
proof but no human-accepted renderer. Its technical renders and Mysterium's
imported stereo score are not perceptual acceptance.

**Technical reference.** [SAF](https://github.com/leomccormack/Spatial_Audio_Framework)
separates its core license from optional modules/dependencies; do not assume a
wrapper or optional GPL component has the core's permissions.

**Recommendation.** Horror-Audio retains source/HRTF/BRIR admission, DSP research,
build choices and localization listening. After acceptance, R8 should expose
only one hero source's signal, source/listener pose and lifecycle/reset contract
to a bounded game renderer. Define coordinates, timing, sample rate, latency and
who owns occlusion before integration. Do not apply HRTF twice, spatialize the
whole stereo score by default, or ship the research workbench as game runtime.
No production dependency or spatial integration is authorized by this report.

## Validation, cleanup and evidence limits

The stdlib validator now rejects malformed/duplicate-key JSON, unsafe or missing
file references, mistyped schema fields, contradictory PASS/blocker states,
phase skips and disconnected/nontraversable current routes. It supports Git
worktree metadata and reads only the 12-byte GLB header for that check. Schema
checks are implemented in Python; this is not an assertion of external JSON
Schema certification. `VALIDATION_PASS` is explicitly static-only.

Thirty-five new Python tests exercise those contracts with malformed inputs and
temporary filesystem fixtures. The actual three metadata documents also pass
their schema/topology checks. Synthetic model/reference fixtures test the
validator, not the real game's assets.

The old executable-grafting algorithm packaged the removed `scripts/` layout,
bundled caches and patched an unrelated executable. Its entry point is now a
fail-closed pointer to the native exporter; the implementation remains in Git
history. Existing references therefore stay useful without leaving an unsafe
release route executable. No files or source media were deleted. Historical
shaders/generators and the apparently unused procedural car alarm remain: map
absence alone is not sufficient proof to delete potentially useful source.
Dated QA reports remain historical, not active authorization. The nonexistent
`legacy` category was removed from the code map.

**Fresh checks performed for this patch:**

- Remote ref/commit comparison and source/test inspection; exact before-copy Git
  blob identities checked for the edited existing files and unchanged topology.
- `python -m unittest discover -s tools/qa -p test_validate_project.py -v`:
  **35 passed**. Includes actual metadata schema checks and negative regressions.
- `python -m py_compile tools/qa/validate_project.py tools/qa/test_validate_project.py tools/release/package_executable_legacy.py`.
- Retired packager invoked in an empty temporary directory: expected exit 2,
  retirement diagnostic and zero files created.
- Text-copy diff/whitespace and scope inspection; no runtime source, shader code,
  `project.godot`, assets, topology, production dependency or gameplay change.

**Not run:** full `python tools/qa/validate_project.py` on a complete checkout;
Godot import/parser/shader execution; the four existing Godot units; smoke;
route, renderer, performance, export and audio campaigns. No historical test
result is represented above as fresh evidence. No visual/listening judgment is
invented. Existing route tests exercise actual input after their declared setup;
teleported probes and screenshot-save success provide different, narrower evidence.

## Smallest R0 closure pass

Use a real clean checkout of the resulting working branch, preserving main.
Run the Python regression suite and full static validator before expensive work.
Resolve R0-B1 with the exact approved binary/effective configuration and record
why any explicit backend pin preserves or intentionally establishes the tested
baseline. Reject an unexpected version rather than substituting another engine.

The [command-line guide](https://docs.godotengine.org/en/4.7/tutorials/editor/command_line_tutorial.html)
documents `--import` and script execution. With the verified 4.7.1 executable,
perform a clean import, run `test_progression.gd`, `test_resource_catalog.gd`,
`test_horror_direction.gd`, `test_atmosphere.gd` and `smoke_test.gd`. Use absolute
log paths. Check exit codes and parser/import/shader errors, not just PASS text.
Headless execution is not GPU shader compilation proof: include a bounded real
Compatibility renderer smoke for shader sanity, not the complete visual suite.

Only if the backend or owning collision systems change, rerun their affected
ordinary-input routes (including descent lanes, hill, water/reset and ritual
cancellation as applicable). Do not run the long audio campaign for unchanged
sound code. Close B1/B2 with fresh evidence, then explicitly disposition R0.
Until that happens, current phase stays R0 and R1 stays unauthorized. All eight
research directions above remain recommendations for their assigned later phase,
not implementation permission.
