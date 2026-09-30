# Master Context

Mysterium Shore is a small Godot 4.7.1 coastal horror walk using GL Compatibility.
Read `AGENTS.md`, then this guide. For world design, placement or expansion also
read `docs/WORLD_DESIGN.md` and `docs/world_layout.json`. `README.md` has the full
directory map and run commands; this file tells you where to look for a particular change.

## Current direction

- Treat the existing road/shore, chasm/descent and impossible lighthouse as the
  durable identity of one finite island. Exact coordinates may evolve as the level
  matures. Add density through branches, loops, tunnels/mines, vertical spaces and
  limited nearshore/underwater exploration rather than new islands or disconnected
  worlds.
- Exploration, navigation, architecture, atmosphere and sound are primary. Do not
  add puzzle chains merely to manufacture progression.

- 480x270 nearest/integer presentation, cold moonlit rain and dense low sea fog.
  Keep nearby footing, the fence and shore access readable.
- Preserve the conifer clusters and the excavated chasm, including the continuous
  112-metre gallery and return route. Its deepest sump uses planar rock mapping.
- The lighthouse is deliberately impossible: 84 km tall, about 57 km offshore,
  with weathered off-white/red bands and a proportioned rigid lantern.
  The lower 38% stays straight; the upper body bows smoothly to 102 degrees.
  A 24-degree offset in the bend plane keeps the curve readable in projection.
  These are artistic world units. Ocean geometry does not extend to the tower.
- Warm-white normal beam; red during the watching approach. Long gradual fade.
- Walk through the guardrail opening near road z=28. Green signal at (-26,28);
  amber signal in the weathered Morrow motor launch at (-48,40). E takes a nearby
  signal while looking toward it. Space supplies faster surface swim strokes.
- Signals are session-local. Two are implemented; a future third and its payoff
  are intentionally undecided. There is no underwater exploration or boat driving.
- Water tension rises to a fixed gain cap over eight seconds and fades out quickly
  on exit. A 49-second SuperCollider performance combines pressure and belches.
  The established distant civil-defence siren remains. No Vital or Surge is used.
- Fog integrates moving three-dimensional banks through empty air and surfaces.
  Standard environment fog and the old chasm material haze are disabled. Footing
  stays readable; deep-shaft dust uses sparse particles and much lower extinction.
- The chamber widens below the unchanged mouth. Sixteen stair flights and level
  landings share welded collision support; guards protect both gallery edges.
  Rusted containment and a red tidal basin sit beside the 112-metre endpoint.
- Footsteps use four field-recorded variations per surface, with contact-based
  selection and chasm reverb. Retain CC-BY credits in THIRD_PARTY_NOTICES.md.
- A sewer/flowing drainage was an example of environmental coherence, not an
  approved feature in this pass.

## Targeted reading leads

