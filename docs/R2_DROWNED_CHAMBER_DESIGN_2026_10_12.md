# Drowned chamber: reference and bounded design record

Codex / Astra High requested / NEW CHAT. Actual model/effort is not independently
exposed. Hybrid R2 candidate, not visual acceptance. Zones: `red_chamber` and its
`descent_gallery` connection. Contracts: C0 ownership, C1 return traversal,
C2 interaction/reset, C3 state agreement, C5 water, C6 presentation.

BASELINE: actual starting/base HEAD `5db828ddd541a75d58ca419f7bfcef0cc90d92a1`,
three local commits beyond published `17271f6a4b5b3f9b4347c1ac11bb4ba57df7ef99`.
Inspected all three runtime changes and their evidence before reuse; published
the intact `codex/r2-underwater-immersion` checkpoint before branching. Its visuals
remain unaccepted. The older acceptance record remains immutable; the new user
request explicitly reopens water realism and pacing. Canonical `938ab183` stays put.

PRESERVE: upstream island/descent, wall-derived water boundary, CPU/GPU waves,
swim forces, single red-sea owner, 37 seconds/24 m, lighthouse, camera/FOV,
Compatibility/OpenGL3/Jolt, 480x270 and complete final 0.80 dither treatment.
MODIFY: sediment depth/profile; supported submerged entry; connected relic
silhouette/burial/local light; underwater readability and transient hints.
FORBID: raised runway, dry island, hidden relic shelf, camera/force manipulation,
unrelated shaft equation, primitive-stack hero, new soundtrack or renderer.
ACCEPTANCE VIEWS: last landing, submerged stairs, actual submerged approach,
buried relic, stair return, flood startup, plus ordinary-input local route motion.
STOP: one candidate, at most one bounded artistic correction, user visual review.

## Inspected references and requirements

