# Principal lighthouse aftermath candidate

BASELINE: canonical remote and local source 0c1edd9e0bd76395917418bc0344c327e86a06b2.
R2 accepted packet: `visual_baselines/r2-integrated-approved-20261012/decision.json`.
TYPE: HYBRID. One integrated aftermath objective; R4 remains NOT OPEN.
ZONES: lighthouse_landmark, viewed from south_approach, shore_threshold and chasm_rim.
CONTRACTS: C0/C2 ownership and recovery, C3/C4 rigid transforms and optics,
C6 fixed camera/rendering, C8 measured audio plus user listening.

PRESERVE: built geometry, thickness, crown, foundation, pre-climax pose/material,
18.5 s climax, eight distant towers, world, renderer, camera and audio bus ownership.
MODIFY: fixed aftermath slouch (78 degrees); bounded joint impulse (3 degrees);
head recoil (4 degrees); reproducible event seed (711). Principal paint and lamp
become blue/white only after completed recovery. Controls clamp at runtime too.
FORBID: geometry rebuilding, scale/FOV compensation, procedural joint noise,
whole-object movement in aftermath, new DSP/dependencies, successor/R4 work.
ACCEPTANCE VIEWS: fixed respawn-principal, coast, rim, horizon; pre/accepted-post/new-post
comparison. Actual runtime recovery/opening/quiet/later-event video with audio.
STOP CONDITION: minimum safety then one candidate, at most one bounded artistic
correction, then AWAITING USER VISUAL/AUDIO REVIEW. No phase acceptance inferred.

Research: Godot 4.7 Basis, AudioStreamPlayer3D and spatial shader documentation;
Daniel Holden's analytic damped springs (Spring-It-On). Existing rigid segment
hierarchy is sufficient, so no skeleton/IK migration. Shared delayed impulses
permit recoil, overshoot and long settling without frame-rate-sensitive integration.

- https://docs.godotengine.org/en/4.7/classes/class_basis.html
- https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html
- https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html
- https://theorangeduck.com/page/spring-roll-call
- https://blog.playstation.com/2024/05/30/silent-hill-2-launches-october-8-new-gameplay-revealed/

Reference limitation: official Silent Hill footage was located, but its embedded
player required personal date-of-birth entry. No fabricated age was entered and
no claim is made to have watched that footage. Its developer description informs
the contrast of aggressive bursts and still attention; timing is an original
procedural proposal. Accepted local panorama was inspected as sampled frames.

## Delivered candidate and limits

Runtime commit: `99d6c71` on `codex/aftermath-lighthouse-procedural`.
The final evidence commit is the commit containing this report. Canonical is
unchanged. R0-R3 remain PASS; no R4 or water/rain/Nihei work is opened here.

`src/world/lighthouse_aftermath.gd` owns a seeded, analytic event sequence.
The opening has four unevenly spaced impulses starting in sections 3, 5, 2 and 6;
later episodes have two opposing impulses and irregular 22-33 second start gaps.
Responses travel 0.16 s per adjacent section, overshoot, and decay. The first
section remains upright; local rotations accumulate through the existing eight
rigid links. Resting tip angle is 78 degrees regardless of proximity, compared
with the old road aftermath's 30 degrees. The original render compression chain
and all mesh construction remain intact. This is authored procedural response,
not a structural dynamics simulation or a new IK solver.

The same strain and upper-spine response drive rigid head recoil, bounded optical
search, a 14 Hz discrete lantern signal, light bursts/darkness, and sound gain,
pitch and friction. Quiet intervals return the beam toward the real eye. No
independent sound/static event timers. The first optical candidate produced
view-filling grain inside the giant beam. One bounded correction removed that
grain; pixel static now lives only on the lantern. Beam intensity and direction
remain disturbed. The before-correction files remain under ignored local
`artifacts/qa/aftermath-lighthouse/views-01/`.

Ritual completion still sets `completed` and `persistent_red` at 18.5 s; the latter
continues revealing the eight distant towers. It also arms a pending opening.
Normal recovery consumes it after the 0.82 s fade-out and 1.45 s fade-in finish,
with the fade at zero. Material, posture and opening then activate together.
Fresh sessions, ordinary falls and pre-completion R/P cancellation do not activate
it. Completed R/P returns retain identity and consume an interrupted pending
opening without playing it. Subsequent R/P or ordinary recovery cannot restart
the event clock. An interrupted completed recovery therefore gets the quiet
aftermath, not the initial violent episode. New sessions construct fresh state.

Audio: two original 12-second mono synthesis textures, with 31 Hz fundamental,
audible 62-248 Hz partials, inharmonic resonances and colored structural friction.
`tools/assets/generate_aftermath_audio.py` and
`assets/audio/aftermath/provenance.json` retain generator/asset hashes and seed.
No third-party samples or dependencies were admitted. Ambience retains gain
ownership and the existing Hollow/Environment/Master routing and limiter.
The old separately timed aftermath siren answer is replaced by the shared event.
Original environmental and climax sources remain. Source peaks are -8.00 dBFS.

