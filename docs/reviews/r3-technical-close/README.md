# R3 technical evidence

Disposition: REVISE for the left entrance/headland contact, not artistic rejection.
See ../../R3_TECHNICAL_CLOSURE_2026_10_12.md and provenance.json.

Reproduce continuous lane failure from normal spawn (PowerShell):

```powershell
$env:SHORE_R3_OUT="artifacts/qa/r3-left-fresh"
& .tools/godot/Godot_v4.7.1-stable_win64_console.exe --headless --audio-driver Dummy --fixed-fps 60 --path . --script tests/integration/r3_closure_route.gd -- --lane=-1.65 --sprint
```

Use a fresh output directory each run. Omit lane/sprint for center walking; use +1.65 and sprint for right edge; use --sprint --jumps for bounded jump input. Full certification keeps physics live and uses no P, reset, teleport, staged start or position assignment. Failed-run stage labels after the first failure are attempted milestones, not proof they were reached; use failures and positions in the JSON.

Shortcut matrix is explicitly staged. Set SHORE_R3_RESULT to a fresh JSON filename and run r3_shortcut_test.gd with --state=ordinary, underwater, 0.5, 3.5, 10.0, 17.5, recovery-early, recovery-late or aftermath. Default P; append --R for R. Non-headless runs also check focused captured mouse events. Input.parse_input_event exercises physical-key dispatch; this is automated injection, not a claim of a human keyboard session.

Performance: r3_closure_gallery.gd with fresh SHORE_R3_OUT, graphical, real clock, no --fixed-fps. Media: same script via Launch_Mysterium_Shore.bat --audio-driver Dummy --fixed-fps 60 --script tests/integration/r3_closure_gallery.gd -- --media. Media and timing are separate runs. Camera transforms for performance live in performance.json; camera orientation in the media is specified by the committed harness, no forced FOV or atmosphere.

Diagnostic logs preserve two rejected harness assumptions: a new natural acquisition warning after three seconds was not residual ritual audio; and a guard slide was moving, not a valid stationary-feedback fixture. Final tests assert immediate cleanup and measure stationary feedback at the reproduced headland snag. No production audio/controller workaround was introduced.

The MP4 contains 150 samples at 15 fps from 600 fixed-60 physics ticks; 480x270 source images nearest-scaled to 960x540, no audio. P at 0.5, 6.0 and 6.05 seconds; walking follows route headings. This is shortcut/motion inspection only. Normal stills and temporal samples were inspected, with no subjective listening.
