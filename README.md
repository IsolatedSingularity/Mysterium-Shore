# Mysterium Shore

*Mysterium Shore* is a first-person coastal horror environment built in Godot 4.7. Crisp low-resolution rendering, a cold blue palette and restrained amber warning lights tie together the coastal route, weather, excavated abyss and impossible offshore lighthouse.

A short coastal walk opens in pale rain and darkens into a moonlit storm over nine seconds. A submerged signal draws the player onto the shore; the road leads to an excavated shaft with a 112-metre maintenance-gallery descent and a continuous route back up. Rain, surf and intermittent distorted civil-defence warnings carry the soundscape. Dense conifer stands remain still apart from wind, while an impossible lighthouse bows its beacon chamber toward the observer.

Start with [Master Context](MASTER_CONTEXT.md) for targeted file-reading leads and [AGENTS.md](AGENTS.md) for the working agreement. World topology and placement intent live in [World Design](docs/WORLD_DESIGN.md) and `docs/world_layout.json`; regression philosophy lives in [Contracts](docs/CONTRACTS.md).

## Controls

| Input | Action |
| :--- | :--- |
| `W` / `A` / `S` / `D` | Move |
| Mouse | Look |
| `Shift` | Sprint |
| `Space` (hold) | Swim faster at the surface |
| `E` | Take the nearby signal you are looking toward |
| `T` | Advance the opening / sky pulse |
| `F11` | Toggle fullscreen |
| `Escape` | Release the cursor |
| Mouse click | Recapture the cursor |

## Design and runtime

- Godot 4.7.1, GL Compatibility renderer, 480×270 internal rendering with nearest integer scaling: 4× at 1080p. Displays that do not fit a whole scale, including 720p, may be letterboxed.
- Tonal quantization with 20% wider steps and restrained stationary ordered dithering, without larger pixels or vertex wobble, layered stone edges, wet beach gravel and a bounded sky pulse. Local lamps and warning lights provide navigation through the darker fog.
- One short coastal route. Headlands, ravines, tree placement and collision share the same terrain height model.
- A 310-metre excavated shaft widens below its unchanged mouth, with rusted reinforcement, hanging cables, sparse drifting mineral dust and sixteen stair flights/landings descending 112 metres. A red tidal basin and observation pier sit beside the endpoint. Welded collision support and guards protect the route. Terrain joins share the existing coastline vertices; the ocean continues offshore but is excluded from the shaft.
- An 84 km lighthouse stands roughly 57 km offshore. Its lower body remains straight and its upper body curves continuously to a 102-degree bow, with a thicker tower, weathered off-white/red paint and proportioned rigid lantern. A long warm-white beam turns red during the approach and fades along its length. Rendered metres are an artistic scale, not a physical simulation; the sea mesh stays local.
- Seeded conifer clusters use varied crown sizes and ground-slope exclusions. Spatial MultiMesh batches let the renderer cull trees outside each shadow/frustum region. The camera pressure narrows the field of view from 69 to 55 degrees.
- Immediate rain with 18-second gust variation drives world-space drops and 96 shared nearby strike/splash slots. Each nearby streak lands at its paired collision-tested splash position and time. Moving three-dimensional fog banks integrate extinction through air and surfaces, retain nearby footing and thin above the coast; the old material haze and standard environment fog are disabled. Deep galleries suppress rain and lens droplets.
- Four shared wave components drive the bounded sea, surface swimming and the Morrow motor launch's height/pitch/roll. Broken wash, crest flecks and a silver moon reflection replace large repeating foam patches. Collect the green corroded anchor near shore and the amber Fresnel-lens fragment in the weathered outboard launch with E. Signals last for the current session; a third signal and its eventual payoff are future work. Sixteen independently spawned lens droplets refract the screen.
- Field recordings of rain, wind and surf form the coastal ambience. A public-domain civil-defence recording begins seven seconds in and recurs at intervals of roughly 35–53 seconds. Saturation, uneven pitch, a 1.85 kHz low-pass filter and reverb turn it into a harsher distant warning. One car sounds an eight-second alarm on approach and rearms only after leaving. A 49-second SuperCollider performance combines persistent water pressure and irregular deep belches; gain grows over eight seconds, stays capped and fades out on exit. Lighthouse attention introduces a related bass cue and moving storm clouds. Descending introduces bowed-metal ambience and stronger wind. Recorded footsteps vary by surface, and anchor/lens pickups have separate metallic/glassy resonances. QA records the post-limiter mix.
- Cached resources, spatial vegetation batches, shared infrastructure geometry and three low-poly CC0 vehicles remain. Indicators have visible blinking lenses at both ends. Tests and captures drain the audio thread before shutdown.
- The performance hook measures wall-clock frame intervals after 240 warmup frames over 1,440 samples. It reports whether the 95th percentile meets 144 fps and fails above the 60 fps minimum. Measurements describe the tested hardware and view, not a guarantee on every machine.

