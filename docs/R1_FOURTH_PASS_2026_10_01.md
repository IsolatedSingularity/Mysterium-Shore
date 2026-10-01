# R1 REVISE - HUMAN VISUAL GATE READY

Rejected human-reviewed baseline: `4728c775e1ac1d0bee3130d9a2ec70663bcde229`,
parent `de4fa8be678057d46e2b3e84a12fe85b342f4c64`. The starting local and live
remote branch matched that checkpoint with a clean tree. Runtime implementation commit:
`f3cbfc9b56f1104b8201c1577ca0743a8f674125`. The closing documentation/capture-guard commit
contains this report; the sealed local evidence manifest records its exact HEAD.
Branch: `agent/roadmap-baseline`.

**R1 remains REVISE. This is a fourth candidate for human inspection, not R1 PASS.
R2 is not authorized or started.** The accepted R0 record is preserved verbatim
as JSON data. Scope is the authored `lighthouse_landmark`, viewed from
`south_approach`, `coastal_spine`, `chasm_rim`, `descent_gallery` and `red_chamber`.
Contracts C4/C6 drive the change; C2/C3/C9 protect reset, ownership and performance.

## Candidate and framing decision

E16 reached the requested extreme category but failed human review for excessive
FOV coverage, bulbous geometry, crown discontinuity, giant veins and weak gross
observer response. E16 is the upper artistic bracket; E8 is the rejected lower
bracket. Neither is an approved implementation to preserve wholesale.

The selected fourth candidate is **E14-D105**, magnification 14 at approximately
630 km offshore, compression 0.003. The initial very thin 12-radial-control draft
fell below E8 in the actual captures and was discarded. The refined search covers
E11/E12/E13/E14 at both 630 and 660 km, alongside freshly rendered historical
E8/E16 controls extracted from Git. The ten alternatives use eight identical
playable camera transforms and view-specific FOV (69 degrees for coast/approach,
55 degrees for watch/descent/finale), including a low coastal heading
that exposes the ocean. Weather is live; cameras and FOV, not every rain pixel,
are controlled.

E14 is just above the suggested corridor because proportion repairs made E11-E13
lose more of the extreme impression. Inspection of actual Compatibility images
favored E14-D105: the coast regains ocean and horizon context, the upper tower
still extends beyond the spawn frame, and the watch silhouette remains wider
than E8. This is the implementation choice awaiting human judgment.

Projected solid footprint, before terrain/weather occlusion, is only diagnostic:

| Fixed view | Historical E8 | Historical E16 | Fourth E14-D105 |
|---|---:|---:|---:|
| Spawn | 24.64% | 81.96% | 43.70% |
| Coastal horizon | 19.21% | 61.85% | 34.67% |
| Acquisition | 24.72% | 81.97% | 43.67% |
| Watch/rim | 10.34% | 32.93% | 14.48% |
| Descent | 13.16% | 42.49% | 19.22% |
| Chasm | 18.48% | 39.71% | 23.62% |
| Finale | 17.56% | 40.99% | 25.58% |

Spawn solid area falls about 47% from E16, equivalent to about 27% in the square
root of area. That diagnostic is consistent with the requested rough 30%
presentation reduction; it is not a perceptual acceptance threshold.

## Geometry, attention and surface

Independent dimensions, before apparent magnification:

| Part | Rejected E16 | Fourth candidate |
|---|---:|---:|
| Foundation base diameter / height | 65.66 / 45.76 km | 58 / 45.76 km |
| Lowest drum diameter / axial length | 49.25 / 25 km | 39.36 / 32 km |
| Upper drum diameter | 24.62 km | 19.68 km |
| Gallery diameter | 64.98 km | 49.40 km |
| Lantern room diameter / height | 49.93 / 22.88 km | 37.96 / 25.60 km |

