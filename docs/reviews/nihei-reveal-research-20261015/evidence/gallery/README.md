# Collector gallery implementation review, 2026-10-14

**PROTOTYPE - FOUNDATION ARTISTIC REVIEW PENDING. REVISE current phase.**

One implemented candidate and one bounded correction are complete. The sample does **not** achieve the requested convincing gameplay composition. The sixth-landing reveal remains occluded by preserved architecture; distant views make the gallery too small, with V1 services dominant. No further artistic iteration is authorized in this pass. This is an honest failed/revisable sample, not a foundation approval.

## Baseline and preservation

Original checkout remains `codex/aftermath-hydra-v6-duet` at `a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03`. All 65 starting modified/untracked files, including the six guidance/status files and previous audit/sourcing packets, remain byte-identical. Original index was empty and remains empty. Root launcher unchanged. Starting inventory and hashes: `root-start-files.json`, `root-start-status.txt`; final summary: `verification-summary.json`.

Live `git ls-remote` verified canonical `0c1edd9e0bd76395917418bc0344c327e86a06b2` and development `5ff70028d58b885caa1935cd8581b558ed26bfa2`. Work isolated at `C:/Users/hunkb/.codex/worktrees/nihei-collector-gallery/Shore`, branch `codex/nihei-collector-gallery`, from original HEAD. Root's uncommitted guidance was read before implementation; it was not replaced with stale checkout guidance.

Installed embedded source `bdd75a72df8954cec34034d2e9c0461a76130241`; EXE SHA256 `648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464`. Root BAT receipt verification and packaged `--verify-hydra` pass; final receipt verification passes. See `installed-hydra.txt` and `installed-final.txt`. Initial packaged probe logged a shader-cache warning. No install, push, merge or R4 activation. Hydra anchor remains `edaf49e53ec58cf5a746e3cf4e9c0573af537a84`; rejected V2 `ca8bdd31e3ede5fdd1c353a27db517449d53bfe3`, reverted by `0dab9cda69b08da009775bf1c06cd28a1797250a`.

## Design, research and authorship

The design is a pressure gallery recessed into one shaft wall: deep concrete abutment, cast collector valve/housing on contoured saddles, and crane runway supported by corbels/pilasters. One radial machine/service axis connects the rear bored bulkhead to a downward pressure socket facing the shaft. See [bounded design](design.md) for references and scope. Actual BLAME panel and Nant de Drance crane/valve photographs were inspected. Their large planar masses, concentrated services, pressure interfaces and legible load paths informed the assembly. Dagachhu engineering text was read; Limmern and John Hart text was retrieved but their images were not inspected. Existing R3, V1 and rejected V2 PNG packets were inspected; they are historical references, not artistic baselines.

Custom Blender parts: asymmetric extruded portal profiles, bevels, layered lintel, concrete lift panels/tie recesses, bored bulkhead/socket, tapered cast housing, bolted flanges and trunnion covers, contoured saddles, hydraulic actuator, I-section runway, corbels, gussets, braces, inspection decks/guards/ladder, joined service lines and lamp housings. Source: [editable blend](../../../art_source/collector_gallery/collector_gallery.blend); [modeling script](../../../tools/assets/model_collector_gallery.py); [runtime GLB](../../../assets/models/collector_gallery/collector_gallery.glb).

Official portable Blender **4.5.14 LTS**, build `62c1db4208e8`; ZIP/executable identities in `design.md`. Source ZIP: https://download.blender.org/release/Blender4.5/ . Godot uses the GLB, not a Blender installation. CC0 admissions: Timothy3D's **Overhead Crane**, unscaled; **Concrete Wall 007** by Charlotte Baglioni (photography), Dario Barresi (processing), Rico Cilliers (tiling); **Rusty Metal Sheet** by Amal Kumar. 1K textures. No other shortlisted prop admitted. Complete exact downloads, revisions, licenses, texture ownership, modifications and SHA256s: [provenance](../../../art_source/collector_gallery/PROVENANCE.json), its `vendor/admission-downloads.json`, and `THIRD_PARTY_NOTICES.md`. Research imagery was not imported.

## Implementation and evidence

Existing source diff: `src/world/abyss_system.gd`, eight insertions and one deletion. It adds the gallery and a bounded recess to the existing shared excavation grid. New `src/world/collector_gallery.gd` owns only the authored placement, local materials/practical lights and recess function. Final cavity: angle 2.94..3.48 radians, depth 55..85 m, maximum radial recession 34 m; unequal shoulders. `wall_point`, route equations, water solver, waves, physics and phase owners remain unchanged. Existing water still samples the actual throat mesh. Original depth-90 taper failed the flood test; the single correction moves its lower transition to depths 80..85 without changing the test. See [correction record](one-correction.md).

