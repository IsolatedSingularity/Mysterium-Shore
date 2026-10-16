# R4-A water candidate

Codex / Astra High requested by handoff / SAME CHAT. Actual model identity is not independently exposed by the runtime tools.

HYBRID. Baseline: browser documentation authority 5125b26ec39f55f3fbaf802022939b7ada93cb25, descended from canonical 9ff104303091cc69119d3c4fca4bb26f2d6fb4e6. Both remote identities verified with ls-remote and fetched. Root checkout and installed review executable are outside this change.

PRESERVE: R1/R2 architecture and ritual, R3 stairs/rails/bearings/collision, red flood equations/seal/reset, Compatibility, 69 degree FOV, native 480x270 and established dither. Boat-level presentation is a preservation reference. MODIFY: both liquid optics, irregular surface normals, localized coastal breakers, foam/wet traces, rock-contact spray, surf and distant-siren treatment. User explicitly unlocked ocean wave shape after the original handoff, then chose subdued water, stronger impacts at rocks and focused sound adaptation. FORBID: unrelated rain/shelter/fog-bank redesign, renderer migration, new camera capture system, canonical merge, normal launcher or installed EXE changes.

Zones: shore_threshold, nearshore_exploration, chasm_rim, descent_gallery and red_chamber. Contracts: C1 traversal, C2 reset, C3 CPU/GPU state, C5 flood, C6 presentation; audio quality remains a listening gate.

ACCEPTANCE VIEWS: matched shore/rock contact, elevated ocean, shallow submerged geometry, grazing boat view, underwater up-view, chasm rim, red stairs/deep water, repeated crossing and rising/cancelled flood. STOP: one integrated candidate, at most one bounded artistic correction, then user visual/audio review. No R4 PASS or R4-B dispatch.

Research consumed: repository R4_ATMOSPHERE and AUDIT_R3_R6; Godot 4.7 screen-reading, advanced post-processing, GPUParticles3D, ParticleProcessMaterial and AudioStreamPlayer3D; Finch GPU Gems water chapter; Longchamps From Shore to Horizon GDC 2017 notes. Separating physical undulation from normal detail avoids adding geometry for every ripple. Shore-conforming waves and a recent high-water history couple wash and wetness. Scene-depth reconstruction reveals actual submerged geometry; a shared air integrator bounds air extinction at the water interface. Reject ALPHA-only water, painted bottom colors, and a new FFT/secondary-camera system.

Sound Physics Remastered source downloaded to ignored artifacts/research at ce6c71b8a5fcffc50e75d0407c9c516b0bfca515. GPL-3.0 license retained with source. Examined SoundPhysics.java and ReflectedAudio.java: camera-position listener, bounded occlusion rays, frequency-dependent direct filtering, material/reflected-path evaluation and smoothing motivate focused Godot work. No WAV/OGG/MP3/FLAC assets found in this source checkout. No Java/OpenAL source is copied into production; no dependency or global propagation port is added. User reports owner permission to inspect/adapt assets and code.

Evidence is under artifacts/qa/r4-a. Initial baseline PNGs succeeded; its attempted AVI failed because its parent directory did not yet exist at writer initialization. Retain qa-r4-baseline.log; do not claim that movie exists. First optical proof shader failed because a built-in was referenced inside a helper without a parameter; explicit camera-position parameter fixed compilation. Retain both logs. These are technical proof iterations, not accepted artistic candidates.

## Single artistic correction
Candidate 01 inspected in the original nine views plus matched close shore and actual stair-contact views. Real red stair transmission is visible, but shore foam remains too subdued and the ocean highlight is overly streaked. The sole correction changes foam/residue readability, emitted highlight strength and a homogeneous reflected coastal-haze term. No camera or environment change accompanies the correction. Further artistic revision requires user direction.

## Result and disposition

**R4-A HOLD / REVISE current phase.** Focused mechanical checks PASS; overall optics and artistic/audio acceptance remain open. No R4 PASS, R4-B dispatch, canonical integration or installation. The one permitted artistic correction is exhausted. Stop for Jeff's review rather than starting another art search.

Runtime source: `48ee94c983109c0c79c6450a184e54f1f4e040b7`, isolated branch `codex/r4-a-water-optics-20261015`. [Review packet](reviews/r4-a-20261015/REVIEW.md), [source/evidence receipt](reviews/r4-a-20261015/receipt.json). The receipt enumerates every changed file and protected source blob. Scoped runtime rollback is a revert of that source commit on the review branch; do not reset or impose this checkout on canonical, the root checkout, or the installed review build. The later evidence commit does not alter the runtime.

