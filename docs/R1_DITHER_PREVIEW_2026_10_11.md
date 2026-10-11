# R1 dithering preview, 2026-10-11

**R1 DITHERING CANDIDATE — AWAITING USER VISUAL REVIEW**

Codex / inherited model and effort / SAME CHAT for visual review.

## Admission and preserved scope

Branch: `codex/r1-lower-taper`, existing `Shore/Test` review worktree.
Starting local HEAD: `6cd7be2819d70d71cb41b259d3d5b328e9b539ab`.
Starting remote HEAD, independently queried:
`a8f221f0f6637284aa1985c40c12531452da5275`.
The exact reported linear history was present: `97faddf`, `14fb905`, `6cd7be2`.
Working tree was clean; every recorded heavy-taper source hash matched. The only
production change since a8f221f was the lighthouse profile. Its source, committed
images, manifest, focused checks and history were inspected. The user now accepts
that silhouette direction sufficiently to proceed; proportions are frozen at
`97faddff5647f350398aff870b5f3d4be9647a22`. This is a partial decision, not R1 PASS.

Normal fast-forward push of the heavy-taper history succeeded and remote HEAD
was verified as the starting local HEAD. [Admission](reviews/r1-dither/admission.json).
The subsequent preview implementation is `bbabb993f5f547e5fbfbe2b5fbf602eddf61e10e`;
final capture source is `8352c83a865b201d020098b3b4beed9ae7e4dab3` (clean source).
The evidence/handoff commit follows without production changes. Exact final
local/remote delivery HEADs are recorded after push in the local
`artifacts/qa/r1-dither/delivery.json` and the chat delivery response.

Canonical `agent/roadmap-baseline` remains
`94af7e8e3b499b414bb8db82c617b4536ec7fa9c`; its working status and recovery-file
contents match the admission snapshot. No merge, reset, force-push, evidence
deletion, new game folder, cache deletion or environment change occurred.
[Preservation checks](reviews/r1-dither/preservation.json).

## One proposed change

Perceptual preview covering C3/C4 presentation across coast, gallery, red chamber
and lighthouse acquisition. Only production edit:
`shaders/post/postprocess.gdshader`, Bayer threshold amplitude **0.42 to 0.46**.
The 4x4 arrangement, `47.0/1.2` tonal-step count, internal resolution options,
colors, gamma, contrast, brightness, vignette, rain/underwater effects, weather and
material shaders are unchanged. The runtime source outside that exact replacement
is identical to the admitted heavy-taper HEAD. No geometry, beam, light, motion,
sinking, flood, camera or audio changes.

The existing screen-texture method was retained after checking
[Godot 4.7 screen-reading documentation](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html).
No artistic strength correction was made; 0.46 is the only proposal.

## Checks actually run

- One bounded headless editor/import: exit 0 with **four** recurring
  `get_multiple_md5` file-hash errors, compared with seven in the prior report.
  Import is **not clean**. All source/output paths referenced by tracked import
  metadata exist. One regenerated bark-normal texture UID and line-ending churn
  were preserved under ignored evidence and restored. Root cause remains unknown.
- Capture harness initially failed parsing due to an inferred String type; fixed
  explicitly, then `--headless --check-only -s tests/integration/dither_preview.gd`
  passed. No production parser/resource defect was reproduced.
- Two finite graphical sessions, same 0.46 candidate. The first was rejected by
  pixel-repeat validation: initial gallery before differed by 9824 pixels and
  acquisition before by 6. Later after repeats were stable. That attempt remains
  intact under `artifacts/qa/r1-dither/`.
- The sole capture correction adds 30 renderer-settling frames after each frozen
  viewpoint. Fresh `candidate02` passes **four matched pairs and all eight exact
  pixel repeats**. Camera transforms/FOV/clipping, uniforms (including droplets),
  weather/ocean clocks, lighthouse poses, acquisition, ritual and flood state match.
  Both shaders compiled/rendered with no script, shader or resource errors.
- Actual Godot 4.7.1 `a13da4feb`, Compatibility/OpenGL3, Radeon 860M, Jolt;
  480x270 viewport, seed 711, 30 fixed-fps warmup frames, then frozen simulation
  and shader TIME. No owned Godot process remained. 360p and live temporal behavior
  were not separately tested; no exhaustive R1, performance, route or audio QA.
- Exact one-line production-diff check, evidence/source checks, canonical/recovery
  preservation, document links and `git diff --check` passed at handoff.

[Import/failure disposition](reviews/r1-dither/import-and-attempts.json),
[resource-path checks](reviews/r1-dither/resource-files.json),
[capture log](reviews/r1-dither/capture-log.txt),
[manifest](reviews/r1-dither/manifest.json),
[comparison checks](reviews/r1-dither/comparison-checks.json).

## Visual review

![Native-scale comparisons: 0.42 left, 0.46 right](reviews/r1-dither/comparison.png)

[Four identical 4x nearest-neighbor crops](reviews/r1-dither/detail.png).
Raw frames and repeats remain beside the sheets. No retouching, sharpening,
resizing of the native frames, exposure adjustment or camera compensation.

I inspected all four full pairs and crops. The increase is subtle at normal scale;
fog and shadow gradients show slightly more ordered texture in the crops. I do
not see an obvious distracting grid or broad tonal shift. The gallery is naturally
dark and the red-water view changes least perceptibly. This is a static visual
assessment, not proof against distraction while moving or human acceptance.
About 2.14-3.49% of pixels change, by at most 7/255 per channel; signed mean channel
changes remain below 0.024/255. Those measurements describe scope, not artistic quality.

The accepted broad taper and crown remain frozen. Beam attachment/appearance/aim
awaits clarification. Light, stationary-approach/motion and sound acceptance remain
open. No R1 PASS, R2, beam fix, sound or sinking-speed change is authorized here.
STOP for user visual review.

## Reproduce the bounded capture

From Test, using the existing engine and Pillow-equipped Python for assembly:

```powershell
New-Item -ItemType Directory -Force artifacts/qa/r1-dither
git show 6cd7be2:shaders/post/postprocess.gdshader | Set-Content -Encoding utf8 artifacts/qa/r1-dither/before.gdshader
.tools/godot/Godot.exe --path . --audio-driver Dummy --fixed-fps 60 -s tests/integration/dither_preview.gd -- --run=<fresh-name>
python tools/qa/dither_preview_evidence.py --run=<fresh-name>
```

The harness refuses an existing output directory. The before shader is checked
against the current shader for exactly the admitted amplitude replacement.