The eight sections retain their taper and open ends. Same-stone joint covers
remain recessed 2%; their reduced radii relative to drum length avoid the former
bead-like proportion. The neck socket now follows that same-stone/recessed rule.
The rigid crown has independently narrowed radial and increased axial dimensions.
The proportion harness exposes whole-body taper, individual joints and neck/crown
in rest/watch/finale, with prior-dimension and wide-crown controls. These isolated
diagnostic cameras use near=10 to avoid extreme-distance depth artifacts; gameplay
camera settings are unchanged and separately tested.

Pose space is explicitly authored in **island/player metres**. A virtual observer
at `A=(-240,160,340)` maps the live eye `P` to direction `P-A`. Horizontal bearing
selects the bend plane; depression controls upper-spine tilt. Eight forward-
kinematic sections distribute the tilt. Smooth ritual pressure adds the slow
approach and biases the bearing 70% toward the authored finale direction, leaving
30% live bearing response and continued elevation response at full pressure.
The neck inherits the upper frame, with at most six degrees of relative nod;
the crown continues that frame without an absolute-angle reset. No endpoint/wrist
IK, target division by magnification, or shaft-centering constraint is present.

The unchanged affine ownership is `p=L+a*q`, `r=C+c*(p-C)`. Fictional base L,
magnification a and compression c never enter the attention solve. The independent
WatchOrigin gimbal solves exact beam aim in render/player space. The bounded
Compatibility volume-beam architecture and warm/red/blood-red escalation remain.
The production ritual owner, timing, flood geometry and traversal are unchanged.

