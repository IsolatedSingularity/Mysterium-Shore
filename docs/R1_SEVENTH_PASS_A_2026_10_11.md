# R1 seventh pass A: upright rest and progressive awareness

**R1 CANDIDATE - AWAITING USER VISUAL REVIEW.** Hybrid, one bounded objective.
Codex / requested Astra High / continue in SAME CHAT for the visual decision.
No model-setting change or independent human acceptance is claimed.

Baseline: canonical `agent/roadmap-baseline` at
`94af7e8e3b499b414bb8db82c617b4536ec7fa9c`.
Candidate branch: `agent/r1-seventh-rest-awareness`.
Rendered final implementation: `69a1df490f01ca5e653cc8a7f1c80859236b471c`.
The subsequent evidence/documentation commit does not change that runtime.
Original checkout, untracked recovery files and historical captures are preserved.

## Bounded contract and controls

Owner: `src/world/lighthouse_system.gd::_sync_pose`; authored rig, zone
`lighthouse_landmark`, seen from coastal spine, rim and red chamber.
Contracts C4/C6, with attachment/reset C2/C3. No second pose owner or exported
tuning control was needed.

- Rest spine: 30 degrees becomes nominally 0 degrees. The crown starts upright.
- Rest heading: fixed island-origin bearing plus the existing 52-degree bow
  azimuth. Neither eye position nor elapsed time steers the dormant crown/beam.
- Awakening: unchanged acquisition
  `a = ease(clamp((influence - 0.35) / 0.65, 0, 1))`.
  Pose awareness is `max(a, ease(finale_pressure))`, or 1 during persistent-red
  aftermath. It weights the existing tip bend, rest-to-live bearing and rigid
  crown orientation; beam correction acquires through that same envelope.
- Fully acquired/finale operation and red aftermath still use the existing
  attentive solver and connected-rig approach destination. Ordinary reset returns
  to neutral; completed ritual recovery retains its red attentive aftermath.
- The user's follow-up explicitly brought the visible chin/gallery intersection
  into scope. A minimum rigid mounting translation keeps the tapered seat behind
  the gallery underside, using the support of its two end circles along crown-up.
  The connected body's offset compensates, preserving the crown's world position,
  orientation and optical trajectory. Rest needs no correction. No new neck bend,
  dimensions, geometry or rig owner was introduced. Existing mating overlap inside
  the corbel housing remains below the gallery, rather than entering its railing
  and lantern area.

PRESERVE: every physical dimension, broad mass, crown proportions, optical
attachment, 16x apparent scale, 0.003 compression, anchor
`(-600000,-90,398937)`, full-width seat, shader/material/texture/fog/VFX identity,
gameplay camera/FOV, environment, audio, flood and ritual timing/ownership.
Only the lighthouse runtime owner changed. No geometry, assets, shaders, camera,
placement, flood, ritual, audio or progression source changed.

FORBID/DEFER: lateral spawn adjustment, reduced final intrusion, other polish,
broad QA, R1 PASS and R2. The first rest/awareness packet remains at
`c21f56d` and `reviews/r1-seventh/`. One bounded seat-clearance correction followed
the user's explicit instruction; the final packet below supersedes it for review.
No further artistic iteration is authorized before the visual decision.

## Fresh review evidence

The review branch retains [seven paired views](reviews/r1-seventh-clearance/comparison.png),
[eight-second paired motion](reviews/r1-seventh-clearance/awakening.gif),
[motion contact sheet](reviews/r1-seventh-clearance/motion-contact-sheet.png) and
[before/after seat correction](reviews/r1-seventh-clearance/seat-correction.png).
Left is fresh `94af7e8` lighthouse source, right is the candidate.
The seat-specific pair instead compares `c21f56d` to `69a1df4`.
[Native manifest](reviews/r1-seventh-clearance/manifest.json),
[focused checks](reviews/r1-seventh-clearance/focused-checks.json) and
[delivery hashes](reviews/r1-seventh-clearance/delivery-hashes.json) identify source, controls,
actual numeric camera transforms, state and files.

Raw 480x270 PNGs, all 121 paired motion samples, logs and copied historical
references remain in `artifacts/qa/r1-seventh/` in the isolated worktree.
`candidate02/` is current; `candidate01/` is preserved historical evidence:

`C:/Users/hunkb/.codex/visualizations/2026/10/11/01a12c8f-9227-75e2-be56-505e6c18e577/shore-r1-seventh`

Six still cameras/FOVs come from the recovered sixth-pass final-review manifest,
without recomputing look-at against the changed rig. The added pre-acquisition
road sample uses z=70, the existing coast heading and production influence.
The clip uses the recorded sixth-pass rim camera and its 55-degree FOV held fixed,
with the established 0.25-to-1 influence sweep over eight seconds. It is a controlled
animation comparison, not ordinary walking or a complete ritual recording.
Gameplay's influence-dependent 69-to-55-degree FOV behavior is unchanged.

