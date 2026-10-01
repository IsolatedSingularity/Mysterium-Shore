# R1 third candidate: human reviewed and rejected

Historical checkpoint: `4728c775e1ac1d0bee3130d9a2ec70663bcde229`, pushed on
`agent/roadmap-baseline`, parent `de4fa8be678057d46e2b3e84a12fe85b342f4c64`.
The human reviewed E16 on 2026-10-01 and rejected its framing, bulbous geometry,
crown tilt, giant surface veins and weak gross observer response. E16 reached the
right megalophobia category and is retained as the upper artistic bracket; E8 is
the rejected lower bracket. The slow ritual approach and successful architecture
remain valuable. R1 stayed REVISE. R2 was not authorized.

The third-pass findings below are historical, not current acceptance evidence.
The fourth candidate and fresh inspection set are recorded in
`R1_FOURTH_PASS_2026_10_01.md`.

Scope: authored `lighthouse_landmark`, viewed from coastal approach, chasm rim and
ritual causeway. Contracts C4 (lighthouse), C2/C3 (reset/shared state), and C9 (performance)
are exercised; flood geometry, forest and traversal are unchanged.

## Diagnosis and revision

The previous wrist solve divided world targets by apparent magnification, making
scale change the pose and saturate its constraints. Eight rigid sections now use
authored watch/finale angles through one affine chain:
`p = L + a*q`, `r = C + c*(p-C)`. Posed local point q, base L, magnification a,
camera C and compression c have explicit ownership. Angle arrays do not depend on
a or c. The fixed base moves from approximately 263 to 600 km offshore to keep
the extreme foundation outside the island. Compression is 0.003; the reef has an
unmagnified root. No animated base/upper-body translation stages the finale.

Body and crown share a quintic acquisition curve. The rigid crown nods 12 degrees
in watch and 24 in finale; the independent WatchOrigin gimbal scans and tracks
exactly. Ray interpolation avoids a 9-degree partial-acquisition snap discovered
in the initial frame-interpolation draft. Eight scan phases now guard continuity.
Crown radius/axial controls are 34.2/286000, compared with 34.2/429000 and rejected
47.88/600600. Body radius is independently 20.52. Recessed 2% joint covers remain.

The additive shell was replaced by a bounded ray integral: analytic cone entry/
exit, 16 density samples, emission/absorption and opaque scene-depth clipping.
The box supplies coverage only. This follows Godot 4.7
[Compatibility depth reconstruction](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html)
and established [volume integration](https://developer.nvidia.com/gpugems/gpugems/part-vi-beyond-triangles/chapter-39-volume-rendering-techniques).
[Renderer constraints](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html)
exclude built-in volumetric fog here. The approximation has no volumetric shadow
maps or multiple scattering; a local spotlight remains the surface-light proxy.
Warm light progresses through red to blood-red while volume density, energy and
lantern emission increase. Finale approach remains slow and articulated.

## Extreme bracket

Identical playable cameras, FOV and joint angles; percentages are **unoccluded
projected-solid masks**, excluding beam, terrain and weather occlusion.

| View | E4: 4 | E8: 8 | E16: 16 |
|---|---:|---:|---:|
| Spawn | 10.55% | 24.64% | 81.96% |
| Coastal | 10.55% | 24.64% | 81.97% |
| Acquisition | 10.57% | 24.72% | 81.97% |
| Watch | 4.26% | 10.34% | 32.93% |
| Finale | 7.67% | 17.56% | 40.99% |

**Historical recommendation was E16**, with intentional partial framing. This is not
an approved megalophobia reference. Finale bearing is authored for the eastern
ritual causeway, rather than forcing the head center onto the shaft center.

## Verification

- Godot 4.7.1 official a13da4feb, Compatibility, actual Jolt backend.
- 2,525 rigid poses, bounded joints, body/room separation and shaft clearance pass.
  Maximum optical error 0.00293223 m, below unchanged 0.003 m tolerance.
  Whole-foundation radial envelope clears the shaft; minimum nonfoundation solid
  vertex height is 938.20 m. These guards are not an exhaustive solid-intersection
  proof. An earlier 142-degree finale draft failed clearance; the final distributed
  pose ends at 100 degrees without loosening tolerances.
- 24 actual GPU/CPU projection probes and nine beam inside/outside/opaque-occluder
  cases pass. Moving-player beam dot minimum 0.99999982. Smoke, ritual completion
  and cancellation at 1/10/24/37 seconds pass; completion lift 23.54 m, flood 24 m.
- Paired acquisition frames peak at 0.109 degrees/frame for crown tilt and 0.836
  for optical direction. Both camera transforms and their 55-degree FOV stay fixed.
- Flicker probe interiors are identical across near-plane/socket controls.
  Frozen isolated material is pixel-identical; live isolated change is at most one
  RGB8 level. Wide joint ROI retains 52 depth-sensitive silhouette pixels, unchanged
  with sockets hidden. Subpixel aliasing remains; this is not universal flicker proof.
- Static validator 8/8; Python 40 passed, one Windows symlink privilege skip.

Performance on AMD Radeon 860M: 480x270 internal, 1280x720 window, serial runs,
240 warmup and 1,440 wall-clock samples. Final p95: lip **4.39 ms**, watch
**3.52 ms**, finale **4.53 ms**, recorded in
`artifacts/qa/r1-extreme/perf-*-stdout.txt`; all three pass both 16.67 ms minimum
and 6.94 ms target. Environmental certificate/cache warnings are recorded;
final checks contain no script/shader errors.

## Human inspection

Evidence root: `artifacts/qa/r1-extreme/`. Start with `scale-comparison.png`,
`acquisition.gif`, `crown-proportions.png`, and `final/04-finale.png`.
`final/` includes nine playable/oblique/joint frames; `beam/` has nine isolated
volume cases. Manifests record cameras and poses. `temporal-metrics.json` and raw
frames retain measurements; `evidence-manifest.json` hashes sources/evidence.
Historical draft logs are retained but are not final acceptance evidence.
The paired 240-frame acquisition clip is an eight-second controlled progression
sweep, not a player-speed benchmark. Ordinary moving input is checked separately.

Launch `Launch_Mysterium_Shore.bat`. At spawn, look upward along the partial tower
and move slightly across body joints. Follow the road past the shore opening,
approach the chasm for acquisition/watch, descend the gallery to the embedded fork,
press E and look through the opening during the rise. R cancels/returns.

Disposition after human review: **REVISE current phase, E16 rejected**.
The fourth-pass record now owns the active review state. No R2 work was authorized.
