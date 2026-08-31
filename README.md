# Mysterium Shore

*Mysterium Shore* is a first-person coastal horror environment built in Godot 4.7. It keeps the cold, uncomfortable PS1-inspired ambience of the original prototype while rebuilding the route, weather, ocean, vehicles, terminal abyss, and offshore lighthouse around a modular runtime.

There are no objectives or scripted jump scares. The experience is a walk toward something increasingly wrong: weather fronts change rapidly, the sky crosses a full day in under a minute, camera pressure closes in, a buried score accumulates volume beneath recurring breaths, the trees stretch out of their normal proportions, and an impossible lighthouse watches from 520 kilometres offshore.

## Controls

| Input | Action |
| :--- | :--- |
| `W` / `A` / `S` / `D` | Move |
| Mouse | Look |
| `Shift` | Sprint |
| `T` | Advance the day/night cycle |
| `Escape` | Release the cursor |
| Mouse click | Recapture the cursor |

## Design and runtime

- Godot 4.7.1, GL Compatibility renderer, 960×540 internal presentation.
- PS1-style vertex snapping, restrained dithering, color quantization, fog, and affine texture treatment.
- CPU-cheap multi-swell water with animated normals and separate breaker ribbons. The ocean mesh has a real cutout around the abyss instead of covering it.
- A readable 48-second day/night cycle and a fast 18-second weather cycle with calm, building, squall, and clearing fronts. Curved, tapered, broken drops replace uniform straight streaks.
- Proximity progression from road `z=42` to the lip at `z=139`, driving weather, audio, water, chasm light, postprocessing, and subtle camera pressure.
- The street has a continuous overlapping collision bed under the generated ribbon, with the former full-width terminal road blocker removed and no gate collider left on the route.
- A textureless 470,880 m procedural monolith roughly 522 km offshore, with a broad roughly 77 km base and an 18.5-second rotating focused beacon. In the final approach, its crown completes a 90-degree arc toward the player while tunnel vision makes its looming motion impossible to miss.
- Grounded coastal silhouettes remain normally proportioned until the final approach. The trees then stretch up to 2.85 times taller and pull toward the player; handmade roadside omens, bent lamps, and utility lines share the same iron-and-slate geometry language.
- A 414-metre multi-chamber abyss built entirely from irregular volumetric geometry: six alternating constrictions and overhangs, 52 inward teeth, 70 embedded three-dimensional fissures, nested solid-black void bodies, and suspended depth motes. The live abyss contains no presentation planes or quads.
- A drone-led adaptive score rises continuously beneath a capped mix without resetting, with a separate breathing surge, half-speed detuned shadow, resonance, pitch movement, supporting-layer ducking, and final peak limiting. Its pressure accumulator never drops while approaching the abyss.
- Cached `ResourceLoader` access and eight `MultiMesh` nature batches. Runtime code never reparses GLTF/GLB files per instance.
- Three deliberately low-poly CC0 vehicles, including a burned-out overlook car.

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
  qa/                   Static project validator
  release/              Official Godot export path and quarantined legacy packager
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
godot.exe --path . -- --performance-test
godot.exe --path . -- --capture=artifacts/qa/route.png
godot.exe --path . -- --capture=artifacts/qa/abyss.png --capture-abyss-lip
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

Vehicle capture modes are `--capture-car-sedan`, `--capture-car-wagon`, and `--capture-car-burned`. Abyss progression modes are `--capture-abyss-far`, `--capture-abyss-mid`, and `--capture-abyss-lip`.

## Windows release

Install the matching Godot 4.7.1 export templates, then run:

```powershell
.\tools\release\build_release.ps1 -GodotExecutable "C:\path\to\Godot_v4.7.1-stable_win64_console.exe"
```

The official exporter writes one embedded-PCK executable to `artifacts/releases/windows/MysteriumShore.exe`. The former executable-grafting script is retained only as `tools/release/package_executable_legacy.py` for provenance and must not be used for releases.

Third-party asset provenance is recorded in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
