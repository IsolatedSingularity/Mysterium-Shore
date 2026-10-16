# R4 dossier: atmosphere, water and storm-soaked materials

Research date: 2026-10-15. Disposition: RESEARCH PROPOSAL FOR REVIEW; R4 IMPLEMENTATION NOT OPEN. The R3 Nihei artistic HOLD remains blocking. No runtime, renderer, asset admission, installation, phase status or accepted artwork is changed by this document.

Read the [cross-phase synthesis](README.md), [R5 dossier](R5_ASCENT_ITEMS_UI.md) and [R6 dossier](R6_SOUND_DESIGN.md) alongside this dossier. Recommendations below are future bounded tasks, not permission to execute them.

## 1. Baseline and evidence boundary

Pinned repository baseline: [63aa608f9a22f7d206b29caf70f3de867fe94b6e](https://github.com/IsolatedSingularity/Mysterium-Shore/tree/63aa608f9a22f7d206b29caf70f3de867fe94b6e), `agent/roadmap-baseline`. The repository records Godot 4.7.1/Jolt/GL Compatibility. This research did not independently run that binary. Exact governing scope is in [the October 15 decision](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/docs/ROADMAP_DECISION_2026_10_15.md), [contracts](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/docs/CONTRACTS.md) and [research brief](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/docs/RESEARCH_BRIEF_R4_R6_2026_10_15.md).

Source inspection, rather than historical prose, establishes the immediate design constraints:

| Owner inspected at the pinned baseline | Finding and consequence |
| --- | --- |
| [water.gdshader](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/shaders/environment/water.gdshader) | Six shared waves, analytical slopes, sparse foam and moving highlights already exist. The top is opaque; actual scene transmission is underside-only. Improve the optical layer, not the accepted wave system. |
| [red_tide.gdshader](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/shaders/environment/red_tide.gdshader) | Shared boundary include, rise and wave uniforms control the sealed chasm surface. Preserve those equations and aperture lighting. |
| [water_interface.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/world/water_interface.gd) | Opaque top depth is intentional. The screen-reading underside renders at priority -110, before coastal fog at -100. Naive transparent tops would invalidate this arrangement. |
| [weather_director.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/systems/weather_director.gd) | Already has 1,400 GPU rain particles, two 96-instance impact/strike pools and bounded CPU impact queries. Exposure and deep-chasm suppression are largely elevation-based, not a complete shelter solution. |
| [coastal_fog.gdshader](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/shaders/effects/coastal_fog.gdshader) | Sixteen quadratically spaced samples integrate moving world-space density. Existing upward clearance protects lighthouse sightlines. Red underwater extinction is already distance-based. Extend these mechanisms before replacing them. |

PRESERVE: accepted R1 silhouette, crown rigidity, optics and motion; R2 flood containment, shared clocks and physical water state; R3 stairs, rails, support, collision and return; 69-degree FOV; coast Bayer algorithm/amplitude 0.80; normal 480×270 presentation; ritual/free-look/reset ownership. The current contract records an 18.5-second ritual with its 24-metre rise complete at 14 seconds. Do not use older 19/37-second capture recipes as current phase timing.

No new asset archive was successfully downloaded and inspected in this pass. External material/reference images were inspected, but no fresh game render, import, benchmark or artistic acceptance occurred. The R2 accepted-directory tree inspected here contains a decision file rather than the corresponding PNGs; recovering comparable accepted frames is an implementation prerequisite.

## 2. Water: preserve simulation, fix transmission and composition

### Established method and project-specific risk

Mark Finch's [GPU Gems water chapter](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models) describes a production split between geometric waves and finer normal variation. The inspected Uru example demonstrates submerged structure plus broken surface reflections. It is a technique reference, not a contemporary fidelity target or an asset/code redistribution license. Shore already uses the appropriate broad architecture.

Godot's [4.7 screen-reading documentation](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html) establishes the important constraint: the 3D screen copy occurs after opaque rendering and before transparent rendering; screen-reading materials themselves join the transparent path. Other transparent objects are not reliably available to that copy. The [advanced post-processing guide](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html) supplies Compatibility's OpenGL depth reconstruction, using `vec3(SCREEN_UV, depth) * 2.0 - 1.0`, inverse projection and homogeneous division. Do not paste a RenderingDevice depth formula into this shader.

The strongest candidate is depth-aware transmission with explicit air/water compositing, while retaining the current waves and perimeter. For a visible opaque submerged point, model transmittance as `T_rgb = exp(-sigma_rgb * d_water)`, where `d_water` is distance through water along the view ray, not distance from the camera to the bottom regardless of medium. Blend the attenuated scene with water scatter and angle-dependent reflection. This is a proposed integration, not a demonstrated drop-in patch.

A simple depth-buffer subtraction is not sufficient at a steep angle, a foreground rail, the sky or a water crossing. Reconstruct positions; reject refracted samples that move in front of the water interface; clamp screen edges; keep a stable fallback where scene information is missing. Preserve the existing rejection logic on the underside. Far and grazing water can be strongly reflective while nearby submerged stairs or rocks remain legible. Red water should obtain opacity from its attenuation/scatter profile, not a flat bright-red paint layer.

The first technical question is the render graph: after making the top screen-reading, how does the fog pass recover the nearer water interface instead of integrating dry fog all the way to the bottom? Test an explicitly ordered interface/fog composition using the existing shared surface state. Account separately for air and water segments, and avoid applying red extinction twice. A dedicated secondary scene-color/depth capture is a fallback only if that bounded composition cannot be made correct; it adds a view, culling synchronization and maintenance. No general renderer rewrite is authorized.

| Option | Quality, cost and decision |
| --- | --- |
| Keep opaque top and add brighter procedural patterns | Lowest cost and minimal maintenance, but cannot reveal real submerged objects. Reject as fulfillment of R4 transmission. |
| Sorted alpha with arbitrary blue/red tint | Cheap demonstration; fragile intersections, ordering and fog depth. Reject as the final method. |
| Screen/depth transmission with explicit media composition | Best first candidate: actual submerged geometry, modest extra sampling, current simulation retained. Foreground edges, transparent objects and fog ordering are blocking tests. |
| Second camera/refraction buffer | Can isolate the desired scene content, but increases render and synchronization cost. Reserve as a separately justified fallback, not the default. |
| FFT ocean or a different renderer | Does not solve the immediate ownership/composition defect economically. Outside this pass; R7 research stays deferred. |

### Camera entry and surface detail

The visual crossing must use the rendered camera position against the shared wave surface at render time. Body swimming/contact and audio smoothing must not decide when the image becomes underwater. Keep one water-state authority; do not add a lens-rain or fog-specific water-height clock. Test repeated wave bobs, lateral crossing, the near plane cutting the surface, a rising flood, cancellation and return. A small optical blend band may be evaluated, but it cannot delay immersion until the head is visibly submerged or repeatedly rearm tutorial hints.

At 270p, prefer broad coherent slopes and restrained moving highlights over high-frequency glitter. Start refraction below roughly one native pixel, then judge motion rather than a still. This is an audition range, not an accepted value. Normal variation should soften with distance and minification; do not increase geometric wave amplitude to manufacture specular activity. Preserve the distinction between shoreline wash, isolated crest foam and deeper water. No bright cellular foam carpet or uniformly glossy red mirror.

## 3. Rain, shelter and wet surfaces

Sébastien Lagarde's production observations distinguish [rainy-world appearance](https://seblagarde.wordpress.com/2012/12/10/observe-rainy-world/) from [physically based wet-surface response](https://seblagarde.wordpress.com/2013/03/19/water-drop-3a-physically-based-wet-surfaces/): porous materials can darken as they absorb water, while a surface water film changes reflection. A single blackening multiplier is not a universal wetness model. His [dynamic-rain discussion](https://seblagarde.wordpress.com/2012/12/27/water-drop-2a-dynamic-rain-and-its-effects/) is a useful exposure/accumulation reference. Columbia's [material-dependent splash research](https://cave.cs.columbia.edu/repository/Splash) is a reference for distinct impacts, not a verified licensed sprite pack.

Recommendation: retain the existing particle/impact pools, improve their physical context, and author one convincing sheltered threshold. Use streaks for moving drops, a very sparse close-camera component, contact splashes selected by material, and localized roof-edge drips. Rain reaching a point must be evaluated upstream along the fall/wind direction, not merely by checking that the player is above a particular Y coordinate. A cached, bounded exposure grid plus a few local collider queries is a better initial tradeoff than tracing every particle. A moving boat needs local treatment; it should not force a world-wide high-resolution weather simulation.

The existing endpoint/normal query can remain the single owner of a strike and its splash. Preserve water-surface priority when it is above solid geometry. Suppress exterior streaks inside a true shelter while keeping visible rain outside. Distinguish sheltered air from dry ground: wind-driven rain can reach a threshold, and a sheltered roof can still drip. Camera droplets must respect camera exposure and immersion, without becoming a permanent dirty-lens overlay.

| Method | Recommendation |
| --- | --- |
| Existing pooled near-player impacts plus bounded exposure sampling | Preferred. Reuses current code and gives controllable material/location evidence. |
| Particle collision everywhere | Do not introduce as a dependency for this slice. Godot's feature table excludes Compatibility SDF particle collision; other collision paths require exact-version verification. |
| Fullscreen rain texture or constant close-up streak curtain | Reject as the main rain representation: no believable depth, shelter or contact. |
| One splash on every surface | Reject. Water rings, steel scatter, wood impacts and sand absorption should not look identical. |

For materials, separate absorption, roughness/film coverage and accumulation. Wet wood follows grain and joints; exposed metal can carry a film without becoming rubber; wet sand remains granular; rock retains broad structure and darker crevices. Use authored roughness and normal maps, not diffuse-only tinting. The [StandardMaterial guide](https://docs.godotengine.org/en/4.7/tutorials/3d/standard_material_3d.html) is the implementation reference; correct texture color-space settings and OpenGL normal orientation must be checked in the actual import.

## 4. Moving banks and atmosphere zoning

Preserve the existing sixteen-sample world-space fog integrator and its lighthouse-view clearance. Its near-sample distribution already addresses a real requirement: nearby wisps without screen-space grain. First adjust spatial density envelopes, not sample count or global fog strength. Distinguish open coast, exposed hill, rim, enclosed gallery and red basin using stable world/volume context. Elevation alone cannot distinguish a roofed gallery from an exposed hillside.

Candidate zoning: coastal low banks cross the shoreline; hill air is more exposed with intermittent banks rather than a uniform screen veil; rim fog preserves the downward route and upward crown; sheltered galleries reduce exterior aerosol, retaining sparse local dust; the basin uses its existing underwater attenuation. Blend overlaps continuously and define precedence. Keep these weights read-only for eventual R6 use; R4 must not create a second audio mix owner.

A small number of geometric fog cards can be useful for a distant authored bank, but intersecting cards around the player risk obvious slices and transparency sorting. Native height/depth fog is inexpensive but cannot alone supply moving local banks. A new volume simulation is unnecessary. The [4.7 feature table](https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html) supports custom fullscreen-quad processing, screen/depth textures and ordinary reflection probes in Compatibility; native volumetric fog, SSR, CompositorEffects and the normal/roughness buffer are not available there. These facts constrain R4, not justify researching a migration. Glow exists in current Compatibility documentation; it is not a reason to restyle the accepted scene.

## 5. Concrete authored material shortlist and rights

The [Poly Haven license](https://polyhaven.com/license) places its asset files under CC0, including commercial modification and redistribution, without required attribution. That does not license website preview renders, logos or unrelated artwork. Keep voluntary author credit and exact provenance. No semantic release version was established for these material assets: the reproducible identity must be asset ID, chosen map/resolution, retrieval date and SHA-256 after download. All new archive hashes/import results below remain UNVERIFIED.

| Asset and original page | Author; scale where verified | Fit and evidence |
| --- | --- | --- |
| [Damp Sand](https://polyhaven.com/a/damp_sand) | eye-candy.xyz; 2 m tile | Already admitted in the repository. Inspected preview has irregular damp grain and scuffing. Preserve the existing 1K diffuse/GL-normal foundation before adding wetness. |
| [Rock Face 03](https://polyhaven.com/a/rock_face_03) | Dario Barresi and Rico Cilliers | Existing 1K triplanar chasm material, recorded in repository notices. Preserve its continuity; no replacement is needed merely to make a new asset list. |
| [Metal Grate Rusty](https://polyhaven.com/a/metal_grate_rusty) | Dimitrios Savva photography; Rob Tuytel processing; 0.5 m | Already admitted. Inspected preview is raised rusty tread plate, not open lattice. Do not turn its dark recesses into alpha holes. |
| [Seaside Rock](https://polyhaven.com/a/seaside_rock) | Dimitrios Savva; 2 m | Coastal rock candidate; pitted/aggregate appearance in inspected preview. Download attempt failed, so map integrity and scale in game remain unverified. |
| [Asphalt 02](https://polyhaven.com/a/asphalt_02) | Rob Tuytel; 3 m | Road candidate. Metadata/maps identified; no game comparison. Avoid baking strong illumination into albedo. |
| [Wood Planks Grey](https://polyhaven.com/a/wood_planks_grey) | Rob Tuytel; listed extent 1.5 m | Preferred weathered timber candidate. Inspected preview shows faded grain, seams and fasteners. Align grain along members; do not stamp plank seams across one continuous stringer. Separate end-grain authoring remains necessary. |
| [Pine Bark](https://polyhaven.com/a/pine_bark) | Dimitrios Savva; 2 m wide | Candidate trunk material only. Keep existing conifer silhouette, placement and forest character. Photoreal bark against unchanged stylized foliage requires a close-context test. |
| [Japanese Cedar Planks](https://polyhaven.com/a/japanese_cedar_planks) | Charlotte Baglioni scan; Rico Cilliers processing | Raw fresh-orange appearance is a poor initial fit for aged coastal timber. Reject unchanged use; no need to buy time by recoloring the entire forest. |

These are asset-page/map-availability findings, not verified archives. Start with 1K albedo, GL normals and roughness/metal packing where suitable; evaluate 2K only for a justified near-player surface. Large texture files do not repair wrong metre scale, missing edge geometry or bad UVs. Import the selected maps, not an entire high-resolution library. Preserve foliage cards and existing mesh licenses; improving vegetation does not authorize a forest rebuild.

## 6. Future bounded implementation sequence

All task cards require fresh baseline verification, recovery of accepted frames, the R3 artistic gate and separate user authorization. Each is a NEW Codex objective, normally Astra High for the first optical/spatial pass, Medium for a fixed follow-through. They are not a combined R4 implementation prompt.

**R4-W1: shore transmission and camera crossing.** BASELINE: pinned water/interface/fog owners plus the actual authorized successor. PRESERVE all wave, perimeter, collision, FOV and global dither properties. MODIFY only four optical controls: attenuation profile, micro-normal strength, highlight roughness and native-pixel refraction amplitude. Establish a correct render-order canary before tuning them. FORBID renderer changes, shoreline reshaping, new waves and audio/UI work. Acceptance views: fixed shore looking down at existing submerged rock; grazing shore; eye exactly crossing; underwater looking up; unchanged chasm-water view as a regression witness. Include a short repeated-crossing clip with moving highlights and foreground occluders. STOP if the fog/depth ordering cannot be resolved within the declared optical scope; do not conceal it with opaque water.

**R4-M1: one wet coastal material junction.** Preserve geometry and existing lighting. Change only texture scale, normal strength and absorption/film response on one rock/sand/asphalt junction. Show dry diagnostic versus wet candidate, but ordinary storm lighting decides acceptance. Failure is pasted texture, inflated grain, rubber gloss or loss of footing. No global material roll-out yet.

**R4-R1: one rain/shelter threshold.** Preserve established weather timing and world layout. Controls: exposure fade, close-streak density, impact size/lifetime and roof-drip density. Show inside-to-outside, outside-to-inside, oblique wind, ground close-up and nearby water. Reject rain through roofs, floating splashes, glowing rods and a camera-attached curtain. This is separate from the material task and contains no new rain audio.

**R4-F1: one coast-to-rim bank transition.** Preserve the approved crown/route views and bank motion mechanism. Controls: zone density, bank scale, drift speed and zone blend width. Show coast, hill, rim, protected gallery and upward chasm view with unchanged camera transforms. Reject white ceilings, sudden visibility switches and fog used to hide architecture.

## 7. Acceptance, performance and rollback

Before visual review: parser/import sanity, relevant shared-water/containment checks, a minimal camera-crossing/reset run, fresh renderer captures and obvious-defect inspection. At most one bounded artistic correction, then STOP for Jeff. A compiling shader is not a water-quality decision.

Capture native 480×270 and a separately labelled 640×360 diagnostic. Keep FOV, camera transforms, light/weather/sea/ritual clocks and post-process parameters fixed; a seed alone is insufficient. Retain native images plus nearest-scaled comparisons, not only attractive high-resolution screenshots. Inspect walking motion for glitter, temporal crawling, unstable alpha and vanishing grain. The normal shipping resolution remains unchanged.

At 360p there are about 1.78 times as many pixels as 270p; this predicts only a fill-related workload increase, not frame time. Record CPU/GPU time when available, draw calls, transparent overdraw and p95 per named view on the target machine. Preserve the distinction between the 16.67 ms/60 fps minimum and 6.94 ms/144 fps stretch. Never report a historical measurement as a fresh result. Do not pay for per-drop lights, doubled fog integration, extra scene views or high-resolution textures without a measured benefit.

After explicit artistic acceptance, run the affected ordinary journey, flood-height seal, cancellation, P/R return, underwater/near-plane and relevant performance regressions. Use existing `chasm_water_boundary_test.gd`, `chasm_water_gpu_test.gd`, `water_response_test.gd`, `red_sea_test.gd`, `swim_exploration_test.gd` and `scene_coherence_test.gd` only where their current assertions remain relevant; inspect them before execution rather than blindly applying obsolete visual expectations.

Rollback is subsystem-scoped: retain the accepted shader/material inputs and one optional candidate switch, then revert only this candidate's optical, material or weather changes. Preserve other agents' Nihei/Hydra work and all negative captures. No global reset, accepted-packet overwrite or canonical integration is part of this research.
