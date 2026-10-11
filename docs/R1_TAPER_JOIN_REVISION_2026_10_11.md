# R1 lower-taper mesh-join revision, 2026-10-11

**R1 TAPER CANDIDATE - AWAITING USER VISUAL REVIEW.**
Codex / GPT-6-family agent, inherited effort / SAME CHAT for review.

The user judged `d83308634baf62a60cda12440587628131e381e9` better but still visibly
discontinuous. It is not accepted. This is one further bounded correction of the
same lower junction, not another taper design or phase advance.
Implementation/capture HEAD: `fcbf7f0c0bf2a434a5d5e4a044acdf0453a3101f`, on the existing `codex/r1-lower-taper` branch.
The following evidence/documentation commit changes no runtime code.

## One reusable test copy

The only test worktree is now **`C:/Users/hunkb/OneDrive/Documents/Embryo/Shore/Test`**.
Run `Test/Launch_Mysterium_Shore.bat` from the main Shore folder. Keep updating
this copy in place. Do not create another full game/worktree per visual iteration,
and do not create sibling game folders outside Shore. Use commits and compact
evidence directories for previous candidates. A separate final build is only
needed when explicitly useful for delivery.

`Shore-R1-Taper` was moved into `Shore/Test`; the redundant clean
`Shore-R1-Review` checkout was removed after moving its unique ignored evidence
to `Test/artifacts/seventh-review-history/`. Its `agent/r1-seventh-rest-awareness`
branch still points to `3a32d5d4a1dfa67833359b7745f6a6664ac335ec`.
The old engine duplicate and generated caches were removed with that checkout.
Canonical `Shore` remains at `94af7e8e3b499b414bb8db82c617b4536ec7fa9c`; its tracked
files and user-owned untracked recovery files are untouched. A local Git exclude
entry `/Test/` keeps the nested worktree out of canonical status.

The exact engine's [directory-scan implementation](https://raw.githubusercontent.com/godotengine/godot/a13da4feb8d8aefc283c3763d33a2f170a18d541/editor/file_system/editor_file_system.cpp)
also skips nested `project.godot` directories, so no production ignore/config
change is needed to isolate the nested test project's resources.

## What the previous check missed

The Hermite radius profile already met the first spine with matching value and
slope. The actual 32-sided cross-sections did not: the foundation retained the
identity basis while the first upright spine carried about -4.38 degrees of yaw.
Their radial polygons therefore had a measurable surface step despite identical
nominal radii. The four-pose diagnostic measured roughly 103.04 to 103.09 nominal
units of mismatch. The nine-pose negative control reaches **103.19551**.

A second real seam remained in the generated end-ring normals. The two open
meshes average differently triangulated adjoining faces, so corresponding
stored normals differed by up to 0.065647 in vector length (about 3.76 degrees).
Alignment alone removed the positional gap but failed the normal-continuity
check. A vertex/normal dump isolated this, rather than relaxing the test.

The production correction:

1. Give the rigid foundation the same yaw basis as the first spine. It stays
   vertical and retains its exact radius profile, endpoints, base/height and scale.
2. Copy the first spine's existing mating normals to the foundation's top ring.
   No first-spine vertices/normals, shader or material are modified.

This rotates the foundation's existing facets into alignment; it is not confined
to the upper ring's screen pixels. Its broad dimensions and volume remain fixed,
but the facet phase/shading shifts slightly along the foundation. No additional
radial slimming, transition widening, geometry subdivision or triangle count
change was made relative to `d833086`.

## Checks and native review

- Focused gate: **22599 checks pass**, including the existing monotonic profile,
  structural radii/tangents, mesh integrity, normals, UVs, and nine representative
  rest/acquisition/deep/finale/aftermath samples.
- The actual polygon gap is **0** across those nine samples; the former identity-
  basis negative control still fails by over 100 nominal units. Mating-normal
  residual is **0.00006210**, below unchanged 0.0001 guard (mesh normal packing).
- Foundation vertex, UV and index arrays are identical to `d833086`. Its profile
  and volume are unchanged by this revision. All **35 other mesh arrays** are
  identical. Sampled spine, crown, seat, approach, render and optical transforms
  are identical. Optical attachment error stays below 0.003 m; the tested seat
  stays below its unchanged clearance guard.
- Exact source parsing and a finite Compatibility/OpenGL3 native capture passed
  on Godot 4.7.1 `a13da4feb`, Radeon 860M, actual Jolt. Same seed 711, 30 fixed-fps
  warmup frames, then frozen ambient clocks and shader TIME as the prior packet.
- [Five matched gameplay pairs](reviews/r1-taper-join/comparison.png), including
  rest and acquisition, plus [identical 2x crops](reviews/r1-taper-join/junction-detail.png).
  Camera/FOV/state/pose metadata matches exactly. Both rest repeats are pixel-
  identical. Road z=100 and rim controls remain pixel-identical before/after.
  [Manifest](reviews/r1-taper-join/manifest.json),
  [comparisons](reviews/r1-taper-join/comparison-checks.json),
  [focused checks](reviews/r1-taper-join/focused-checks.json), and
  [junction diagnostic](reviews/r1-taper-join/junction-probe.json) are retained.
- The stable `Shore/Test/Launch_Mysterium_Shore.bat` passed a separate silent
  graphical smoke from an unrelated working directory: `SMOKE_PASS`, exit 0.
- One diagnostic alignment capture and one production candidate capture ran,
  12 images each. The first normal check incorrectly compared opposite facet
  normals at duplicated corners; correcting the matching exposed the actual
  0.065647 mismatch. That failure and the discriminating normal dump remain under
  `artifacts/qa/r1-taper-revision/`. No tolerance was loosened.

I inspected the five full pairs and both crops. The diagnosed lower join now
reads as a continuous edge, with the intended overall taper still present.
The image change is subtle at the fixed 480x270 presentation. These checks fix
the measured geometry/shading seam; they do not substitute for the user's
judgment about any remaining perceived change in slope. No further visual
iteration, full R1 QA, performance sweep or stationary-motion investigation ran.
Sinking speed, cameras/FOV, crown, ritual, flood, audio and VFX remain untouched.

Canonical is not merged; R1 remains open and R2 is not authorized.

## Reproduce in the same test worktree

```text
python tools/qa/r1_taper_evidence.py prepare --revision
.tools/godot/Godot.exe --headless --path . -s tests/unit/test_lighthouse_taper.gd
.tools/godot/Godot.exe --path . --audio-driver Dummy --fixed-fps 60 -s tests/integration/lighthouse_taper_evidence.gd -- --revision --run=<fresh-run-name>
python tools/qa/r1_taper_evidence.py assemble --revision --run=<fresh-run-name>
```

Exact source changes for this revision: `src/world/lighthouse_system.gd`,
`tests/unit/test_lighthouse_taper.gd`, `tests/integration/lighthouse_taper_evidence.gd`,
`tools/qa/r1_taper_evidence.py`. Handoff/state: `MASTER_CONTEXT.md`,
`docs/roadmap_status.json`, this report, and the compact `docs/reviews/r1-taper-join/`
packet. Historical packets and commits remain unmodified.
