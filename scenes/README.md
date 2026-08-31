# Scenes

`main.tscn` is intentionally small. It attaches `res://src/core/main.gd`, which composes the environment, focused world builders, player, ambience, weather, chasm progression, postprocessing, and QA hooks at runtime.

Reusable authored scenes can be added here later. Procedural geometry and systems belong in `src/world/` and `src/systems/`, not in the entry scene.