## Repository layout

```text
assets/                 Runtime-only audio, fonts, models, sky, and textures
scenes/                 Small authored entry scenes
shaders/
  effects/              Fog, rain, and lighthouse volumes
  environment/          Terrain, foliage, water, and shore materials
  post/                 Full-screen presentation treatment
src/
  audio/                Ambience and bus director
  core/                 Composition root and resource catalog
  player/               First-person controller
  systems/              Weather and chasm-progression directors
  world/                Focused terrain, ocean, prop, abyss, and lighthouse builders
tests/
  unit/                 Deterministic progression and cache checks
  integration/          Full scene/physics/runtime smoke test
tools/
  assets/               Offline asset generators
  qa/                   Static project and world-contract validation
  release/              Official Godot export path
artifacts/               Ignored QA frames and release outputs
legacy/                  Ignored historical prototype and replaced generated assets
```

Godot ignores offline tools, generated artifacts, and legacy material during runtime imports; the export preset also excludes tests. Generated editor/cache data, QA output, and releases are excluded from Git.

## Run and test

For the normal play path, double-click `Launch_Mysterium_Shore.bat`. It uses the bundled GUI Godot 4.7.1 build and does not use the console wrapper. You can also open `project.godot` in Godot 4.7.1 or use a matching command-line build:

```powershell
godot.exe --path .

python tools\qa\validate_project.py
godot.exe --headless --log-file .godot\test_progression.log --path . -s tests\unit\test_progression.gd
godot.exe --headless --log-file .godot\test_resource_catalog.log --path . -s tests\unit\test_resource_catalog.gd
godot.exe --headless --log-file .godot\test_horror_direction.log --path . -s tests\unit\test_horror_direction.gd
godot.exe --headless --log-file .godot\test_atmosphere.log --path . -s tests\unit\test_atmosphere.gd
godot.exe --headless --log-file .godot\test_smoke.log --path . -s tests\integration\smoke_test.gd
godot.exe --headless --audio-driver Dummy --log-file .godot\test_time_sequence.log --path . -s tests\integration\time_sequence_test.gd
godot.exe --headless --audio-driver Dummy --log-file .godot\test_collision_sequence.log --path . -s tests\integration\collision_sequence_test.gd
```

Graphical QA hooks are routed after `--`:

```powershell
godot.exe --path . --fullscreen --resolution 1920x1080 -- --performance-test
godot.exe --path . -- --capture=artifacts/qa/route.png
godot.exe --path . -- --capture=artifacts/qa/abyss.png --capture-abyss-lip
godot.exe --path . -- --capture=artifacts/qa/boat.png --capture-boat --capture-night

godot.exe --path . -- --capture=artifacts/qa/sump.png --capture-sump --capture-night

godot.exe --path . -- --capture=artifacts/qa/lighthouse.png --capture-lighthouse
godot.exe --path . -- --capture=artifacts/qa/lighthouse-watch.png --capture-lighthouse-watch
godot.exe --path . -- --capture=artifacts/qa/rain-low.png --capture-rain-low
godot.exe --path . -- --capture=artifacts/qa/rain-gust.png --capture-rain-gust
godot.exe --path . -- --capture=artifacts/qa/day.png --capture-day
godot.exe --path . -- --capture=artifacts/qa/night.png --capture-night
godot.exe --path . -- --capture=artifacts/qa/weather-calm.png --capture-weather-calm
godot.exe --path . -- --capture=artifacts/qa/weather-squall.png --capture-weather-squall
godot.exe --path . -- --capture=artifacts/qa/trees-watch.png --capture-trees-watch
```

`swim_exploration_test.gd` exercises the complete two-signal swim and return using real controller input. `scene_coherence_test.gd` checks paired rain, boat flotation, car lights and sheltered galleries, with thirteen graphical views. The acceptance test checks shoulder/lip support, a controller fall/reset, deep open shaft, continuous ocean, beam attachment and scanning. `descent_walk_test.gd` walks down and back up using the actual player controller. `refinement_visual_test.gd` captures lights, forest and galleries and checks alarm entry/stop/rearming. The audio test writes a reviewable mix to `artifacts/qa/coastal-mix.wav`.

Vehicle capture modes are `--capture-car-sedan`, `--capture-car-wagon`, and `--capture-car-burned`. Abyss progression modes are `--capture-abyss-far`, `--capture-abyss-mid`, and `--capture-abyss-lip`.

## Windows release

Install the matching Godot 4.7.1 export templates, then run:

```powershell
.\tools\release\build_release.ps1 -GodotExecutable "C:\path\to\Godot_v4.7.1-stable_win64_console.exe"
```

The official exporter writes one embedded-PCK executable to `artifacts/releases/windows/MysteriumShore.exe`. Obsolete executable-grafting tooling is retained in Git history rather than the active release tree.

Third-party asset provenance is recorded in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
