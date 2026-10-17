# Reproduce this candidate

Source `1212aad`, Godot 4.7.1 Compatibility/Jolt. Use normal renderer/audio access,
normal driver caches, fresh evidence directories and no other game/encoder during
performance runs. Do not use the installed EXE as development source.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-coastal-continuation-20261016'
$engine = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
& $engine --headless --editor --import --path $task
$env:R4B_COASTAL_OUT = '<fresh absolute output directory>'
& $engine --path $task --script tests/integration/r4b_coastal_preview.gd --resolution 480x270 --windowed
$env:R4B_COASTAL_CHECK_OUT = '<fresh absolute JSON path>'
& $engine --headless --path $task --script tests/integration/r4b_coastal_checks.gd
$env:R4B_SAFETY_OUT = '<fresh absolute JSON path>'
& $engine --headless --path $task --script tests/integration/r4b_safety.gd
$env:R4B_STARTUP_TEST_OUT = '<fresh absolute directory>'
$env:R4B_RNG_ADVANCE = '17'
& $engine --path $task --script tests/integration/r4b_startup_state.gd --resolution 1280x720 --windowed
$env:R4_PROFILE_SHORT = '1'
$env:R4_PROFILE_OUT = '<fresh first-process directory>'
& $engine --path $task --script tests/integration/r4b_input_profile.gd --resolution 1280x720 --windowed
# Confirm process exit before the separate repeat-process run.
$env:R4_PROFILE_OUT = '<fresh repeat-process directory>'
& $engine --path $task --script tests/integration/r4b_input_profile.gd --resolution 1280x720 --windowed
$env:R4B_COASTAL_MEDIA_OUT = '<fresh absolute directory>'
& $engine --path $task --script tests/integration/r4b_coastal_motion.gd --resolution 480x270 --windowed --fixed-fps 30 --write-movie '<fresh absolute AVI path>'
```

The preview explicitly stages selected weather/film inputs; motion does not.
Neither MovieWriter nor headless timings are performance evidence. Raw source
baseline was captured at d8a64e0 before runtime edits using the same fixtures.
To repeat that baseline, use a separately isolated checkout of d8a64e0 and copy
only the preview harness; never reset the active task or root checkout.
The normal-production observer run used a temporary autoload only, then moved
its override into evidence; no active override remains. Its actual command and
routing metadata are recorded in evidence/production-context.json.

No packaging or installation steps belong to this review.
