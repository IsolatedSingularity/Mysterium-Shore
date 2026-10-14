# Industrial chasm V2 architectural candidate

## Superseding user decision: REJECTED, 2026-10-14

The user rejected the primitive, barely textured construction as a regression
and directed an asset-first approach. This is not final or accepted art.
Runtime commit `ca8bdd3` was reverted by `0dab9cd`. The active runtime once again
matches installed V1 source `bdd75a7`, with the EXE and every runtime resource
verified by `tools/Verify-InstalledBuild.ps1`. No V2 push or installation occurred.
The temporary V2 review launchers and test harnesses were removed by the revert;
they remain recoverable in `ca8bdd3`. Evidence remains in `c6f6cd7` and the review
packet. Below is the historical candidate report, not current launch guidance.

Disposition: **REVISE current phase**. R4 remains NOT OPEN. No new candidate was
built after rejection. Ordinary industrial assets should come from suitable
licensed authored models, with coherent materials and assembly; custom excavation
and genuinely bespoke connections may remain procedural. Adding textures to the
rejected slabs alone would not repair the architectural composition.

Actual source previews inspected after rejection:
- [Poly Haven modular industrial pipes](https://polyhaven.com/a/modular_industrial_pipes_01):
  weathered flanged segments, elbows, junctions, valve and gauge; 12K triangles
  for the listed set. Candidate for human-scale service detail.
- [Poly Haven overhead crane](https://polyhaven.com/a/overhead_crane):
  authored beam, trolley, winch and hook assembly with weathered materials;
  listed 12.5 m wide and 90K triangles. Candidate for a legible machinery anchor.
- Both list glTF downloads and [CC0 licensing](https://polyhaven.com/license).
  No download, import, optimization or in-engine appearance has been validated.
  These props do not constitute the main architectural kit, which remains
  unresolved. No paid asset purchase was made.

Handoff: **Codex / requested Astra High / SAME CHAT**. This names the requested
setting, not a verified model identity. Asset-first revision remains the objective;
the rejected candidate must not be treated as an accepted baseline.

## Historical candidate report

User-authorized bounded HYBRID reconstruction, 2026-10-14. Codex / requested
Astra High / NEW CHAT. R0-R3 PASS; R4 NOT OPEN. Artistic acceptance remains open.

BASELINE: local `daaccc6`, development remote `5ff7002`, canonical `0c1edd9`
verified live. Installed V1 source `bdd75a7`, SHA256
`648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464` verified.
Tracked working tree clean; pre-existing untracked notes and UIDs preserved.

PRESERVE: R3 route, treads, stringers, guards, bearings, collars, 642 route points,
112 m descent, entrance, basin/relic, water equations and ownership, ritual,
Hydra, island/forest, controls, 69-degree FOV, 480x270 Compatibility/Jolt.
MODIFY: authored excavation envelopes, massive service spine, hall crossings and
lower pressure interfaces. Replace V1 repeated pipe racks and unrelated machines.
FORBID: camera compensation, staircase redesign, water overhaul, audio synthesis,
fog/material pass, canonical integration and additional architectural iterations.
ACCEPTANCE VIEWS: fixed rim, upper, middle, lower, upward and basin views in
`tests/integration/chasm_v2_preview.gd`, recorded before runtime modification.
STOP CONDITION: one candidate, at most one bounded correction, then user review.

Zones: chasm_rim and descent_gallery; protect red_chamber. Contracts C0-C6 and
short C9 smoke. Excavation remains a single closed triangulated surface shared
with collision/water. Architectural assemblies remain focused authored builders.

## Section and connection plan

```text
depth   west / original stair route       east / inland excavation
  0     accepted entrance                uncut headland
 12     compression / retaining header == embedded intake bulkhead
 30     stair continues around void       reinforced service spine
 40     main revelation  <-------------> lateral pressure hall / back wall
 48     preserved collar ===== supported service crossing ===== spine
 70     northern recess <--------------- distribution / transfer gallery
 85     cavities close into bedrock       widening anchor foundation
100     unchanged lower stair            pressure bends / embedded outlets
114     accepted drowned basin and relic, unchanged flood envelope
```

Controls: eastern cavity extent/depth band; northern recess extent/depth band;
spine section and connected civil assemblies. No random density target.

## Reference inspection

Inspected actual retained Nihei panels and Sousbach construction section,
penstock photographs and turbine hall images in `artifacts/qa/industrial-research`.
These are research references only, not runtime assets. The V1 comparison was
also inspected directly. Primary cues: overlapping slab masses, narrow access
routes, deep negative space, supported pressure bends and embedded bulkheads.

- [Kodansha](https://kodansha.us/series/blame/): attribution; dynamic reader not inspected.
- [Nihei panels](https://www.yokogaomag.com/editorial/infinite-world-of-blame-manga).
- [Sousbach](https://www.bkw.ch/en/energy/energy-generation/hydropower/sousbach-hydropower-plant).
- [John Hart](https://www.bchydro.com/news/press_centre/news_releases/2014/john-hart-powerhouse-contract-signed.html): underground powerhouse context; no diagram inspection claimed from this page.
- [Godot 4.7 SurfaceTool](https://docs.godotengine.org/en/4.7/classes/class_surfacetool.html): triangulation, clockwise faces and batched authored mesh construction.

## Results

Runtime checkpoint: `ca8bdd31e3ede5fdd1c353a27db517449d53bfe3`. Final delivery
checkpoint follows with documentation/media only. No canonical integration.

The eastern cavity extends 62 m beyond the original excavation in a bounded
30-80 m depth band, with its southern edge confined inland. A smaller northern
recess extends 28 m at 55-85 m depth. Both are actual throat/facing geometry;
route wall sampling remains independent. The civil spine has an embedded crown,
shear walls, service galleries, an eastern transfer bridge and northern crossing.
V1 repeated racks and collector rings are replaced.

Connection map: two intake penetrations `(62,-15,212)` and `(62,-15,226)` feed
continuous swept bends, vertical lines at X=3, three saddle levels (31/55/78 m),
lower long-radius bends and wall outlets `(97.15874,-96,212)` and
`(90.63508,-96,226)`. The exact paths are in `geometry-inland.json`.
These are intended engineering relationships, not accepted artistic coherence.
The long horizontal runs and their structural integration still read inadequately.

### Evidence and measured limits

[Six matched baseline/candidate views](reviews/industrial-chasm-v2/comparison.png)
and [30.7-second traversal](reviews/industrial-chasm-v2/traversal.mp4) are retained
with raw frames, numeric camera manifests and source/resource hashes. The clip has
three explicitly staged starts, ordinary movement input and production physics;
309 recorded samples are grounded. It is not a full descent/return certificate or
manual keyboard playtest. Agent inspected all six comparisons and six temporal
samples. Existing recorded game audio accompanies the clip; no subjective
listening or audio-quality acceptance is claimed.

- Runtime parsing/loading and dedicated source BAT smoke complete, exit 0.
- 1,920 floor rays and 484 bearing contacts PASS. All 642 route coordinates,
  gallery support, guards, collars, water mesh and submerged support hashes match
  the fresh baseline. Descent source, treads/stringers/rails implementation is
  unchanged. Only excavation hashes intentionally differ.
- 960 capsule samples: zero new assembly overlaps. 18,216 assembly triangles
  pass finite/nondegenerate checks. The final changed excavation samples retain
  at least 134.48 m of exterior cover. Exact skirt-seam point rays initially
  missed; final probes offset angle by 0.0001 rad without relaxing the 2 m cover
  threshold. Initial southern breaches and 71 stair conflicts are retained as
  rejected diagnostics, not hidden or claimed passing.
- Water boundary PASS at 0/6/12/18/24 m rise, including containment, wave solve,
  mesh winding and reset. All throat vertices at depth >=85 m remain original;
  neither cavity intersects the flood envelope. Basin/relic owners unchanged.
- Real-clock 1,440-frame smoke per view: entry/landing/basin p95
  6.368/5.804/5.718 ms. These sampled p95 values meet 60/144 fps thresholds, but
  entry had two frames above 16.67 ms and landing had one 443.938 ms hitch.
  No hitch-free or scene-wide performance certification is claimed.
- Static 7/8 PASS; unchanged `lighthouse_system.gd` remains 580 lines versus its
  520-line limit. No threshold weakened. Diff whitespace check passes.
- Runs report a pre-existing user-directory/shader-cache creation error under
  the sandbox. Rendering and output succeed; cache writes are unavailable.
  Console BUILD_IDENTITY still reads the preserved ignored V1 identity file;
  manifests and runtime hashes identify the actual source candidate.

### Visual disposition and practical review

**CHASM V2 CANDIDATE: AWAITING USER VISUAL REVIEW. Agent recommendation:
REVISE current candidate. R4 REMAINS NOT OPEN.** Mechanical passes do not accept
this architecture. The middle reveal is obscured by a broad spine face, the
excavated hall has weak gameplay legibility, the upper/lower masses remain too
plain, and the lower convergence/support relationships are not convincing enough.
The requested artistic outcome is not achieved. One candidate and one correction
are exhausted; subsequent edits only repaired identified containment/query defects.
No further redesign, detail density, fog, lighting or acoustic pass was attempted.

Installed V1 is unchanged: source `bdd75a7`, SHA256
`648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464`.
No export/install was performed because the visual gate is unsatisfactory.
`Launch_Chasm_V2_Source_Review.bat` opens the candidate with the existing Godot
4.7.1 runtime; P reaches the entrance. `Launch_Installed_V1_Review.bat` verifies
the preserved installed EXE receipt and opens V1 explicitly. The original
`Launch_Mysterium_Shore.bat` remains unchanged and correctly refuses the current
source/install mismatch. All previous releases and review packets are retained.

Runtime files changed: `src/world/abyss_system.gd`,
`src/world/industrial_chasm.gd`, new `src/world/chasm_excavation.gd`.
Supporting changes: `PROJECT_MAP.json`, three `tests/integration/chasm_v2_*.gd`
harnesses, two named review BATs, `MASTER_CONTEXT.md`, `docs/ROADMAP.md`,
`docs/roadmap_status.json`, this report and the new review packet. Exact inventory:
[changed files](reviews/industrial-chasm-v2/changed-files.txt).

Handoff: **Codex / requested Astra High / SAME CHAT**, user visual judgment only.
Requested model/effort is a handoff setting, not a verified active runtime identity.

