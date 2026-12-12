# Local recovery, 11 October 2026

The authoritative active source is `agent/roadmap-baseline` at
`94af7e8e3b499b414bb8db82c617b4536ec7fa9c`, recovered from the fresh clone's
remote-tracking branch. It is 18 commits ahead of `main` at `4f90f24`.
No lighthouse implementation or roadmap disposition was changed during recovery.

## Local data and backup boundary

The source archive is `N:\Clones.zip`, assembled on 9 October with mixed-date
preservation inputs. Recovery manifests are under `artifacts/qa/recovery-audit/`:
`consolidation-summary.json` summarizes the transfer; `consolidation-files.jsonl`
records every selected entry, its destination, byte count, CRC and action.
Newly written files also have SHA-256 hashes. ZIP decompression validates CRCs.

- Missing `.tools/`, `artifacts/`, and `legacy/` files are restored in place.
  Existing differing files are retained; the archived variant is saved under
  `artifacts/recovery/existing-file-conflicts/`.
- The complete preserved Horror Audio project is inside
  `.tools/horror-audio-source/`. It is an archival authoring source and includes
  its original local workspace, media, projects and environment. Its copied
  Python environment and native launch paths are not certified as relocatable.
  Shore playback uses the tracked `assets/audio/` files, not this nested project.
- Older `.godot/` data is under `artifacts/recovery/shore-cache-archive/`.
  The active cache is rebuilt for the current source rather than replaced by it.
- Obsolete/untracked files from the old Shore root are under
  `artifacts/recovery/shore-archival-extras/`, away from active source/imports.
- The old Git database is preserved separately under
  `artifacts/qa/recovery-audit/preserved-backup/.git/`. Its local `1887580`
  commit deletes the shader tree. That deletion was not applied. The old database
  has missing historical objects; the fresh clone's Git database is authoritative.
- `.gdignore` sentinels exclude restored tools, evidence and legacy files from
  Godot imports. Historical captures are references, not fresh validation.

All four selected score WAVs match the SSD Horror Audio originals and the tracked
provenance hashes exactly. The restored sixth-pass review set is at
`artifacts/qa/r1-sixth/final-review/`; motion references are `acquisition.gif`
and `ritual.gif` in the same sixth-pass parent directory.

For a complete future backup, archive/copy the entire Shore directory, including
hidden `.git`, `.tools`, `.godot`, `artifacts` and `legacy` directories. A Git push
or Git-only archive omits ignored authoring data and review evidence. Keep another
verified copy outside this checkout. Do not blindly overlay an older backup onto
newer tracked source. Recovery retains the SSD archive unchanged.

## Current work and next chat

`docs/roadmap_status.json` remains authoritative: R0 is complete; R1 requires
revision and human visual review; R2 is not authorized. The scoped decision is
`docs/visual_baselines/R1_SIXTH_PARTIAL_DECISION_2026_10_01.md`.
The user reiterated that the initial lighthouse is already bent and looking down,
while the subsequent sinking/lowering is desirable. The current implementation
starts distributed tip bend at 30 degrees; see `src/world/lighthouse_system.gd`.

The next Codex / Astra High / NEW CHAT should first produce a bounded R1 preview
for upright rest and progressive bending before the preserved sinking approach.
Preserve colossal mass, rigid crown proportions, current surface treatment,
live attention/beam attachment, ritual ownership/timing, free look and reset.
Review any conflict between upright crown presentation and exact live attention
explicitly instead of silently replacing the mechanism.

The earlier requests for crown/seat self-clearance, modestly reduced final chasm
intrusion and a lateral-right spawn composition remain open in the existing R1
record. Fix any safety regression introduced by the staging candidate, but do not
bundle independent composition changes into this first preview. Follow the bounded
visual workflow: minimum safety checks, comparable playable views and one short
motion clip, at most one correction, then stop for human review. Do not infer R1
acceptance from tests or begin R2.
## Completed recovery verification

The transfer accounted for 66,024 archive entries and 23,790,155,124 bytes:
64,505 restored files, 1,517 existing identical files and two differing `.gdignore`
sentinels preserved as conflicts. All destinations passed existence/size checks.
Both Godot executables and all four restored score originals passed their hashes.

On the recovered active branch, all eight static categories passed. Python
regressions ran 77 tests with zero failures/errors and two skips, using a writable
workspace temporary directory. The initial system-temp permission failure was
environmental; no tests or acceptance rules were changed to obtain the pass.

The refreshed editor import exited 0. The actual graphical smoke exited 0 on
OpenGL Compatibility / Radeon 860M, with grounded player, 48 nature batches,
1,043 instances and 65 cached resources. It verified the official Godot 4.7.1
engine hash and the actual `JoltPhysicsDirectSpaceState3D` implementation. The
fresh renderer capture `artifacts/qa/recovery-audit/latest-scene.png` was inspected.
The sandbox still warns that the `user://` shader cache cannot be created; the
final smoke has no script/shader compilation failure. Full gameplay, performance
and subjective audio acceptance were not rerun for this consolidation.

The active Git database passes `git fsck`; existing tracked source has no diff.
Two recovery/handoff documents and ten Godot-generated test `.gd.uid` files are
left untracked and uncommitted. Generated import newline changes were normalized
back to their checkout form. No commit, push or phase promotion was performed.
`artifacts/qa/recovery-audit/final-consolidation-result.json` is the final receipt.

