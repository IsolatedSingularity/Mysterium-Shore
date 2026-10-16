# Reproduction notes, not authorization for another repair

Runtime commit: `1f8fabf1230c6b7d511b2571ea7261ef17e6d2d1`.
Engine: root `.tools/godot/Godot_v4.7.1-stable_win64_console.exe`.
Worktree: root `artifacts/r4-b-atmosphere-20261016`.
Use a fresh output directory per run. Do not replace retained evidence.

The input harness uses production input and two passes through eight five-second
sections. `R4_PROFILE_OUT` names its output directory; `R4_PROFILE_CAP` defaults
to zero. It was launched with `--path <worktree> --script
res://tests/integration/r4b_input_profile.gd --log-file <new-log>`.
Installed-baseline measurement used `--main-pack <normal-root-EXE>` and the
absolute external harness path. The installed run predates extension to eight
sections and therefore contains four. No encoding ran during any timing probe.

For the cache-disabled diagnostic, the task had no override.cfg. A temporary
task-local `override.cfg` contained exactly:

```ini
[rendering]
shader_compiler/shader_cache/enabled=false
```

The same traversal was run once, then that exact temporary file was removed.
No driver or Godot cache directory was deleted. The normal baseline was not
repeated in this diagnostic condition. Do not describe it as a clean-driver-cache
experiment or a controlled attribution of every long stall to new code.

Native movie capture used `R4B_MEDIA_OUT=<fresh-dir>`, `--path <worktree>
--resolution 480x270 --fixed-fps 30 --write-movie <fresh-dir>/native.avi --script
res://tests/integration/r4b_review_motion.gd --log-file <fresh-dir>/runtime.log`.
Conservative adds `-- --atmosphere=conservative`. Chapter clock relocations,
camera targets, progression/daylight staging and normal-input sections are in the
harness and manifests. Both integrated recordings are 480x270, 30 fps, with stereo
48 kHz 16-bit PCM audio. MP4 review copies use libx264 CRF19 and AAC192k; FLAC
preserves the source PCM. Encoding used the already installed ffmpeg.

Focused checks are the unchanged water_response_test.gd, chasm_water_boundary_test.gd,
old_b_integrated_water.gd and hydra_duet_test.gd, plus new r4b_safety.gd. They ran
headless. Normal source Hydra verification used `-- --verify-hydra`; its mechanical
PASS is accompanied by the blocking warmup overlay error, not a clean smoke PASS.
The actual normal root BAT ran `-- --verify-hydra` and
`-- --verify-old-b-integrated`; both installed probes passed and exited.

`SHA256SUMS.json` covers the review packet's original bytes, excluding itself.
This directory disables Git newline translation to preserve those bytes. Raw
engine logs deliberately retain their whitespace and failure messages. Source
hashes in source-manifest.json describe tested local bytes; Git checkout newline
policy can alter textual byte hashes without changing the committed source.

Do not run r4b_startup_audit.py over an existing packet: it is the original
startup-only audit/authority transport. The summary/pack scripts describe the
creation workflow, not a command to overwrite accepted or retained evidence.
