# Reproduce without promoting

Use the existing `codex/r4-b-atmosphere-20261016` worktree and root Godot 4.7.1 console executable. Run serially, from a normal renderer/audio-capable environment. A permission-denied sandbox/cache run is not representative. Do not reset or purge existing caches, reuse an evidence output directory, or replace the normal EXE.

The source commit is recorded in REPORT.md. Every new run gets a fresh directory under the task's ignored `artifacts/qa/r4b-repair/`. Exact commands and complete sampled rows are retained in the evidence files. Driver caches remain in place. The baseline source snapshot was generated with `git archive 941703f src shaders assets scenes project.godot export_presets.cfg`, then imported separately before profiling.

```powershell
$env:R4_PROFILE_OUT = '<fresh absolute output directory>'
$env:R4_PROFILE_CAP = '0'
$env:R4_PROFILE_SHORT = '0'
& '<root>/.tools/godot/Godot_v4.7.1-stable_win64_console.exe' --path '<task>' --script '<task>/tests/integration/r4b_input_profile.gd' --resolution 1280x720 --windowed --log-file '<fresh log>'
```

The same command uses `--path <baseline-source>` for the imported baseline or `--main-pack <root>/artifacts/releases/windows/MysteriumShore.exe` for the installed normal-cache baseline. Cache-disabled runs temporarily add only the following task-owned override, after verifying no override already exists, then move it into that run's evidence:

```ini
[rendering]
shader_compiler/shader_cache/enabled=false
```

`R4_PROFILE_SHORT=1` makes one pass. `R4_PROFILE_DIAG=fog-off` is the explicitly reduced-quality diagnostic only; never treat it as the candidate. Source startup duration is logged separately as R4B_STARTUP. No cap/VSync tuning was introduced.

```powershell
$env:R4B_STARTUP_TEST_OUT = '<fresh absolute output directory>'
& '<godot>' --path '<task>' --script tests/integration/r4b_startup_state.gd
```

The rendered startup test must currently FAIL solely on global RNG consumption. Headless should pass. `R4B_STARTUP_CANCEL=1` tests clean cancellation; additionally `R4B_STARTUP_ERROR=1` injects the watchdog deadline and expects process exit 2 with readiness false, camera restored and cover removed. Clear those environment variables between independent runs. `evidence/rng_probe.gd` isolates particle construction/duplication consumption without a world.

Focused checks are r4b_safety (both intensity arguments), water_response_test, old_b_integrated_water and hydra_duet_test under tests/integration. Set SHORE_R2_RESULT and R4B_SAFETY_OUT to fresh paths. The continuous route uses SHORE_R3_OUT and r4b_continuous_route.gd; no position assignment or physics disabling. It extends the established route with a forest/hill out-and-back branch. Its result records any failure rather than changing traversal geometry.

For startup media, the retained observer override adds only R4BStartupObserver, pointing at tests/integration/r4b_startup_observer.gd. Set R4B_STARTUP_MEDIA_OUT and use --fixed-fps 30 --write-movie <fresh>/native.avi. Do not run this during timing. Frame timings in a MovieWriter run are not performance measurements.

Handoff: Browser, model/effort as configured and not exposed here, NEW CHAT for independent inspection of the pushed diff and HOLD evidence. No main integration or installation is cleared. The bounded runtime correction allowance has been used; retain this packet rather than silently continuing a fix search.

SHA256SUMS.json hashes canonical Git-blob bytes. Text uses LF; Windows checkout CRLF conversion may differ. Gzip profiles preserve the exact original raw measurement bytes.