| Change | Read first | Then, only if needed |
| --- | --- | --- |
| World design / placement / new branch | `docs/WORLD_DESIGN.md`, `docs/world_layout.json` | `docs/CONTRACTS.md`, owning runtime files |
| Startup, sky, QA camera | `src/core/main.gd` | `project.godot`, `scenes/main.tscn` |
| Pixelation/lens rain | `project.godot`, `shaders/post/postprocess.gdshader` | `src/systems/lens_rain.gd` |
| Lighthouse shape/light | `src/world/lighthouse_system.gd` | `shaders/environment/lighthouse_monolith.gdshader`, `shaders/effects/lighthouse_beam.gdshader` |
| Fog and rain impacts | `src/systems/weather_director.gd` | `shaders/effects/coastal_fog.gdshader`, `rain_strike.gdshader`, `rain_impact.gdshader` |
| Sea, moon reflection | `src/world/sea_state.gd`, `src/world/ocean_system.gd` | `shaders/environment/water.gdshader` |
| Motor launch | `src/world/motor_launch.gd` | `shaders/environment/boat.gdshader`, `tools/assets/generate_boat_texture.py` |
| Swimming and pickups | `src/player/player_controller.gd`, `src/systems/shore_exploration.gd` | `src/world/ocean_system.gd`, `src/world/maritime_relics.gd` |
| Terrain and road | `src/world/world_geometry.gd`, `src/world/terrain_builder.gd` | `shaders/environment/ps1_surface.gdshader`, `shore_ground.gdshader` |
| Forest, cars, lamps | `src/world/prop_field.gd` | `shaders/environment/foliage.gdshader`, `authored_prop.gdshader` |
| Chasm geometry/materials | `src/world/abyss_system.gd` | `src/world/descent_route.gd`, `shaders/environment/abyss_ground.gdshader` |
| Existing ambient audio | `src/audio/ambience_director.gd` | `assets/audio/README.md` |
| Authored sound/footsteps | `tools/assets/horror_sound_design.scd`, `src/audio/surface_footsteps.gd` | `tools/assets/prepare_horror_audio.py`, `tests/integration/horror_audio_test.gd` |
| Red basin and relics | `src/world/chasm_basin.gd`, `src/world/maritime_relics.gd` | `shaders/environment/red_tide.gdshader` |
| Shared approach state | `src/systems/chasm_progression.gd` | `src/world/shore_world.gd` |

## Connections to preserve

- Lighthouse CPU and shader curves must agree; CPU positions carry the beam.
- `sea_state.gd` wave coefficients and ocean physics clock also drive shader
  displacement, swimming and four-point boat flotation. Do not add a separate bob.
- Terrain height is shared by mesh construction, tree placement and chasm joins.
  Analytical background-rain clipping also contains its inland height expression.
- Nearby rain and splashes share a hit point and timestamp; deep galleries suppress
  rain and lens droplets. Low fog fades out below the galleries and above the sea.
- The sea is finite (under 2 km diagonal). A gentle offshore current keeps swimmers
  inside it; the launch lies well inside the unaffected exploration area.
- Vehicle lights are children in model coordinates; rotation/scale must be inherited.

## Verification and artifacts

`docs/CONTRACTS.md` defines the player-facing regression contract. Preserve useful
existing traversal/coherence tests, but do not add brittle exact-count assertions
unless the exact count is itself a design requirement.


Start with `python tools/qa/validate_project.py`; `tests/README.md` routes the tests.
Use `.tools/godot/Godot_v4.7.1-stable_win64_console.exe` with an **absolute**
`--log-file` under `artifacts/qa/` in restricted environments. `--fixed-fps 60`
accelerates deterministic controller tests; omit it for audio and performance.

- `swim_exploration_test.gd`: actual shore/swim/collect/return input, sound reset,
  duplicate prevention, camera water clearance, chasm exclusion and sea boundary.
- `scene_coherence_test.gd`: graphical captures plus paired rain, boat flotation,
  car attachment, bounded ocean, beam attachment and sheltered gallery checks.
- Existing collision, coastal walk, descent and atmosphere tests protect the route.
- `horror_visual_test.gd` captures fog, rear road, relics, both vehicle ends,
  synchronized lighthouse/storm, stairs, basin and shaft scale. Descent tests
  accept `-- --lane=1.1` / `-- --lane=-1.1` for both sides of the walkway.
- `horror_audio_test.gd` records 60 seconds of swimming across the sound loop,
  exit, chasm ambience, metal footsteps and distinct pickup resonances.
- `audio_mix_test.gd`: actual post-limiter siren/rain/water/pickup mix. Its WAV is
  for headphone review; sample peak alone does not establish subjective quality.
- `--performance-test`: 240 warmup frames, 1440 samples, 60 fps minimum/144 target.

Generated QA and session snapshots live in ignored `artifacts/qa/`. Never confuse
old captures with current validation. Windows certificate-store and restricted
shader-cache write warnings can occur; script/shader errors must be resolved.

Technique references: [Godot depth reconstruction](https://docs.godotengine.org/en/latest/tutorials/shaders/advanced_postprocessing.html)
and [GPU Gems wave superposition](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models).
