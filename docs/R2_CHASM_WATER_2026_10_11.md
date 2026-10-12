# R2 chasm water candidate, 2026-10-11

**R2 IN PROGRESS / USER VISUAL REVIEW PENDING. R0/R1 remain PASS.**
Codex / requested Astra High / NEW CHAT; actual model selection is not independently
exposed. Continue the bounded technical gate in the SAME CHAT after visual approval.

## Scope and baseline

Hybrid work, one water-boundary candidate. Baseline and verified canonical/closure
remote HEAD: `938ab18311e022e41d515f27e45b22e002ea0081`, descended from approved
`caa10e0be8c306ff9ae781afbc6d9074b20f2a8c`. Candidate branch:
`codex/r2-chasm-water-boundary`, directly in Shore. Zones: `red_chamber` and its
contact with `descent_gallery`; contracts C0/C2/C3/C5/C6.

PRESERVE: excavation/collision, galleries/collars, floor/causeway/relic/ramp,
water palette and coefficients, ritual/player/reset ownership, lighthouse,
camera/FOV, fog/lights, 0.80 dithering, Compatibility/Jolt and 480x270.
MODIFY: surface boundary and its displacement synchronization only.
FORBID: chamber/route changes, visual restyling, camera concealment, R3 or phase PASS.
ACCEPTANCE VIEWS: accepted chamber camera; route views at rise 0/6/12/18/24;
underwater; separately labelled oblique diagnostic; short fixed-gallery motion.
STOP: this candidate packet for human review, without the full route/cancellation
or performance campaign.

## Representation and ownership

`chasm_water_boundary.gd` reads the **emitted** `ExcavatedThroat` triangle vertices,
not `wall_point()`, `rim_radius()` or a second excavation formula. A 161 by 63 RGB32F
texture preserves the original 160 sectors, 5 m rows and closing TAU column.
For a horizontal ray at the current water height, its containing row/sector is
selected. The original `(a,b,c),(b,d,c)` diagonal chooses the intersected triangle.
Ray/triangle-plane intersection gives the actual radius. Using the triangle plane
avoids cancellation on vanishingly short slice segments at row boundaries.

A single indexed mesh has a fixed 80 m interior (55 rings, 320 angles) and a
12-ring annulus (640 angles). Only the annulus moves horizontally in the vertex
shader. Four bounded fixed-point iterations solve the wall radius at the existing
wave-displaced height, including disturbance and agitation. A radial 0.08 m seal
offset covers the residual chord error between samples. No frame-time mesh rebuild,
texture upload, CSG or new collision. Opaque collars/gallery intrusions naturally
occlude the water behind them. The existing floor and walls bound the volume.

The node stays at `ShoreRedSeaState.LEVEL`. The existing shader adds `rise` once,
then unchanged waves. Material coordinates still come from actual world XZ/Y;
UV.x is an annulus interpolation weight only. State, coarse 108 m classification,
swimming and ritual timing remain with their original owners.

Minimum GPU validation exposed an existing synchronization defect: signed ripple
distance was squared using GLSL `pow(x,2.0)`, undefined for negative x. At clock
19 every original displacement probe failed; at clock 0 they passed. Replacing
that square by `x*x` in displacement and the matching ripple shading preserves
the equation but keeps the surface finite after the ripple passes. The same fix
is used by the new boundary solver. All 9,600 production-vertex probes then passed
the unchanged 1 mm CPU/GPU tolerance. This is the single bounded containment
correction; no material coefficients or lighting were retuned.

