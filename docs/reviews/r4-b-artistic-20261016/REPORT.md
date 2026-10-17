# R4-B artistic continuation: preservation stop

16 October 2026. **REVISE: frozen lighthouse silhouette conflicts with the requested boundary correction.** No atmospheric candidate was implemented. The normal-cache entry canary passed; the cache-disabled debt was not used to block this pass. The user's explicit stop condition was reached by the subsequent visual diagnosis.

## Decisive evidence

![Native renderer comparisons with diagnostic labels](media/boundary-comparison.png)

The sharp right-hand boundary is the visible edge of `ShoreWorld/LighthouseLandmark/ColossalLighthouseTower/LowerMasonry`. Hiding fog, ocean, beam or reef individually leaves it present. Hiding LowerMasonry removes it. Fog-off reveals the opaque masonry silhouette and its bottom edge. All removals are temporary diagnostic visibility toggles, not proposed improvements. Original visibility is recorded and restored.

The preserved installed A/Hydra package shows the same boundary. Camera transform, FOV, lower-masonry transform/bounds, landmark location, apparent scale and render scale match between installed and corrective source runs. Lighthouse source and monolith shader have no diff against main. This is inherited frozen art, not a newly identified fog discontinuity. Eliminating its silhouette requires reopening lighthouse presentation/geometry or concealing the structure with fog, both outside this task's preservation rules. No claim is made that every possible rendering defect elsewhere is excluded.

Within each diagnostic sequence, gameplay and camera are frozen. Across installed/source runs, weather systems and elapsed clocks differ; shader TIME and GPU particles are not frozen. These are matched-camera causal diagnostics, **not pixel-identical weather comparisons**. Native PNGs, complete toggle manifests and repeated restored views are retained in `media/boundary-final/` and `media/installed-final/`; `evidence/comparison.json` records the comparison limits. No capture camera, FOV, scale or production geometry was changed to improve the result.

## Authority, scope and source

Jeff's attached artistic-continuation request supersedes the prior technical stop only for the authorized sampling. It explicitly requires stopping if the vertical boundary cannot be resolved without changing frozen art. Classification: hybrid diagnostic work, halted before perceptual implementation.

- BASELINE: corrective runtime `1e77a1d80ee1db4ac7466ad0ffede23abd310752`, published task HEAD `ef23edba0fc45023937192e66c0fbdd7926c3c49`.
- PRESERVE: accepted lighthouse/Hydra, ocean/red water, score, ritual/flood/reset, stairs/rails/collision, weather ownership, 480x270, 69-degree FOV, Bayer 0.80, Godot 4.7.1 Compatibility/Jolt.
- MODIFY: diagnostic harness and evidence only. Runtime, materials, audio, terrain, assets, engine and settings remain unchanged.
- FORBID: geometry/FOV/scale changes or atmospheric concealment of the frozen silhouette; installation, main integration, R5/R6/R7 work and cleanup.
- ACCEPTANCE VIEWS: original startup camera, individually isolated owners, restored camera and actual production walk. STOP CONDITION: the user's frozen-art conflict, reached before the representative atmospheric proof.

Live remote and local main were both `941703f7bee4075e1a87e4822162bc35ccc9bccb`; live remote and local task branch were both `ef23edba0fc45023937192e66c0fbdd7926c3c49`, nine commits ahead and zero behind main. The existing worktree already held the published HEAD. No reconciliation, new branch or root checkout edit was needed. Publication adds only this packet and `tests/integration/r4b_boundary_diagnostic.gd`; the final publication SHA is reported in chat and is not a new runtime identity.

Relevant zones: south_approach, coastal_spine, shore_threshold, nearshore_exploration, hill_branch, chasm_rim, descent_gallery and red_chamber. Contracts C0-C6, C8-C10 inform preservation and evidence; no zone geometry changed.

## Verification and normal-use performance

| Completed check | Result |
| --- | --- |
| Headless editor/parser/import | Normal-access retry exit 0, no errors/warnings. Initial sandbox run returned 0 but logged user-directory access errors and a recreated observer UID; retained as failed environment setup, not a clean import PASS |
| Normal-cache ordinary-input canary | Eight 5-second sections, 6,873 frames; p95 10.270 ms, p99 11.570 ms, max 16.257 ms; zero frames above 16.67 or 33.3 ms |
| Worst section p95 | Forest 11.768 ms; all sampled sections meet the 60 fps minimum, not all meet the 144 fps stretch |
| Rendered startup state, RNG advanced 17 draws | PASS, no failures; exact sampled world/RNG state, particle/light restoration and existing 50 ms audio-position tolerance retained |
| Same-camera isolation, source and installed package | Both exit 0; boundary attributed to LowerMasonry |
| Normal engine-started production scene | Exit 0; loading cover clears, ordinary movement advances, wind/rain playback resumes and advances |
| Installed/root source verifier | PASS; original EXE/source nomination preserved |
| Preservation | 224 protected files and two archives match; installed files and rollback hashes match; 214 pre-existing task files match the prior audit |

