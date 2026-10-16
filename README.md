# Mysterium Shore

Current authority, 2026-10-16: `main` is the sole integration authority for the latest viable playable development version. Integration is not artistic acceptance or phase closure. The installed-equivalent A/Hydra runtime is `62b8e08a73742c7e4c6c0ff1046d95c30bea3875`; preserve its ocean/red water, lighthouse/Hydra, score, ritual/flood/reset and stairs/rails/collision. See `docs/MAIN_CONSOLIDATION_2026_10_16.md` for provenance and verification.

R4-B `4b18999843cf1aef0eba1be479415f960f42e14f` remains excluded on TECHNICAL HOLD: repeatable first-use stalls up to 608 ms and a startup overlay error; puddles, drainage and wet-metal art remain incomplete. R4-A optical debt, reported boat visibility and stair/wall flicker remain unresolved. Nihei architecture is rejected. Architecture retry and elevator design wait until AFTER R6 and a new design review; only then may an elevator replace playable stairs. Preserve stairs and dependencies in Git and rollback evidence. Hydra is FOUNDATION FROZEN with refinement deferred. No R4-B repair or R5 implementation is authorized by this consolidation.

Sequence: R4 atmosphere; R5 ascent/organs/UI; R6 targeted audio; R7 renderer experiment. Historical acceptance records retain their original scope. Older canonical/browser/task branches and dated instructions below are historical or candidate evidence, not competing integration authorities.

Launch `Launch_Mysterium_Shore.bat`. Its retained EXE is the original installed A/Hydra review build, not a new export. The verifier checks that original nominated source and EXE. The consolidation receipt separately proves root/main runtime equivalence.

## Historical feature overview

The following feature overview predates the current runtime; current contracts and the receipt take precedence.

*Mysterium Shore* is a first-person coastal horror environment built in Godot 4.7. Crisp low-resolution rendering, a cold blue palette and restrained amber warning lights tie together the coastal route, weather, excavated abyss and impossible offshore lighthouse.

A short coastal walk opens in pale rain and darkens into a moonlit storm over nine seconds. A submerged signal draws the player onto the shore; the road leads to an excavated shaft with a 112-metre maintenance-gallery descent and a continuous route back up. Rain, surf and intermittent distorted civil-defence warnings carry the soundscape. Dense conifer stands remain still apart from wind, while an impossible lighthouse bows its beacon chamber toward the observer.

Start with the [Roadmap](docs/ROADMAP.md) for phase sequencing, [World Design](docs/WORLD_DESIGN.md) for spatial/art direction, [Player Contracts](docs/CONTRACTS.md) for acceptance, [Master Context](MASTER_CONTEXT.md) for targeted reading, [PROJECT_MAP.json](PROJECT_MAP.json) for code/test ownership, and [AGENTS.md](AGENTS.md) for the working agreement.

## Controls

| Input | Action |
| :--- | :--- |
| `W` / `A` / `S` / `D` | Move |
| Mouse | Look |
| `Shift` | Sprint |
| `Space` | Jump on land; hold in water to rise, release to sink |
| `E` | Take the nearby signal you are looking toward |
| `R` | Development shortcut: return to spawn, retaining collected signals |
| `T` | Advance the opening / sky pulse |
| `F11` | Toggle fullscreen |
| `F8` | Toggle 480×270 / 640×360 internal detail |
| `Escape` | Release the cursor |
| Mouse click | Recapture the cursor |

## Design and runtime

