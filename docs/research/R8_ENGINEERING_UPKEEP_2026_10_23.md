# R8 engineering upkeep: less scaffolding, stronger game

**23 October 2026 | Research and roadmap specification only.** R8 follows the R7 Compatibility/Forward+ decision and precedes the combined R9 creature work. The user's planned hiatus remains after R6. This document does not open R8, authorize deletion, deploy an executable, change a renderer, refactor runtime, or cancel a QA contract.

**Goal:** Make the same accepted Mysterium Shore easier to understand, change, test, recover, and distribute. The end product should be a smaller *maintenance surface*, not necessarily fewer lines, fewer tests, a shorter Git history, or more abstractions. The user's metaphor is sculpting: remove spent scaffolding without removing the statue or its provenance.

## 1. Evidence that should drive the work

Browser inspected remote `main@941703f7bee4075e1a87e4822162bc35ccc9bccb` on 23 October, not Codex's current local checkout. Relevant source and contracts:

- `src/core/main.gd` is 519 lines on this remote commit. It is still responsible for composition, weather/daylight updates, camera presentation, capture/QA CLI, smoke handling, cleanup and performance measurement. `src/world/shore_world.gd` is already an 86-line composition module: do not undo that existing separation or reflexively make a new framework.
- `tools/qa/validate_project.py` enforces a blanket 520-line upper bound on GDScript modules, plus resource, metadata and runtime-architecture checks. Dated later R4-B evidence reports a 548-line `main.gd` in its producing source and a static validation failure. This *does not mean* the earlier remote main contains 548 lines. Re-evaluate the currently selected R8 source before repairing a validator failure.
- `src/core/resource_catalog.gd` already caches loaded resources/meshes. `src/audio/ambience_director.gd` owns environmental audio and buses. `src/world/ocean_system.gd`, `src/world/shore_world.gd` and the ritual/progression owners have existing one-owner state boundaries. More singleton managers would not automatically improve these.
- `PROJECT_MAP.json` explicitly enumerates system owners and their test paths. `tools/qa/test_validate_project.py` tests schema/phase checks. Neither inventory is disposable as 'agent boilerplate' before equivalent checks are established. Several dated documentation fields still describe the older R3/R4 gate; distinguish historical truth from current scoped sampling.
- `.gitignore` excludes `.godot/`, generated `artifacts/`, build/dist directories and temporary imports. At least some authored review evidence lives under *tracked* `docs/reviews/` and accepted baselines under `docs/visual_baselines/`. Exclusion from the release and deletion from history are three different questions.
- `export_presets.cfg` presently exports resources, includes `build_identity.json` and an old-B fixture JSON, and excludes tests/docs/tools/artifacts. Inspect dynamic resource consumers and exact export inventories before modifying those filters.
- Dated R4/R5 reports document severe startup/cache-disabled stalls, fragile launcher/EXE identity, inconsistent script-size checks, retained art debt, and historical local recovery bundles. These are candidate inspection targets, **not fresh reproduction**.

[Source map](../../PROJECT_MAP.json) · [Runtime architecture](../ARCHITECTURE.md) · [Contracts](../CONTRACTS.md) · [R5-A installed audit](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/dccfbda0ace0202c4fa62d1af63eeb31cd7f7aca/docs/reviews/r5a-installed-reconciliation-20261017/README.md) · [R4-B review](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/940e745df781c57dcda8ae7674837a230cf96981/docs/reviews/r4-b-rain-response-20261017/REPORT.md) · [R12 release research](deep-roadmap-20261015/R12_RELEASE.md).

## 2. Why a bulk rewrite or test purge would fail

Godot's [4.7 scene-organization guidance](https://docs.godotengine.org/en/4.7/tutorials/best_practices/scene_organization.html) recommends independent, loosely coupled scenes and parent-mediated configuration. Its [project-organization guidance](https://docs.godotengine.org/en/4.7/tutorials/best_practices/project_organization.html) explicitly relates source layout to scene/dependency ownership, and notes that `.gdignore` suppresses resource imports, including subsequent `load()`/`preload()` access. Thus a neat directory tree that breaks an actual `res://` path is worse architecture.

Martin Fowler's [Branch by Abstraction](https://martinfowler.com/bliki/BranchByAbstraction.html) favors gradual, reversible replacement while the application remains usable. [Refactoring](https://martinfowler.com/books/refactoring.html) is behavior preservation by small verified steps, not permission for code motion plus gameplay redesign in the same diff.

