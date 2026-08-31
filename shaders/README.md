# Shaders

This directory contains custom Godot Shading Language (`.gdshader`) files engineered for the stylized retro-modern aesthetic of *Mysterium Shore*.

---

## Shader Index

### 1. `environment/ps1_surface.gdshader` (Spatial Surface Shader)
- **Type:** `spatial` (Render Mode: `diffuse_burley, specular_schlick_ggx, cull_disabled`)
- **Key Techniques:**
  - **Vertex Snapping (Jitter):** Simulates fixed-point geometry coordinates by projecting vertices to a virtual grid (`snap_resolution = vec2(480.0, 270.0)`).
  - **Camera Plane Preservation:** Safely handles near-clip planes by preserving the sign of $W$ to avoid triangle explosion behind the camera on the Compatibility renderer.
  - **Procedural Strata & Grain:** Generates subtle surface stratification and macro texture variation using procedural 2D hashes and palette step quantization (`31.0` steps).

### 2. `environment/water.gdshader` and `environment/shore_foam.gdshader`
- **Type:** `spatial` (Render Mode: `diffuse_burley, specular_schlick_ggx, cull_disabled`)
- **Key Techniques:**
  - **Multi-Octave Ocean Displacement:** Gerstner-like swell equation combining rolling oceanic swells, cross-currents, and shoreward surf surge.
  - **Dynamic Shoreline Foam Wash:** Animated wash surge onto the beach slope with trailing procedural foam lace.
  - **Depth-Based Coloring:** Deep cold navy (`deep_color`) transitioning to translucent petrol teal (`mid_color`) and seafoam (`foam_tint`).
  - **Fresnel & Specular:** Grazing-angle reflectance highlighting moonlight glints on wave crests.

### 3. `environment/shore_ground.gdshader`
- **World-space shingle:** Mixed pebble sizes, shell flecks, wet tidal bands, and rust/pale stone variation without texture-memory overhead.
- **Rift handoff:** Beach detail fades into dark rock before the terminal drop so shoreline material never spills into the abyss.

### 4. `environment/abyss_ground.gdshader` (live abyss material) and `environment/abyss_water.gdshader` (retained legacy asset)
- **Stratified depth rock:** Depth-darkened facets, mineral fractures, and irregular horizontal layers shared by the chamber bands, overhangs, and hanging ribs.
- The live abyss is built from the ground material over six volumetric chamber bands; the retained water shader is not assigned by runtime code, so there is no flat abyss pool covering the chasm.

### 5. `effects/fog_card.gdshader` (retained legacy fog-card asset)
- **Type:** `spatial` (Render Mode: `unshaded, blend_mix, depth_draw_never, cull_disabled`)
- **Key Techniques:**
  - **Drifting Value Noise:** Two-octave scrolling value noise simulating low-lying marine fog banks.
  - **4-Way Edge Softening:** Horizontal and vertical smoothstep falloff at card boundaries eliminating sharp clipping seams against the sky dome.
- The live abyss uses suspended `GPUParticles3D` depth motes instead of fog cards, avoiding screen-facing presentation planes.

### 6. `post/postprocess.gdshader` (Screen Treatment & Color Quantization)
- **Type:** `canvas_item`
- **Key Techniques:**
  - **Color Banding / Palette Steps:** Quantizes screen colors to 31 steps (equivalent to 15-bit RGB555 PS1 framebuffer output).
  - **Dither & Grain:** Dynamic hash-based film grain and subtle CRT scanline ripple.
  - **Atmospheric Vignette:** Lens falloff that darkens outer screen borders while tinting toward cool predawn blue tones (`predawn_tint`).

### 7. `effects/lighthouse_beam.gdshader` (Mist-Faded Beacon Volume)
- **Type:** `spatial` (Unshaded additive beam volume)
- **Key Techniques:**
  - **Radial Edge Falloff:** Softens the cone boundary so the beam reads as light through mist rather than a solid mesh.
  - **Distance Fade & Breakup:** Fades the near/far ends and adds restrained animated density variation during the rotating sweep.

### 8. `effects/rain_drop.gdshader` and `effects/rain_overlay.gdshader` (Wind-Torn Rain)
- **Type:** `canvas_item` (Unshaded additive overlay)
- **Key Techniques:**
  - **Curved drop silhouettes:** Both the spatial particles and sparse foreground accent use tapered hooks, broken bodies, and terminal beads instead of rectangular straight streaks.
  - **Gust Response:** Slants, curves, and fractures the rain from the same pulse and wind direction driving the bounded 3D volume.

### 9. `environment/lighthouse_monolith.gdshader` and `environment/authored_prop.gdshader`
- **Predatory landmark deformation:** Curves the 470,880-metre monolith toward the actual player through a 90-degree circular arc while keeping its foundation anchored and its beacon attached to the displaced crown.
- **Textureless monolith:** Uses a flat height grade and atmospheric claim tint rather than masonry grain, painted bands, or an imported surface texture.
- **One authored world language:** Keeps vehicles and maritime remnants in a shared iron, slate, and mineral-cyan treatment while the roadside poles, insulators, lamps, gates, spikes, and omen signs use project-built geometry.
- **Long-distance silhouette:** Uses a controlled custom mist response so the lighthouse remains a readable black mass at roughly 522 kilometres instead of vanishing into uniform depth fog.
