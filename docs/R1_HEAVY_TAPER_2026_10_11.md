# R1 heavy single-taper silhouette candidate, 2026-10-11

**R1 SILHOUETTE CANDIDATE — AWAITING USER VISUAL REVIEW**

Codex / GPT-6-family agent, inherited effort / SAME CHAT for visual review.

## Contract and baseline

Hybrid work, limited to the body silhouette (C4; lighthouse_landmark, viewed from
coastal_spine/shore). Baseline: `a8f221f0f6637284aa1985c40c12531452da5275`.
Implementation/capture: `97faddf` on `codex/r1-lower-taper`, in the existing
`Shore/Test` worktree. The subsequent report commit changes no runtime code.
Canonical `agent/roadmap-baseline` remains `94af7e8`; reviewed motion lineage
remains `3a32d5d`. Neither the canonical working files nor its user-owned files
were changed. No new game folder was created. Commits remain local.

PRESERVE: broad mass, base width, height, placement, magnification/compression,
upright dormancy, acquisition, crown proportions/rigidity, seat clearance,
sinking/approach, camera/FOV, material/shader/fog/VFX/environment, ritual/flood/audio.
MODIFY: lower/mid radius progression only. FORBID: slimming, crown redesign,
camera compensation, sinking-speed change, new audio, R2 or unrelated refactors.
ACCEPTANCE VIEWS: existing coast, coast-junction, road z=90 and z=100 acquisition,
and rim crown control. STOP: one credible candidate; at most one correction.
One candidate was rendered; no artistic correction was needed or made.

## Profile change

The old foundation slope was -0.120192 radius/height, versus -0.026923 in the
first drum, a 4.464 ratio. Local seam continuity could not remove that shape.
The base stays 28000 and the upper spine endpoint stays 15000 at height 253760.
Intermediate radii now follow their shared -0.0512295 taper:

| Existing control | Before | Candidate |
| --- | --- | --- |
| lower_body_radii | 22500, 21800, 21200 | 25655.7377, 24323.7705, 22991.8033 |
| upper_body_radii | 20007, 15000 | 21659.8361, 15000 |

No body-radius scale multiplier changes. This fills the waist and central mass;
no sampled radius shrinks. Maximum radial increase is 14.10%; integrated
foundation/spine volume increases 14.96%. These are geometry measurements, not
claims of perceptual quality. The existing Hermite foundation join becomes
straight with these defaults. Topology, polygon alignment and join-normal repair
remain. The neck/seat/crown are unchanged. The existing ArrayMesh path was checked
against [Godot 4.7 documentation](https://docs.godotengine.org/en/4.7/classes/class_arraymesh.html).

## Fresh checks and limits

- `--headless --editor --quit`: exit 0, no script errors, but seven
  `get_multiple_md5` file-hash errors while scanning old evidence/assets.
  This is **not a clean-import claim**. [Notes](reviews/r1-heavy-taper/import-notes.json)
  preserve the errors; verbose log stays in `artifacts/qa/r1-heavy-taper/import.log`.
  All 97 generated tracked import-file differences were verified as line endings
  only and restored. Newly generated unrelated UIDs were retained under ignored evidence.
- Owner `--check-only`: exit 0, no errors. [Log](reviews/r1-heavy-taper/parse-log.txt).
- New focused gate: **23830 assertions pass**. Monotonic heavy profile, no radial
  slimming, valid foundation triangles/normals/UVs/topology; mating polygon gap 0;
  normal residual 0.00009876 under unchanged 0.0001 tolerance. Nineteen meshes
  outside the changed foundation/drums/sockets remain byte-equivalent as arrays.
  Nine rest/acquisition/deep/finale/aftermath samples retain exact spine, crown,
  seat, approach, render and optical transforms. Seat guard <0.05 passes (maximum 0);
  optical attachment error 0.002028 m stays below 0.003 m.
  [Focused results](reviews/r1-heavy-taper/focused-checks.json).
- **One graphical session**, exit 0 without errors, twelve captures: five paired
  views plus paired repeat. Actual Godot 4.7.1 `a13da4feb`, Compatibility/OpenGL3,
  Radeon 860M and Jolt. Seed 711, thirty fixed-fps warmup frames, then frozen
  ambient clocks/TIME and declared state samples. Camera/FOV/state/poses match.
  Both rest repeats and the rim crown control are pixel-identical.
  Game reset/persistent-red checks pass. No owned Godot process remained.
  [Manifest](reviews/r1-heavy-taper/manifest.json),
  [comparison checks](reviews/r1-heavy-taper/comparison-checks.json),
  [native log](reviews/r1-heavy-taper/capture-log.txt).
- Diff/links/evidence/source checks completed at delivery. No exhaustive R1 QA,
  route, live temporal, performance or audio pass. The historical seam-only unit
  gate is superseded by this pass's profile gate, not claimed passing on new radii.

## Visual assessment and review

![Matched before/after, before left](reviews/r1-heavy-taper/comparison.png)

[Identical 2x nearest-neighbor detail crops](reviews/r1-heavy-taper/junction-detail.png).
The raw before/after PNGs are beside these sheets. No retouching or camera reframing.

I inspected all five pairs and both detail pairs. The resting coast silhouette
now reads to me as one dominant straight-sided, heavy taper; the prior shoulder
at the lower red/gray transition is reduced by filling the waist. Road z=90 keeps
the same broad read during early acquisition. Road z=100 retains its visible
articulated bend, which is frozen motion, not a claim of a straight moving axis.
The rim crown image is unchanged. Perspective and band boundaries still make the
body widen strongly toward the viewer; only the user can decide whether this is
now the intended monolith rather than a dress-like shape.

Remaining R1: human silhouette/scale acceptance, the separate stationary-approach
question, and deferred full technical/temporal acceptance. R1 is not PASS; R2,
lighthouse sound and slower sinking/inertia work remain unopened.

## Reproduce in Shore/Test

```powershell
python tools/qa/r1_taper_evidence.py prepare --silhouette
.tools/godot/Godot.exe --headless --path . --audio-driver Dummy --check-only -s src/world/lighthouse_system.gd
.tools/godot/Godot.exe --headless --path . --audio-driver Dummy -s tests/unit/test_lighthouse_heavy_taper.gd
.tools/godot/Godot.exe --path . --audio-driver Dummy --fixed-fps 60 -s tests/integration/lighthouse_taper_evidence.gd -- --silhouette --run=<fresh-name>
python tools/qa/r1_taper_evidence.py assemble --silhouette --run=<fresh-name>
```

Assembly requires Pillow; this run used the existing bundled Codex Python/Pillow.
Production still launches through `Shore/Test/Launch_Mysterium_Shore.bat`.

Exact changed files are listed in [changed-files.txt](reviews/r1-heavy-taper/changed-files.txt).
