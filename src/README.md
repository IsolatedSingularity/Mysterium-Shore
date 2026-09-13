# Runtime source

The runtime is divided by responsibility so world iteration does not require editing a monolithic scene builder.

| Area | Responsibility |
| :--- | :--- |
| `core/main.gd` | Composition, environment, opening and moonlit sky pulse, presentation, QA hooks |
| `core/resource_catalog.gd` | One-load resource/mesh cache and scene instantiation |
| `player/player_controller.gd` | Movement, view, footsteps, proximity camera pressure |
| `audio/ambience_director.gd` | Rain/surf field recordings, distant siren, spatial mixing and limiting |
| `audio/surface_footsteps.gd` | Contact-based field recording banks with repeat avoidance |
| `systems/weather_director.gd` | Persistent rain, gusts, fog, water and surface impacts |
| `systems/shore_exploration.gd` | Signal interaction/HUD, pickup chime and bounded water tension |
| `systems/lens_rain.gd` | Independent screen droplets, gravity and lifetimes |
| `systems/chasm_progression.gd` | Smoothed distance signal shared across all approach effects |
| `world/shore_world.gd` | Thin world composition root and public update surface |
| `world/world_geometry.gd` | Shared mesh/material/collider helpers |
| `world/terrain_builder.gd` | Sealed coastal terrain, slate outcrops, shore access, road and collision |
| `world/ocean_system.gd` | Bounded ocean, shared sea clock, signal objects and moon reflection |
| `world/sea_state.gd` | Wave parameters and CPU water-height sampling |
| `world/motor_launch.gd` | Shaped, textured outboard launch with shared-wave flotation |
| `world/prop_field.gd` | Cached assets, MultiMesh vegetation, cars, infrastructure |
| `world/abyss_system.gd` | Excavated shaft, continuous headland joins and fall recovery |
| `world/descent_route.gd` | Sixteen stair flights, welded collision support, rusted collars, cables, rails and lamps |
| `world/chasm_basin.gd` | Contained red tidal basin and guarded observation pier at the deep landing |
| `world/maritime_relics.gd` | Corroded anchor and broken Fresnel lens collectible geometry |
| `world/lighthouse_system.gd` | Colossal offshore landmark and beacon |

Dependencies flow from `main.gd` into focused systems. World builders do not reach into the player or audio implementations; the progression and weather directors distribute shared state.
