# Environmental audio

The active mix uses field recordings of rain, wind and surf, with original SuperCollider instruments tied to water immersion, lighthouse attention and chasm depth.

- `weather/rain_field.ogg`: ezwa's public-domain rain recording, audible from startup.
- `ambience/wind.ogg` and `ambience/shore.mp3`: coastal wind and spatial surf.
- `maritime/civil_defense_siren.ogg`: Techtonic's public-domain civil-defence siren. The first cue begins at seven seconds; subsequent cues start approximately 35–53 seconds apart. Each cue fades over 18 seconds.
- `vehicles/engine_tick.wav`: occasional restrained metal ticks beside the route.
- `abyss/water_belches.wav`: 49-second seamless performance of chest pressure, irregular glottal/formant belches and wet internal catches. Playback stays active while immersed; gain caps after eight seconds and fades out on exit.
- `abyss/lighthouse_pressure.wav`: separate low creature/metal performance synchronized with the watching approach.
- `abyss/metallic_chasm.wav`: sparse bowed-steel modes and inharmonic phrases, introduced with descent depth.
- `maritime/anchor_pickup.wav` and `lens_pickup.wav`: distinct heavy-metal and prismatic-glass resonances.
- `vehicles/recorded_car_alarm.wav`: CC0 recording, retaining the eight-second approach/leave/rearm behavior.
- `footsteps/`: four recorded variations per asphalt, gravel, grass, metal, water and wood; collider contact selects the surface, adjacent variants never repeat, and deep footsteps use chasm reverb. Source attribution is bundled per material.
- Other audio files remain as historical assets and are not loaded by the ambience director.

The director uses the resource catalog, duplicates streams for playback settings, and mixes through Rain, Wind, Shore, Hollow, Maritime and ChasmFoley buses. Maritime applies atan saturation with input/output gain compensation, a 1.85 kHz low-pass filter, uneven pitch and reverb; the emitter remains offshore. Master limiting has a -1.2 dBFS ceiling. Loop lengths account for stereo frame size.

Offline authoring uses SuperCollider 3.14.1 under `.tools/audio/supercollider/SuperCollider/`. Run `sclang.exe -D tools/assets/horror_sound_design.scd <absolute workspace path>`, then `python tools/assets/prepare_horror_audio.py`. The latter uses workspace-local NumPy/SoundFile. The `.scd` retains all original instruments and scored events; no synth runs inside Godot. Vital was never installed and the temporary Surge download was removed.

Sources and licensing are in `THIRD_PARTY_NOTICES.md`. Run `tests/integration/audio_mix_test.gd` to record the actual post-limiter output as `artifacts/qa/coastal-mix.wav`. Sample-peak measurement verifies clipping and silence; headphone listening remains the subjective acceptance check.