Render ordering: opaque scene color/depth is captured before the screen-reading water. Underside is priority -110, dry/underwater fog -100, top water -90. The top replaces the behind-water air fog with the shared eye-to-interface air integration. Above-surface transmission uses real opaque scene depth and per-channel Beer-Lambert absorption, separate ocean/red parameters and a foreground refraction rejection. Submerged air integration now excludes points below the local tangent waterline. That tangent is an approximation at waves/grazing angles, not an exact ray/curved-surface intersection. The ocean eye-depth postprocess now samples the render-time camera state, as red water already did.

The added ocean GPU probe exposed a real error: GLSL pow of a negative base is undefined even at exponent 2. Replacing Gaussian squares with multiplication fixed all probes without changing their 1 mm tolerance. The same numerical fix was applied to foam. Original failed shader/import, failed baseline movie initialization and failed GPU diagnostic logs are retained. The initial per-sample GPU PNG diagnostics were superseded by the rerun; their original failure values remain in the diagnostic log. Future failing probes now use unique filenames.

### Executed verification

- Baseline and candidate parser/import and actual Compatibility graphical startup succeeded after the documented shader helper repair.
- `water_response_test.gd`: PASS, 3,701 envelope samples, 124 depth samples, 18.5 s completion, idempotent cancel and fixed 69-degree FOV.
- `swim_exploration_test.gd`: PASS, 1,809 swimming frames, both pickups, dry return; sampled eye clearance 0.35–0.89 m.
- `red_sea_test.gd`: PASS, stair entry/return, held-Space resurfacing, fall catch, physical R reset and stationary movement feedback.
- `chasm_water_boundary_test.gd`: PASS at all five heights. `chasm_water_gpu_test.gd`: PASS, 9,600 vertex probes at 1 mm.
- `r4_ocean_gpu_test.gd`: initial FAIL retained, corrected PASS, 1,536 production-vertex samples at 1 mm across four clocks/three wind strengths.
- Motion capture: five ocean and four red immersion transitions; maximum postprocess-versus-camera depth difference 0 m over each 600-frame record. Red staged flood reached 24 m and reset to 0. Twenty localized spray events recorded during the ocean clip. These measurements do not certify the appearance of the crossings or splashes.
- Protected red-state/boundary/chamber/stairs/lighthouse/destruction/ritual/project files are Git-blob-identical to baseline. Root checkout remains at a865f1c; its existing modifications were not incorporated.
- `git diff --check` passed. No unrelated regression suite or installed-build probe was run.

### Performance and sound evidence

Godot 4.7.1 a13da4feb, GL Compatibility, Radeon 860M, native 480x270, vsync off. Each stationary gameplay view uses 90 warmup frames and 240 real-clock samples, without movie writing or fixed-FPS timing. Weather and ordinary world systems continue running; player movement is disabled for the fixed camera.

| View | Baseline p95 ms | Candidate p95 ms | Candidate median draws | 60 fps | 144 fps |
|---|---:|---:|---:|---|---|
| Shore | 10.266 | 10.908 | 686 | PASS | below stretch |
| Boat | 10.580 | 7.012 | 489 | PASS | below stretch |
| Red stairs | 4.419 | 5.280 | 215 | PASS | PASS |

These are representative measurements, not an island-wide guarantee or evidence of a general speedup. Recorded ocean mix: stereo 48 kHz PCM, peak -22.12 dBFS and RMS -42.62 dBFS. Siren source envelope reached -23 dB; the sampled shore voice varied approximately -23 to -14.07 dB. Existing recordings are reused with fixed coastal emitters and wave-following envelopes; no sound asset was extracted from the mod. The siren has a fixed offshore proxy outside the ritual, a bounded 4 Hz occlusion/enclosure update, filtered direct sound and restrained enclosure-dependent reverb. This is not HRTF or a complete reflected-path propagation solver. Subjective loudness, localization, reverberance and the requested surf impact quality await Jeff's listening.

### Remaining blocking review and R4-B boundary

The new red stair-contact view proves visibility of real submerged treads that vanish under baseline opaque water. Ocean highlight bands are less regular; wash/foam and wet traces move with the coastal state. However, a sharp geometric band remains at near-surface/grazing camera crossings. A related strip is present in the baseline, and the candidate can make its dark underside more prominent. This is retained as an optical HOLD, not declared corrected because depth-state numbers pass. Shore foam/spray strength and distant red-water complexity also require human judgment; no artistic approval is inferred.

Screen-space refraction cannot recover offscreen or separately transparent geometry. Reflection is engine sky lighting plus a bounded homogeneous coastal-haze approximation, not local SSR or reflected chasm geometry. Wet traces reconstruct five recent samples of the shared height function, not a full water-film simulation. The source does not implement overturning fluid dynamics or particle/terrain collision for every droplet. These tradeoffs must be assessed in the clips.

R4-B retains rain/shelter, moving coastal fog-bank design and island-wide wet PBR. Its scope is not opened here. No further visual or audio iteration is authorized by this report itself. Continue review in Codex / requested Astra High / SAME CHAT, or Browser coordinator for independent review; new work requires an explicit direction following this gate.
