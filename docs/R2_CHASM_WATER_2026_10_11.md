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
