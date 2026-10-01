# R1 sixth pass: colossal recovery and crown intrusion

**R1 REVISE - HUMAN VISUAL GATE READY. R2 was not started or authorized.**

Starting branch `agent/roadmap-baseline`, clean HEAD `8ff2b10497bc56b90a4d3307a9ee37ac0ec36e95`.
Lighthouse implementation: `285cbe453743ee9af114bcacc4ba884d739b3024`.
Separate mouse fix: `d453753`.
The closing documentation HEAD is recorded in the handoff and local
`artifacts/qa/r1-sixth/evidence-manifest.json`. Fourth/fifth reports remain unchanged
as rejected historical evidence. No assets or dependencies were added.

## Selected change

Owner: `src/world/lighthouse_system.gd`, authored builder, zone
`lighthouse_landmark`; views from coastal road, rim, descent and red chamber.
Primary contracts C4/C6; lifecycle, attachment and performance remain C2/C3/C9.

- Reverted the fifth-pass 950 km / magnification 4.8 thin silhouette to the
  earlier E16 mass family. Current resting anchor is `(-600000,-90,398937)`,
  approximately 720.5 km horizontal range, apparent scale 16, compression 0.003.
  The final lateral adjustment changes X by -112401 m from the recovered anchor;
  its longitudinal Z remains 398937. It is not another road-axis relocation.
- Foundation height 45760, radius 28000; lower radii 22500/21800/21200 nominal
  metres. These locally trim the historical giant's lower profile. Eight 26000-m
  rigid drums plus a 22000-m full-width seat preserve the recovered combined
  230000-m shaft/seat length. Upper radius reaches 15000, matching the seat.
  Recessed joint covers retain continuous painted stone.
- Gallery radius 18000; lantern radius 14979.6, height 22880; roof height 6864,
  spire 4290. Local crown proportions remove the thin neck / oversized-head pairing.
  The seat has zero independent nod. All crown parts remain rigid.
- Removed procedural weathering noise and the moving world-space sine veil,
  both implicated in visible veins. Facet shading, paint bands, mist, reef breakup
  and emissive color progression remain. No vertex deformation was added.

## Live gaze and physical approach

The rigid crown and attached beam aim at the current camera from spawn onward.
There is no boat target, idle sweep or amplified/stale virtual observer. The body
uses live bearing with a constant 52-degree oblique structural bow, explicitly
staged to leave the opening visible; it is not claimed to point exactly at the eye.
Distributed tip bend progresses from 30 degrees at spawn to 50 at the rim,
65 deep below, and approximately 81 at the sampled rising-water climax. Individual
joint changes remain bounded; the full-width seat inherits the last drum.

To fulfill the later request for a close crown and **partial entry below the rim**,
the entire connected rig also translates. Acquisition brings the optical center
1800 rendered metres above the live eye. Ritual pressure brings it toward the
mouth at `(0, approximately 701, 196)`, so part of the crown crosses below the rim.
The crown follows the actual eye throughout. This deliberately moves offshore
lower masonry below sea level, rather than treating the tower as a fixed-base
physical structure. The reef retains its resting anchor. Pose calculations use
fixed authoring units, independently of adjustable display scales.

The original universal above-ground guard was explicitly replaced with triangle
intersection checks against a conservative shaft envelope. Main-body entry remains
forbidden; crown entry is positively required at full pressure. This is the user's
authorized exception, not proof of arbitrary solid clearance everywhere.

## Decisive review evidence

All paths below are relative to `artifacts/qa/r1-sixth/`:

- `final-review/key-review.png`: approach, deep chasm and climax; historical giant
  on the left, current candidate on the right, using identical playable cameras.
- `final-review/review.png`: adds untouched spawn, coastal horizon and rim.
- `acquisition.gif`, `ritual.gif`: playable motion; manifests retain camera,
  production ritual age, actual gaze and transforms. Normal pitch limits apply.

Fresh Compatibility frames were inspected, including five points through the
ritual. The crown is close overhead and enters the opening. Spawn shows an immense
partial silhouette rather than the whole tower; deep/climax views are deliberately
cropped and strongly red. Those composition, glow, apparent-scale and motion choices
still require human judgment. No visual PASS is claimed. Draft folders preserve
rejected iterations and are not current goldens.

## Executed checks

- Static validator 8/8; Python 41 tests, 40 pass, one Windows symlink-privilege skip;
  Python compilation and `git diff --check` pass. Runtime-baseline/progression pass:
  official Godot 4.7.1 `a13da4feb`, Compatibility, actual Jolt direct-space class.
- Rig unit: 2525 poses pass rigidity, attachment, section limits, self-intersection
  guards, shaft clearance, positive crown intrusion, reset, live gaze, continuity
  and scale/distance independence. Maximum optical attachment error 0.002339 m
  against unchanged 0.003 m tolerance. Offshore minimum solid height is -9654.79 m,
  disclosed above. An early short-seat trial failed self-intersection and was rejected.
- Ordinary 168.273-m movement passes watch and full-pressure gaze tests. Worst
  actual gross residual 0.000123 degrees; beam dot at least 0.99999982. The overhead
  crown tracks primarily by position before pressure, then also by rotation.
- Smoke and ordinary ritual journey pass: 23.537 m player lift / 24 m flood.
  Cancellation at 1/10/24/37 seconds passes. Timing, flood and free look unchanged.
- Renderer: 12 views / 24 CPU-GPU probes; beam: nine cases; six paired recovery
  views; 120 paired acquisition and 100 paired ritual frames. Ritual optical range
  falls 1638.66 to 790.19 rendered metres; largest 0.4-s step 24.90 m.
- Joint precision controls: 576 frames. Near-plane changes affect up to 55 pixels,
  34 within the eroded overlap mask; hiding sockets affects up to 25/24 pixels.
  These are retained residual raster differences, not a universal flicker-free claim.
- Windows native `GetClipCursor` verification passes. Focused play confines to
  `[256,144,1280,720]`; QA, focus loss, minimize, close and process exit restore
  `[0,0,1536,864]`. The isolated fix guards focus/visibility, releases on lifecycle
  events and requires a click to recapture. Final test processes exited.

Serial performance on Radeon 860M, 480x270 internal / 1280x720 window,
240 warmup + 1440 wall-clock samples, no fixed FPS:

| View | Average ms | p95 ms | Max ms |
|---|---:|---:|---:|
| Lip | 3.95 | 4.97 | 11.98 |
| Watch | 2.77 | 3.45 | 8.62 |
| Finale | 3.89 | 4.70 | 6.22 |

All three meet both the 60-fps minimum and 144-fps p95 target. Logs ending
`-final.log` identify final runs. Native cursor evidence is `mouse-native.json`.
Evidence is ignored/local; source, harnesses and this report are committed.
Certificate-store and restricted shader-cache warnings persist; final runs show
no script/shader compilation failure. No audio changes or listening claim.

Primary Godot 4.7 references checked: [Basis](https://docs.godotengine.org/en/4.7/classes/class_basis.html),
[Quaternion](https://docs.godotengine.org/en/4.7/classes/class_quaternion.html),
[Window](https://docs.godotengine.org/en/4.7/classes/class_window.html),
[Input](https://docs.godotengine.org/en/4.7/classes/class_input.html).

**R1 REVISE - HUMAN VISUAL GATE READY**
