# R10: a narrow, perceptually justified spatial-audio boundary

2026-10-15. Research only. No new audio campaign, native dependency, source replacement or runtime integration is authorized. R6 crafts sounds; R10 renders a selected source spatially after the separate listening gate. Preserve the existing score, ambience arbitration, ritual/depth state and source-event ownership.

## The external gate is real and still open

Inspected Horror-Audio remote `main`: `102a922477e87c3e0f0115d5a7e3e4aa9fc8711b`. Its [STATUS](https://github.com/IsolatedSingularity/Horror-Audio/blob/102a922477e87c3e0f0115d5a7e3e4aa9fc8711b/docs/STATUS.md) records a 14-file blind spatial proof with native SAF direct/near-field, SuperCollider FOA/HRIR, ordinary panning and measured Surrey room responses. Three HUTUBS HRTFs were available. Signal, orientation, interpolation and continuity checks were reported; the new proof's human localization/externalization was **not yet tested**. BeRTA did not provide audio because its OSC route failed. Earlier front/back and height failures remain negative evidence, not erased by a newer UI or successful waveform test.

These are remote records, not a fresh local audition or installed-build verification. The [proof](https://github.com/IsolatedSingularity/Horror-Audio/blob/102a922477e87c3e0f0115d5a7e3e4aa9fc8711b/docs/spatial/PROOF.md) remains the external decision route. Do not relaunch its campaign or alter that repository under this research task. R10 stays HOLD until Jeff selects a perceptually useful renderer or expressly changes the gate. Ordinary Godot spatial playback remains a valid production baseline meanwhile.

## Distinguish four acoustic problems

A source's sound design establishes material and event identity. Binaural rendering supplies direction-dependent cues at the ears. Distance/near-field rendering shapes a different set of cues. Propagation adds paths through/around geometry, reflections and reverberation. One package may cover several, but implementing stereo output does not prove any of them. Preserve this separation in the interface and listening test.

A finished stereo score is not a point source. Do not route the four selected musical performances or broad stereo beds through the first mono-source HRTF effect. The first candidate should be one breathing/whisper/structural hero with a meaningful world position, dry source material and an unambiguous onset/stop. Keep its existing game event owner. Do not add random trigger timing to demonstrate movement.

## Approach comparison and licensing boundaries

| Route | Quality/fit | Cost, maintenance and decision |
| --- | --- | --- |
| Existing ordinary Godot spatial source | Proven project integration, low cost; directional perception is the baseline to beat, not declared HRTF | Retain as bypass and comparison. |
| Narrow native SAF renderer selected by the lab | Reuses the actual research investment and allows exact source-to-ears control | Preferred only after the listening gate; native build, buffering, data and license obligations must be pinned. |
| Steam Audio SDK | Provides binaural and geometry-aware propagation capabilities | Potential later comparison if tunnels demand more than the selected narrow path. Not an automatic Godot plugin or permission for full acoustic simulation. |
| Offline binaural stereo clip | Useful fixed reference, but listener/source movement cannot generally update its encoded direction | Not a replacement for the realtime requirement. |
| Ad hoc gain/pan/delay effect | Cheap signal demonstration | Reject as evidence of reliable front/back/elevation localization without listening. |

The [Spatial Audio Framework](https://github.com/leomccormack/Spatial_Audio_Framework) identifies an ISC core and separately licensed optional modules. Some optional modules are GPLv2; do not infer a permissive build from the top-level name. Its [structure and dependency documentation](https://leomccormack.github.io/Spatial_Audio_Framework/md_docs_2_f_r_a_m_e_w_o_r_k___s_t_r_u_c_t_u_r_e.html) should be used to record the exact enabled module/FFT/reader path. SPARTA plugins are a separate GPLv3 product, not interchangeable with the core library's licensing.

[Steam Audio](https://github.com/ValveSoftware/steam-audio) publishes an Apache-2.0 SDK and lists official Unity, Unreal, FMOD and Wwise integrations; the inspected list does not establish a supported Godot integration. The [C API guide](https://valvesoftware.github.io/steam-audio/doc/capi/guide.html) documents the native buffer/effect boundary. A community adapter would require its own version, maintenance and license review before adoption. No adapter was compiled or tested here.

[libmysofa](https://github.com/hoene/libmysofa) has a BSD-3-Clause code license with additional component notices. SOFA is a container convention, not a license for all HRTF/BRIR data. Keep the lab's exact dataset files, creators, terms, hashes and modifications. Do not download a convenient HRTF and assume it shares the reader library's license. No new dataset is admitted by this dossier.

## Proposed realtime contract

After approval, pin the renderer commit, selected HRTF/data identity, sample rate, input channel convention, block size and output layout. Define a minimal mono-input/stereo-output source instance, listener-relative position/orientation parameters, source gain, reset/stop and bypass. Keep source lifecycle and ambient bus arbitration in their existing owners. The native boundary should not own the ritual, trigger logic, camera or master gain.

Godot's [AudioEffectInstance](https://docs.godotengine.org/en/4.7/classes/class_audioeffectinstance.html) exposes the native audio buffer callback through GDExtension; GDScript/C# overrides are not the appropriate path for this callback. Its silence-processing policy also matters for retained tails. This supports a native adapter candidate, not a proof that bus processing automatically has the correct per-source coordinates. Use a dedicated first-hero route whose source is not already directionally panned by AudioStreamPlayer3D, or explicitly bypass that panning. Applying Godot directional panning and then HRTF directional filtering would confound the comparison.

The following are proposed engineering requirements, to be checked against the chosen library. Allocate renderer/filter state and buffers outside the audio callback. Do not load files, log, allocate effects, acquire blocking locks or access scene nodes there. Transfer small coherent parameter snapshots from the game thread. Adapt variable callback frame counts to the renderer's required blocks using preallocated buffers; document added buffering latency instead of dropping or duplicating samples. Preserve sample format/channel order and headroom through conversions.

Crossfade or interpolate filter/parameter changes using the selected renderer's supported approach. Replacing an impulse response abruptly can click; indiscriminate smoothing can smear localization. Reset must clear retained convolution/history state and source tails when the game's cancellation requires it. Silence processing should retain legitimate decay without wasting a permanently active expensive effect. No silent source may unexpectedly revive old audio after reset or device reinitialization.

Convert source position into the listener's local frame once, explicitly mapping Godot's axes to the renderer convention. Verify front, rear, left, right, above and below with known vectors and then listen. Camera rotation, player movement, a near-origin interior transition and any scaled-space source proxy must not be interpreted as accidental source acceleration/Doppler. The existing Hydra bearing proxy is not a physical distance estimate. One owner must determine distance attenuation; do not multiply it independently in the native renderer, Godot source and ambience bus.

## Listening acceptance, not an impressive signal plot

Use the existing lab decision first. For the later in-game canary, compare the accepted candidate against ordinary panning with the same dry source and matched loudness, preserving dynamic contrast rather than peak-normalizing each direction. Retain randomized neutral labels and reveal their key only after ratings. Declare the conditions and success judgment before selecting results. Do not search many HRTFs and report only the best remembered three trials.

Include front/rear confusions, elevation, lateral motion, near/far conditions, stationary listener and deliberate head/camera turns. Ask for direction, apparent distance/externalization and comfort, retaining the errors as well as successes. Test the source inside the real restrained mix and in isolation. A near-field gain boost is not necessarily improved externalization. A filter with wider stereo may be less localizable. Headphones are the intended target; mono/speaker checks guard pathological output but do not replace headphone judgment.

Engineering checks are separate: finite bounded output, sample continuity, orientation mapping, no clipping/DC accumulation, source start/stop/reset, bypass equivalence, callback timing and actual game performance. A successful offline render or native library call is not proof of stable realtime operation. A successful realtime test is not proof of perceptual localization.

## First authorized slice and stop

**BASELINE:** the selected lab renderer and exact current Mysterium source/build. **PRESERVE:** the score, source/event timing, ritual, listener ownership, non-hero routing and accepted visuals. **MODIFY:** one hero's source-to-ears rendering and the minimum reversible native boundary. **FORBID:** full soundtrack processing, global backend replacement, unapproved dataset/dependency, geometry simulation, live external synthesis server or new Horror-Audio campaign. **EVIDENCE:** known-axis diagnostics, actual game lossless capture, blind headphone judgments and callback/performance limits. **STOP:** one candidate, one bounded correction, then KEEP BASELINE / REVISE / PROPOSE HERO ADMISSION. Do not scale to all sources until the hero is explicitly accepted.