Long nested-sine mortar/runoff are replaced by two low-contrast 3D value-noise
scales in rest material coordinates; derivatives filter unresolved detail. Paint,
cold masonry and red response remain. Technique references inspected for this pass:
[Godot 4.7 Basis](https://docs.godotengine.org/en/4.7/classes/class_basis.html),
[Godot 4.7 spatial shader spaces](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html),
and [value-noise interpolation](https://thebookofshaders.com/11/).

## Completed verification

Fresh evidence root: `artifacts/qa/r1-fourth/`. Runtime identity is official Godot
4.7.1 `a13da4feb`, Compatibility/OpenGL, actual `JoltPhysicsDirectSpaceState3D`.

- Static validator: 8/8. Python validator suite: 40 passed, one Windows symlink
  privilege skip. `git diff --check` passed. Runtime-baseline and progression units pass.
- Lighthouse unit: 2,525 poses pass rigid dimensions/proper basis, optical attachment,
  section length/joint limits, foundation/nonlocal/room separation and shaft-height
  guards. Maximum attachment error 0.002028 m remains below the unchanged 0.003 m
  tolerance; minimum nonfoundation solid vertex height is 1011.92 m. These are
  bounded guards, not an exhaustive solid-intersection proof.
- Added full upper-spine/neck quaternion continuity and neck/crown agreement.
  Live gross pose remains invariant under E11-E14 and both tested compressions
  at multiple eyes, in watch and full finale. No artistic exact-angle golden.
- Fixed-acquisition observer samples show body changes of 3.26/11.20/12.97 degrees
  between approach, rim, gallery and causeway. At full finale they remain
  2.33/11.20/7.49 degrees. Crown response and separate exact beam aim pass.
  `observer-metrics.json` contains each eye and tangent.
- Actual sprint/strafe attention test: body changes 0.479 degrees, crown 0.590;
  minimum beam dot 0.99999988. Smoke and ordinary-input ritual journey pass,
  with 23.537 m lift and 24 m flood. Cancellation at 1/10/24/37 seconds passes.
- Real renderer: 80 fixed-camera comparison views plus masks, 12 final views,
  24 CPU/GPU silhouette probes and nine beam outside/inside/occluder cases pass.
  The 27 proportion diagnostics, paired 240-frame acquisition sweep and paired
  40-second production-ritual-clock capture are complete. Controlled camera
  flood-following is explicitly distinguished from the ordinary-input journey.
- Acquisition maximum crown tilt step is 0.246 degrees per 30-fps sample. The
  ritual trace peaks at 2.067 degrees per 0.3-second capture; rendered optical
  distance decreases from 13403.4 to 11895.4 m. Inspect motion perceptually.
- Frozen isolated material is pixel-identical across 48 frames; isolated live
  material changes by at most one RGB8 level. Joint normal/near-10 comparisons
  have at most 5/27 changed pixels, with 1/0 in the five-pixel-eroded interior.
  Hiding sockets changes up to 17/13 pixels, including expected exposed cover
  areas. Subpixel motion still aliases silhouettes. See `temporal-metrics.json`;
  this is not a universal flicker-free claim.

Serial target-machine performance: AMD Radeon 860M, 480x270 internal, 1280x720
window, 240 warmup frames and 1,440 wall-clock samples per view, no fixed FPS:

| View | Average | p95 | Maximum | 60 fps minimum / 144 fps target |
|---|---:|---:|---:|---|
| Chasm lip | 3.90 ms | 4.76 ms | 8.96 ms | both pass |
| Lighthouse watch | 3.02 ms | 3.76 ms | 10.99 ms | both pass |
| Finale | 4.06 ms | 5.15 ms | 11.99 ms | both pass |

Final measurements are `perf-final-*-stdout.txt`. The first benchmark crashed
before scene startup on unwritable `user://logs`; its separate failure log is
retained as `perf-abyss-lip-stdout.txt`. Retrying with an absolute workspace log
resolved that setup failure. Certificate-store and restricted shader-cache write
warnings remain environmental. Final image inspection also caught diagnostic
camera offsets leaking into the ritual clip and later render-test views. The
harnesses now restore the playable camera offset and assert its location before
capture. Those views were regenerated and inspected; `invalid-camera-draft.zip`
retains the rejected draft. Completed final runs contain no script/shader
compile errors. No subjective audio claim is made.

## Human inspection and reproduction

Start with `human-framing.png`, `intermediate-bracket.png`, `proportions.png`,
`acquisition.gif`, `ritual.gif`, and `final/04-finale.png` in the evidence root.
`beam/` contains the isolated volume cases. Manifests retain cameras, FOV,
dimensions, poses and controls. `evidence-manifest.json` seals source/evidence
hashes with Git HEAD. Earlier thin/refined drafts under this root remain labeled
draft evidence; the selected comparison is `comparison/selected/`.

Check the coast's ocean/horizon context without losing the impossible scale,
then body taper/joints, crown proportions, approach acquisition, rim watch,
descent/chasm reaction and slow ritual approach. The excavation naturally
occludes the lighthouse in some fixed chasm headings; diagnostic views expose
the actual gross orientation. Fog, beam saturation, apparent distance and crown
readability in those confined views still require human approval.

Launch `Launch_Mysterium_Shore.bat`, turn toward the landmark at spawn, approach
the rim, descend to the fork, press E, and look upward through the opening during
the rise. R cancels/returns. Human review must include movement, not only masks.

Reproduction uses the bundled console Godot. Always provide an absolute
workspace `--log-file`. Run headless units directly; use `--headless --fixed-fps 60`
for attention, smoke and ritual journey, adding `-- --cancel-at=N` for the four
cancellation cases. Renderer harnesses use `--rendering-method gl_compatibility`.
Before the comparison, run `python tools/qa/r1_fourth_evidence.py prepare` to
extract the historical controls. Temporal arguments are
`-- --label=fourth --diagnose`. The six renderer harnesses and assembly commands
are listed in `tests/README.md`. Benchmarks use `-- --performance-test
--capture-night --capture-abyss-lip` (or `--capture-lighthouse-watch`,
`--capture-finale`) with no fixed FPS. `assemble` builds the review media;
`seal` records provenance after the closing commit.

**Disposition: R1 REVISE - HUMAN VISUAL GATE READY.** Human approval blocks
advancement, `next_phase_authorized=false`. Stop at this checkpoint.
