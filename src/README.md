# Runtime source

The runtime is divided by responsibility so world iteration does not require editing a monolithic scene builder.

| Area | Responsibility |
| :--- | :--- |
| `core/main.gd` | Composition, environment, day/night state, presentation, QA hooks |
| `core/resource_catalog.gd` | One-load resource/mesh cache and scene instantiation |
| `player/player_controller.gd` | Movement, view, footsteps, proximity camera pressure |
| `audio/ambience_director.gd` | Audio buses and spatial/progressive ambience |
| `systems/weather_director.gd` | Independent rain, wind, fog, water, and overlay state |
| `systems/chasm_progression.gd` | Smoothed distance signal shared across all approach effects |
| `world/shore_world.gd` | Thin world composition root and public update surface |
| `world/world_geometry.gd` | Shared mesh/material/collider helpers |
| `world/terrain_builder.gd` | Road, coastal terrain, guardrails, collision |
| `world/ocean_system.gd` | Cutout ocean mesh and animated breakers |
| `world/prop_field.gd` | Cached assets, MultiMesh vegetation, cars, infrastructure |
| `world/abyss_system.gd` | Rift bed, water, spires, fissures, mist, fall trigger |
| `world/lighthouse_system.gd` | Colossal offshore landmark and beacon |

Dependencies flow from `main.gd` into focused systems. World builders do not reach into the player or audio implementations; the progression and weather directors distribute shared state.
