# R4-B atmosphere: TECHNICAL HOLD, not installed

Disposition: **REVISE current phase**. One implementation candidate, one bounded
material-tint correction and one focused startup-warmup correction were attempted.
The latter did not clear first-use stalls. Development stopped at the requested
gate. No R4 PASS, canonical merge, R3 artistic acceptance, export or nomination.

## Identity and preservation

| Item | Verified identity |
|---|---|
| Canonical remote | `agent/roadmap-baseline` at `9ff104303091cc69119d3c4fca4bb26f2d6fb4e6` |
| Browser authority | `browser/r3-old-b-integrated-trial-20261015` at `3f02d873349765ee52a95274f42d66498e314a04` |
| Task branch | `codex/r4-b-atmosphere-20261016` |
| Runtime foundation | `62b8e08a73742c7e4c6c0ff1046d95c30bea3875` |
| Root checkout | `codex/aftermath-hydra-v6-duet` at `a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03`, existing dirty/untracked state preserved |
| Installed source receipt | source `5936698516fd7645ba7adae09bcf3ec50ddc1805`, integration base `ea8ce4dd687535701927480d1ae5bcb6312d231c` |
| Installed EXE SHA256 | `bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2` |

The isolated worktree is `artifacts/r4-b-atmosphere-20261016` beneath the Shore
root. The final branch commit is recorded by Git and the delivery receipt;
runtime commit `1f8fabf` contains the held candidate. Initial comparison
found 304 byte-identical installed source/configuration files, three differing
only in newline encoding and the expected absent generated `build_identity.json`.
The Browser history was read separately and its applicable documentation copied
without merging divergent runtime. Rejected repair `e98969834eff7cdc79e3473d41b346a4099b22f7`
was not imported. Its independent input-profiling harness was adapted and disclosed.

`startup-audit.json` records all 18 worktrees and root dirty/untracked state.
The task's substantive implementation is committed separately. Godot left 164
pre-existing import sidecars marked modified with newline-only differences and
50 generated UID files for older resources untracked; these are not included in
the candidate commit. No unrelated cleanup was performed. The pre-evidence-commit
task status is retained in `task-state-before-evidence-commit.txt`.
`preservation-final.json` independently rehashes all **224** cleanup-protected
files and both compressed historical log archives, with zero mismatches. It also
compares the root HEAD/status and EXE, BAT, verifier and nomination receipts to
startup. The 8.74 GB deletion remains a cleanup-receipt result, not a fresh census;
archive decompression was not repeated. No operation was performed on the remaining
nested Horror Audio material or the separate authoring repository.

Normal launcher remains `Launch_Mysterium_Shore.bat`, targeting
`artifacts/releases/windows/MysteriumShore.exe`. Receipt SHA256 is
`f5545e516624a656388795de59156b906ef8e61d5d5f6f364092f66f7a00da91`.
The actual root BAT passed the installed Hydra probe (eight voices) and integrated
chasm probe (17 collision meshes), printing the expected embedded source identity.
No install occurred, so the previous viable build is still installed and all
existing rollback copies remain untouched. No new rollback package was necessary.

## Scope and implemented candidate

This is hybrid work. BASELINE: integrated R4-A/Hydra foundation, not artistic
approval. PRESERVE: geometry, routes, lighthouse/Hydra, water equations, flood,
camera/FOV, raster, score and ritual ownership. MODIFY: shared atmosphere,
bounded shelter queries, existing particle/postprocess shaders and sampled wet
materials. FORBID: rejected repair, water rewrite, architecture changes, R5/R6/R7,
lightning and unrelated cleanup. ACCEPTANCE VIEWS: matched coast, material junction,
forest/hill, rim/gallery and water views plus native movement/audio. STOP CONDITION:
one candidate/correction, or unresolved severe stalls. The stop condition was met.

Affected layout zones: `south_approach`, `shore_threshold`, `nearshore_exploration`,
`coastal_spine`, `hill_branch`, `forest_witness`, `chasm_rim`, `descent_gallery`
and basin views. Contracts C0/C1/C3/C4/C5 remain preservation obligations;
C6 presentation, C8 audio and C9 performance govern this review. Weather, fog and
surface response remain continuous systems; focused helper scripts own cover,
material application, accumulation survey and warmup, without a world refactor.

- Weather fronts last 165–255 seconds after a 210-second opening front, with
  reproducible build/squall/easing/lull states and irregular gusts. One state drives
  rain direction, foliage crown/branch/grass motion, fog drift, wetness and audio.
  The default intended multiplier is 1.0; `--atmosphere=conservative` uses 0.68.
