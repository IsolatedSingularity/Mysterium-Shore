# Assets

This directory contains runtime assets used by *Mysterium Shore*. Third-party licenses and provenance are recorded in the root `THIRD_PARTY_NOTICES.md`.

---

## Directory Overview

| Directory | Content Description | Formats |
| :--- | :--- | :--- |
| [`audio/`](audio/README.md) | Ambient loops, coastal wind, surf, wire whistling, flasher relay clicks, and lighthouse foghorns | `.ogg`, `.mp3`, `.wav` |
| [`fonts/`](fonts/) | Atmospheric Space Grotesk geometric typeface for minimal HUD hints | `.ttf` |
| [`models/`](models/README.md) | Low-poly nature, roadside, maritime, and vehicle assets | `.gltf`, `.glb`, `.obj`, `.mtl`, `.png` |
| [`textures/`](textures/) | Seamless procedural foam lace and shoreline surf wash textures | `.png` |
| [`sky/`](sky/README.md) | 1K high-dynamic-range panorama for environment lighting and backdrop | `.hdr` |

---

## Asset Pipeline Guidelines

1. **Polycount & Geometry:**
   - Keep mesh complexity low to maintain the authentic retro aesthetic and minimal draw call overhead.
   - Avoid fine sub-polygon details; rely on authored low-poly silhouettes and custom vertex shading.

2. **Textures & Shading:**
   - Textures are mapped using custom spatial shaders under `res://shaders/environment/`, with affine texture treatment, vertex wind-sway, wave displacement, and appropriate mipmap filtering.
   - Use clean power-of-two resolutions (256&times;256 to 1024&times;1024).

3. **Audio:**
   - Ambient soundscapes are imported with looping enabled and compressed in OGG/WAV/MP3 format.
   - Micro-sound effects (e.g. gravel footsteps, metal creaks, hazard flasher relay clicks) are synthesized procedurally or recorded cleanly at 44.1 kHz.

4. **License & Provenance:**
   - All third-party assets are documented in [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md).
