# Pre-Implementation Adversarial QA

Audit date: 2026-09-23  
Baseline reviewed: `main` at `fc0031fc6d0a0e0cba7b194ca928ad9f618681e9`  
Purpose: failure discovery and agent handoff. This is not an implementation plan.

## Scope and test status

The audit reviewed the repository tree/history, README/AGENTS/MASTER_CONTEXT/next handoff, project/export configuration, release and validation tooling, every runtime GDScript under `src/`, every current unit/integration test, the active rendering/audio paths and key shaders/import metadata, plus the current asset-authoring scripts.

Repository-state/static checks were performed against the GitHub HEAD above. No local checkout or bundled `.tools` runtime was available in the audit environment, and this repository has no GitHub Actions workflow, so Godot runtime tests, graphical captures, exported EXE execution and headphone acceptance were **not re-run in this audit**. Findings below therefore distinguish repository-reproduced/static facts from runtime hypotheses. A green historical test claim must not be treated as re-verification.

The user's separate note about newer simulated-chunk work in Bloc Fantome / Minecraft Generation is not treated as a Mysterium Shore defect. Do not import that concern here unless code is explicitly shared later.

Evidence labels:
- **REPO-REPRO**: directly confirmed from current repository state.
- **STATIC**: control flow/math proves the failure or a reachable failure path.
- **RUNTIME NEEDED**: credible failure hypothesis requiring Godot reproduction.
- **ARCH**: architecture/agent-workflow risk.
- **DOC**: stale or contradictory documentation/governance.
- **FUTURE**: improvement, not a current defect.

## P0 — resolve before substantial further implementation

### P0-1 — The documented first QA gate cannot pass on a clean clone
**Evidence: REPO-REPRO / STATIC.** `tools/qa/validate_project.py` requires both `artifacts/.gdignore` and `legacy/.gdignore`. Neither path exists at the reviewed HEAD, and both parent directories are ignored by `.gitignore`. Fetching both paths at HEAD returns missing. Therefore the validator fails in `validate_structure()` before its later checks on a clean clone.

Why it matters: README/MASTER_CONTEXT/tests instruct future agents to run this validator first. A guaranteed-red first gate teaches agents either to ignore the gate or to make unrelated local state just to satisfy it.

Smallest acceptance criterion: on a fresh clone at a known commit, `python tools/qa/validate_project.py` exits 0 without requiring pre-existing ignored directories. Then run it once more after deleting generated local artifacts.

Timing: **fix now, before the next feature/visual pass.**

## P1 — concrete bugs and high-value adversarial tests

### P1-1 — Calm/low rain is unreachable and the tests currently enforce the wrong behavior
**Evidence: STATIC.** `ShoreWeatherDirector.weather_profile()` defines rain down to 0.015, and `--capture-rain-low` sets a QA override of 0.14. `_apply_weather()` subsequently clamps the target to `[0.68, 0.98]`, so CALM, most BUILDING/CLEARING rain values, and the low-rain override are forced to at least 0.68. `time_sequence_test.gd` then fails if rain drops below 0.65, locking in the contradiction. `unit/test_atmosphere.gd` only checks the constructor's initial `_current_rain = 0.78`; it never configures the director or proves launch behavior.

Why it matters: the weather state machine, capture modes and test names advertise variation that cannot occur. This is exactly the kind of green-test false confidence this audit is meant to catch.

Smallest acceptance criterion: define the intended minimum-rain product rule, then assert representative clocks for CALM/BUILDING/SQUALL/CLEARING plus `--capture-rain-low`. The reported state and actual particle/audio intensity must agree.

Timing: **before the next atmosphere pass.**

### P1-2 — Lighthouse custom culling bounds exclude the lighthouse's own geometry
**Evidence: STATIC, renderer reproduction still required.** `lighthouse_system.gd` assigns every tower segment the same custom AABB: position `(-42000,-7000,-8000)`, size `(65000,68000,50000)`, so the box ends at `y=61000`. Straight authored tower geometry reaches roughly `0.95 * 84000 = 79800`. The base is centered near `x=-44000, z=36000` with maximum lower radius about 8160, so even its x/z extents fall outside the declared box. Godot uses `custom_aabb` for frustum culling.

Why it matters: crown/base segments can disappear depending on camera/frustum even though nodes, materials and saved PNG files all exist. Current visual tests do not inspect captured pixels, so this can pass.

Smallest acceptance criterion: compute an AABB that encloses sampled CPU/shader positions for watch influence 0..1 plus all segment radii, assert the bound numerically, and render the landmark from several near-road/off-axis cameras while checking a lighthouse ROI is non-background.

Timing: **before further lighthouse work.**

