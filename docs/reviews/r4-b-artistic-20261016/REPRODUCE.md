# Reproduce the diagnostic, not a new artistic authorization

Use normal renderer/audio access and the existing task worktree. Never run timing alongside another game, import or encoder. Use fresh output directories; do not overwrite retained evidence. Leave driver and Godot shader caches intact.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-atmosphere-20261016'
$engine = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
$installed = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\releases\windows\MysteriumShore.exe'
$env:R4B_BOUNDARY_OUT = '<fresh absolute output directory>'
& $engine --path $task --script tests/integration/r4b_boundary_diagnostic.gd --resolution 480x270 --windowed
# For the preserved installed baseline, select another fresh output directory.
$env:R4B_BOUNDARY_OUT = '<different fresh absolute output directory>'
& $engine --main-pack $installed --script "$task/tests/integration/r4b_boundary_diagnostic.gd" --resolution 480x270 --windowed
```

The harness instantiates the configured scene, waits for startup and 20 process frames, freezes gameplay, captures ten visibility variants and restores original visibility. It records actual camera, near/far, FOV, weather, clocks and lighthouse transform/bounds. GPU particles and shader TIME are not frozen. Installed/source weather and elapsed time are not matched; do not claim pixel equality. This is visibility diagnosis only, never an acceptable way to remove the lighthouse from production.

```powershell
$env:R4_PROFILE_OUT = '<fresh absolute output directory>'
$env:R4_PROFILE_SHORT = '1'
& $engine --path $task --script tests/integration/r4b_input_profile.gd --resolution 1280x720 --windowed

$env:R4B_STARTUP_TEST_OUT = '<another fresh absolute output directory>'
$env:R4B_RNG_ADVANCE = '17'
& $engine --path $task --script tests/integration/r4b_startup_state.gd --resolution 1280x720 --windowed
```

Clear diagnostic/cancellation/cache override variables before running independent tests. The original input and startup harnesses were unchanged. Parser/import used `--headless --editor --import`. Normal production media used the pre-existing startup observer autoload, a temporary `override.cfg` containing only that autoload, and the exact MovieWriter command retained in `media/production/command.json`. The observer override was moved into evidence afterward. Source hashes and original raw AVI hash are in `evidence/source.json`; the AVI remains under ignored `artifacts/qa/r4b-artistic-20261016/production-media/`. MP4 is a review transcode; FLAC preserves the original game-mix PCM. No subjective audition was performed.

Early broader-owner and narrowed-owner diagnostic runs remain locally in the same ignored task evidence directory. Final publication uses the harness revision that explicitly records/restores original visibility; both installed and source originals were all visible. A packaging attempt found Pillow absent from Python 3.13; the existing Python 3.12/Pillow 12.2.0 assembled the labelled contact sheet, with no dependency installation. A missing empty diff file was removed from the packaging list; it was not missing runtime evidence.