## Evidence and actual checks

- [Matched fixed views](reviews/aftermath-lighthouse/fixed-comparisons.png)
- [Pre/post colors and lantern static](reviews/aftermath-lighthouse/color-and-static.png)
- [48-second runtime motion with synchronized audio](reviews/aftermath-lighthouse/aftermath-motion.mp4)
- [Lossless runtime listening file](reviews/aftermath-lighthouse/Master-review.flac)
- [Frame sampling](reviews/aftermath-lighthouse/motion-keyframes.png)
- [Measurements](reviews/aftermath-lighthouse/measurements.json)
- [Camera, event, optical, joint and gain telemetry; original PNGs and logs](reviews/aftermath-lighthouse/evidence-traces.zip)
- [Source/evidence provenance](reviews/aftermath-lighthouse/provenance.json)

Godot 4.7.1 `a13da4feb`, Compatibility on Radeon 860M; fixed captures use 480x270,
69 degrees, daylight 0.12, shared frozen simulation/shader clock, and numeric
camera transforms per view. Accepted geometry is freshly rendered from canonical
source using the exact same camera as the candidate. The archived R2 overview
remains contextual reference; it is not represented as a new matched capture.

Final import/parsing and real shader rendering PASS. Focused production recovery
and cancellation hooks PASS, including no premature opening and R/P no replay.
A 40-second default rig/event sample and 30/60 Hz sequence comparison PASS:
maximum local joint 14.101 degrees, rigid crown determinant within 0.0001,
WatchOrigin error 0.002014 rendered metres, beam search 3.150 degrees. A corrected
seat-plane assertion initially found +0.0232 nominal units of float rounding.
An aftermath-only 0.1 nominal-unit clearance (0.0048 rendered metres) fixes it;
the final maximum seat-plane value is -0.0706 nominal units. Tolerance unchanged.
Proximity invariance, seed recurrence and quiet/idempotent start checks PASS.

The first sandboxed engine attempt crashed before startup. Outside-sandbox
execution succeeded; failed logs are retained. A capture-harness numeric-vector
serialization parse error was repaired before rendering. No failures were hidden.

Pre-climax images match exactly in four views. Rim differs at five pixels in the
bottom strip, bounds (66,258)-(273,269), outside the principal tower; no blanket
pixel-identity claim. Frozen world, distant towers, destruction, experience timing,
descent and project configuration have identical Git blobs to the baseline.

The 48.02 s actual WASAPI recording is finite, with zero dropped frames and zero
clipped samples. Pre-limiter peak is -7.88 dBFS; delivered PCM peak is -10.38 dBFS.
Opening strain reaches 0.980 and hum gain -8.07 dB; the 9-19 s quiet window drops
to at most 0.00150 strain and -38.58 dB; recurrence reaches 0.529 and -13.12 dB.
The later event begins at aftermath age 22.23 s. These are contribution controls,
not claims of perceptual loudness or localization.

Video setup stages only the last ritual tick at age 18.48; completion, fade,
respawn, motion, weather and audio then run on actual runtime clocks. It does not
re-prove the full 18.5-second climax or ordinary-input journey. The real player
stands on the road while a declared free-look itinerary moves between existing
directions; no view is solved from the moving head. PNG timestamps place frames
against the simultaneously captured mix; output is 30 fps with nearest-neighbor
2x display scaling. Capture cadence is approximately 15 fps, so very brief motion
may be undersampled. Audio remains unnormalized. No subjective listening by the
agent is claimed. Audio quality requires USER LISTENING APPROVAL.

I inspected the comparison sheets and sampled motion frames. The bend displaces
the crown outside the old principal-facing camera and sometimes above the motion
frame. The gap view shows the head/static and the massive lower body; whether
this communicates sufficient weight and violence needs user judgment. No automatic
camera or scale compensation was used. Whole-scene self-intersection, moving-player
coverage, physical-key interruption at every recovery frame, long-session behavior
and performance have not received broad QA. Those checks follow artistic review.

## Reproduction and disposition

Run `tools/qa/prepare_aftermath_baseline.py` to materialize the three canonical
comparison owners. Use the pinned Godot binary with `--headless --path . --script
tests/integration/aftermath_lighthouse_test.gd`. For renderer stills/motion, set
`SHORE_AFTERMATH_OUT` to a new `res://artifacts/qa/...` directory and run the matching
`aftermath_lighthouse_views.gd` or `aftermath_lighthouse_motion.gd` without headless.
The package script records the concrete directories used in this packet. Capture
source was uncommitted at recording time; provenance explicitly records this,
with only two comment wording edits between capture and runtime commit.

**AWAITING USER VISUAL/AUDIO REVIEW.** No artistic acceptance or phase closure.
Continue in Codex, requested Astra High, SAME CHAT for the review response.
This agent cannot verify or change the current chat's configured model/effort;
the requested setting is not presented as a verified execution fact.
