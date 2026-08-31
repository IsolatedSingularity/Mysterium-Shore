# Sky & Panoramic Environment

This directory contains the High-Dynamic-Range panorama used for the background skybox and ambient lighting in *Mysterium Shore*.

---

## Asset Information

- **File:** `cannon_1k.hdr`
- **Source:** *Cannon HDRI* by Greg Zaal ([Poly Haven](https://polyhaven.com/a/cannon))
- **License:** CC0 1.0 Universal / Public Domain
- **Resolution:** 1024 &times; 512 (1K) High-Dynamic-Range Radiance file.

---

## Runtime Lighting & Grading

In `res://src/core/main.gd`, the panorama is configured with:
- **Panorama Material:** Energy multiplier dialed to `0.55` for a crisp, cold predawn intensity.
- **Radiance Size:** `Sky.RADIANCE_SIZE_128` for smooth realtime ambient reflections.
- **Directional Sunlight / Moonlight:** Cool moonlight `#9db5c4` with energy `0.95` angled at `(-48°, -37°, 0°)`.
- **Volumetric Depth Fog:** Light color `#607887`, density `0.012`, height `7.5`, height density `0.038`, and sky affect `0.38` tuned to eliminate zenith dome clipping and blend distant water into the sea fog seamlessly.
