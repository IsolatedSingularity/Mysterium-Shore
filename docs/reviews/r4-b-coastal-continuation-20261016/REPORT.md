# R4-B coastal continuation: REVISE

16 October 2026. One integrated candidate and one bounded correction are retained
for Jeff/Browser. **The atmospheric sample is not artistically convincing enough
to accept.** Fog/front variation improves, but the shallow pool, drainage and wet
rail remain difficult to read at 480x270. No further artistic iteration, R4 PASS,
R5 work, installation or main integration occurred.

## Source and actual changes

Starting local and live remote task HEAD:
`d8a64e08e856327b16ebe2755b2658b301f09852`, 10 ahead/0 behind
`main@941703f7bee4075e1a87e4822162bc35ccc9bccb`.
Isolated continuation: `codex/r4-b-coastal-continuation-20261016`.
Runtime commit: `1212aad` (full identity and producing file hashes in
[evidence/source.json](evidence/source.json)). Final publication HEAD is the
commit containing this packet and is reported in the delivery chat; it adds
review evidence, not another runtime iteration. Existing R4-B worktree import
changes and root untracked files remain untouched.

- Existing weather owns stronger natural squall/lull bank contrast and the same
  advection clock. Low banks remain spatial; the lighthouse edge is preserved.
- Asphalt retains its admitted 3 m Poly Haven maps with less tint loss. Porous
  darkening is reduced; existing flat guardrails use selective thin films and
  partly oxidized metallic response without a new texture or mesh.
- One shingle pocket near world (-12.30245,122) is cut at most 0.22 m into existing
  triangle geometry. Only intersecting coastal triangles are refined; render,
  ground sampling and collision consume the same result. A narrow inlet and
  downhill outlet stay outside the road and tidal interface.
- Rain-fed storage has an explicit antecedent wet opening, a measured spill
  saddle at -1.069717 m, infiltration and overflow. The 22 m2 catchment, 1.8 m2
  effective storage area and 60 mm/h maximum rainfall are authored approximations,
  not measured hydrological predictions. There is no ocean/flood physics change.
- Foliage response varies with inland shelter, ridge exposure and crown height;
  accepted tree placement and silhouettes are retained. Lens and audio owners
  are reused unchanged.

Owners changed: `src/world/terrain_builder.gd`, new `coastal_drainage.gd`,
`src/systems/rain_accumulation.gd`, `weather_director.gd`, `weather_materials.gd`,
`shaders/effects/air_fog.gdshaderinc`, `rain_puddle.gdshader`,
`shaders/environment/weathered_material.gdshader`, `ps1_surface.gdshader` and
`foliage.gdshader`. Four focused survey/capture/check harnesses and this packet
complete the change. Zones: coastal_spine and adjacent shore; preserved reference
views cover south_approach, hill_branch, chasm_rim and descent_gallery.
Contracts C0/C1/C3/C4/C5/C6/C8/C9 govern ownership, traversal and evidence.

## Research used and rejected methods

[The initial card](PLAN.md) records baseline/preserve/modify/forbid/views/stop and
the actual terrain survey. R4_ATMOSPHERE and FOREST_COAST_SITE led to a connected
source/pocket/outlet, rather than adding generic puddle decals. The first proof
is the actual surveyed shelf and its matching collision, followed by the weak
native render. The visual failure is retained, not redefined as success.