### P1-3 — Two independent abyss respawn paths can race
**Evidence: STATIC reachable path; graphical reproduction needed.** The abyss Area3D starts the main fade/reset around y=-276..-294, while `ShorePlayer` independently hard-teleports to spawn below y=-305. With gravity 20 m/s², a free fall reaching the area is moving on the order of 100 m/s and can cross from the top of the trigger to -305 in roughly 0.27 s, before the main fade reaches full black at 0.55 s. The controller can therefore snap to spawn mid-fade and then be teleported again by the main tween. `atmosphere_acceptance.gd` only checks eventual recovery, so both paths can fire and still pass.

Why it matters: visible pop/flicker, duplicated state transitions and future save/checkpoint hooks firing twice.

Smallest acceptance criterion: instrument a single fall and assert exactly one reset owner/event, no spawn-position jump before fade alpha reaches 1, and stable input/camera/audio after recovery.

Timing: **before adding more fall/checkpoint behavior.**

### P1-4 — Windows release can omit required third-party attribution
**Evidence: REPO-REPRO / STATIC.** `THIRD_PARTY_NOTICES.md` records CC-BY 3.0 footsteps that require attribution. The export preset uses `export_filter="all_resources"` with an empty `include_filter`. Godot's export rules do not include ordinary non-resource Markdown files unless included separately. `build_release.ps1` emits a single EXE and does not copy the notices beside it. The preset's `application/copyright` also says “CC0 / Public Domain assets” despite CC-BY audio and an OFL font.

Why it matters: a technically successful release can be distribution-incomplete.

Smallest acceptance criterion: inspect a built release and prove the notices/CC-BY attribution are present inside the package or distributed adjacent to the EXE; make release metadata accurate.

Timing: **before any public/shared release; may be deferred while purely local.**

### P1-5 — The executable/test baseline is not actually pinned
**Evidence: STATIC / ARCH.** The documented baseline is Godot 4.7.1, but `Launch_Mysterium_Shore.bat` falls back to any `godot.exe` on PATH and `build_release.ps1` accepts any supplied executable without checking `--version`. The project does not explicitly pin the 3D physics engine. Godot changed the default 3D engine in recent 4.x releases, so an older fallback can exercise different collision behavior.

Why it matters: “works on my machine” can mean a different renderer/physics/import baseline; generated `.godot` state can also differ.

Smallest acceptance criterion: launcher/release/test bootstrap rejects or clearly warns on a non-approved Godot version; record the active physics engine in a smoke log and test one clean import.

Timing: **before relying on cross-machine QA or release.**

### P1-6 — Several “visual” tests prove file creation, not visual correctness
**Evidence: STATIC.** `horror_visual_test.gd` succeeds if PNG saves succeed; it has no image/content oracle. `refinement_visual_test.gd`, `scene_coherence_test.gd`, `coastal_walk_test.gd` and graphical portions of acceptance tests similarly generate captures but do not compare or inspect them. Structural checks are useful, but the test descriptions overstate visual verification.

Why it matters: black frames, missing/cropped lighthouse geometry, bad fog composition, wrong framing or severe shader regressions can remain green.

Smallest acceptance criterion: keep human visual review, but add cheap objective guards: non-black/non-empty image, expected foreground variance, stable dimensions, and ROI presence for critical landmarks. Store a capture manifest so old artifacts cannot be mistaken for new ones.

Timing: **before trusting visual-test green status for a major art pass.**

### P1-7 — Audio acceptance can also be green while an intended cue is absent
**Evidence: STATIC test-gap.** `audio_mix_test.gd` verifies aggregate post-master peak/length plus water state; `horror_audio_test.gd` mostly verifies player state, loop duration and control values. It does not prove each required cue contributes energy at its scheduled interval, and an 84-second recording can exist while one intended stem is silent/missing.

Why it matters: a healthy rain bed can mask a missing siren, pickup, chasm layer or footstep bank in aggregate metrics.

Smallest acceptance criterion: measure bounded RMS/peak windows around required events and verify each expected bus/cue contributes above a conservative floor; retain headphone listening for subjective quality.

Timing: **before treating audio QA as release evidence.**

### P1-8 — Footsteps/head bob continue from input even when movement is blocked
**Evidence: STATIC.** `_update_head_bob()` uses input magnitude + `is_on_floor()`, not actual displacement/horizontal speed. Holding W against a guardrail, vehicle or pole can therefore advance bob and trigger footsteps while the character is stationary.

Why it matters: obvious first-person feedback desynchronization; existing traversal tests do not hold input against an obstacle.

Smallest acceptance criterion: hold forward into a solid blocker for 2–3 seconds and assert negligible displacement produces no new footstep event and no locomotion bob phase advance.

Timing: **before movement/audio polish.**

