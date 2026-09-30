# Shaders

Materials favour large readable forms, restrained surface detail and the existing cold sky. The Compatibility renderer remains the target.

| File | Runtime role |
| :--- | :--- |
| `environment/ps1_surface.gdshader` | Matte mineral strata and road wear with detail fading at distance. |
| `environment/shore_ground.gdshader` | Damp beach bands and small near-camera stones. |
| `environment/water.gdshader` | Continuous offshore swells, surface foam, broken moon reflection and a shaft exclusion. |
| `environment/abyss_ground.gdshader` | Rock bedding and layered rust, runoff, seams and bolts on industrial surfaces. |
| `environment/red_tide.gdshader` | Displaced red water, moving sediment and localized disturbances across the deep chamber. |
| `environment/storm_sky.gdshader` | Original sky panorama with moving clouds and darkness tied to lighthouse attention. |
| `environment/lighthouse_monolith.gdshader` | Straight lower body and upper circular arc with rigid crown, facet shading and atmospheric veils. The matching CPU curve carries the camera-tracking beam. |
| `environment/foliage.gdshader` | Stable clustered foliage tones and small wind movement, without growth or distortion. |
| `environment/authored_prop.gdshader` | Shared iron/slate treatment for vehicles and coastal props. |
| `effects/rain_drop.gdshader` | Thin drops aligned to the projected wind/fall direction, with analytical terrain clipping. |
| `effects/rain_impact.gdshader` | One-shot rings/bursts synchronized with nearby rain strike arrival. |
| `effects/rain_strike.gdshader` | Falling streaks sharing each splash endpoint and timestamp. |
| `effects/coastal_fog.gdshader` | Sixteen-sample world-space fog banks, integrated scattering/extinction and clear nearby footing. |
| `effects/signal_glow.gdshader` | Soft distant signal halos with visibility falloff. |
| `environment/boat.gdshader` | Weathered painted hull, stripe, cockpit and wooden seat materials. |
| `effects/lighthouse_beam.gdshader` | Warm-white scattering beam turning red during the approach, rotating initially and locking onto the observer at full attention. |
| `effects/moon.gdshader` | Visible lunar disc and restrained halo. |
| `post/postprocess.gdshader` | Sixteen independently animated lens droplets, stable tonal steps and vignette; pixelation comes from the 480×270 viewport. |

The old `abyss_water`, `shore_foam`, `rain_overlay`, `fracture_mist` and `fog_card` shaders remain as historical assets and are not assigned by the current runtime.

The rock surface uses world-space triplanar diffuse/normal maps; no cylindrical
UV seam or plate grid. Water wash samples the same beach profile as geometry.
The postprocess adds depth-controlled underwater tint, small refraction and blur
before the unchanged ordered dithering. Relic iron and buoy paint use separate
materials rather than reusing the shaft lining shader.

The lighthouse and beam share camera-relative 0.015 distance compression; this
preserves perspective while keeping their depth values within a useful range.
The CPU and GPU crown shift must stay identical. The final optical shutter lives
in a separate roof material. Fog is a custom 16-sample bank integral, not Godot
Forward+ Environment volumetric fog. It thins for the upward view from the deep
shaft; its Compatibility-specific depth reconstruction must be addressed in R4.
Foliage uses filtered mipmaps and MSAA alpha coverage.

Current refinement: six shared geometric waves plus independent fine normal detail.
Red-water fragment normals are explicitly transformed from world to view space;
its local light function limits moon contribution through the shaft aperture.
Flood culling bounds include the full 24 m rise and crest amplitude; this does not
establish wall-to-wall geometry or sealed containment (R2). Chasm depth shading
uses fragment world height, so the outdoor rim retains its light while descending.
`horizon_lighthouse.gdshader` draws twelve cheap opaque silhouettes with staged
reveal and red beacons. Crown axial stretch is a fixed 1.5, shared with the CPU.
