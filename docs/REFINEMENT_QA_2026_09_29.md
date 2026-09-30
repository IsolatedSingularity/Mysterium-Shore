# Visual and audio refinement

Implemented locally against `main` at `f026416`. Changes are unstaged and uncommitted.

## Delivered

- Retained the moving fog-bank shader and postprocessing/dithering; reduced fog density by 25%.
- 100 km artistic lighthouse, thicker body, smooth 125-degree bend above a straight lower 16%, rigid lantern nearly overhead. Removed the off-axis bend and watching sweep. The red beam follows the moving camera. Conservative displaced-geometry bounds prevent culling the crown.
- Rusted CC0 tread textures, continuous paired rails, distance-spaced posts, stringers and wall brackets. Existing chasm route and forest remain.
- Chamber-wide red sea at -114.5 m, shared ocean wave coefficients/clock, swimming, submerged return ramp and R-to-spawn development shortcut. Pickups remain collected across R. Recovery has one owner; R cancels pending recovery fades.
- Smaller pickup halos, more localized object/boat light, no persistent signal counter.
- Four original Horror Audio WAVs copied byte-for-byte with provenance. One stereo voice finishes each full piece, then selects the current stable area; no obsolete queue or simultaneous pieces. Edge fades, an eight-second repeat gap and separate playback trims preserve the source dynamics. Rain, wind, surf, siren and foley remain.
- BAT verifies the approved Godot version. Static validation no longer requires ignored local artifact directories or generated test images.

## Verified

Godot `4.7.1.stable.official.a13da4feb`, GL Compatibility, AMD Radeon 860M.

- All four unit scripts, scene smoke, road collision, startup sequence, coastal out/back, two-signal swim, descent/return in center and both ±1.1 lanes pass.
- New red-sea test uses controller input down and back up the ramp, checks ten seconds of wave clearance and no ocean current, catches a chasm fall, injects physical R during recovery, and checks blocked movement does not advance footsteps/bob.
- New attention test uses actual sprint approach and lateral movement. Minimum beam/camera direction dot product: `0.99999988`. Unit coverage samples bow continuity, rigid crown, apparent scale and culling bounds.
- Graphical attention, coherence, atmosphere and refinement tests pass. Captures were actually inspected; a separate manifest records dimensions, image variance and hashes. They show full bend states, shore fog, stairs, red sea and pickups.
- 84-second swim/foley recording passes. Final four-piece recording is **160.09 seconds**, master peak **−1.20 dBFS**. Source-to-recording waveform correlations are **0.9934–0.9997**; late-passage correlations **0.9922–0.9999**. All four performances appear in order without overlap. The verifier measures the approximately 10 ppm engine resampler drift before comparing waveforms.
- Fullscreen 1920×1080, internal 480×270, 240 warmup + 1,440 measured frames per view: p95 **4.24 ms road**, **2.06 ms lighthouse**, **2.15 ms descent**, **1.92 ms red sea**. All meet the existing 144 fps target on this machine.
- BAT launched the real GUI executable and produced its requested capture. Static validation also passes against a snapshot without generated caches/artifacts. Diff whitespace check passes.

Evidence is under `artifacts/qa/`: `patch-*.log`, `final-perf-*.log`, `final-audio-mix.log`, `score-events.json`, `score-waveform-verification.json`, `refinement-capture-manifest.json`, `coastal-mix.wav` and `score-isolated.wav`.

## Limits and prior audit disposition

Headphone listening and the user's judgment of perceived scale remain the next review. No new exported EXE or publication was requested. The restricted environment reports a Windows certificate-store warning; initial shader-cache write warnings disappeared with workspace-local APPDATA/LOCALAPPDATA for graphical QA. No final parser/shader failures remain.

The earlier audit's clean-checkout validation, lighthouse bounds, competing recovery, launcher version, weak visual/audio evidence and blocked footsteps were addressed within this work. Dense rain behavior and latitude-based approach remain unchanged to preserve this patch's atmospheric scope. Missing-vehicle fault injection and release packaging/attribution verification remain separate work; new source credits are recorded here. Existing gallery collider count was retained and measured rather than refactored.