[Lagarde's wet-surface physics](https://seblagarde.wordpress.com/2013/03/19/water-drop-3a-physically-based-wet-surfaces/)
and [rain observations](https://seblagarde.wordpress.com/2012/12/10/observe-rainy-world/)
led to separate porous darkening and metal films. Existing asphalt/wood diffuse
maps were visually inspected and all six admitted map hashes match provenance.
The rusty tread texture was rejected for the flat guardrail. No new asset,
dependency, purchase or license admission. Fresh external photo retrieval failed
through web image fetches and the browser timed out; no unseen photographs are
claimed as inspected. Prior native game stills and sampled moving-capture frames
were inspected directly.

[Godot 4.7 stutter guidance](https://docs.godotengine.org/en/4.7/tutorials/rendering/jitter_stutter.html)
supported retaining the repaired Compatibility startup loader and normal caches.
No opaque fog concealment, camera/FOV change, renderer migration, additional
fullscreen pass, new roof or lighthouse edit was used.

## Evidence and acceptance limits

[Matched native sheet](media/matched-sheet.png) contains eleven source/candidate
pairs. [Comparison metadata](evidence/comparison.json) verifies identical camera
transforms, FOV, selected weather clocks, rain and daylight values. GPU particle
ages, shader TIME and other world clocks are not pixel deterministic. Static
fixtures explicitly stage saturation/film; natural motion is separate.

The final drainage and metal views are still weak. More exposed masonry in a lull
is not a defect fixed by hiding the inherited LowerMasonry rectangle. The far
lighthouse's overall presentation remains unaccepted inherited debt. Shelter is
an existing descent collar, not a newly constructed coastal interior. The full
road-to-shelter approach was not recorded as one uninterrupted journey.

The natural-motion packet records actual weather and storage at 1x from startup,
with location cuts disclosed between chapters. Only the labelled shelter crossing
uses a continuous input-driven threshold route. Lossless game-mix PCM is retained
in FLAC; signal/routing checks do not constitute listening or localization
acceptance. Native clips and sample analysis are listed in MEDIA.md.

## Verification

- Existing weather/shelter/shared-state suite: **1,213 checks passed**.
- Existing graphical startup/RNG test, 17 prior RNG draws: **PASS**, preserving
  sampled world, particle, light and audio state and existing tolerances.
- 221 local ground/collision samples agree within 3 mm; capsule crosses the edited
  shelf both ways on the floor. Natural storm integration reaches overflow,
  storage balance error below 2e-16 m3 in the tested interval, and 600 dry seconds
  reduce the level. This is model consistency, not physical calibration or art.
- Parser/import and graphical run records are retained. Initial sandbox import
  crashed on user-directory access; normal-access retry succeeded. A new-script
  type-inference error was diagnosed and fixed before valid candidate captures.
- No exhaustive route, packaging, installed-candidate or phase-exit QA was run.
  Main and the installed build were never replaced.

| Normal-cache run | frames | p50 ms | p95 ms | p99 ms | max ms | >16.67 / >33.3 |
|---|---:|---:|---:|---:|---:|---:|
| Source first process | 7527 | 4.422 | 10.158 | 11.718 | 16.859 | 1 / 0 |
| Source repeat process | 7330 | 4.740 | 10.284 | 11.460 | 14.350 | 0 / 0 |
| Candidate first valid process | 7481 | 4.920 | 9.868 | 11.015 | 14.325 | 0 / 0 |
| Candidate repeat process | 7588 | 4.427 | 9.819 | 11.005 | 26.297 | 2 / 0 |

Same existing eight-section input harness, 1280x720 window/480x270 raster,
Compatibility/Jolt/Radeon 860M, uncapped/VSync off. Explicit relocations precede
sections; this is not an uninterrupted full-island run. First/repeat processes
share normal driver caches and are not clean-driver-cache certification. Valid
runs were serial with no encoder. Two overlapped attempts were excluded and all
available raw data retained with reasons. Candidate p95 meets 16.67 ms, misses
6.94 ms; no >33.3 ms ordinary-play regression appeared in these samples.
Draw-call p95 source 1112/1113, candidate 1113/1114; maxima 1142/1140 vs 1143/1144.
Measured renderer CPU p95 stays 2.41-2.60 ms and GPU p95 9.46-10.00 ms. The separate
Performance.TIME_PROCESS monitor reports inconsistent larger/stale values and is
preserved without treating it as per-frame CPU time. Raw frames, engine information
and all metrics are in [performance-summary.json](evidence/performance-summary.json).
Historical cache-disabled stalls remain sampling debt, not shipping clearance.

## Preservation, rollback and remaining decisions

224 protected file hashes and both log archives match; installed EXE SHA256 remains
`bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2`.
BAT, receipts, rollback copies, root source and the separate Horror Audio repository
remain separate and untouched. See [preservation.json](evidence/preservation.json).
No deletion, cache purge, archive replacement, cleanup, export or installation.

Source-only rollback on this continuation branch, after checking for later work:

```powershell
git -C 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-coastal-continuation-20261016' revert 1212aad
```

This reverses only this candidate source/harness/card commit and retains the later
review evidence. Do not reset/clean the checkout, revert earlier repaired startup
commits, or touch main/installed files. Starting source remains pinned at d8a64e0.

Debt: pool/drainage and wet-metal readability **REVISE**; shelter/audio listening
and sustained motion quality **unaccepted**; LowerMasonry silhouette **explicitly
DEFERRED**; R4-A optics, boat visibility, red-water legibility and stair/wall flicker
**OPEN**; historical first-use stalls **nonblocking for artistic sampling only**.
Hydra frozen, Nihei rejected, architecture/elevator after R6. R4 stays OPEN.
Conditional R5-A sampling requires Jeff's explicit acceptance of a convincing
R4-B sample and Browser's separate authorization; neither has occurred.

Stop packet to Browser and Jeff. Codex, requested Astra High; actual configured
model/effort is not independently exposed by these runtime tools. SAME CHAT for
clarification of this packet; no further implementation is inferred.
