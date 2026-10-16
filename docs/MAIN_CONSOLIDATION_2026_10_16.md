# Main consolidation, 2026-10-16

Status: PREPARED; root transition and remote push pending. This is deterministic runtime-preserving integration, not phase closure or artistic approval.

## Authority and runtime

`main` is the sole current integration authority: latest viable playable development, including explicit artistic holds. Merge parents are installed-equivalent `62b8e08a73742c7e4c6c0ff1046d95c30bea3875` and documentation authority `3f02d873349765ee52a95274f42d66498e314a04`. Live remote main initially `4f90f243607d10ecb6ddc440db85a9edf0fcb78d`, an ancestor 109 commits behind the runtime source.

The existing EXE is retained, not rebuilt or relabelled. Its original producing identity is `5936698516fd7645ba7adae09bcf3ec50ddc1805`, integrated over `ea8ce4dd687535701927480d1ae5bcb6312d231c`. Embedded runtime inventory SHA256: `dfb90ad656c1337aa8d16a146d2883ab4224ddeda997837ca4c36115be89af25`. EXE SHA256: `bc98581a52a0fe72221c3c63e0cf5f5c48d32b0d3eb3f02ea23349a0bf46dcb2`. Integration/documentation descendants do not produce a new binary. The original nominated exporting tree and receipts remain intact. `main_runtime_inventory.json` adds independent root-source verification to the normal launcher's original EXE/source checks.

All 305 runtime/assets and two configuration files match the nominated exporting tree: 166 exact and 141 newline-only. UTF-8 text line endings are normalized explicitly; binary resources are exact. Generated `build_identity.json` is preserved in the binary and original exporting tree, not fabricated in Git. The package was inspected through Godot: 502 resource entries and original embedded identity. No runtime, shader, scene, configuration or asset delta is admitted by the documentation merge.

## Preservation and checks

Local recovery: `artifacts/main-consolidation-20261016/recovery/`. Verified all-ref Git bundle, original index, separate staged (empty) and unstaged binary patches, original status, 67 existing/absent dirty and untracked paths, 18 worktree status/local-only-commit inventories, original EXE/receipt/nomination. Root began at `codex/aftermath-hydra-v6-duet@a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03`. Other worker worktrees remain untouched. Ownership checks found relevant chats idle and no Shore runtime/build process. No branch/worktree deletion, reset, cleanup or Horror Audio mutation.

Evidence: `artifacts/main-consolidation-20261016/`. Clean Godot 4.7.1 parser/import passed. Metadata tests: 44 run, one skipped, no failures. Full static validation is NOT PASS: inherited `lighthouse_system.gd` has 580 lines against a 520-line limit; unchanged runtime and threshold retained. Two additional inherited static failures remain: optional generated `build_identity.json` is absent from Git, and the validator expects the older `scenes/main.tscn` instead of the installed integrated entry scene. All three are baseline validator/runtime mismatches, not new merge changes; thresholds/configuration were not weakened or changed. `static-all.json` reports each independent check. The initial sandbox capture failed before rendering; the corrected invocation with normal engine access succeeded. No negative evidence deleted.

Actual root BAT baseline Hydra and integrated-chasm probes passed (17 collision meshes). Bounded ordinary controller input completed coast/swim/boat/red-water sections (5,180 frames), and staged input including descent completed (6,168 frames); sections start at declared teleports, not a full human-operated journey. Four required fixed views (coast, boat, entrance, basin) are pixel-identical between actual installed package and staged source; inspected side by side in `comparison.png`. Camera/state manifests match. This establishes preservation, not artistic acceptance or full performance certification. All 224 cleanup-protected file hashes and both historical archive hashes passed. The 8.74 GB cleanup is historical only.

## Remaining holds and references

- R4-A optical art remains HOLD; reported boat visibility and stair/wall flicker unresolved.
- R4-B `codex/r4-b-atmosphere-20261016@4b18999843cf1aef0eba1be479415f960f42e14f` is an excluded active candidate on TECHNICAL HOLD: repeatable stalls up to 608 ms and startup overlay attachment error. Puddles, drainage and wet-metal art/material work incomplete. No repair or admission here. Rejected `e989698` is excluded.
- Hydra FOUNDATION FROZEN, refinement deferred. Nihei architecture REJECTED. Architecture retry/elevator design waits until AFTER R6 and a fresh design review; a later approved elevator may replace playable stairs, whose source/dependencies and rollback history must remain preserved.
- R4 atmosphere; R5 ascent/organs/UI; R6 targeted audio; R7 renderer experiment. No R5 implementation and no new phase PASS.
- Historical authority: `agent/roadmap-baseline@9ff104303091cc69119d3c4fca4bb26f2d6fb4e6`; documentation parent above is historical after integration. Hydra, Nihei, old-B, R4-A repair and other task refs remain historical/candidate evidence, not competing canonical branches. Full local ref index retained with recovery; none deleted.

Rollback: retain the installed EXE unchanged. Recover original root on its preserved branch using the saved index, separate patches and exact `root-files` copies, with absence records and original `status.z`; do this only in an owned checkout. The bundle preserves all original refs/local-only history. Existing deployment rollback at `artifacts/recovery/pre-r4a-install-20261015` also remains untouched. Do not reset newer main or overwrite another worker to roll back.

Disposition: pending final root/remote convergence; artistic holds remain REVISE/DEFER as stated. Handoff: Codex, GPT-6 (configured effort not exposed), SAME CHAT for consolidation; subsequent implementation requires its own scoped authorization.
