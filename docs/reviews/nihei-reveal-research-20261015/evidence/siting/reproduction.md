# Reproduction

Run in the isolated `codex/nihei-collector-gallery` worktree. The scripts never save runtime transforms or modify production owners. Use fresh output directories; existing ones intentionally refuse to run. Godot 4.7.1 is the existing root portable binary. Python uses the bundled runtime with NumPy. Mesh `.bin` files are contiguous little-endian float32 XYZ vertices, with byte offsets and vertex counts in `geometry.json`; triples form triangles. `mesh-evidence.zip` retains the exported originals.

```powershell
$godot = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
$python = 'C:\Users\hunkb\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe'
$env:COLLECTOR_OUT = 'res://artifacts/qa/collector-siting-new-preflight'
& $godot --path . --resolution 480x270 --script tests/integration/collector_gallery_siting.gd
& $python tools/qa/collector_siting_clearance.py artifacts/qa/collector-siting-new-preflight
```

```powershell
$env:COLLECTOR_OUT = 'res://artifacts/qa/collector-siting-new-oriented'
& $godot --path . --resolution 480x270 --script tests/integration/collector_gallery_siting_oriented.gd
& $python tools/qa/collector_siting_clearance.py artifacts/qa/collector-siting-new-oriented
```

Set `COLLECTOR_ORIENTED` to `0` for unchanged production or `1` for the temporary C preview. Use a different fresh output directory for each invocation. Fixed mode preserves the original four camera targets and adds four identified approaches.

```powershell
$env:COLLECTOR_ORIENTED = '1'
$env:COLLECTOR_OUT = 'res://artifacts/qa/collector-siting-new-fixed'
& $godot --path . --resolution 480x270 --script tests/integration/collector_gallery_siting_walk.gd -- --fixed
$env:COLLECTOR_OUT = 'res://artifacts/qa/collector-siting-new-motion'
& $godot --path . --resolution 480x270 --fixed-fps 60 --script tests/integration/collector_gallery_siting_walk.gd
```

The diagnostic moves visible facing only; throat collision stays original. This is explicitly unsuitable for cavity-entry certification. Both walking runs stay on the protected route. Production safety checks run on unchanged source, separately from the diagnostic preview:

```powershell
$env:COLLECTOR_PROTECTED_BASE = 'res://docs/reviews/collector-gallery-20261014/baseline-protected.json'
$env:COLLECTOR_PROTECTED_OUT = 'res://artifacts/qa/collector-protected-new.json'
& $godot --headless --path . --script tests/integration/collector_gallery_protection.gd
$env:SHORE_R3_RESULT = 'res://artifacts/qa/collector-r3-new.json'
& $godot --headless --path . --script tests/integration/r3_gallery_safety.gd
$env:SHORE_R2_RESULT = 'res://artifacts/qa/collector-water-new.json'
& $godot --headless --path . --script tests/integration/chasm_water_boundary_test.gd
```

`start.json` is the before-work filesystem inventory, including pre-existing changes, not a clean-tree claim. `verification.json` records the final comparison against it. Image sheets preserve pixels and add external labels only. MP4 files encode captured PNGs at 15 fps, H.264 CRF 18. The comparison's left side is unchanged production, right side is diagnostic C. No audio is present.
