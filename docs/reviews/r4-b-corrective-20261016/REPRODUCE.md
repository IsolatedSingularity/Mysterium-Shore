# Reproduce the bounded checks

Use the existing R4-B worktree and root Godot 4.7.1 console executable in a renderer/audio-capable environment. Keep driver caches intact. Each invocation needs a new output directory; run timing serially without import/movie encoding. Exact commands, environment and engine logs accompany each evidence run. A denied or headless graphics invocation is not representative.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-atmosphere-20261016'
$engine = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
$env:R4B_STARTUP_TEST_OUT = '<fresh absolute directory>'
$env:R4B_RNG_ADVANCE = '17'
& $engine --path $task --script tests/integration/r4b_startup_state.gd --resolution 1280x720 --windowed
```

The original zero-advance RNG case remains the default. `R4B_STARTUP_CANCEL=1` exercises cancellation; add `R4B_STARTUP_CANCEL_LIGHT=1` to cancel while temporary lighting is active. `R4B_STARTUP_ERROR=1` with cancellation injects the existing 30-second watchdog failure and expects exit 2, no readiness and successful restoration. Clear all those environment variables between independent cases. Headless verifies state/logic but cannot establish audio advancement or rendering quality. The earlier immutable particle constructor/duplicate probe and failing rendered startup test remain in the prior packet.

```powershell
$env:R4B_TARGET_OUT = '<fresh absolute directory>'
$env:R4B_TARGET_VISITS = '2'
& $engine --path $task --script tests/integration/r4b_targeted_route.gd --resolution 1280x720 --windowed
```

For the baseline, use the existing imported `artifacts/qa/r4b-repair/baseline-source` as `--path`, with the **absolute candidate harness path** as `--script`. `baseline-identity.json` verifies that snapshot against Git archive main `941703f`. The same route points are selected around retained spike coordinates. This harness relocates only before each window, waits for deferred construction at spawn, then uses actual input and physics during each window. Its PASS marker means traversal completed, not performance acceptance.

Cache-disabled diagnostics temporarily place this exact `override.cfg` in the tested source directory only after checking that no override exists, then move it into the run's evidence immediately afterward:

```ini
[rendering]
shader_compiler/shader_cache/enabled=false
```

No cache deletion or driver configuration is authorized. This diagnostic is not a clean-driver-cache test. `R4B_TARGET_DIAG=beacon-off` hides only BeaconSurfaceLight after startup; it must never be used for a production candidate or acceptance run. Leave that variable unset otherwise.

```powershell
$env:SHORE_R3_OUT = '<fresh, nonexistent absolute directory>'
& $engine --path $task --script tests/integration/r4b_continuous_route.gd --resolution 1280x720 --windowed
```

The existing continuous route uses normal spawn, coast, hill out-and-back, complete descent, deep-water join, dry return and full ascent, without position assignment or physics disabling. Its `startup` interval is initial settling, not interactive route traversal; retain both inclusive and interactive-only statistics. Run a baseline with the same absolute harness and baseline source path. Do not repeat full sweeps without a new diagnostic reason.

Focused safety checks use `r4b_safety` in both intensity modes, `water_response_test`, `old_b_integrated_water` and `hydra_duet_test`. `R4B_SAFETY_OUT` and `SHORE_R2_RESULT` select fresh output files. Parser/import is `--headless --editor --import`; normal main-scene smoke is `-- --smoke-test`.

Production media uses the unchanged `r4b_startup_observer.gd` autoload, engine-started configured scene and MovieWriter at 30 fps. Its native stills, movement clip and lossless mix are presentation/continuity evidence only, never frame-pacing measurements or subjective listening approval. Source hashes distinguish the particle-reuse-only continuous run from the later bounded lighting-coverage correction.