- Godot 4.7.1, GL Compatibility renderer, 480×270 internal rendering with nearest integer scaling: 4× at 1080p. F8 selects 640×360, scaling 3× at 1080p. Both use 2× MSAA and foliage alpha coverage. Displays that do not fit a whole scale may be letterboxed.
- Tonal quantization with 20% wider steps and restrained stationary ordered dithering, without larger pixels or vertex wobble, layered stone edges, wet beach gravel and a bounded sky pulse. Local lamps and warning lights provide navigation through the darker fog.
- One coastal route with a switchback timber stair trail to the hill lookout. Solid treads, posts and landings have smooth continuous collision. Tree roots sample the actual triangulated ground. A visible rockfall closes the road behind spawn; a matching rock face contains the inland backdrop.
- Scanned rock, continuous world-space mapping, substantial concrete collars and wall-anchored stair brackets replace the old patchwork lining. The excavated shaft widens below its unchanged mouth, with rusted reinforcement, hanging cables, sparse drifting mineral dust and sixteen stair flights/landings descending 112 metres. A red sea fills the chamber below the endpoint, above a continuous bedrock floor, with shallow channels, a raised stone causeway and a ramp back to the observation pier. Welded collision support and guards protect the route. Terrain joins share the existing coastline vertices; the ocean continues offshore but is excluded from the shaft.
- The lighthouse stands roughly 263 km offshore, twice its preceding distance. Its nominal 286 km model and body width remain; the rigid crown is 50% taller. A broken submerged reef joins its foundation to the sea. Its lower 16% remains straight and its upper body curves to a 150-degree bow, carrying a taller rigid lantern. The light acquires the observer in red before the body turns; a shadowed local spotlight illuminates nearby surfaces. Camera-relative distance compression preserves its angular size while reducing depth artifacts. The finale lowers the crown over the shaft and opens a red optical aperture. These are artistic world units; the sea mesh stays local.
- One elongated figure waits at the end of the signed lookout trail and disappears after being observed and then left outside the gaze. Seeded conifer clusters use varied crown sizes and ground-slope exclusions. Spatial MultiMesh batches let the renderer cull trees outside each shadow/frustum region. A brief tremor and dimming mark the lighthouse noticing you. The camera pressure narrows the field of view from 69 to 55 degrees.
- Immediate rain with 18-second gust variation drives world-space drops and 96 shared nearby strike/splash slots. Each nearby streak lands at its paired collision-tested splash position and time. Moving three-dimensional fog banks, eased by 25% without changing their structure or the dithering, integrate extinction through air and surfaces, retain nearby footing and thin above the coast; the old material haze and standard environment fog are disabled. Deep galleries suppress rain and lens droplets.
- Six shared wave components drive the sea, diving and the Morrow motor launch's height/pitch/roll. Narrow broken shore wash, sparse crest flecks, local light and a silver moon reflection replace broad foam patches. The launch is farther offshore at (-74,54), lit by a small lamp, with a trembling hooded passenger and directional breathing. A distant wreck marks the horizon. Collect the green anchor and amber lens with E; release the roughly 25.6 m ritual fork through its reachable binding on the basin causeway. It remains in the world. After a brief hush, a 42-second climax raises the sea 24 m, carries the player upward, escalates alarms and bounded camera shake, then returns to spawn with the lighthouse red and twelve distant lighthouses emerging through fog. R cancels the sequence. Signals last for the session; there is no drowning timer.
- Field recordings of rain, wind and surf form the coastal ambience. A public-domain civil-defence recording begins seven seconds in and returns once after the ritual; acquisition and descent use separately authored event cues with shared cooldowns. Saturation, uneven pitch, a 1.85 kHz low-pass filter and reverb turn it into a harsher distant warning. One car sounds an eight-second alarm on approach and rearms only after leaving. Four unchanged Horror Audio selections supply the contextual score: Listening Membrane (36 seconds) in the ocean, Counterweight Vault (36 seconds) for lighthouse attention, Dead Letter Circuit (48 seconds) on the stairs and Lacuna Relay (38 seconds) near/in the red sea. Stable proximity triggers use 1.6-second crossfades and preserve playback positions on return. Counterweight enters at six seconds. Completed pieces leave an 18-second quiet gap; rain, wind and surf retain an audible presence beneath the performances. Lighthouse attention retains the moving storm clouds; the sky darkens on approach and deep galleries take their light from the red sea. Recorded footsteps vary by surface, and anchor/lens pickups have separate metallic/glassy resonances. A 42-second original SuperCollider performance adds sustained sub-bass and long decays to the ritual. Underwater bubbles and filtering follow camera depth. QA records the post-limiter mix.
- Cached resources, spatial vegetation batches, shared infrastructure geometry and three low-poly CC0 vehicles remain. Indicators have visible blinking lenses at both ends. Tests and captures drain the audio thread before shutdown.
- The BAT launches fullscreen; F11 toggles windowed mode. The performance hook measures wall-clock frame intervals after 240 warmup frames over 1,440 samples. It reports whether the 95th percentile meets 144 fps and fails above the 60 fps minimum. Measurements describe the tested hardware and view, not a guarantee on every machine.

## Repository layout

```text
PROJECT_MAP.json        Code owners, related files and checks
docs/                   Roadmap, world design, contracts, topology, architecture and dated QA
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

For the normal play path, double-click `Launch_Mysterium_Shore.bat`. It verifies Godot 4.7.1 stable, uses the bundled GUI build and does not use the console wrapper. You can also open `project.godot` in Godot 4.7.1 or use a matching command-line build:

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

`Mysterium Shore.lnk` launches the BAT with the transparent lighthouse icon.
After moving the checkout, regenerate it with `tools/release/create_launcher_shortcut.ps1`.
The PNG and multi-size ICO are in `assets/icons/`; this pass does not build an EXE.
The current encounter, sound and rendering evidence is in
[Coherence QA](docs/COHERENCE_QA_2026_09_29.md).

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

The official exporter writes one embedded-PCK executable to `artifacts/releases/windows/MysteriumShore.exe`. The former executable-grafting script is retained only as `tools/release/package_executable_legacy.py` for provenance and must not be used for releases.

Third-party asset provenance is recorded in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
