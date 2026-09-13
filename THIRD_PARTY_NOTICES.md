# Third-Party Assets and Licensing

Third-party assets use the licenses recorded below. The surface footsteps include CC-BY 3.0 recordings; retain their attribution when distributing the game.

## Models

- **Ultimate Stylized Nature Pack** by Quaternius: https://quaternius.com/packs/ultimatestylizednature.html (CC0).
- **City Kit (Roads)** by Kenney: https://kenney.nl/assets/city-kit-roads (CC0). The roadside models depend on their colocated `Textures/colormap.png` atlas.
- **PSX Style Cars** by GGBotNet: https://opengameart.org/content/psx-style-cars (CC0). The runtime uses selected sedan, wagon, and burned vehicle variants under `assets/models/vehicles/psx/`.
- **Maritime buoy**: original generated low-poly asset, released with this project under CC0.
- **Lighthouse and abyss geometry**: generated procedurally at runtime by this project; no third-party lighthouse model is used.

## Sky and typography

- **Cannon HDRI** by Greg Zaal, Poly Haven: https://polyhaven.com/a/cannon (CC0).
- **Space Grotesk** by Florian Karsten: https://github.com/floriankarsten/space-grotesk (SIL Open Font License 1.1).

## Audio

- **Civil-defense-siren-waver.ogg** by Techtonic, recorded in St. Paul, Minnesota: https://commons.wikimedia.org/wiki/File:Civil-defense-siren-waver.ogg (public domain, PD-self). Downloaded unchanged as `assets/audio/maritime/civil_defense_siren.ogg`; the runtime excerpts, fades, spatializes and low-pass filters it.
- **Rain (1).ogg** by ezwa / PDSounds: https://commons.wikimedia.org/wiki/File:Rain_(1).ogg (public domain, PD-author). Downloaded unchanged as `assets/audio/weather/rain_field.ogg`; looped as the foreground rain bed.

- **Sea and River Wave Sounds** by RandomMind: https://opengameart.org/content/sea-and-river-wave-sounds (CC0).
- **Wind Whoosh Loop** by SketchMan3: https://opengameart.org/content/wind-whoosh-loop (CC0).
- **Loopable Dungeon Ambience** by JaggedStone: https://opengameart.org/content/loopable-dungeon-ambience (CC0).
- `hazard_relay.wav`, `foghorn_echo.wav`, `wire_wind.wav`, `engine_tick.wav`, `creepy_drone.wav`, `abyss_wind.wav`, and `earth_groan.wav` are original synthesized assets released with this project under CC0.
- Guardrail ticks remain synthesized. Surface footsteps now use the recordings listed below.

## Original assets added for shore exploration

- Morrow motor-launch geometry is authored procedurally in `src/world/motor_launch.gd`.
- `boat_wear.png`, `water_howl.wav`, and `signal_pickup.wav` are original generated assets. Reproduction scripts are `tools/assets/generate_boat_texture.py` and `tools/assets/generate_water_audio.py`; no third-party boat or audio downloads are used.

## September atmosphere and sound pass

- `recorded_car_alarm.wav`: **Car Alarm MUS 152.mp3** by **ja20208**, https://freesound.org/people/ja20208/sounds/570218/ (CC0 1.0). Source: public HQ preview https://cdn.freesound.org/previews/570/570218_12756793-hq.mp3 ; converted to mono PCM and normalized.
- Surface footsteps are selected from **Footsteps on different surfaces**, mastered by **congusbongus**, https://opengameart.org/content/footsteps-on-different-surfaces . Four variations per material were converted to PCM with short edge fades and level normalization. Individual credits also accompany the assets in `SOURCE.txt`.
  - Asphalt: **footstep-concrete.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38873/ (CC-BY 3.0).
  - Grass: **footstep-grass.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38874/ (CC-BY 3.0).
  - Wood: **footstep-wood.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38876/ (CC-BY 3.0).
  - Metal: **fboots on aluminum ladder 01**, **Eelke**, https://freesound.org/people/Eelke/sounds/462598/ (CC-BY 3.0).
  - Water: **Water Footsteps**, **EminYILDIRIM**, https://freesound.org/people/EminYILDIRIM/sounds/608663/ , mixed with swuing's concrete recording above (CC-BY 3.0).
  - Gravel: **Gravel Footsteps**, **Ali_6868**, https://freesound.org/people/Ali_6868/packs/21608/ (CC0 1.0).
- CC-BY 3.0 terms: https://creativecommons.org/licenses/by/3.0/ . CC0 terms: https://creativecommons.org/publicdomain/zero/1.0/ .
- `water_belches.wav`, `lighthouse_pressure.wav`, `metallic_chasm.wav`, `anchor_pickup.wav` and `lens_pickup.wav` are original SuperCollider performances, released with this project under CC0. Editable instruments and scores: `tools/assets/horror_sound_design.scd`; mastering: `tools/assets/prepare_horror_audio.py`.
- SuperCollider 3.14.1 is an offline authoring tool, downloaded from https://github.com/supercollider/supercollider/releases/tag/Version-3.14.1 . Its executable is excluded from the game and repository. No Vital or Surge instrument/preset is used in these renders.