- Existing 1,400 GPU drops and 96+96 impact/strike pools remain. A 17x17, 3 m
  world-anchored height cache uses at most eight cover columns per physics tick,
  plus a 10 Hz upstream eye query. Unknown columns fail closed. Separate bounded
  impact/roof-drip queries are additional, not included in that nine-query limit.
  Material metadata differentiates contact response. Existing pools carry roof drips.
- The existing 16-slot lens effect now has sparse arrivals, short lives, restrained
  refraction, wind drift, shelter clearing and immediate underwater suppression.
- Existing 16-step world-space air fog gains shared advection, low/hill banks and
  near-shelter attenuation. Shared air parameters still reach water materials;
  water extinction, face ordering, waves and player/flood physics were not edited.
- Existing rain/wind sources and buses gain shared-state levels and low-pass
  shelter/canopy filtering. No new voices, room graph, HRTF, score or Hydra edits.
- Real road/wood PBR maps, existing rock and damp-sand maps support porous
  darkening and selective upward-facing films. Meshes and terrain routes are intact.

## Research decisions and rights

The current Browser research packet was read first. Godot 4.7 Compatibility
constraints favored the existing particle pools, spatial fog include and postpass
over another fullscreen layer or Forward+-only fog. A small cached collision
height map plus eye ray was chosen over per-drop physics; it supports actual
colliders and bounded cost, with conservative edge artifacts acknowledged below.
[Godot's particle height-field approach](https://docs.godotengine.org/en/4.7/classes/class_gpuparticlescollisionheightfield3d.html)
informed this separation of surface data from particle simulation.

[Lagarde's wet-surface study](https://seblagarde.wordpress.com/2013/03/19/water-drop-3a-physically-based-wet-surfaces/)
informed separate absorption and water-film response, rather than universal gloss.
Actual source diffuse maps were inspected. Asphalt 02 and Wood Planks Grey, both
by Rob Tuytel, are [Poly Haven CC0 assets](https://polyhaven.com/license). Six
unmodified 1K diffuse/OpenGL-normal/roughness JPGs were downloaded from the asset
API, MD5-verified and SHA256-recorded with source metadata in
`assets/textures/environment/r4b/provenance.json`. Source dimensions are 3 m and
1.5 m; wood uses a within-board crop. New maps have mipmaps; normal imports are
tagged appropriately. Website preview imagery is not shipped. Existing admitted
rock/sand maps are reused. New dependencies and a renderer migration were rejected.

[Godot 4.7 stutter guidance](https://docs.godotengine.org/en/4.7/tutorials/rendering/jitter_stutter.html)
motivated the single corrective attempt: 44 rendered views behind an opaque
startup cover, with gameplay processing disabled and player/camera state restored.
Cached warmup took 2.53 s; cache-disabled warmup took 16.23 s. The exact 4.7
[GLES3 cache code](https://github.com/godotengine/godot/blob/4.7-stable/drivers/gles3/rasterizer_gles3.cpp#L311-L338)
confirmed the temporary diagnostic setting. It was removed afterward; existing
caches were never deleted. This attempt is retained as failed evidence, not a
proven startup solution. Audio playback positions during the muted warmup and
coverage of later shader variants need review before any admission.

## Performance gate

Godot `4.7.1.stable.official.a13da4feb`, GL Compatibility, Jolt, Radeon 860M,
reported 60 Hz, native 480x270, 69-degree FOV, VSync off, uncapped. Performance runs
used normal input/controller and mouse events, with explicit relocation between
sections, no movie encoding and no concurrent renderer/import. Each section was
sampled for five seconds, then repeated in the same process.

| Measurement | Walking p95 | Red-entry p95 | Decisive maximum |
|---|---:|---:|---:|
| Installed baseline, repeated | 10.70 ms | 9.97 ms | 13.69 ms across its four repeated sections |
| Untouched source, repeated | 10.31 ms | 9.81 ms | 27.47 ms across eight repeated sections |
| Candidate before warmup, first traversal | 10.79 ms | 10.84 ms | 1186.45 ms |
| Candidate with warmup, cached first traversal | 10.48 ms | 10.46 ms | 38.06 ms |
| Candidate with warmup, Godot cache disabled | 12.21 ms | 11.34 ms | 607.64 ms first, 147.88 ms repeated |

The cache-disabled run also had 402.85 ms shore, 423.92 ms forest and 101.71 ms
hill stalls. First-use rendering is implicated by the pattern, but no profiler
trace proves the exact compiler/driver/resource cause. The baseline did not use
the cache-disabled condition; this is **not** a controlled attribution of every
stall to new code. It still fails the candidate's viability gate. Driver caches
were retained throughout, so no clean-driver-cache certification is claimed.
Detailed median/p95/p99/max, threshold counts, draw calls and asynchronous CPU/GPU
monitor measurements are in `PERFORMANCE.md`, `performance-summary.json` and raw
profiles. Monitor components must not be summed as synchronous frame costs.
No wattage/temperature measurements, thermal claims, cap experiments or general
144 fps certification were made after the blocking result.

## Evidence and checks

The `evidence/` packet retains raw profiles, focused logs, JSON results and source
hashes. `media/` contains native PNG comparisons, MP4 motion and lossless game-mix
FLACs, with manifests and hashes. See `MEDIA.md` for exact chapter times,
comparison limits and measured audio signal. Full original AVIs remain local in
`artifacts/qa/r4b`; compressed review copies preserve 480x270 at 30 fps. Movie
capture is fixed-time evidence, not a real-time frame-pacing result.

Passed: parser/import, graphical source harness runs, 1,213 weather/shelter/shared
state checks; water response (3,701 envelope samples, 124 depth samples,
18.5-second completion/cancellation/reset); generic and integrated chasm water
boundary checks; 17 Hydra controller checks. Protected source/asset hashes and
bounded installed probes supplement these. This is not exhaustive natural-route
or perceptual certification. Existing negative tests/tolerances were not weakened.

Failed/invalid attempts are preserved: sandbox cache-denied startup, initial
parser/type and lens-parent errors subsequently fixed, an initial camera harness
route lookup error, dark first material tint, pre-warmup stall run, failed
cache-disabled warmup correction, and the first motion recordings' generic-scene
mismatch. Corrected motion evidence explicitly requires the configured integrated
scene. Early matched static previews freeze selected clocks but not shader TIME
or particle age; they are framing comparisons, not pixel-deterministic storm states.

## Exact holds and next decision

**Technical HOLD:** unresolved first-use/repeated stalls. No export or normal-root
update is authorized through a failed viability gate. Cold-start coverage remains
unproven even though cached ordinary frame times are often below 16.67 ms.

A separate normal source launch also exposed a production-startup defect in the
warmup attempt: `Parent node is busy setting up children, add_child() failed` at
`atmosphere_warmup.gd:20`. The loading overlay cannot attach during that startup
path. The Hydra probe still returned its mechanical PASS, but that does not cancel
the runtime error. Harness-created scenes did not expose it. This is an additional
smoke-test FAIL and installation blocker, retained in `candidate-hydra.log` after
the allowed correction limit; it has not been silently repaired.

**Implementation HOLD:** the terrain survey found **zero** eligible depressions,
so there are no delivered puddles. Directional runoff is only a slope-dependent
film approximation, not visible drainage. Industrial metal was preserved, not
given the requested wet/aging treatment. Shared material wetness is not locally
roof-masked. The 3 m cover cache can create overly dry margins, assumes static
colliders, and its vertical columns differ from the slanted eye ray. Gallery wind
uses coarse region/exposure weighting, not actual opening connectivity. No
lightweight-object response or dedicated surface-specific rain audio was added.

**Artistic HOLD:** the viewed material junction remains dark; forest/hill views
are canopy-heavy; coast views do not establish intermittent full lighthouse
glimpses. The bounded tint correction is exhausted. Clips do not establish every
material impact, roof drip, convincing runoff or a continuous shelter-threshold
crossing. Recorded mix signal is measured, but no subjective listening or spatial
quality judgment is claimed. Jeff must judge native motion, wind/rain balance,
lens readability, fog glimpses and material grounding. This is an incomplete held
candidate, not a complete atmospheric acceptance package.

Both 76-second integrated mixes contain signal with peak approximately -5.08 dBFS
and zero full-scale PCM samples. Intended coast squall/lull RMS is -36.90/-40.06
dBFS; changing source gains and gallery attenuation are logged. Whole-mix RMS is
nearly equal between settings because other preserved audio contributes strongly.
These measurements do not establish audible weather balance.

R4-A crossing band, red-water clarity/presentation and macro shoreline issues
remain deferred artistic debt for sampling only. R3 art remains HOLD. A rollback
of this uninstalled experiment is scoped to the R4-B branch commits; do not reset
the root or replace its installed runtime with an older canonical build.

Handoff: **Browser, independent review, NEW CHAT**, then Jeff's actual gameplay,
visual and audio judgment. **Codex, requested Astra High (actual backend/effort
not independently exposed), SAME CHAT** only after an explicit scoped continuation
decision. No additional autonomous artistic variants or performance repairs.
