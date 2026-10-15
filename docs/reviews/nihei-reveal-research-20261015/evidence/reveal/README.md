# Collector reveal: preservation conflict

**REVISE current phase. Stopped before production correction under the explicit preservation-conflict clause.** No revised artistic candidate or approval is claimed. The requested reveal remains unresolved. R4 remains NOT OPEN.

Baseline: local `codex/nihei-collector-gallery` at `a39d608eaf24227882937dad4b2e7e2c2eed1460`; live remote canonical `0c1edd9e0bd76395917418bc0344c327e86a06b2`, development `5ff70028d58b885caa1935cd8581b558ed26bfa2`. Root remains `a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03`. Installed source `bdd75a72df8954cec34034d2e9c0461a76130241`, EXE SHA256 `648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464`. Receipt verification and root BAT packaged Hydra probe passed, with the prior shader-cache warning. Original 65 protected files and every previously tracked isolated file remain byte-identical. See `baseline.json`, `verification.json` and final Git receipt.

Hybrid scope: BASELINE is the unaccepted prior prototype. PRESERVE all R3/water/ritual/Hydra/lighthouse/control/render properties and authorship. MODIFY was limited to placement, cavity, proven art-only occluders and local lights. FORBID functional geometry changes. ACCEPTANCE VIEWS remain the four fixed cameras, 69 degrees, 480x270. STOP on protected-geometry conflict; this stop occurred before the one production correction. Affected zones: `chasm_rim` / `descent_gallery`; contracts C0/C1/C5/C6. No zone expansion.

## Measured obstruction

Fixed landing eye is `(0.222382,-40.485,266.7861)` in world metres. Gallery origin is `(-5.020176,-86,281.8533)`, Y rotation `-3.2` radians, scale 1. Portal centre `(−5.020176,-72,281.8533)` is blocked at **1.048 m** by `DescentRoute/RailsGratingsAndCables`; housing sightline is blocked by the same owner at **1.415 m**. Portal crown `(−5.020176,-57,281.8533)` hits `DescentRoute/ConcreteCollars` at **7.668 m**, world `(-1.528312,-46,271.817627)`. All seven named architectural rays first hit protected R3 geometry. These are visible mesh triangle tests, including noncolliding art, not physics-only rays.

[Diagnostic image comparison](occlusion-diagnostics.png) confirms that hiding the entire V1 installation does not uncover the landing composition. Only the forbidden additional hiding of protected R3 reveals the gallery. [Coverage](protected-coverage.png): 245/312 sampled rays first hit R3, 67 hit excavation; this measures obstruction, not artistic acceptance. [Actual mesh section](protected-section.png), [3D rays](diagnosis-before/sightlines.json), and [bearing contacts](section-and-mask.json) retain the spatial evidence.

The primary failure is placement below the near rail/deck and behind the 46..51.5 m collar, with the upper wall closing the remaining sightlines. Removing V1 clutter cannot fix it. Forward movement retains the near rail/deck obstruction; the straightforward upward cavity expansion crosses protected bearing contacts around Y=-42.455/-45.455, Z=273.56..276.05. R3 builds collars from `excavated_point` and bearings from actual facing triangles, so changing those surfaces moves protected geometry. I did not establish a safe placement-only solution. This is a bounded diagnosis, not a mathematical proof that every imaginable placement is impossible. A further pass needs a resolved composition/preservation contract, rather than an inferred exception for these R3 owners.

## Changes, evidence and QA

Production changes: **none**. Placement, angle 2.94..3.48, depth 55..85 m, maximum recess 34 m, materials and three shadow lights remain unchanged. V1 art-only whitelist is empty. Blender, GLB, textures and provenance hashes match the baseline. Modeling deficiencies remain deferred.

The [four prior fixed comparisons](../collector-gallery-20261014/gameplay-comparison.png) remain the baseline. Fresh landing reproduction matches its camera exactly. No after-correction views exist because no correction was made. [New 11.47-second walking clip](diagnostic-walking.mp4) and [samples](walking-samples.png) use production input/collision, staged start only, a three-second 35-degree glance, then onward movement. The subsequent unfilmed return completed on the starting segment, 1.60 m from the staging position; zero airborne ticks. The gallery still fails to become an intelligible destination. This differs from the old no-glance protocol and is not a matched motion A/B or human playtest.

Executed passes: Godot 4.7.1 import/startup; 1,920 floor checks / 484 bearings; all 1,471 protected geometry records unchanged; 148,825 water checks at original tolerances; short descent/return. Landing remains 436 draw calls, no optimization claimed. No broad regression or listening claim. The model remains hidden, and its generic facade, shoulder gaps and faceted elbow remain unresolved.

Only three diagnostic harnesses and this evidence packet are added. Final commit/status are in `git-final.json`. No push, merge, install or runtime rollback. Discarding/reverting the diagnostic commit changes no game behavior; the prior prototype remains independently recoverable at `a39d608`.

Methods checked against official [Geometry3D](https://docs.godotengine.org/en/latest/classes/class_geometry3d.html) and [Camera3D](https://docs.godotengine.org/en/latest/classes/class_camera3d.html) documentation; latest docs carry an unstable warning, so the actual 4.7.1 execution is the compatibility evidence.

Handoff: **Codex / requested Astra High, model setting not independently verified / SAME CHAT**. User artistic review remains required; no revised prototype was produced at this conflict stop.
