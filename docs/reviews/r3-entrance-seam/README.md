# R3 entrance evidence

See [closure](../../R3_ENTRANCE_SEAM_REPAIR_2026_10_12.md). Starting source:
`f82db525c6eedd9f57e4d68bcb2e9a952c641d41`; repair source:
`42448ac45066102a74a7404ac5f83d49f8520a5c`. Manifest hashes normalize CRLF to LF
for text, preserving binary hashes. Historical approval packets are unchanged.

`comparison.png` is baseline left, repair right. Identical fixed normal-camera
transforms, FOV 69, seed 711, QA daylight 0.12, normal renderer settings. Stills
freeze physics only to match state. Both return views and nearby view are identical;
down differs at 1,099 of 129,600 pixels. This is agent inspection, not new user art
acceptance. Raw source meshes can be regenerated with `r3_seam_preview.gd`.

`walking-comparison.mp4` is silent, baseline left / repair right, four seconds,
15 samples/sec from fixed-60 physics, 480x270 per panel. It stages the same initial
left-edge position, uses live movement and turns toward route targets. The repaired
trajectory clears the target, so later cameras diverge; these frames are not matched
still comparisons. `walking-contact-sheet.png` records inspected temporal samples.
This clip is not full-route certification. No subjective listening is claimed.

Full route reproduction (fresh output directory required):

```powershell
$env:SHORE_R3_OUT="artifacts/qa/r3-left-recheck"
& .tools/godot/Godot_v4.7.1-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . --script tests/integration/r3_closure_route.gd -- --lane=-1.65 --sprint
```

Omit lane/sprint for center; `--lane=1.65 --sprint` for right;
`--sprint --jumps` for bounded jumps. This existing harness is unchanged. No position
assignments, P, R or tolerance adjustments occur during certification.

Set `SHORE_R3_RESULT` to a fresh JSON filename for `r3_gallery_safety.gd`,
`r3_seam_support.gd`, `r3_seam_capsule.gd` or `r3_shortcut_test.gd`.
The dense point-ray test deliberately retains its one failing ray and nonzero exit;
do not describe it as passing. The separate capsule test measures actual support at
that location and its 2 mm neighborhood. It does not replace route certification.
Gallery safety runs without historical whole-scene equality; preservation.json
explicitly accounts for changed throat/facing/guard hashes and retains all other
invariants. Baseline/candidate invariant snapshots provide independent comparison.

Shortcut args: `--state=ordinary`, `underwater`, `recovery-early`, `recovery-late`,
`aftermath`; append `--R` for R, otherwise P. Automated physical-key event dispatch,
not a human keyboard session. Unchanged launcher, ritual-window and full ritual
coverage is reused from `../r3-technical-close/`, not rerun here.

For matched media set fresh `SHORE_SEAM_OUT` and run `r3_seam_preview.gd` graphically
with `--fixed-fps 60`. For timing set fresh `SHORE_R3_OUT` and run
`r3_closure_gallery.gd` graphically without `--fixed-fps` or `--media`.
Timing and media are separate runs. The 60-fps gate passes; this is not an exhaustive
GPU sweep or a retirement of scene-wide stretch debt.

Negative evidence includes original contact inspection, original route failure,
retained point-ray miss and rejected weld traversal failures. Early diagnostic
logs may print a road body's first child under BOX; ROAD_END identifies the actual
contacted shape. The committed probe corrects that diagnostic labeling.