The canary uses the existing `r4b_input_profile.gd`, normal caches, Radeon 860M, 1280x720 window, 480x270 internal raster, uncapped/VSync off and intended atmosphere. Sections use controller input with explicit relocation between sections. It is not a continuous full-island journey or clean-driver-cache test. Percentiles select sorted sample index `floor((n-1)*q)`. All raw samples are retained in `evidence/canary-profile.json.gz`; section statistics are in `evidence/canary-summary.json`. Timing ran without movie encoding or a concurrent game. Startup warmup is excluded from interactive frame statistics and retained in logs.

Remaining historical cache-disabled maxima of 60.417 and 56.837 ms remain technical debt. No new cache-disabled benchmark, purge, warmup repair or attribution claim was made. Previous negative evidence is unchanged.

**Explicitly unrun:** new full continuous traversal, candidate cold/warm comparison, intended/conservative candidate captures, water/flood/reset regression suite, Hydra/chasm mechanical suites, exhaustive tests and staged/exported build verification. No runtime change reached their trigger. Existing earlier passes are historical, not fresh certification. No severe ordinary-play failure occurred in this bounded entry sample; it does not certify every route or future candidate.

## Media, audio and unfinished art

[Production startup and short walk](media/production/startup.mp4), [lossless actual game mix](media/production/startup.flac), native loading/ready/walking PNGs and voice/weather provenance are in `media/production/`. The capture uses the existing observer autoload and configured production scene at fixed 30 fps. The temporary observer configuration is retained as evidence and absent from the active worktree. MovieWriter timing is not real-time performance evidence. Wind/rain voices resume with preserved playback identities; **no subjective audition or localization judgment occurred**. This is baseline continuity evidence, not the requested finished audiovisual atmosphere proof.

No new fog, rain/shelter, material, drainage, wind-motion or audio-mix work was performed. Startup reports zero eligible accumulation sites, so **puddles remain absent**. A convincing source-to-drain site and wet industrial metal example remain incomplete and were not visually certified. The representative shore-to-shelter proof, ten-view integrated candidate, candidate before/after movement comparison and conservative/intended review build were not produced because the explicit stop condition intervened. There was no artistic correction attempt.

## Research used

Read the R4 atmosphere, browser consultation, forest/coast site and R7 depth/compositing dossiers, current contracts, visual workflow and previous B evidence. Their distinction between actual geometry, moving fog and optical compositing led to owner-isolation captures rather than global opacity tuning. Current [Godot 4.7 depth/postprocessing documentation](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html) and [screen-reading documentation](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html) were checked against the fog and lighthouse shader code. The Compatibility NDC reconstruction matches the documented convention; the opaque boundary survives removing that fog pass entirely.

Chosen approach: temporary visibility isolation with the unchanged camera and an installed baseline. Rejected approaches: adding fog to hide the edge, altering lighthouse scale/FOV, modifying frozen masonry, or pursuing an unrelated renderer/performance experiment. First visible proof is the retained fog-off/LowerMasonry-off comparison. Wetness, drainage and professional material recommendations remain unconsumed by implementation because art work stopped; no new asset/license claim is made. The unresolved question is artistic authority over the inherited silhouette, not a guessed fog parameter.

## Preservation, publication and resumption

Installed EXE remains SHA256 `bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2`, with original producing identity `5936698516fd7645ba7adae09bcf3ec50ddc1805` and installed-equivalent runtime `62b8e08a73742c7e4c6c0ff1046d95c30bea3875`. BAT, receipt, nomination, main, other worktrees, original archives, nested Horror-Audio and separate Horror Audio repository are untouched. All 18 worktree paths remain. Existing rollback copies and the main-consolidation recovery packet remain intact. No additional deletion occurred. `evidence/preservation.json` provides exact hashes and state; old B/startup/corrective packets remain unchanged.

No staged export, new installed build, launcher promotion or main integration. This is a published diagnostic stop packet only. Runtime rollback is unnecessary because no runtime edit occurred; any later revert must target only this harness/packet and preserve prior source/evidence and user files.

Before resuming, Jeff/Browser must decide whether to explicitly defer the existing LowerMasonry silhouette for B or authorize a separately bounded review of the frozen lighthouse presentation. Neither decision is inferred here. R4-A boat-hull visibility, waterline/camera-crossing optics, red-water legibility and entrance stair/wall flicker remain unresolved. Nihei remains rejected; architecture/elevator review waits until after R6. No R4 PASS or R5-A. Codex stop packet, GPT-6 (configured effort not exposed), SAME CHAT for any explicit resumption.
