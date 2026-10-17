# Launch, reproduce and roll back

Codex / requested Astra High / NEW CHAT was the implementation handoff.
The runtime provider/model was not independently verified by this packet.
No new implementation handoff or phase approval is implied.

## Play this separately staged review

Run the following BAT. It verifies the nomination, EXE, committed runtime bytes
and configuration before launch. Do not bypass it or reuse the root BAT to claim
this candidate is installed. The root BAT still launches the previous review.

```powershell
& 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-environmental-believability-20261017\artifacts\believability\staged\Launch_Staged_Review.bat'
```

Staged runtime `cae41933b42b4fd07699f33a40b7ad4ad07c72f0`, EXE SHA256
`0a7a86215453abf0a08a863be71776f4fe71347ecd7247e9957ff0bc24123e42`.
[Build manifest](evidence/build-manifest.json) binds 337 runtime files, engine,
template, configuration and embedded identity. [Package inventory](evidence/package-inventory.json)
confirms review/test/art-source folders were excluded and new resources imported.
`evidence/staged-bat-smoke.txt` proves actual launch; `staged-verifier.txt` records
the unchanged verifier result. The EXE is local only.

## Focused evidence reruns

Use fresh output directories rather than overwriting retained evidence. Close
other game/encoder runs before performance measurements. Import through the
matching 4.7.1 editor first for a fresh checkout. Existing artifacts in this
worktree are immutable review evidence, not destinations for a rerun.

```powershell
$task = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-environmental-believability-20261017'
$engine = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
$out = Join-Path $task 'artifacts/believability-rerun'
New-Item -ItemType Directory -Path $out -ErrorAction Stop
$env:R4B_GROUNDED_MEDIA_OUT = Join-Path $out 'motion'
& $engine --path $task --script tests/integration/r4b_believability_motion.gd --resolution 480x270 --windowed --fixed-fps 30 --write-movie (Join-Path $out 'natural.avi')
$env:R4_PROFILE_OUT = Join-Path $out 'profile'
$env:R4_PROFILE_CAP = '0'
Remove-Item Env:R4_PROFILE_SHORT -ErrorAction SilentlyContinue
& $engine --path $task --script tests/integration/r4b_input_profile.gd --resolution 1280x720 --windowed
```

The existing contact/response harnesses require a graphical renderer. Headless
Multimesh observations returned zero contacts and the response capture awaited a
rendered frame indefinitely. Those failures are retained, not converted to passes.

```powershell
$env:R4B_GROUNDED_CONTACT_OUT = Join-Path $out 'contacts.json'
& $engine --path $task --script tests/integration/r4b_grounded_contacts.gd --resolution 480x270 --windowed
$env:R4B_RESPONSE_OUT = Join-Path $out 'response'
& $engine --path $task --script tests/integration/r4b_rain_response.gd --resolution 480x270 --windowed
$env:R4B_STARTUP_TEST_OUT = Join-Path $out 'startup'
$env:R4B_RNG_ADVANCE = '17'
& $engine --path $task --script tests/integration/r4b_startup_state.gd --resolution 480x270 --windowed
```

New beach checks are `tests/integration/r4b_believability_checks.gd` (output folder
`R4B_BELIEVABILITY_OUT`); existing checks are `r4b_safety.gd` and
`r4b_coastal_checks.gd`. The sand-owner comparison excludes other StaticBodies
only when comparing the sand's own mesh/collision authority. Actual player
walking retains all real colliders, including the overlapping slate outcrop.

For image reproduction use `r4b_believability_preview.gd` with its output variable
`R4B_GROUNDED_OUT`. The evidence encoder/analysis is
`tools/qa/r4b_believability_evidence.py`; it intentionally refuses existing media
destinations. Stored raw data remains under `artifacts/believability/`.

Assets already committed are the authoritative admitted bytes. To reproduce
conditioning in a separate scratch checkout, populate `artifacts/believability/references/`
from the retained `art_source/weather_believability/*-source.mp3` and the six
admitted texture JPGs, and inspect `r4b_believability_assets.py` before running.
Do not overwrite accepted assets. Ogg container/encoder versions can change
encoded hashes even when conditioning is identical. Tool versions are in
`evidence/processing-tools.json`; SHA256s are in admitted provenance/build manifests.

## Source-only rollback

`source-forward.patch` contains only this candidate's source/shader changes and
the corresponding dither contract update. Reverse-check passed against the
producing source. It leaves admitted assets, evidence, root installation and
owner worktrees intact. Apply only to this isolated candidate, after checking
for subsequent edits. It intentionally invalidates the staged source verifier;
rebuild a separate identity if a reverted build is needed.

```powershell
git -C $task apply --reverse --check docs/reviews/r4-b-believability-20261017/source-forward.patch
git -C $task apply --reverse docs/reviews/r4-b-believability-20261017/source-forward.patch
```

The installed review has not changed, so installation rollback is unnecessary.
Its complete independent historical rollback remains at
`C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\artifacts\r4-b-grounded-weather-20261017\artifacts\grounded-20261017\rollback`,
with all 550 manifest entries reverified. No uncertain content was deleted.
