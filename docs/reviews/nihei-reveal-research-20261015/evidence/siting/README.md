# Collector siting: bounded comparison and HOLD

**HOLD / REVISE current phase. PROTOTYPE / ARTISTIC REVIEW PENDING.** No site in this bounded comparison meets both the safety and convincing-reveal gates. No production relocation was implemented. R3 remains frozen; R4 remains NOT OPEN. This is not proof that every possible site fails.

Baseline/runtime HEAD: `440a8d30fde0e9746c91620ad085306c4fd81a48`, branch `codex/nihei-collector-gallery`. Original prototype `a39d608` remains an ancestor and unchanged. Live canonical `agent/roadmap-baseline` and `codex/r3-technical-close`: `0c1edd9e0bd76395917418bc0344c327e86a06b2`; live development: `5ff70028d58b885caa1935cd8581b558ed26bfa2`. Remote `main` is separately `4f90f243607d10ecb6ddc440db85a9edf0fcb78d`. See `remote-refs.txt`, `start.json`, `verification.json`; final local commit/status are in `git-final.json`.

Hybrid scope: **BASELINE** is the rejected-location collector and approved R3 packet. **PRESERVE** all R3, authored asset geometry/scale/materials, other subsystems and installed game. **MODIFY** diagnostic placement/yaw and owned recess only. **FORBID** occluder removal, route/camera/FOV changes, production promotion without evidence. **ACCEPTANCE VIEWS** retain the four original cameras and add identified route-center eyes. **STOP CONDITION** is one credible candidate or HOLD. Zones: `chasm_rim`/`descent_gallery`; contracts C0/C1/C3/C5/C6/C9.

## Siting comparison

All positions are world metres; yaw is radians; scale is exactly one. Radial previews retain floor -86 and radius 86. The small set was derived from the route helix, collar bands and actual bearings. One approach-facing refinement was evaluated at C, with no production candidate or subsequent correction.

| Rank/site | Origin; yaw | Safety and visual result |
|---|---|---|
| 1 C, later east | (76.644,-86,156.991); -1.1 | No swept-volume/protected-triangle overlap, no changed bearings, no route-margin overlap. Radial facade reads side-on. |
| C, approach-facing | same origin; -2.295433 | Faces the actual t=0.78 approach. Safe measured separation remains; foreground services still fragment the facade and machinery. HOLD. |
| 2 B, later north | (52.046,-86,127.537); -0.65 | Excavation clears bearings, but 19 route samples enter the gallery's 2.5 m clearance envelope; three protected triangle bounding boxes overlap its envelope. Reject. |
| 3 A, sixth tangent | (-67.813,-86,248.890); -4.05 | Proposed excavation displaces 22 bearing hits, up to 30.29 m; 25 route-margin overlaps. All seven main landmark rays hit R3 at the middle approach. Reject. |

C's oriented recess spans azimuth 0.90..1.58, with core 1.00..1.48, unchanged depth taper 55/60/80/85 m and maximum 34 m radial recession. Its envelope follows the transformed mesh extent, not invented viewpoint coordinates. The unchanged assembly remains seated into the lower wall band, but clear visual communication of its bearing relationships was not achieved.

At t=0.75, all seven main landmark rays first hit existing installation geometry. At t=0.78 the housing is reached, but portal center and shoulders are blocked. At t=0.81, eye `(47.979794,-89.485001,123.948418)`, the crown hits `CollectorTier02/Services2` at 21.02 m; the right shoulder hits `PressureBay01/Services1` at 48.88 m. The nine projected landmark points span about 112 by 113 pixels, but this is an envelope, not visible silhouette area. All are inside the actual Camera3D frustum. The close t=0.84 view requires a 43.2-degree upward glance and still loses a shoulder and crane. Enlarging or reframing was not used.

## Evidence and verification

- [Labeled siting comparison](siting-comparison.png), [original fixed cameras](fixed-comparison.png), and [distant/close approaches](approach-comparison.png). All are unenhanced Godot 4.7.1 Compatibility pixels, 480x270, FOV 69; all R3 and V1 geometry stays visible. Right columns are explicitly temporary diagnostic previews, not production after-images.
- [12.53-second production-controller comparison](walking-comparison.mp4), [preview alone](walking-preview.mp4), [samples](walking-samples.png). Initial staging only; ordinary forward input, unchanged collision, one three-second glance. Both selected down/back traversals complete with zero airborne ticks. Return stops at selected index 493, 3.40 m from staging, not an exact return-to-spawn test.
- Eight fixed camera transforms match exactly; the original four also match the historical packet. Walking body traces match exactly; camera bases match for 169/188 frames. The final 19 retain small dynamic camera differences, so the complete clips are not exact camera/pixel A/B. Still clocks likewise do not establish full pixel determinism. Frames and decoded prior-clip samples were inspected; no subjective listening claim.
- Production preservation PASS: 1,471 exact records, 1,920 floor checks, 484 bearing contacts, 148,825 water checks, unchanged tests/tolerances. Import and actual scene startup pass. Import warns about an already-existing nested project under ignored artifacts.
- C's diagnostic sweep and assembly envelope have zero conservative overlap with all exported protected visual/collision triangles. All 484 wall/collar bearing rays remain unchanged. Broadphase nonzero counts are not claimed as exact triangle intersections. Full raw geometry is retained in `mesh-evidence.zip`; named hits, frusta, projections, coordinates and bearings are under `preflight/` and `oriented/`.
- Approach draw calls at t=0.75/0.78/0.81/0.84: production 354/333/253/190; diagnostic 431/612/642/557. No sustained performance certification or optimization work.

## Preservation and rollback

Only three new diagnostic harnesses, their UIDs, `tools/qa/collector_siting_clearance.py`, and this packet are committed. All 1,948 inventoried starting isolated files and 1,797 original-checkout files remain byte-identical, including Blender/GLB/provenance and existing uncommitted work. Original checkout remains `a865f1c`; its 47 starting status entries are preserved. Isolated starting status had 179 entries. No push, merge, installation or EXE replacement.

Root receipt and rendered BAT `--verify-hydra` PASS: embedded source `bdd75a72df8954cec34034d2e9c0461a76130241`, EXE SHA256 `648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464`. Initial nonrendering probe could not satisfy its `frame_post_draw` wait; that exact process was stopped and the proper rendered probe passed. No repair was made.

Runtime rollback is unnecessary: runtime still equals `440a8d3`, including the rejected original placement. To discard this pass, revert only its diagnostic commit on this isolated branch. Preserve `a39d608`, existing uncommitted files and the original checkout; never reset the root or install an older canonical build.

Methods use Godot 4.7 [Camera3D projection/frustum APIs](https://docs.godotengine.org/en/4.7/classes/class_camera3d.html) and [Geometry3D triangle intersections](https://docs.godotengine.org/en/4.7/classes/class_geometry3d.html). Reproduction commands and exact artifacts are recorded in `reproduction.md`.

Handoff: **Codex / model and effort not independently exposed / SAME CHAT**. The sample remains artistically unaccepted; no further search or production promotion is implied.