### P1-9 — Wagon asset failure has an unchecked null path
**Evidence: STATIC.** Sedan creation is partially guarded, but `_place_vehicles()` uses the wagon immediately through `_vehicle_surface(wagon)` and `wagon.add_child(...)` without confirming instantiation succeeded. A missing/corrupt/unexpectedly imported wagon can null-dereference during world build.

Why it matters: one asset import problem can prevent the entire game from starting; the resource-catalog unit test only covers valid happy-path assets.

Smallest acceptance criterion: inject a failed model lookup or temporary invalid path through a test seam and assert a clear controlled failure/skip rather than a null dereference.

Timing: **before asset churn/import changes.**

### P1-10 — Chasm progression is latitude (z), not actual approach distance
**Evidence: STATIC behavior; intent confirmation needed.** `chasm_progression.gd` computes influence solely from `player.global_position.z`. A player far offshore/inland at z>=139 receives full lighthouse/weather/audio/post effects even when not spatially near the road/chasm approach. Existing progression tests only sample z and the swim test remains around z≈40.

Why it matters: exploration added a second traversal space, but the progression abstraction still assumes a single corridor. Documentation calls it a “distance signal,” which is stronger than the implementation.

Smallest acceptance criterion: place the player at equal z values on-road and far offshore. Decide/document whether they should match. If not, derive influence from the intended route/proximity metric and add the adversarial swim case.

Timing: **resolve intent before expanding exploration/world size.**

### P1-11 — The descent gallery creates about 1,284 individual guard StaticBody3D nodes
**Evidence: ARCH / RUNTIME NEEDED.** `descent_route.gd` creates 642 route segments and two box-collider StaticBody3D children per segment, plus an end guard and additional trimesh collision/geometry. This is bounded, but unusually node/body-heavy for a static gallery.

Why it matters: CPU/physics/scenetree cost can dominate low-end Compatibility targets or long-session editor iteration. The performance hook is not automated and its 60-fps failure threshold does not prove the stated 144-Hz target.

Smallest acceptance criterion: record node/body counts and p50/p95 frame/physics time on target hardware at road, lip and deep gallery, with and without the route; only refactor if measured cost is material.

Timing: **test before the next geometry expansion; do not refactor speculatively.**

## P2 — cleanup, ambiguity and deferred risks

1. **Handoff was stale (DOC, mitigated by this audit).** At the baseline, `next.txt` listed light beam/fog/siren/rain/car alarm/street lamps as pending although those systems already exist. This audit preserves the old text but marks it historical and points future agents here.
2. **Dead foliage shader parameters (STATIC cleanup).** `prop_field.gd` sets `watch_scale` and `gothic_stretch`, but `foliage.gdshader` declares neither. Shader parameters are name-sensitive. The smoke test even checks that `gothic_stretch` is absent from shader code, so implementation and test disagree about the same concept.
3. **Resource-catalog telemetry is not a complete cache proof (ARCH/test).** Runtime code directly `load()`s several shaders, while the validator's “cache bypass” patterns do not prohibit generic `load()`. Catalog load counts therefore cannot represent all resource loads. Godot also caches resources internally, so do not confuse wrapper counts with engine-level loading.
4. **Historical code still looks executable/current (ARCH).** `src/audio/car_alarm.gd` is unreferenced procedural alarm code. `tools/release/package_executable_legacy.py` is explicitly legacy but remains executable under the release directory and writes root `mysteriumShore.exe/.pck` if invoked. README warns against it, but an autonomous agent can still choose the wrong tool.
5. **Offline generators no longer map cleanly to the active runtime (DOC/ARCH).** Some generators write historical/root audio or texture paths while the current runtime uses newer subdirectories/SuperCollider assets. Keep them clearly historical or make generated-output ownership explicit before asking agents to regenerate assets.
6. **Terrain-builder API contains dead design parameters (STATIC cleanup).** `_land_point()` ignores its base-height/amount/column/cliff-side inputs, so height arrays/arguments suggest control they no longer exert. This is a small Frankenstein seam that can mislead future procedural-terrain work.
7. **Documentation drift (DOC).** `assets/sky/README.md` still describes old radiance/fog values and standard environment fog, while current weather disables standard fog. `assets/models/README.md` claims eight nature batches while current spatial-cell batching intentionally allows many more. Correct when touching those docs; not an implementation blocker.
8. **No CI and unprotected single branch (ARCH/governance).** There are no workflows/status checks and `main` is unprotected. For a private solo repo this is not intrinsically wrong, but no green badge/check should be inferred and future agent commits can bypass all tests.
9. **Release exports all project resources (ARCH/bloat).** Unused/historical resources that remain under active resource directories can be packaged even if runtime never loads them. Measure release contents before cleaning; do not delete provenance assets blindly.
10. **CPU/shader world formulas are duplicated (ARCH).** Road/water/terrain equations live in GDScript and shaders. They currently largely match, but future changes can drift silently. Add equivalence checks only where a mismatch is user-visible; do not redesign solely for deduplication.
11. **Huge lighthouse coordinates deserve precision coverage (RUNTIME NEEDED).** The landmark operates tens of kilometres from the origin and writes world-space `POSITION` manually in shader code. After fixing culling bounds, inspect jitter/depth stability from the actual player cameras before deciding whether any large-world technique is necessary.
12. **Asset authoring is not clean-clone reproducible (ARCH).** `prepare_horror_audio.py` expects ignored `.tools` source material and generated stems. Runtime assets are present, so this is not a playability bug, but a new agent cannot fully regenerate every mastered asset from tracked files alone.
13. **One-shot builder assumptions are implicit (ARCH).** Multiple `build()` methods append nodes/route points without idempotence. Current composition calls them once, so this is not a runtime defect. Future reload/regeneration tools must either recreate nodes or explicitly clear state.
14. **Initial standard fog enable is redundant/fragile, not currently a bug (STATIC).** `main.gd` first enables Environment fog; `WeatherDirector.configure()` immediately disables it and owns extinction thereafter. Current ordering ends in the documented state, but future reordering could expose double fog.
15. **No project-wide LICENSE file is present (DOC/FUTURE).** Third-party licenses are documented, but the repository does not state an overall code/content license. Only resolve this if/when distribution or outside contribution requires it.