The [Google Testing Blog's test-hourglass analysis](https://testing.googleblog.com/2020/11/fixing-test-hourglass.html) explains why large end-to-end suites can be expensive and brittle while too few component-level integration checks leave coupling untested. The [testing pyramid discussion](https://testing.googleblog.com/2015/04/just-say-no-to-more-end-to-end-tests.html) describes a practical shape, not a quota to force onto a small artistic Godot game. Keep a tiny set of strong player-journey checks, owner-level focused tests and a real renderer/audio review for perceptual changes. Raw test count is not the objective.

**Specific project consequence:** avoid a 'rename 100 folders, rewrite main, delete half the tests' diff. First prove that a concrete bottleneck or duplication exists; replace or remove one ownership slice at a time and demonstrate equivalent or better protection.

## 3. R8-A: evidence inventory and safe maintenance plan

**This half starts read-only.** Codex alone has access to the local Windows worktrees, installed source, original bat/exe and ignored artifacts. Browser GitHub evidence cannot infer them. Codex records, without modifying:

1. Git roots/branches/HEADs, remote ancestry, `git status --porcelain=v2`, `git worktree list --porcelain`, stashes, unpushed commits, local-only files and locked/missing worktrees. For missing linked worktrees, inspect first and consider `git worktree repair`; `git worktree prune -n` is a dry-run, not permission to prune. See [Git worktree documentation](https://git-scm.com/docs/git-worktree.html). Capture owner IDs and exact recovery/rollback locations.
2. Logical disk use by owner and purpose, not only folder size: reachable Git objects, caches and imports, exported builds, audio raw sources, accepted/rejected renderer evidence, archives, worktrees, logs, independently needed source assets and user-owned material. Account for deduplication, hard links and copies; a second worktree is not necessarily a second full Git object store.
3. Current installed EXE/PCK/BAT/verifier identity compared with nominated source and tracked resources, Godot version/templates and output inventory. Keep installed, local worktree, pushed branch and canonical remote separate.
4. Runtime owner graph: each module's responsibilities and callers, runtime string path loads, scenes/UIDs, scripts/scene size, resource caching/memory lifetime, signal connection/disconnection, draw calls and audio voices; flag specific duplicate work or coupling, not imagined debt.
5. QA catalogue: each `tests/`, `tools/qa/`, image-golden, profiler, synthetic fixture and historical review, with purpose, owner, costs, last known source, acceptance scope, freshness, overlaps, flakiness, dependency and failure history. Identify failed/stale tests enforcing rejected appearance separately from regression guards protecting accepted behavior.

Use reproducible inventories and a short prioritized risk/benefit table. Do not recursively relabel every file, install an audit framework or generate gigabytes of new reports to audit gigabytes of old ones. Keep the original baselines and negative evidence.

**High-priority examples to investigate (not preapproved fixes):** the arbitrary 520-line validator threshold versus changing `main.gd`; obsolete scene/packaging assumptions recorded in the 16 October consolidation; dormant duplicate capture modes and per-candidate QA harnesses; export filters and dynamic paths; cache/stall costs in cold and warmed modes; production versus diagnostic audio players; multiple historic documents asserting superseded current status; underused generated media and duplicate acquisition archives.

## 4. Rationalize QA without deleting safety

Classify each check:

| Class | Treatment | Evidence requirement |
| --- | --- | --- |
| Contract-critical | Keep or replace with stronger, focused equivalent | Ordinary movement and safe descent/ascent/return; three pickups, ritual/flood/reset/cancel; water owner clocks; accepted lighthouse/Hydra and settings; launcher/export identity |
| Good focused check | Prefer as fast default | Owner/state boundaries, import/parser, shared wave/depth, interaction selection, signal/audio lifecycle, essential resource references |
| Duplicative expensive check | Merge, scope or move to gated suite | Same invariant tested repeatedly in several full scene walks; retained coverage map and baseline timing |
| Historically informative renderer/audio packet | Preserve immutable evidence, not necessarily rerun | User-approved reference images/motion/audio, rejected trials and reproduction/hash provenance |
| Stale assertion | Update to accepted contract or retire with explanation | Previously rejected FOV/geometry/timing, superseded source or invalid assumption; independent user judgment, not agent preference |
| Unowned generated scratch | Deletion candidate only after approval | Exact path, class, size, content hash, references, reproducibility and verified absence of protected/user work |

Target simple QA entry points: **FAST** (static/schema/parser), **FOCUSED** (affected owner + one real-game proof), **JOURNEY** (selected route, input, water and reset), **RELEASE** (clean export, original BAT/EXE identity, dependency/notice audit, performance). The selection is driven by changed components and accepted contracts, not by numbers of assertions. On an artistic candidate stop at FAST + relevant FOCUSED + actual preview; do not trigger unrelated exhaustive temporal sweeps before the user's judgment.

When retiring a check, provide old-check ID, reason, preserved invariant, replacement check or archived evidence, cost saved and a before/after proof that a representative injected fault is still caught where practical. Do not delete the only check of water/perimeter or fall support simply because it is long. False positives arising from rejected art must be repaired, not made green by raising tolerances in secret.

## 5. R8-B: bounded refactor, storage and output hygiene

**Architecture:** Start with the highest concrete pain point from R8-A, typically composition/QA boundaries around `src/core/main.gd`, *if* the latest source confirms it. Separate QA command/capture orchestration from ordinary gameplay initialization through a small interface or service; keep the source of player/world lifecycle and lighting/water state unchanged. Preserve ordering of `_ready`, rendering pre-draw synchronization, reset teardown, input/focus and serialized resources. Remove dead routes only after call-site/runtime proof. Keep `shore_world.gd` and existing world/system owners, rather than a generic event bus or project-wide singleton rewrite.

**Resource/audio/performance:** Profile before changing cache behavior. Audit duplicate `AudioStreamPlayer` creation, stale `AudioEffect` buses/tails, listener/source reuse, native/memory allocation, resource retention/import invalidation, material duplicates, scene/tree rebuilds, first-use shader stalls and overdraw. Benchmark on the actual Radeon 860M in representative coast, hillside, deep chasm, red surface, lighthouse/Hydra and aftermath views, including cold/first-use and warmed walking. Distinguish startup/warmup hiding a stall from a real fix; preserve 60 fps minimum and 144 fps stretch. Use Godot [profiling guidance](https://docs.godotengine.org/en/4.7/tutorials/scripting/debug/the_profiler.html) and more detailed [4.7 C++ profiling guidance](https://docs.godotengine.org/en/4.7/engine_details/development/profiling/index.html) when native costs exceed the built-in profiler's visibility.

**File structure:** Prefer a few scene/feature-ownership adjustments over a universal migration. Retain original resource paths/UIDs and update *all* declared and dynamic references if relocation is actually justified. Run clean import and export checks; on Windows test casing and spaces. Confirm `.gdignore` will not hide loadable assets. Keep provenance notices for material/audio derivatives and do not declare assets unused from filenames alone.

**Storage:** Keep production source/assets, owner worktrees, local-only commits, raw Horror-Audio sources, user files, rollback archives, approved art and rejected evidence. Generated logs and recreated caches are candidates only after inventories and exact rollback. Avoid whole-repository Git history surgery, force-push, retroactive rewriting of immutable source identities and blanket `git gc --prune=now`; Git [warns about concurrent pruning](https://git-scm.com/docs/git-gc). Prefer a narrow manifest of deletions/moves and explicit authorization per consequential class. If release-packet size is the problem, fix export filters after examining the actual packaged bytes rather than deleting source media.

**Documentation:** Consolidate only competing *current* pointers. Keep dated decisions and rejected visual packets intact. Align `AGENTS.md`, `PROJECT_MAP.json`, `docs/ROADMAP.md`, status JSON, authoritative owner docs and testing entry points without adding duplicate agent guides. Preserve historical revision context. The current future-phase order is R8 upkeep, R9 unified creature; R10-R12 do not change.

## 6. Measurable outcomes and rollback

R8-A output: one protected inventory, dependency/QA matrix, ranked remediation list, exact baseline timings/sizes and an approval gate for irreversible actions. If the inventory is unavailable, HOLD. No file deletion by inference.

R8-B output: one coherent, high-return set of behavior-preserving changes, with scoped commits, reverse mapping/rollback packets and evidence of measurable simplification (e.g. fewer duplicated/expensive QA routes, reduced retained cache stalls, fewer central responsibilities or smaller source/export footprint). Any claim must compare the same scope, input and hardware before/after. Smaller LOC alone does not pass.

Minimum validation: JSON/schema/static invariants, parser/import; selected integration and ordinary player actions; fixed native-renderer frames plus short motion and sound reference where touched; resource/UV/material and audio routing only for affected owners; cold/warm performance where touched; original BAT source/EXE verifier and installed smoke after authorized promotion. A clean clone/isolated export is needed for changes to resource paths or packaging. Then authorize broader journey/release regression only after reviewed outcomes.

**PRESERVE:** all accepted artwork/animation/sound, spatial and movement semantics, R1/R2/R3 scoped approvals, current R4/R5/R6 good foundations, world topology, target resolution/pixel language, asset rights, user data and launcher behavior.

**FORBID:** creative redesign disguised as cleanup, deletion of uninspected data, changing tests to fit a bad candidate, unapproved worktree/branch disposal, renderer/physics migration, wholesale architecture rewrite, destructive Git maintenance, installing over another owner's work.

**STOP:** after the first accepted bounded structural improvement and one correction, or on any irreducible ownership/preservation conflict. The user must separately approve destructive actions and review the resulting actual game. R8 status remains future-only until explicitly authorized after R7.

## 7. Source quality and limitations

The Godot 4.7 documentation governs scene/filesystem/export/profiling behavior; Fowler's incremental refactoring and Google's QA architecture inform method, not project-specific performance claims; Git's official manual governs safe worktree/pruning constraints. Code observations above are pinned to remote `main` as inspected, and dated review reports retain their original producing identities. No local Windows filesystem, untracked archive, Godot runtime, actual build output or fresh test was examined during this browser research. R8-A is responsible for refreshing and challenging these hypotheses against the selected later code and installed EXE.

Supporting external primary references: [Godot 4.7 project organization](https://docs.godotengine.org/en/4.7/tutorials/best_practices/project_organization.html), [scene organization](https://docs.godotengine.org/en/4.7/tutorials/best_practices/scene_organization.html), [exporting projects](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html), [Fowler: Branch by Abstraction](https://martinfowler.com/bliki/BranchByAbstraction.html), [Google: Fixing a Test Hourglass](https://testing.googleblog.com/2020/11/fixing-test-hourglass.html), [Git worktree](https://git-scm.com/docs/git-worktree.html), [Git gc](https://git-scm.com/docs/git-gc).
