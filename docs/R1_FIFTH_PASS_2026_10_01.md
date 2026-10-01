# R1 fifth pass: independent observer and bounded visual repair

**Disposition: R1 REVISE - HUMAN VISUAL GATE READY.** R2 was not started and remains unauthorized.

Starting branch `agent/roadmap-baseline`, HEAD `789109fdbabe2d4c699353c8ca7df48388a2d73e`, and clean tracked tree were verified before editing. Implementation commit: `0b738f2134d6b24d802d15ef66f042e245074a00`. The closing documentation commit is identified by final HEAD in `artifacts/qa/r1-fifth/evidence-manifest.json` and the handoff. Fourth-pass runtime `f3cbfc9b56f1104b8201c1577ca0743a8f674125` and rejected checkpoint `789109f` remain historical evidence; the fourth-pass report is unchanged.

## Selected geometry and ownership

Authored builder in `src/world/lighthouse_system.gd`; zone `lighthouse_landmark`, viewed from coast/approach, rim, descent and red chamber. C4/C6 are primary; C2/C3/C9 protect lifecycle, ownership and performance. No assets or dependencies were added.

- Base `(-735264.85,-90,601569.45)`, approximately 950 km offshore, 50.8% farther than 630 km. Apparent scale 4.8; compression unchanged at 0.003. These are separate visual controls, not inputs to pose.
- Nominal foundation: height 35 km, base radius 14 km tapering to 9 km. Eight 24 km drums: first three radii 9/8.5/8 km; upper profile 7.5 to 4.5 km. First joint diameter 17.64 km, axial height 6.7032 km; all covers recessed 2%, axial/radial ratio 0.38.
- Neck: 30 km long, radius 3.6 to 3.06 km. Gallery radius 17.5 km, corbel height 4.2 km, deck height 2.2 km. Lantern room radius 13.14 km and height 40 km, genuinely taller than its 26.28 km diameter. Roof radius factor 1.07, height 8.5 km; spire height 6.5 km. Optical center is 22.2 km above the head pivot.

## Attention architecture

The canonical POINT is anchor `(153200,0,-125300)` plus player offset from `(0,1,139)`, with authored X/Z gains 200/100, horizontal displacement capped at 40 km, and Y gain 80 capped to [-12,8] km. No current distance or visual scale is read by this mapping. Body bend follows that point; pressure adds at most 12 degrees of bearing bias and deepens/reallocates the eight-section bend. The rest tip leans back 12 degrees; acquisition brings it forward. Metrics distinguish actual upper-body horizontal tangent, signed tip angle and bend-plane bearing. Reset restores this authored rest, not the obsolete perfectly straight pose.

The neck inherits the upper frame with a signed, bounded 12-degree nod toward the point. A minimal quaternion swing plus two optical-center refinements rotates the rigid crown independently; its relative basis is actually applied to `_head.transform`. Gross gaze is measured on -Z. The separate gimbal retains exact acquired tracking; idle scanning is now a bounded five-degree sweep around gross gaze, rather than a full-circle sweep that conceals gross misalignment. No endpoint IK, animated scale, shear or body translation is used.

