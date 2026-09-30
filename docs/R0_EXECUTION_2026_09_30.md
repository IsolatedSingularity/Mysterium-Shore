# R0 execution and verification, 2026-09-30

**PASS to next phase.** R0-B1 and R0-B2 are closed. `current_phase` remains R0;
R1 is authorized for a later coordination chat, with no R1 implementation here.

## Provenance and scope

Starting branch: `agent/roadmap-baseline`, clean at
`9c8c5f8db1271d048a1fcd605b213ab943929fc6`. Local and remote `main` matched the
protected runtime baseline `4f90f243607d10ecb6ddc440db85a9edf0fcb78d`.
The commit containing this report identifies the closing source tree; its SHA
is reported in the chat handoff rather than embedded self-referentially.

This is configuration/verification work, not procedural or authored-world
implementation. Coverage spans `south_approach`, `shore_threshold`,
`nearshore_exploration`, `coastal_spine`, `hill_branch`, `forest_witness`,
`chasm_rim`, `descent_gallery` and `red_chamber`, under contracts C0-C3.
No gameplay source, collision geometry, physics tuning, assets or existing
Godot acceptance thresholds changed. Future C4/C5/C7/C8 targets remain pending.

## Exact runtime and backend decision

Executable: `.tools/godot/Godot_v4.7.1-stable_win64_console.exe`.
`--version`: **4.7.1.stable.official.a13da4feb**.
Engine hash: `a13da4feb8d8aefc283c3763d33a2f170a18d541`.

SHA256:

- Console wrapper: `35dab11e04ece16a2b93035e65204f4a944a3e00b020d43e54409193379d5eef`.
- Engine executable: `323f9c4cc5db674e98815cdd8e69da007d5efc779abedc8c0e42883b7fdea12a`.

The [4.7 settings reference](https://docs.godotengine.org/en/4.7/classes/class_projectsettings.html#class-projectsettings-property-physics-3d-physics-engine)
distinguishes implicit `DEFAULT` (GodotPhysics3D) from the Jolt default for projects
created starting in 4.6. The [4.7 Jolt guide](https://docs.godotengine.org/en/4.7/tutorials/physics/using_jolt_physics.html)
specifies the explicit `Jolt Physics` selection. Both were checked in this pass.

Runtime `ProjectSettings.get_setting_with_override` returned `DEFAULT` before
the change. A new World3D's `PhysicsServer3D.space_get_direct_state(...).get_class()`
returned `GodotPhysicsDirectSpaceState3D`. After restarting with explicit Jolt,
these returned `Jolt Physics` and `JoltPhysicsDirectSpaceState3D`. The generic
server singleton class alone is insufficient. No override.cfg or external settings
override was active. Tick rate stayed 60, interpolation false, separate thread false.

Real graphical startup reported OpenGL 3.3, Compatibility, AMD Radeon(TM) 860M
Graphics, driver context `25.20.32.03.251128`. Headless runs do not prove rendering.

Jolt was admitted by the authorized controlled comparison, not by assuming the
previous backend was Jolt. All nine existing route cases passed unchanged:

| Case | Godot Physics | Explicit Jolt |
| --- | --- | --- |
| collision_sequence_test | 10 samples, end z=130.0 | Same |
| coastal_walk_test | 3317 floor frames, return passed | Same |
| descent_walk_test center | 18937 floor frames, both directions | 18918, both directions |
| descent lane=1.1 | 18400, both directions | 18381, both directions |
| descent lane=-1.1 | 18829, both directions | 18812, both directions |
| hill_route_test | Lookout, witness, return passed | Same |
| swim_exploration_test | 1833 swim frames; gap 0.34..0.89 m | 1831; same gap |
| red_sea_test | Ramp, float, fall, R reset passed | Same |
| ritual_journey_test default | Lift 23.4517 m; flood 24 m | Lift 23.5374 m; flood 24 m |

The small numerical differences do not violate the existing traversal, support,
clearance, lift or reset criteria. No material regression was observed in this scope.

## Fresh verification and reproduction

`git clone --no-hardlinks --branch agent/roadmap-baseline . artifacts/qa/r0-clean-clone`
created the complete baseline checkout without `.godot` or `.tools`. Static checks
ran before creating cache/output directories. Only the temporary physics setting
changed for A/B. A second cold clone, `artifacts/qa/r0-final-clone`, received the
candidate files and independently repeated static, import, units, smoke and routes.
Import rewrote line endings in tracked sidecars but produced no semantic sidecar diff.

Actual commands, with the bundled executable as `$godot`, clone path as `$clone`,
and absolute per-run evidence path as `$log`:

```powershell
python tools/qa/validate_project.py
python -m unittest discover -s tools/qa -p test_validate_project.py -v
git diff --check
& $godot --version
& $godot --help
& $godot --headless --path $clone --import --log-file $log
& $godot --headless --audio-driver Dummy --fixed-fps 60 --path $clone --log-file $log -s $test
& $godot --audio-driver Dummy --fixed-fps 60 --path $clone --log-file $log -s tests/integration/smoke_test.gd
python tools/release/package_executable_legacy.py
```

For `$test`, ran the nine integration cases above (append `-- --lane=1.1` or
`-- --lane=-1.1` for edge lanes), `tests/integration/smoke_test.gd`, and all four
requested units: `test_progression.gd`, `test_resource_catalog.gd`,
`test_horror_direction.gd`, `test_atmosphere.gd`. All exited 0 and emitted PASS
on both backends. The new `tests/unit/test_runtime_baseline.gd` also passes on Jolt.
Final cold-clone repetition: all 15 headless invocations pass, plus graphical smoke.

Static validation: **8/8**. Initial Python suite: **34 passed, 1 skipped**;
final suite: **40 passed, 1 skipped**. The skip is Windows symlink creation privilege.
Metadata checks cover map owners/references, roadmap gating and route adjacency;
they make no visual/artistic claim. Focused fixes reject commented/wrong-section
pins, duplicate assignments, conflicting feature overrides and implicit physics.
PASS can record the current completed phase without opening its successor.

Cold import/parser and Compatibility smoke had no script/shader errors. Initial
editor import could not create its user-data snapshot directory; redirecting
process `APPDATA` to `artifacts/qa/r0-execution/appdata` resolved that setup error
in the second cold import. Windows certificate-store access remains restricted;
the engine uses built-in certificates. Six OBJ ambient-material warnings are
nonblocking importer notices, not shader failures. A type-inference error in the
new identity test was fixed with an explicit bool before final verification.

Raw commands, logs, backend probes and journey samples remain ignored under
`artifacts/qa/r0-execution/` (`before-results.json`, `jolt-results.json`,
`final-results.json`, `final-import.txt`, `final-graphical-smoke.txt`). No generated
evidence, clones, caches or binaries belong in the closing commit.

The legacy grafting stub still exits **2**, prints **RETIRED**, and does no work.
No release packaging, full visual suite, performance suite, audio campaign,
subjective listening or ritual cancellation variants ran. Graphical smoke checks
renderer sanity, not human visual acceptance. Existing R1-R10 debt stays assigned
to those phases. No prerequisite is deferred, and no next-phase work began.