API references: [Godot 4.7 ArrayMesh](https://docs.godotengine.org/en/4.7/classes/class_arraymesh.html),
[ImageTexture](https://docs.godotengine.org/en/4.7/classes/class_imagetexture.html),
[shading language](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/shading_language.html).
These establish indexed clockwise topology, float data textures and shader sampling;
the actual 4.7.1 Compatibility binary is the execution authority.

## Evidence status

Final clean-source captures, minimum checks, preservation receipt and limitations
are recorded in the evidence completion below. Early failures remain in the local
`artifacts/qa/visual/r2-boundary-20261011/` diagnostic logs. Initial images with the
undefined signed-power behavior are rejected evidence, not an approved baseline.

## Completed preview packet

Production implementation: `4031faa`; exact clean capture/check source:
`624f5136079d668113e47f4d152a4fc6479addb1`. The subsequent evidence commit changes
documentation/packaging only. Final branch HEAD and remote equality are recorded
in the closing chat receipt after the normal push; canonical stays at `938ab18`.

Tracked packet: [before/after contact sheet](reviews/r2-chasm-water/before-after.png),
[lossless rising-water sequence](reviews/r2-chasm-water/rising-water.webp),
[native motion keys](reviews/r2-chasm-water/motion-keys.png),
[manifest](reviews/r2-chasm-water/manifest.json),
[capture hashes](reviews/r2-chasm-water/hashes.json).
All 16 original selected PNGs are byte-preserved beside the contact sheet.
The WebP decodes to all 61 original RGB motion frames without loss. The manifest
also retains hashes of every raw PNG, full numeric camera transforms/FOV/near/far,
rise, ritual age, water uniforms, clocks, runtime and protected-source hashes.

| Rise (m) | Max mean-slice error (mm) | Wave-solve residual (mm) | Sampled seal min–max (cm) |
| ---: | ---: | ---: | ---: |
| 0 | 0.039 | 0.043 | 0.81–13.31 |
| 6 | 0.022 | 0.028 | 0.96–13.65 |
| 12 | 0.022 | 0.025 | 0.57–13.20 |
| 18 | 0.024 | 0.024 | 1.63–13.52 |
| 24 | 0.024 | 0.036 | 2.05–14.16 |

Independent triangle-plane slicing measures each mean section and displaced
perimeter at clocks 0/6.3/19, with quarter-edge samples between all 640 vertices.
Positive seal means hidden radial overlap into rock, not a dry gap. Its variation
comes from straight water edges crossing the wall's diagonal kinks and interpolated
wave heights. The 8 cm offset is small relative to the approximately 99 m radius;
maximum sampled radius is 99.330 m, inside the unchanged 108 m gameplay region.
The measured range is evidence for these states, not an all-time guarantee.

Mechanical minimum:
- Godot `4.7.1.stable.official.a13da4feb`, actual `gl_compatibility` / `opengl3`,
  Radeon 860M, `JoltPhysicsDirectSpaceState3D`, 480x270 confirmed in the manifest.
- Import/resource and focused script execution completed. Boundary PASS: 148,825
  checks, 25,281 vertices, 49,920 triangles; manifold interior, 640-edge closed
  perimeter, positive projected areas at all samples and exact mesh-row crossings.
- Production vertex shader PASS: 9,600 readback probes, unchanged 1 mm tolerance
  for both radius and world height. No duplicate rise. Immediate scalar/uniform
  reset passes. Shader and CPU coefficients are unchanged.
- Startup PASS: ordinary held swim, released-swim underwater entry and actual
  interaction start; eye clearance 0.506 m, ritual age 4.517 s and carrier active.
  This short relocated test does not substitute for the full ordinary-input route.
- Static validator 8/8; Python 41 tests, 40 passed and one Windows symlink skip;
  diff whitespace check passes. Initial schema spelling and restricted temporary
  directory failures were corrected without changing validation criteria.
- Eight matched before/after views; all 16 interleaved repeats pixel-identical.
  Four-second staged motion uses ages 17–21 and one fixed accessible gallery
  camera, explicitly driven clocks and frozen shader TIME. No ordinary-input
  motion or performance claim is made from this capture harness.

Visual inspection: original native stills and representative motion-sequence keys
show a plausible continuous water surface at the wall through the sampled rise,
with no obvious dry wedge or square water corner in the gameplay views. Red palette,
waves and highlights remain recognizable. The major flood comparison includes the
necessary signed-square repair: the old shader disappears after the ripple passes,
revealing bedrock. This is not represented as a geometry-only visual difference.
The exterior oblique diagnostic is largely occluded by the headland and shows the
preserved square **floor**. It is retained but is not useful artistic proof of the
water boundary. Underwater remains deliberately dark; human judgment is pending.

Limitations: this is sampled containment, not a completed temporal/performance
gate. No full 42-second journey, phase cancellation matrix, full ramp/shore traversal,
aftermath campaign or representative performance benchmark was run. The 60 fps
minimum remains binding, 144 fps remains a stretch target, and recorded road stretch
debt is untouched. Nonfatal restricted `user://` cache warnings persist; graphical
shaders nevertheless compile and GPU readback passes. No audio listening was claimed.

Production changes are confined to `chasm_basin.gd`, new `chasm_water_boundary.gd`,
`red_tide.gdshader` and its new boundary include, plus their UIDs. Existing wall,
floor, route, player, ritual, red-state, lighthouse, postprocess and project settings
are unchanged from baseline. All 12 user-owned files retain their admission SHA-256.
Accepted R1 packets and ignored source/recovery assets were left intact. Import-only
metadata changes were archived diagnostically and restored. Shore remains the only
worktree/game root, with no `Test`, reset, force-push or canonical change.

**Disposition: R2 IN PROGRESS / USER VISUAL REVIEW.** No R2 PASS or R3. After explicit
approval: **Codex / Astra High requested / SAME CHAT**, bounded C5 technical close.