Compatibility/OpenGL3, official Godot 4.7.1 `a13da4feb`, Radeon 860M,
actual `JoltPhysicsDirectSpaceState3D`. Seed 711, 30 fixed-60-fps warmup frames;
ambient script owners and shader TIME then freeze with Engine time scale zero.
Weather and ocean clocks are 0.483333 seconds. Production progression, lighting,
water-state presentation and ritual endpoints are applied explicitly and equally.
Both repeated rim views differ by **zero pixels**. All seven pairs have identical
camera/FOV/near/far, influence, pressure, ritual age, flood rise and scale/placement.
Historical images were inspected as art references; their uncontrolled clocks
make them unsuitable for exact pixel comparisons.

## Verification actually completed

- Isolated Godot import and changed-script parsing: exit 0.
- Focused rest/awareness/seat test: **29,524 assertions pass**, including vertex
  plane checks across 121 onset poses and 16 acquired/pressure/player cases. Dormant eye/time
  independence, vertical rest, onset, monotonic bounded bend, rigid crown/sections,
  optical attachment, live acquired gaze, baseline acquired/finale equivalence,
  fresh reset and red aftermath. The seat's maximum numerical excursion above the
  gallery plane is 0.02344 nominal metres (1.125 mm rendered), within the new
  0.05 nominal-metre floating-point guard. No existing tolerance was relaxed.
- Maximum optical attachment error 0.002932 m, below unchanged 0.003 m guard.
  Minimum acquired beam dot 0.99999994. At 15-fps sweep sampling, maximum crown
  step 1.907 degrees, beam step 2.245 degrees, optical displacement 234.60 rendered
  metres; these are descriptive bounds, not perceptual approval.
- Sixteen acquired/pressure/player comparisons: maximum optical-position difference
  from baseline 0.001942 m. Crown world position/orientation and body articulation
  remain preserved; the seat correction necessarily changes connected-body
  translation and its visible junction. Still-image differences at rim/deep/finale
  are 787/0/9 pixels. All three dormant views are pixel-identical to the first
  rest/awareness candidate.
- Progression unit: seven samples pass. Updated old spawn-gaze assertions parse;
  the exhaustive 2,525-pose suite was deliberately **not run**.
- Final graphical session: 258 images, real game debug-reset and aftermath checks
  pass, exit 0; all native processes ended. PNG dimensions/nonempty checks,
  matching metadata, repeated-view stability and diff whitespace checks pass.
  Two graphical sessions ran in total: initial candidate and the user-requested
  bounded clearance correction. No unrelated QA expansion followed.

Initial launch attempts exposed local path/profile restrictions: a relative log
path failed before import, then the original portable editor lacked write access.
A byte-identical engine copy in the candidate's ignored tooling directory completed
isolated import. The graphical run reported unavailable user shader caching, but
no script/shader compilation failure. No recovery investigation was reopened.
No broad temporal, performance, route, cancellation, ritual or audio suite ran.
No listening claim.

## Visual assessment and next gate

I inspected the seven pairs and the sampled native motion sequence. The lower
coastal silhouette remains enormous; the dormant crown points neutrally and the
beam no longer illuminates the eye. Attention develops through a visible turn and
growing bend, then rejoins the established overhead red pose. I found no obvious
new snap or squash in this packet. Early coast/spawn cameras crop the upper tower,
so those stills alone communicate the rest change weakly; the motion view is
decisive. Its middle portion still closes distance aggressively. This timing and
threat need the user's judgment.

The seat-specific comparison now exposes a coherent corbel/gallery edge where
masonry previously crossed the railing/lantern boundary. The broad full-width
connection remains. The mounting join still needs human visual acceptance; this
plane guard is not a universal collision proof. The highly intrusive, saturated
final crown and slightly rightward spawn composition remain deferred.

Review this candidate before deeper QA or further artistic iteration. The
canonical branch stays at `94af7e8`; R1 is not PASS and R2 remains unauthorized.

Implementation references: Godot 4.7 [Basis rotation interpolation](https://docs.godotengine.org/en/4.7/classes/class_basis.html#class-basis-method-slerp)
and [shader TIME/time-scale behavior](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html#global-built-ins).

## Local launcher handoff, 2026-10-11

The review worktree now lives at
`C:\Users\hunkb\OneDrive\Documents\Embryo\Shore-R1-Review`.
Run `Launch_Mysterium_Shore.bat` from that folder, or paste its quoted absolute
path into Win+R. The original `Shore` checkout remains the canonical baseline.

The launcher now accepts both the versioned executable name and the portable
`Godot.exe` name in `.tools\godot`, retaining the existing 4.7.1 stable version
check. The review contained the portable name, which the old launcher missed.
4.7.1 identifies the engine, not the lighthouse candidate revision.

Verified the actual batch file through `cmd.exe` from an unrelated working
folder, using `--audio-driver Dummy -- --smoke-test`: graphical Compatibility
renderer on Radeon 860M, `SMOKE_PASS player=grounded systems=5 resource_cache=65`,
exit 0. Runtime log: `.godot/launch.log`. This launcher-only repair does not change
the reviewed game code or establish visual acceptance.
