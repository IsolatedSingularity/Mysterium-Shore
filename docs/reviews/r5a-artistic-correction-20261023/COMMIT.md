# Local identity and reproduction

Candidate source/evidence commit: `0c9fd16cade4ef960086a45195148c4dfb10d0dd`.
Branch: `codex/r5a-artistic-correction-20261023`.
Parent baseline: `50fc0e8d4e91becf0622268cc54cc12c5ed7292b`.
This file is a documentation-only descendant; it changes no runtime bytes.
Final branch HEAD is reported in the chat. Local only, HOLD, art unaccepted.

Worktree: `artifacts/r5a-artistic-correction-20261023` beneath the Shore root.
`checks/runtime-source-hashes.json` records the captured working-file bytes;
Git may normalize text newlines. `evidence/hashes.json` records deliverable bytes.
`checks/owner-preservation.json` records original owners' unchanged file hashes
by aggregate result; the detailed initial inventory stays at
`artifacts/r5a-correction/preservation.json` within this worktree.

Use the root's Godot 4.7.1 executable from this worktree. Diagnostic renders need
the normal desktop renderer; sandbox-only runs previously crashed before startup.
Run renderer captures individually, and performance without concurrent captures.
All scripts terminate themselves. Existing output folders are evidence: archive
or choose a fresh output directory before reproducing captures, never overwrite
an accepted packet. No repro command implies authorization for a new art iteration.

```powershell
$engine = '../../.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
& $engine --headless --path . --editor --quit
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_neutral.gd
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_views.gd
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_stairs.gd
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_motion.gd
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_walk.gd
& $engine --headless --path . --script tests/integration/r5a_pickup_reset.gd
& $engine --path . --rendering-method gl_compatibility --script tests/integration/r5a_correction_performance.gd
python tools/r5a_audit_exports.py
```

Blender 4.5.14 source preparation: `tools/r5a_correct_anatomy.py`, then
`tools/r5a_finalize_brain.py`. The latter preserves the known failed topology gate;
it is not a further repair instruction. Packaging uses existing Python 3.12/Pillow
and ffmpeg, with no installed dependency changes. Silent motion MP4s preserve
measured timestamps and contain no audio stream. Prior captures, failed runs and
authoring backups remain under ignored artifacts/source backups as applicable.

Root install verifier: `../../tools/Verify-InstalledBuild.ps1`; final successful
receipt is `checks/installed-verification.txt`. This candidate was not exported.