- [Four-view gameplay comparison](gameplay-comparison.png), V1 left and corrected prototype right.
- [Rim](corrected/01-shaft-rim.png), [sixth landing](corrected/02-r3-landing.png), [lower staircase](corrected/03-lower-stair.png), [cross-shaft](corrected/04-cross-shaft.png).
- [15-second production walking sequence](walking.mp4), [sampled motion frames](walking-samples.png), [trace](walking-manifest.json).
- [Blender inspection only](model-inspection-NOT-GAMEPLAY.png), supplemental, **not gameplay acceptance evidence**.

All gameplay images are actual Godot 4.7.1 Compatibility at 480x270, FOV 69. Numeric camera/source metadata: `baseline-fixed/manifest.json`, `candidate/manifest.json`, `corrected/manifest.json`, `runtime-source.json`. Cameras match exactly. Repeated still pixels differ, so these are camera-matched comparisons, **not a pixel-deterministic A/B**. Ocean/weather clocks were staged, but not every dynamic owner was frozen. Initial baseline-only occluded camera setup is retained separately; final cameras were chosen before the first candidate render and never changed afterward. See `camera-setup.md`. Historical V1/V2 images remain REFERENCE ONLY.

Walking uses a staged start on the existing route, ordinary forward InputMap input, production collision/camera and fixed-60-fps simulation; 225 frames at 15 fps, 35.84 m actual displacement, final route index 259, grounded at end. It is a synthetic-input gameplay sequence, not a human playtest or complete down/up traversal. No audio audition or full-route certification is claimed.

## Self-critique and QA

The source has a coherent pressure-shell/saddle/civil hierarchy, realistic crane scale and explicit bearing/termination details. These are not enough in gameplay. The portal reads as a small bright opening from below; the intended landing view is obscured. The unchanged old installation dominates the shaft. The neutral inspection reveals a rather generic facade, shallow-looking broad concrete courses, awkward dark triangular gaps at the upper portal shoulders, and faceted/patchy elbow shading. The crane and human-scale details mostly disappear at 270p. Connections exist in the model, but their structural logic is not convincingly communicated from the preserved route. The promised oppressive monumental composition has **not** been demonstrated. No camera reframing, global darkening or expanded iteration was used to conceal this.

Executed: baseline/final Godot import and scene-load; source diff check; R3 1,920 floor rays and 484 bearing contacts; exact comparison of 1,471 protected route/rail/collision/chamber/ritual geometry records; assembly AABB with 2.5 m clearance margin has zero route-point overlaps; corrected water boundary passes 148,825 checks with original tolerances. Initial water failure and its 3.1294 m residual remain recorded. No protected geometry changed. No new collider or gameplay route was added.

GLB: 185,752 triangles, 13 material surfaces, approximately 25.5 MB, 12 embedded 1K maps; every primitive has normals, UV0 and tangents. Crane contributes 89,964 triangles. Godot import completed; Blender warned that shared texture samplers use the first image node, which is compatible with these same-repeat texture nodes. Local shadow lights increase captured draw calls substantially (landing 82 to 436, other views about +81). This is unresolved performance risk; no sustained benchmark or broad regression campaign was run before review. Read `verification-summary.json` for exact counts and repeat-pixel discrepancy. Mechanical checks are bounded passes, not production approval.

## Git and rollback

Only candidate-owned files are committed locally; exact commit, index and remaining generated UID inventory are recorded in `git-final.json`. Root's 65 pre-existing changes remain untouched and unstaged. The worktree's importer-generated unrelated UIDs are not silently included.

Rollback is isolated: revert only the candidate implementation commit on `codex/nihei-collector-gallery`, or simply leave this worktree unused. Do not reset/switch the original checkout, restore an older canonical runtime, replace the installed EXE or run this worktree's installed-build BAT. Root normal launcher still runs preserved V1. A separate source-review command is provided in `review-source.ps1`; it requires the existing approved Godot binary and launches only this checkout.

Handoff: **Codex / requested Astra High, runtime model setting not independently verified / SAME CHAT**. Stop here for user review. **PROTOTYPE - FOUNDATION ARTISTIC REVIEW PENDING; REVISE current phase.**
