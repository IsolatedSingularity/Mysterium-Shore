# Runtime source

Use [PROJECT_MAP.json](../PROJECT_MAP.json) for owners and their checks, and
[ARCHITECTURE.md](../docs/ARCHITECTURE.md) for runtime boundaries. The map is an
index, not another runtime configuration; the roadmap/status gate governs changes.

`core/main.gd` composes the experience and coordinates recovery/debug return.
`world/shore_world.gd` composes terrain, ocean, props, chasm and lighthouse.
`core/experience.gd` holds a subset of shared authored constants, not all tuning.
The focused builders/directors remain authoritative for their other values.

The runtime is modular, but not a strict one-way dependency graph: witness logic
reads player/camera state, and basin/encounter nodes own local emitters. Ritual
progression has one director; reset helpers are idempotent and may be reached more
than once by the main coordinator. `ambience_director.gd` owns bus-gain arbitration;
`context_score.gd` owns stereo score scheduling and bookmarks. No production
SAF/HRTF backend has been admitted here.

Current lighthouse code is a single arc plus finale translation, not the R1
articulated actor. Current basin water is a square plane, not the R2 volume.
Current descent already has continuous support collision under visible stairs.
`chasm_progression.gd` uses z-based approach plus a local shaft-depth boost.
Preserve those behaviors until the relevant roadmap phase changes them.

Source/media retained for provenance is not automatically an active runtime owner
or a regeneration instruction. See the dated R0 review before choosing old asset
generators; use the official Godot release exporter, not the retired grafting tool.
