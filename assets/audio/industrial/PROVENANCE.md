# Original industrial chasm gestures

Original SuperCollider NRT synthesis, authored for this project, 2026-10-13.
No third-party recordings, model outputs, or sampled commercial media.
Editable score: `tools/assets/industrial_sound_design.scd`.
Renderer: existing system SuperCollider 3.14.1, 48 kHz mono signed 16-bit WAV.
The incomplete `.tools/audio/supercollider` class library was not used for output.

`pressure.wav`: irregular 27-39 Hz mechanical excitation, detuned saw body,
noise-driven resonators at 58/91/137/203/317 Hz and filtered friction.
`settle.wav`: two displaced impacts driving decaying 31-607 Hz structural modes
and friction. `drain.wav`: filtered water/noise and irregular resonant droplets.
All have finite envelopes; no endless loop or generic Python oscillator source.

Runtime routing: positioned equipment emitters -> ChasmFoley -> Environment ->
protected Master. Existing footstep recordings and bus settings are preserved.
Measurements and source hashes: `docs/reviews/industrial-chasm/audio-measurements.json`.
No subjective headphone approval or genuine HRTF localization is claimed.
