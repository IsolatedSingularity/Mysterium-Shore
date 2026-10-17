# Reproduce and roll back

Producing runtime `380d9a6d0e02cc6c0323a401ea18a0e9061f4013`. The ordinary root BAT remains installed source 7623534. The staged launcher below is explicitly REVISE / UNACCEPTED and does not promote itself.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-grounded-weather-20261017'
$engine = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
& "$task\artifacts\grounded-20261017\staged\Launch_Staged_Review.bat"
```

The independent pre-task rollback verifies all copied originals and the complete nominated source before launching the previous EXE. Prior A/Hydra rollback remains separately available at the unchanged root `artifacts/unified-playable-20261016/rollback/Launch_A_Hydra_Rollback.bat`.

```powershell
& 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-grounded-weather-20261017\artifacts\grounded-20261017\rollback\Launch_PreTask_R4B_Rollback.bat'
```

Only if deliberately reversing this candidate's ten runtime files on its continuation branch, inspect current status and later work first. This patch was checked against the delivered source and preserves tests, research, tools and review evidence:

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-grounded-weather-20261017'
$patch = "$task\docs\reviews\r4-b-grounded-weather-20261017\evidence\runtime-forward.patch"
git -C $task apply --reverse --check -- $patch
# Execute only after the check succeeds and current work is reviewed:
git -C $task apply --reverse -- $patch
```

Do not reset main, alter another worktree, clean artifacts or overwrite earlier review packets. Root installation needs no rollback because it was never replaced.

Reversing runtime intentionally invalidates the staged candidate's source receipt. Its verifier should then reject launch; the unchanged root installation and independent pre-task rollback remain valid. New candidate-specific probes depend on candidate runtime methods. Do not interpret their failures after rollback as failures of the restored baseline.

Use fresh output directories for all reproductions. The existing static preview stages the same weather/film/daylight fixtures as its baseline; natural motion does not. Keep normal caches and stop other game/encoder processes during performance measurements. Section starts in the existing eight-section profile relocate the player. Cold-process and repeat-process measurements are separate launches, not clean-driver-cache tests.

```powershell
Set-Location $task
$env:R4B_GROUNDED_OUT = '<fresh absolute views directory>'
& $engine --path $task --script tests/integration/r4b_grounded_preview.gd --resolution 480x270 --windowed
$env:R4B_GROUNDED_CONTACT_OUT = '<fresh absolute contacts JSON>'
& $engine --path $task --script tests/integration/r4b_grounded_contacts.gd --resolution 480x270 --windowed
$env:R4B_SAFETY_OUT = '<fresh absolute safety JSON>'
& $engine --headless --path $task --script tests/integration/r4b_safety.gd
$env:R4B_COASTAL_CHECK_OUT = '<fresh absolute coastal JSON>'
& $engine --headless --path $task --script tests/integration/r4b_coastal_checks.gd
$env:R4B_STARTUP_TEST_OUT = '<fresh absolute startup directory>'
$env:R4B_RNG_ADVANCE = '17'
& $engine --path $task --script tests/integration/r4b_startup_state.gd --resolution 1280x720 --windowed
$env:R4_PROFILE_SHORT = '1'
$env:R4_PROFILE_OUT = '<fresh absolute first-process directory>'
& $engine --path $task --script tests/integration/r4b_input_profile.gd --resolution 1280x720 --windowed
# Wait for exit, then repeat with a separate fresh R4_PROFILE_OUT.
$env:R4B_GROUNDED_MEDIA_OUT = '<fresh absolute movie metadata directory>'
& $engine --path $task --script tests/integration/r4b_grounded_motion.gd --resolution 480x270 --windowed --fixed-fps 30 --write-movie '<fresh absolute AVI path>'
```

Full raw evidence, protected snapshots, failed attempts and logs remain at `$task\artifacts\grounded-20261017`. The `.gdignore` in this task's generated artifacts prevents editor scans from rewriting copied import metadata. Do not remove it or rerun immutable preservation over an existing snapshot. Stage, media and finalization tools are retained in `tools/qa/r4b_grounded_*.py`; the bundled desktop Python supplies Pillow for review sheets and the existing ffmpeg supplies encoding. No production dependency was added.