| Source inspected | Observation and resulting choice |
| --- | --- |
| [U-DIVE submerged quarry stairs](https://www.u-dive.pl/gdzie-nurkujemy-t58/wapienniki-sulejow-g62), [photograph](https://www.u-dive.pl/content/photos/klasyczny-zoom/1ec96f3df0d8798749391651d441b1-1535539774.jpg) | Browser image inspection: paired stringers, continuous handrails, steps diminishing into the water, angular rubble embedded in accumulated fines. Use two joined flights with rails and braced bents ending in a continuous bed; no isolated platform. |
| [K60 stringer stair system](https://www.k60-gitterroste.de/en/staircases/stringer-stairs/) | Inspected product photograph and construction description: treads fasten between continuous steel side members; rails fasten to those members; plates terminate load paths. Use continuous stringers, posts, bearing beams, sediment-embedded columns and cross braces. Keep upstream redesign open. |
| [Science Museum iron trident](https://collection.sciencemuseumgroup.org.uk/objects/co124054), [object photograph](https://coimages.sciencemuseumgroup.org.uk/409/383/large_smg00158291.jpg) | Image inspected: continuous forged junction, outward-curved side branches, tapered points and irregular blackened surface. Borrow construction language only. The game's occult marks are fictional, not copied religious signs. |
| [Poly Pizza trident candidates](https://poly.pizza/search/Trident), [MiniPoly CC0 listing](https://poly.pizza/m/fephtx6tRg) | Search thumbnails and MiniPoly viewer inspected. MiniPoly is a faceted colored weapon with gold heads, handle collars and red accents; the other thumbnails are thin handled weapons. Rejected for hero use. Sketchfab's [download API](https://sketchfab.com/developers/download-api/guidelines) requires account authentication. No suitable inspected account-free hero survives this gate; author a connected mesh. |
| [Poly Haven Damp Sand](https://polyhaven.com/a/damp_sand), [license](https://polyhaven.com/license) | Inspected material preview: granular compacted sediment and small embedded stones, no giant repeated rock slabs. Admit 1K diffuse/OpenGL normal maps at 2.04 m repeat, with broad geometry controlling accumulation. Assets CC0; website preview images are not automatically CC0. |
| [Godot 4.7 postprocessing](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html), [PBRT transmittance](https://pbr-book.org/4ed/Volume_Scattering/Transmittance) | Compatibility uses OpenGL NDC `vec3(SCREEN_UV, depth)*2.0-1.0`. Retain the inherited spatial eye-to-opaque-depth extinction, local surface clipping, then canvas eye-depth absorption, then unchanged dithering and HUD. No opaque color overlay. Test actual camera/classification/uniforms at playable bed depth. |
| [Godot 4.7 3D formats](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) | glTF 2.0 is the recommended scene format. Repository-owned editable metre profile and stdlib exporter produce one closed GLB; no runtime Blender dependency. |

The reference images above were viewed, not retained or admitted as game assets.
Texture provenance, license and original-file hashes live beside the admitted maps.

## Chosen composition

Keep resting Y=-114.5. Nominal central bed changes from 1.75 m below water and
a +0.65 m causeway to approximately 8 m below it. A radial triangulated sediment
fill obtains its perimeter from `ExcavatedThroat` triangles through the existing
boundary adapter. Closed side/bottom faces lie behind/below the excavation.
Broad talus rises at the wall; no entrance-to-relic height interpolation remains.

The new 3.2 m-wide stair has two 24-tread flights and a 2.8 m submerged landing.
Its smooth collision follows the tread route, with no collider bridge to the relic.
Three warm return lamps follow one cable on the stringer. Existing upstream cables
are deliberately unchanged and remain a separate blocking R2 visual delivery.

Relic: one bevelled, closed, connected iron silhouette, 32 m high and 14.1 m wide,
authored in metres. Four metres of tang are placed below the sampled central bed;
small lean and yaw face the arrival side. Three tall points, broad continuous
shoulders, taper and restrained incisions replace collars/rods. Its low binding
requires swimming/diving; no invisible dry path. Raking work light and a local
bed light reveal contact. Measured world bounds and screen occupancy belong in
the final evidence, not assumed from these design dimensions.

## Remaining pre-R2-closure deliveries: all OPEN / BLOCKING

1. **Water realism and decisive pacing.** [GPU Gems chapter 1](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models)
   separates geometric waves from finer normal detail. [NOAA enclosed-basin
   oscillation](https://oceanservice.noaa.gov/facts/seiche.html?lv=true) supports
   investigating wall response and standing modes, not importing an ocean preset.
   Next preview should compare world-scale crest/trough, independently moving detail,
   reflections and wall response with the smallest convincing shared-state model.
   Current 24 m rise takes about 26.43 seconds; increasing carrier cap cannot speed
   its envelope. Revise envelope/escalation deliberately while keeping 37 seconds
   unless explicitly reopened. Inspect `ambience_director.gd` Score -24 dB and initial
   Environment ducking: hush, submersion filter and excessive suppression are distinct.
   No new audio in this candidate; no listening claim.
2. **Chasm architectural coherence.** K60 load paths and continuous rail attachment
   inform a later bounded upstream support/cable/landing pass. These visuals are
   user-authorized R2 dependencies. R3 retains its traversal/safety identity.
3. **Authored finale wall break-off.** [Godot 4.7 AnimationPlayer](https://docs.godotengine.org/en/4.7/classes/class_animationplayer.html)
   supports authored property tracks/reset. Use several separated wall-facing pieces
   with contact-timed tracks, bounded dust/debris and explicit restoration. Preserve
   the containment shell and essential route supports; no general fracture system.
   Not implemented; motion review required.
4. **Megalophobic aftermath towers.** Twelve simplified towers need their own scale
   and composition preview. Preserve the principal lighthouse and avoid twelve rigs
   or an unexplained uniform scale change. Not implemented.
5. **Integrated R2 closure.** After visual gates: full journey/cancellation matrix,
   escape/return/reset, temporal, audio-state and representative performance QA.
   This bounded scene check is not integrated closure. R3 onward unchanged; outdoor
   ocean overhaul and new lighthouse/ambient/proximity audio stay separately staged.