Godot 4.7 primary references checked: [Basis](https://docs.godotengine.org/en/4.7/classes/class_basis.html), [Quaternion](https://docs.godotengine.org/en/4.7/classes/class_quaternion.html), [SphereMesh](https://docs.godotengine.org/en/4.7/classes/class_spheremesh.html).

## Objective state evidence

`c-final/manifest.json` records live eyes, canonical points, bearings, -Z forward, actual player rays, exact beam dots, camera transforms/FOV, poses and separate whole/crown masks. Coordinates below are projected extrema at 480x270; occupancy excludes beam and ignores scene occlusion. This is a geometric measurement, not proof that a wall-hidden crown is visible.

| State | Gross error deg | Gimbal deg | Whole occupancy | Crown occupancy | Crown projected bounds | Crown clipped |
|---|---:|---:|---:|---:|---|---|
| 01-coast | 0.0011 | 0.000 | 2.63% | 0.47% | (228.5408, 31.43466) to (250.1552, 73.85186) | False |
| 02-acquisition | 0.0006 | 0.189 | 2.88% | 0.60% | (228.2491, 6.703484) to (251.9806, 55.87943) | False |
| 03-rim | 0.0002 | 0.186 | 2.36% | 0.94% | (223.4315, 67.94186) to (255.6043, 126.0291) | False |
| 04-descent | 0.0003 | 3.692 | 0.00% | 0.00% | (313.0714, -376.3682) to (421.0653, -187.5378) | True |
| 05-deep-before | 0.0001 | 3.457 | 2.88% | 1.76% | (96.8278, 2.993603) to (173.46, 55.26653) | False |
| 06-ritual-start | 0.0001 | 3.460 | 2.88% | 1.76% | (96.97202, 2.96552) to (173.6327, 55.25917) | False |
| 07-mid-rise | 0.0000 | 5.470 | 6.79% | 4.27% | (162.7959, 1.247911) to (280.0327, 76.86227) | False |
| 08-finale | 0.0001 | 7.276 | 12.29% | 9.48% | (152.5642, 23.56988) to (330.7921, 127.5868) | False |

Whole-tower projected and raster bounds/clipping are retained separately for every row in the manifest. Fully acquired sampled beam dots are at least 0.9999999 (float rounding can exceed 1). Coast and acquisition retain the entire crown, with approximately 31 and 6.7 pixels of upper margin respectively. Descent uses actual `route_point(0.55)`; ritual samples use the production owner at ages 0/19/37 seconds and the established causeway view, following the 24 m flood rise.

## Executed verification

- Static validator: 8/8; Python unittest validator suite: 41 run, 40 pass, one Windows symlink-privilege skip. Runtime-baseline and progression units pass: official Godot 4.7.1 `a13da4feb`, Compatibility, actual `JoltPhysicsDirectSpaceState3D`. `git diff --check` and evidence-helper Python compilation pass.
- `test_horror_direction.gd`: 2,525 poses pass rigidity, attachment, section/joint limits, spatial clearance, independent applied head, -Z gaze, reset, acquisition continuity, crown proportions and magnification/compression/distance invariance. Maximum attachment error 0.000782 m against unchanged 0.003 m tolerance; minimum nonfoundation solid height 355.767 m. Conservative separation guards are not an exhaustive solid-intersection proof.
- `attention_tracking_test.gd`, ordinary movement over 168.273 m: bearing response 3.678 degrees, crown response 2.547 degrees at watch and 7.407 at full pressure. Both verify response direction and absolute residual; worst residual below 0.00024 degrees, beam dot at least 0.99999982. Progression/pressure are held fixed to isolate live tracking.
- `smoke_test.gd` passes. Its obsolete 1-to-25-degree crown tilt golden was replaced by independent rotation and actual gaze checks. `ritual_journey_test.gd` passes with 23.537 m player lift and 24 m flood; cancellations at 1/10/24/37 seconds pass.
- `lighthouse_r1_render_test.gd`: 12 views and 24 CPU/GPU silhouette probes pass. `lighthouse_beam_test.gd`: nine cases pass. `lighthouse_visual_loop.gd --stage=c-final`: all eight objective framing/gaze checks pass.
- `lighthouse_motion_test.gd`: paired 120-frame acquisition sweep and paired 100-frame production-clock ritual captures. Over the 40-second ritual, rendered optical distance falls from 3677.57 to 1350.97 m; largest 0.4-second distance step 77.19 m. Maximum recorded gross residual 0.031 degrees and gimbal correction 7.276 degrees. Production 42-second timing, flood, free look and reset ownership were not changed.
- `lighthouse_temporal_test.gd --label=fifth --diagnose` and `lighthouse_joint_probe.gd` completed. Frozen/live isolated material changes are at most one RGB8 level; subpixel motion reaches 23 levels at edges. Near-plane control differs by at most 1/7 pixels at the two joints, with one interior pixel each; hiding sockets changes up to 28/29 pixels. No universal flicker-free claim.

Final serial performance, AMD Radeon 860M, 480x270 internal / 1280x720 window, 240 warmup + 1440 wall-clock samples per view, no fixed FPS:

| View | Average ms | p95 ms | Max ms |
|---|---:|---:|---:|
| Lip | 3.72 | 4.47 | 11.09 |
| Watch | 2.00 | 2.65 | 8.37 |
| Finale | 3.66 | 4.41 | 7.01 |

All three pass both the 60 fps minimum and 144 fps p95 target. Final isolated runs are `perf-final-*-stdout.txt`. Earlier trial measurements are not the final benchmark.

## Codex inspection and human gate

A compared two proportion families in six views. B used small four-view sets, rejecting clipped or shaft-missing trials before choosing 950 km. C exposed an acquisition crop and prompted a bend-profile correction; a signed neck refinement was followed by refreshed affected evidence. Draft `a`, `b*`, and `c*` directories preserve iterative images, not current golden references. The current harness reproduces the final candidate; historical drafts used intermediate source. Heavy verification followed selection, not an exhaustive initial 80-view comparison.

I inspected actual Compatibility frames: the base/drums no longer resemble the rejected fat stack, coast/approach show the complete crown and ocean/fog context, and the rigid crown enters the opening during the slow ritual. The independent head is visible in oblique views. This establishes a materially improved review candidate, not artistic acceptance. Shaft walls still hide the crown before the ritual, and the chosen descent heading excludes it. Finale framing remains partly wall-occluded. Small coast crown detail, bloom, apparent distance, perceived megalophobia and motion quality need human judgment.

Start with `artifacts/qa/r1-fifth/human-states.png`, `acquisition.gif`, `ritual.gif`, and `final/06-finale-oblique.png`. Inspect movement in the game as well. `c-final/` holds originals and both masks; JSON manifests retain measurements. `temporal-metrics.json`, `motion-metrics.json` and `evidence-manifest.json` retain diagnostics/provenance. Evidence is local and ignored; source, harnesses and this report are committed.

Trial failures were diagnosed: a short rim strafe hit a barrier, so the moving test now follows the real road; the smoke failure was the obsolete tilt golden; early framing trials were rejected. Certificate-store and restricted shader-cache write warnings persist. Completed final runs have no script/shader compilation failure. No audio implementation changed and no subjective listening claim is made.

**R1 REVISE - HUMAN VISUAL GATE READY**