## Adversarial matrix for the next agent

Run in this order; stop on first prerequisite failure.

| Area | Adversarial case | Acceptance |
|---|---|---|
| Clean clone | Fresh checkout, no `artifacts/`, `legacy/`, `.godot/`, or `.tools/` | Static validator passes without hand-created sentinels |
| Import/parse | Exact approved Godot; clean `--import`; parse scripts/shaders | No parser/import/shader errors; log retained |
| Unit baseline | All unit scripts | Exit 0; no hidden ERROR lines |
| Smoke | Main scene, exact engine/physics backend | Grounded, required systems present, clean shutdown/log |
| Weather | Calm/build/squall/clear clocks + rain-low/rain-gust overrides | State, particles and reported rain agree; low mode is actually low |
| Lighthouse | watch=0/.5/1 from road, lip, far/off-axis cameras | Culling AABB contains all sampled geometry; tower/crown/beam visible in expected ROI |
| Fall recovery | Repeated rim falls, including low/high FPS | Exactly one reset sequence per fall; no pre-black teleport or stuck input/audio |
| Blocked movement | Hold W into car, pole, rail, gallery guard | No stationary footsteps/bob; no tunnelling |
| Route collision | Existing center and ±1.1 descent lanes, low FPS and fixed 60 | Down/up traversal without snag/fall |
| Resource failure | Missing/corrupt/wrong-type wagon or one audio asset via test seam | Controlled diagnostic/fallback, never null dereference |
| Progression geometry | Same z on road vs far offshore/inland | Behavior matches explicitly documented intent |
| Swim | Boundaries, shaft exclusion, long swim, exit/re-enter, duplicate pickup | No escape/false water; interaction state resets correctly |
| Long session | >=20 min, multiple weather/siren/audio loops | No bus/effect duplication, runaway node count, memory growth or stale state |
| Audio | Event-window RMS for rain/siren/alarm/pickups/chasm/steps + headphone pass | Each required cue is present; no clipping/loop break; subjective review retained |
| Visual | Fresh captures after deleting `artifacts/qa` | New manifest; correct size; non-black/variance guards; human review of named frames |
| Performance | Road, lip and deep gallery on target hardware | Report p50/p95 and physics/body counts; compare to stated 60/144 targets |
| Release | Clean Windows export using approved Godot/templates | EXE launches outside repo; correct resources; attribution accompanies build; no test/tool junk |
| Path/FS | Repo under path with spaces; read-only/failed QA output path | Launch/build errors are explicit; no silent partial artifact mistaken for success |
| Restart | Quit/relaunch after pickups/alarm/fall | Session-local state resets exactly as documented |

## Gate recommendation

Do **not** broadly refactor. First restore a runnable clean-clone QA gate (P0-1). Then reproduce/fix or explicitly disposition P1-1 through P1-11, with the weather/culling/fall/release-oracle issues first. P2 items should be touched opportunistically when their owning area is already being edited.

The existing test suite is relevant, especially traversal, collision, swim, flotation and structural smoke checks. It is **not sufficient evidence** for the risks above because there is no CI, the clean-clone static gate is currently broken, several visual/audio tests lack semantic oracles, and some tests encode the current rain contradiction.
