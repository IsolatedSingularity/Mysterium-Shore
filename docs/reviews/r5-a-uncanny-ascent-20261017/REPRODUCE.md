# Reproduce this HOLD checkpoint

Codex / current supplied model / SAME CHAT continuation after Browser and Jeff
review. No full-route or production integration is authorized by this document.
The original R5-A request remains REQUEST.txt. No additional half-phase is created.

Use the owned worktree and the existing engine from the normal root. These commands
do not run the root BAT, replace its EXE, or change production scene selection.
Use a new output folder for each rerun, preserving the original evidence.

```powershell
Set-Location 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r5-a-uncanny-ascent-20261017'
$engine = '../../.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
$env:R5A_OUT = 'res://artifacts/r5a/review-rerun'
& $engine --path . --script res://tests/integration/r5a_switchback_preview.gd --fixed-fps 60 --audio-driver Dummy --log-file "$PWD/artifacts/r5a/review-rerun.log"
```

Add `--headless` for centre and +/-0.6 m lane checks in both directions. For the
old route at the exact same camera transforms, set a fresh output and append
`-- --baseline`. For one continuous input-driven up/down recording, use a fresh
output and `--fixed-fps 30 --write-movie artifacts/r5a/review-rerun.avi`, followed
by `-- --walk --movie-once`. The movie manifest records the continuous walk's frame
interval; initial placement and later still-camera cuts are outside that interval.
Graphical runs need normal shader-cache access; cache-unavailable evidence is
retained but is not comparable to a normal-cache benchmark.

`r5a_survey.gd` records the complete original terrain/route samples. It uses the
underlying main scene; the configured wrapper only adds the separately preserved
R3 chasm installation. It does not implement route fitting. The raw 1.2 MB survey
is retained locally as `artifacts/r5a/survey.json`.

`tools/qa/r5a_source_research.py` is the original individual-file source intake;
its ledgers pin exact downloaded bytes. It resolves current upstream refs when
run again, so use the retained ledgers' immutable URLs for exact reproduction.
The 27 MB left-eye addition has its own ledger. `r5a_inspect_anatomy.py` runs in
the existing Blender with `--background --python`; append `-- --hra-eye` for
that extra comparison. Raw GLB/OBJ files are research-only, not game resources.

`tools/qa/r5a_preserve.py` verifies the immutable before-ledger when run again.
The raw preservation ledger, all worktree statuses, failed parser/walk logs,
full AVI and independently copied installed rollback remain under `artifacts/r5a/`.
The public review directory contains compact positive and negative evidence.

Review [incoming comparison](media/incoming-comparison.png), the individual
[candidate views](media/candidate/incoming.png) and
[continuous walk](media/switchback-walk.mp4). Five baseline/candidate cameras match;
the old route does not place a player's feet on all those new sample positions.
These are site-construction comparisons, not a matched whole-route walkthrough.

Return to ordinary gameplay through the **existing root** `Launch_Mysterium_Shore.bat`.
It still launches the verified R4-B review. No rollback action is needed. Retain
the isolated prototype branch rather than resetting the root or another worktree.
