# Workflow paradigm reset — 2026-10-01

## Scope and source

Dedicated branch: `agent/workflow-paradigm-reset`.
Verified fork point: `8ff2b10497bc56b90a4d3307a9ee37ac0ec36e95` on
`agent/roadmap-baseline` (tree `89595d169f179d2f21bc2d65f307cba741ab91f2`).
The recorded fifth implementation is `0b738f2`; R1 remains human-review pending.
The user's reset request authorizes this orthogonal process/infrastructure change,
not another lighthouse redesign. Another Astra worker was reported active.

Inspected root instructions, recent commits, roadmap/status, master context, world
design/topology, player contracts, architecture/map, relevant lighthouse exports,
visual-loop/presentation harnesses and fifth evidence assembler. No scoped nested
AGENTS files were present under the modified docs/tools paths at the fork point.

## Findings and resolution

The roadmap already separates human judgment from numerical checks, but lacks a
concrete freeze/modify protocol and an early mandatory stop. An accepted artistic
bracket has been confused with a complete accepted implementation. The new workflow
retains all roadmap phases while making acceptance, scope and evidence explicit.

At the fork, ARCHITECTURE.md still describes fourth-candidate anchors/dimensions;
MASTER_CONTEXT.md and source describe the fifth. This is documented drift, not
permission to restore fourth-candidate code. Its owning worker should reconcile
runtime prose once stable; this branch deliberately does not touch that file.

The current visual loop reconstructs hard-coded distance/magnification variants,
uses fixed output directories, and does not export a complete source/clock recipe.
The existing evidence seal snapshots HEAD after captures, which does not by itself
prove capture-time identity. This is an evidence gap, not a claim those captures
are invalid. The migration in VISUAL_WORKFLOW.md addresses these points without
editing Astra's harness or making unsupported determinism claims.

## Changes

- AGENTS.md links the workflow/asset rules and enforces preserved properties,
  bounded controls, an early user stop and explicit model/location/chat handoffs.
- VISUAL_WORKFLOW.md supplies taxonomy, scope grammar/examples, per-phase gate
  integration, rollback rules, fixed-view seeds and a concrete runtime migration.
- visual_baselines/README.md defines v1 metadata, storage and approval conventions.
  No R1 baseline or screenshot is fabricated or accepted by this pass.
- visual_review.py builds initial or side-by-side embedded HTML from existing PNGs,
  rejects mismatched recipes/cameras/states and unauthorized declared property
  changes, and keeps visual decisions distinct from technical evidence.
- test_visual_review.py exercises synthetic positive/negative cases without Godot.
- ASSET_STRATEGY.md records optional source leads, licensing/import requirements,
  control-preserving wrappers and explicit no-purchase/no-admission disposition.

## Verification and limits

Executed in an isolated file snapshot: 36 Python unittest cases, all passing;
Python compilation; whitespace/diff inspection. Original AGENTS.md bytes were
checked against its remote Git blob before the additive edit. Tests include CLI
preview/compare/check, frozen shape/crown changes, lens/state/renderer mismatches,
missing/corrupt PNGs, duplicate JSON, unsafe image paths, nonfinite data, missing
user decisions, output overwrite refusal and non-mutating embedded HTML.

This is not a full repository clone: container Git transport lacked DNS; repository
reads/writes use the authorized GitHub connector. Full-project static validation,
Godot import/runtime, real screenshots, motion, route and performance tests were
not run. No runtime behavior or visual improvement is claimed. The offline checker
validates recorded declarations, not actual mesh identity or authentic approval.
No dependencies, runtime sources, shaders, scenes, assets or existing tests changed.
ROADMAP.md, roadmap_status.json, PROJECT_MAP.json and active R1 reports remain intact.

## Integration procedure

This branch is based on a clean remote commit, not the other agent's local worktree.
An unchanged remote HEAD does not establish that its worker has stopped. Unless
completion/quiescence is independently established, leave this branch pushed and
unmerged. Do not infer a safe integration merely from two equal HEAD observations.

After the owning worker is stable, use a separate clean worktree; never switch or
reset its working directory. Commands below are a low-risk integration procedure,
not a request for another authorization. Run them only in that stable condition.

```sh
git fetch origin
git worktree add -b agent/workflow-reset-integration ../Mysterium-Shore-workflow-integration origin/agent/roadmap-baseline
cd ../Mysterium-Shore-workflow-integration
git merge --no-ff --no-commit origin/agent/workflow-paradigm-reset
# Inspect status/diff. On a conflict, preserve both workers' instructions;
# resolve only this pass's seven files. Never choose an entire active tree wholesale.
python -m unittest discover -s tools/qa -p test_visual_review.py
python -m unittest discover -s tools/qa -p test_validate_project.py
python tools/qa/validate_project.py
git diff --cached --check
# Stop on any failed check; inspect the staged diff and confirm no runtime changes.
git commit -m "Integrate bounded visual workflow without lighthouse changes"
git push origin HEAD:agent/roadmap-baseline
```

The push is a normal non-forced fast-forward update. If rejected because the remote
advanced, fetch and reconcile in this integration worktree, rerun cheap checks, and
retry only after the worker is stable. Do not force-push. If unexpected broad conflicts
appear, `git merge --abort` in this clean integration worktree preserves the dedicated
branch. If already merged, inspect ancestry and do not make duplicate integration.
The final delivery records the actual pushed commit and last observed canonical HEAD.

Deferred: actual user baseline selection, capture-time export/clock wiring, preview
view filtering, a preserving per-object control preset, live asset A/B, and correction
of stale runtime prose. These are not prerequisites to accepting this process change;
they are explicit prerequisites to claiming deterministic runtime visual comparisons.
R1 remains open; no R2 authorization is issued.
