# R5 dossier: forest ascent, living discoveries and restrained typography

Research date: 2026-10-15. Disposition: RESEARCH PROPOSAL FOR REVIEW. No R5 implementation or asset admission is authorized here. R3 Nihei remains ARTISTIC HOLD; the approved R4 -> R5 -> R6 sequence is unchanged. See the [synthesis](README.md), [R4 optics/material dossier](R4_ATMOSPHERE.md) and [R6 sound dossier](R6_SOUND_DESIGN.md).

## 1. Baseline, preservation and the actual replacement scope

Canonical research baseline is [63aa608f9a22f7d206b29caf70f3de867fe94b6e](https://github.com/IsolatedSingularity/Mysterium-Shore/tree/63aa608f9a22f7d206b29caf70f3de867fe94b6e), branch `agent/roadmap-baseline`. The [October 15 decision](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/docs/ROADMAP_DECISION_2026_10_15.md) takes precedence over historical numbering. Research observations are not user acceptance, installed-build evidence or a claim that a candidate has been imported.

Three inspected owners establish the bounded change:

* [hill_route.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/world/hill_route.gd) builds the existing timber stairs procedurally: batched treads, posts, stringers, level landings and concealed smooth collision. The liked stair module is not an imported asset requiring replacement. Whole-flight elevation adjustments avoid terrain burial but can produce an overly rigid, raised route. The inspected builder does not supply a continuous grasp rail between its posts.
* [maritime_relics.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/world/maritime_relics.gd) still constructs an anchor, a Fresnel fragment and a full drowned fork GLB. The fork's child meshes generate trimesh colliders. The heart therefore replaces an assembly and its fork-specific collision, not merely a decorative mesh at the old item anchor.
* [shore_exploration.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/systems/shore_exploration.gd) owns session discoveries, nearest/facing selection, prompt priority and pickup feedback. Selection is within 2.5 m of the interaction point and facing dot product above 0.3. Swim/lift hints currently last up to three seconds; their seen flags are session-local and are not rearmed by presentation reset.

PRESERVE accepted R1/R2 art, R3 chasm stairs and safety, forest character, physical water/ritual ownership, the existing three pickup roles, session persistence and reset semantics. Keep the normal 480×270 viewport, 69-degree FOV and accepted global dither. The current old anchor/fork labels may be revised to fit the new objects, but the work does not authorize an inventory, additional collectibles, new ritual puzzle, save system or conventional menu.

The research reviewed actual construction/material reference images and an eye-material preview. It did not inspect a newly downloaded anatomy archive, a neutral-lit imported organ, fresh game motion or an accepted in-game screenshot packet. A source license or medical label is not evidence of production-ready art.

## 2. Forest ascent: preserve timber, correct its relationship to land

### What real construction contributes

[Taylor Cullity Lethlean's Innes National Park project](https://tcl.net.au/projects/innes-national-park), with photography credited to Emily Taylor, is the strongest inspected compositional reference. The actual staircase image shows successive flights and landing changes responding to the terrain, continuous rails, credible ground contact and vegetation occupying the surrounding slopes. The useful lesson is not to copy its route, but to make each turn and support explain why the route is there. [Contek's Cape Schanck boardwalk project](https://contek.com.au/info/project/cape-schanck-boardwalk) is an additional builder reference for a maintained coastal access structure. These photographs are references only, not licensed textures or geometry.

Recommendation: retain the existing tread proportions, timber identity and smooth traversal principle. Choose a few contour-responsive landing anchors, then connect them with straight buildable flights. Shorten or split a flight when it otherwise needs implausibly tall posts or cuts through an uphill edge. A switchback should occur at a plausible resting shelf, not merely at alternating X coordinates. Drainage and erosion should explain the ground around supports; avoid arbitrary retaining walls added solely to fill empty pixels.

The existing module has 2.7-metre treads and 3-metre-square landings. Preserve those liked dimensions initially rather than silently narrowing or widening the route. Validate full-width terrain clearance, not just the centre line. Posts need visible bearings and a believable relationship to stringers. Continuous grasp rails/guards should follow flights and turns without gaps that invite routine falls. These are game construction/readability requirements, not a certification of compliance with a real jurisdiction's building code.

| Approach | Quality, cost and decision |
| --- | --- |
| Reposition existing modules through a small authored landing/flight plan | Preferred: preserves accepted identity and keeps ownership inspectable. Requires careful topographic/support checks. |
| Generate a continuously curving stair ribbon along a spline | Easy to fit to a curve, but risks warped treads, implausible stringers and a snake-like silhouette. Reject as the default. |
| Replace the whole route with a downloaded stair kit | Potentially polished parts, but unnecessary mesh/style change and scale/import work when existing modules are liked. No sufficiently superior, license-verified kit was established here. |
| Hide falls with invisible teleport/recovery triggers | Reject. It changes traversal semantics rather than repairing support, guard continuity and return readability. |

The bounded first area is one problematic switchback, including its preceding flight, landing, following flight and structural supports. Show it from ascent and descent. Do not distribute a new route across the hill before this joint looks convincing and a normal player can traverse its inside and outside corners reliably.

For material refinement, [Wood Planks Grey by Rob Tuytel](https://polyhaven.com/a/wood_planks_grey), CC0, is a promising weathered source examined in R4. Grain alignment, cut edges and end grain matter more than a new high-resolution texture. A plank atlas laid indiscriminately over posts is not preservation of believable timber. Defer material replacement if the first route correction can preserve the currently liked material exactly.

## 3. Anatomy sourcing: useful foundations, no verified finished hero

### Provenance and license shortlist

Availability and rights are separated below. A public listing or link is not a downloaded archive. Exact selected files, component authors, included licenses, source hashes and export rights must be retained before any future admission. Prefer exported GLB to an implicit live-DCC dependency; Godot's [3D-format documentation](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html) is the import reference. Keep editable source and game export separate.

| Candidate and original source | Author/version/rights evidence | Suitability and remaining gap |
| --- | --- | --- |
| [MakeHuman system assets](https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html) | Pack identifies core high/low-poly eyes and system eye materials under author `makehuman_system`, CC0. [Project licensing](https://static.makehumancommunity.org/about/license.html) distinguishes core assets from software and community submissions. No semantic pack version or archive hash verified; public archive links are exposed. | Best low-friction eye foundation. The inspected blue-eye preview has radial iris detail, a dark limbal ring, sclera and vessels. It does not prove a convincing cornea, posterior anatomy, wet shading or game-ready export. Do not apply a blanket CC0 claim to every community eye material. |
| [Human Reference Atlas source library](https://github.com/hubmapconsortium/ccf-3d-reference-object-library) | Repository README explicitly identifies CC BY 4.0. [Heart male v1.2 metadata](https://apps.humanatlas.io/kg-explorer/ref-organ/heart-male/v1.2) credits Kristen Browne and Heidi Schlehlein, dated 2022-05-06, DOI `10.48539/HBM373.VSTV.568`. [Brain female v1.0 metadata](https://apps.humanatlas.io/kg-explorer/ref-organ/brain-female/v1.0) credits Kristen Browne, dated 2021-03-12. | Strong authored anatomical geometry candidates, not established wet PBR heroes. Exact organ export, topology, external surface completeness and component/texture licenses remain unverified. These versions identify leads, not a claim to the newest release. |
| [NIH 3D HRA collection](https://3d.nih.gov/collections/hra) | First-party collection connects organ experts/medical illustration to the reference library. Individual records still require their own rights inspection. | Useful anatomy provenance and viewing route. Government hosting does not make every model public domain. No assumption of textures, animation or automatic game redistribution. |
| [UBC whole-brain specimen](https://www.neuroanatomy.ca/3D/wholebrainPG.html) | Connor Dunne photogrammetry/annotation and Ishan Dixit scanning are identified by the source. The [site](https://www.neuroanatomy.ca/) uses CC BY-NC-SA terms. | Valuable specimen reference for cortex/sulci. Exclude from the default potentially commercial asset path because of NC, not because the anatomy is poor. No game admission. |
| [Z-Anatomy models](https://github.com/Z-Anatomy/Models-of-human-anatomy) | Gauthier Kervyn's project and underlying BodyParts3D materials involve attribution/share-alike licenses and component provenance. Exact selected derivative would need review. | Backup anatomy source, not a quick CC0 substitute. Share-alike does not automatically imply opening the entire game; it does impose derivative-asset obligations and an audit burden. |
| [Innerscene eye derivative](https://www.innerscene.com/tools/library/3d-parts/eye-anatomy-model-3e876b1b) | Listing dated 2026-10-08 attributes a GLB derivative to MakeHuman/MPFB and claims CC0. Binary not inspected. | Prefer the original MakeHuman source until derivative mesh/material provenance is checked. A convenient download label is not stronger evidence than the source pack. |

For CC BY 4.0, preserve creator/source/license and identify modifications under the [actual terms](https://creativecommons.org/licenses/by/4.0/). Do not imply endorsement by anatomy authors. CC0 permits adaptation and redistribution, but still retain a provenance record. Website photographs, preview renders and scientific labels are not automatically licensed with mesh files.

**Asset gap:** this search did not establish a free, no-signup, archive-verified package containing photoreal external brain and heart meshes, matching wet vascular materials and suitable animation. Do not replace that gap with spheres, noise-displaced blobs or a medical mesh hidden behind heavy censorship. The bounded fallback is deliberate DCC authorship from a legally admitted anatomical foundation: inspect the outer surface, retopologize only where needed, author/bake material layers and create a few controlled shape keys. This requires separate approval of tools/dependencies and a preview gate, not a silent downgrade or a purchase.

### Production methods compared

Medical reference geometry offers proportion and identifiable structure, but often lacks game-ready UVs, material detail and deformation topology. Photogrammetric specimens can provide excellent real surface variation but can carry baked illumination, missing undersides and restrictive licenses. A custom sculpt has the best art control but costs more and needs an actual anatomical reference. The recommended hybrid is authored legal anatomy plus a bounded surface/deformation pass, not procedural invention of the anatomy itself.

At 270p, prioritise silhouette, large folds/vessels, wet highlight placement and motion timing. Fine normal maps support those cues but cannot establish them alone. Show each asset uncensored in a neutral diagnostic and censored in ordinary gameplay. A successful black mask over bad anatomy is not an accepted hero.

## 4. Distinct visual treatment of the three living objects

### Shore brain

Keep the discovery near the existing shore role, oversized relative to nearby rocks and the player's reach. Preserve recognizable paired hemispheres and broad cortex folds; avoid a perfectly symmetric walnut or an undifferentiated mound. Slight patchy discoloration should retain tissue identity rather than becoming a bright-green magical object. Moisture should appear in varying roughness and broad reflections, not uniform metal-like shine.

For subtle life, use a small authored pressure/deformation field with restrained regional motion. Do not inflate the entire mesh sinusoidally. Initially tune apparent size, discoloration, pressure amplitude and censorship coverage. Lighting should come from an existing plausible source or a separately justified restrained local light, not a glowing loot beacon.

### Exposed boat eye

The eye must be the visible object, not an item inside glass, a radio or a housing. Require a readable iris/pupil, scleral asymmetry and credible exposed rear attachment. Start from MakeHuman's anatomical eye components, then validate iris depth and corneal bulge in the game's renderer. A flat iris decal on an opaque sphere will not meet the requirement merely because the texture is high resolution.

Compare two rendering treatments: an opaque anatomical interior with a carefully authored surface highlight/coat is cheaper and depth-stable; a distinct refractive corneal shell can improve close-up depth but adds transparency sorting and water/fog interactions. Trial the cheaper treatment first without claiming it reproduces full corneal optics. An upstream [MPFB eye-material issue](https://github.com/makehumancommunity/mpfb2/issues/334) reinforces that export/material separation must be checked rather than assumed from a source DCC preview.

Motion should consist of rapid short saccades, irregular holds, aborted changes and a separate small tissue pulse. Preserve iris readability during motion. No continuous globe spinning, independent pupil texture sliding through the sclera or uniform rubber-ball scaling. Controls: gaze excursion, saccade/hold timing profile, tissue pulse amplitude and censorship coverage. The eye may occasionally search away from the player; do not equate uncanny attention with permanent direct tracking.

### Whole chasm heart

Replace the entire drowned fork silhouette and its fork-specific colliders. The heart itself is monumental, with a readable apex, major vessel roots and asymmetric chambers. It cannot be a small object inside the previous monolith, a heart decal on the fork or a red sphere buried in sediment. Keep the floor, submerged approach, reachable interaction and return route intact.

Use a few authored contraction/relaxation blend shapes, with local shortening/twist and restrained expansion rather than one uniform scale factor. Anchor major vessel roots so the object seems attached to the world; avoid floating or sliding contact points. Store one visual beat phase for later R6 consumption, but no new audio system is part of this art task.

A fixed conservative collision envelope is preferable to rebuilding animated concave collision every frame. It must not intrude into the approved swim/stair route. The interaction point should remain stable and reachable despite mesh deformation; its relationship to the giant organ needs an in-game reach test, not a distance measured to the mesh origin. Controls: apparent mass/placement within the approved space, contraction amplitude, relaxation timing and censorship coverage. Do not move the chamber or alter flood timing to fit the asset.

## 5. Heavy object-local living censorship

The effect belongs on all three objects and nowhere else. Keep the global stationary Bayer treatment unchanged. Recommended candidate: an opaque material mask evaluated in stable object/rest coordinates, with a slowly changing pattern phase and value quantisation/blackened regions. Deformation should carry the mask with the tissue, or intentionally move it in a controlled local field. It must not swim in screen space when the player turns.

| Method | Decision |
| --- | --- |
| Per-object opaque shading mask/quantisation | Preferred first slice. Preserves depth, water visibility and silhouette while allowing dense moving censorship. |
| Alpha-discard stipple | Can be visually forceful, but cuts holes in depth and may break water/fog composition and outline readability. Not the default. |
| Fullscreen glitch or camera-attached censor rectangle | Reject: affects unrelated scenery, loses material identity and violates the local-effect requirement. |
| Dense noise used to hide unfinished geometry | Reject regardless of mechanical correctness. Anatomy must survive a diagnostic view without the effect. |

Preserve gross boundaries, major folds and motion legibility. A heavily censored object need not expose every anatomical detail, but it must remain unmistakably a brain, eye or heart. Tune pattern scale in native pixels at normal approach distances, checking 270p and 360p separately. Reject rapid high-contrast flashing, moire and an effect that disappears at the distance where the discovery is composed. Hold censorship behavior constant while judging a new anatomy model, then change its controls in a separate review when necessary.

## 6. Interaction typography and competing titles

Use the existing [Space Grotesk attribution](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/THIRD_PARTY_NOTICES.md): Florian Karsten, SIL Open Font License 1.1. There is no need to acquire a new font before testing the established one at native resolution. Keep the lower-screen centre and existing vertical intent. Start near the existing 12-pixel size; test actual readability rather than shrinking text to imitate a screenshot.

An E keycap should appear near the reachable item anchor, only for the current valid interaction candidate. A projected Control can be snapped to native pixels; [Godot's 3D text guide](https://docs.godotengine.org/en/4.7/tutorials/3d/3d_text.html) compares this with Label3D/TextMesh and notes the projection/occlusion work needed for 2D overlays. Use short opacity transitions, not large bouncing motion. Hide misleading prompts behind opaque obstruction as a presentation decision, but do not silently add a new interaction-occlusion rule to the established range/facing contract. The owning selection system must still decide what E does.

Remove unnecessary spawn movement instructions. Show the brief SPACE hint only on first actual swimming entry; preserve seen flags across wave crossings and reset. A roughly 0.75–1-second presentation is the user-directed target, to be tested for legibility. Truthful obstruction feedback must still outrank tutorial text. Do not keep reintroducing the hint when the player bobs at the surface. Keep item notices sparse, with no inventory checklist or achievement-style fanfare.

[Eclipsium's publisher page](https://www.criticalreflex.com/eclipsium) and [official game page](https://store.steampowered.com/app/2419670/Eclipsium/) are aesthetic references, not an asset source. Transfer restraint, contrast, withheld information and sparing text, not its artwork, symbols, anatomy or exact layouts. Trailer/GIF timing was not fully inspected here; no claim about its specific UI timing or rendering algorithm is used as a production requirement.

Compare the two requested title treatments in the same ordinary opening camera:

* **Actual spatial typography near the lighthouse:** Label3D or TextMesh with a real world-space anchor, scale, perspective and occlusion. The lighthouse's scaled-space representation makes placement nontrivial: use its established world-to-render ownership, not an unrelated screen-space imitation. Text must not cover the frozen crown or change its apparent scale. A camera-facing, fixed-size overlay should not be represented as a spatial title.
* **Brief cinematic overlay:** one restrained screen-space title, with a short fade and no input lock. Lower implementation risk and stable legibility, but less environmental integration. A proposed 2–3-second exposure is a preview hypothesis, not a requirement borrowed from Eclipsium.

Do not ship both by default. Present a matched pair and let Jeff choose. Controls are position, apparent size, exposure duration and opacity curve; do not redesign camera movement, lighthouse motion, music and menus to sell the title.

## 7. Proposed task order and gates

All tasks require a fresh authorized working baseline and user selection. Use NEW Codex chats for new primary objectives; Astra High for route/art/motion, Medium for the bounded UI implementation. At most one artistic correction per candidate, then STOP. The cards below are recommendations, not dispatch prompts.

**R5-A1: one contour-following switchback.** BASELINE: accepted timber module plus one measured problem joint. PRESERVE tread/material identity, forest character, R3 and player movement. MODIFY landing anchors, flight pitch/length, support contact and continuous guard alignment. FORBID whole-hill regeneration, hidden recovery teleports and unrelated materials. Acceptance: fixed ascent, landing, descent and side-support views; ordinary centre/edge/corner walking in both directions, with a bounded sprint/jump check. Reject visible floating, excessive post height, buried uphill edges and routine falls.

**R5-O1: one exposed eye hero.** First complete source/license/file intake, then neutral and in-boat previews from the same admitted source. PRESERVE the boat, its motion and interaction role. MODIFY only eye anatomy/material realization, bounded gaze/pulse and local censorship. Four controls are defined above. Evidence: close reachable view, normal approach, oblique silhouette, censored/uncensored diagnostic and a short motion clip at both target resolutions. STOP at archive ambiguity, inadequate anatomy or renderer sorting failure. No brain/heart replication yet.

**R5-O2/O3: brain, then entire heart, separate candidates.** Reuse only the censorship foundation actually accepted for O1; do not impose the eye's motion or wetness on the other organs. Brain needs a shore-distance reveal. Heart needs last-landing, swim approach, reachable binding and contraction views, plus a fixed camera showing the entire replacement footprint. Recover the old fork in rollback, including only its own colliders. The heart cannot pass by showing a close-up that hides the remaining fork.

**R5-U1: contextual prompt and one-shot hint.** Preserve selection, pickup and session/reset behavior. Controls: native font/keycap size, anchor offset, opacity duration and hint lifetime. Test out-of-range, facing away, competing items, blocked view, first swim, repeated crossing, pickup and P/R reset. Then submit the two title treatments as a separate U2 choice, not an automatic add-on.

Engineering checks before art review: parser/import validity, transforms/UV/material/culling sanity, one-pickup events, stable interaction anchor, minimum affected route/collision checks and actual renderer preview. Full route/ritual/reset/performance coverage follows explicit visual acceptance. Inspect existing `hill_route_test.gd`, `coastal_walk_test.gd`, `dive_relic_test.gd` and `drowned_chamber_test.gd` before use; old fork-shape assertions must not enforce a user-rejected visual identity, while reachability and ritual assertions remain important.

Record mesh/texture source hashes, triangle/material counts, deformation bounds, draw calls and frame-time deltas. No invented triangle budget guarantees quality. A source mesh with many disconnected medical components may need a simpler exterior export; a tiny mesh with inadequate silhouette is not a win. Test deformation culling and reimport behavior, especially the giant heart.

Rollback is per objective: retain existing hill waypoint/module source; keep old pickup wrappers and fork-only collision definition separately recoverable; keep UI changes separate from selection semantics. Never erase unrelated Nihei/Hydra work, change canonical status or infer approval from a successful import. ARTISTIC ACCEPTANCE requires Jeff's explicit decision on the actual gameplay packet; TECHNICAL PASS is a separate later disposition.
