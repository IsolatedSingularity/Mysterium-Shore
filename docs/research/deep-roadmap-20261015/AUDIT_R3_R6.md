# Audit: is the existing research actually useful?

2026-10-15. Scope: research quality, not acceptance of visuals, recordings, imported assets or implementation. Read [the current index](../README.md) and [the Nihei reset](../../R3_NIHEI_ARCHITECTURE_RESET_2026_10_15.md). Audited documentation/source base: `c7f6fc3f481818babdfdf9180b826ec005dd9e0e`; separate Nihei packet: `e8557f45596292f4ce40ea42655f4cd8b3e6922e`.

## Overall disposition

**KEEP the R4-R6 dossiers as substantive research foundations; REVISE the unresolved environmental and architectural reasoning before implementation; HOLD all artistic and asset-admission claims.** The dossiers are not merely link lists. They identify real source owners, expose integration hazards, compare approaches and name bounded first proofs. Their main deficit is not a lack of words or tests: several real-world causal relationships and principal asset choices still end at proposals. This extension fills those arguments, while preserving honest gaps.

### R4: strong technical research, not yet an optical solution

The [R4 dossier](../r4-r6-20261015/R4_ATMOSPHERE.md) correctly distinguishes the opaque water tops, underside interface and subsequent fog. It preserves CPU/GPU wave ownership and treats screen-copy/depth ordering as a design constraint. It also separates wet-material absorption from surface-film response and proposes shelter-aware rain instead of a global effect. Those are useful, nontrivial implementation inputs.

What remains unresolved is the actual composition of air and water along a viewing ray, including grazing views, foreground intersections, sky/no-hit depth, transparent objects, and the first crossing frame. Beer-Lambert is not a complete renderer: the attenuated background must be the correct scene sample, in the correct color space, over the correct segment, without fog being applied twice. A polished screenshot above one flat pool cannot settle this. The original W1/W2 optical canaries remain necessary. The new [R7/physics dossier](R7_RENDERING_PHYSICS.md) also identifies version-sensitive depth reconstruction and controlled renderer comparison.

The material list is useful but does not establish a believable landscape. Rain, puddles, soil, exposed rock, vegetation and timber should agree about where water goes, what is sheltered, and what was maintained. The [site dossier](FOREST_COAST_SITE.md) provides that missing causal model. It does not authorize replacing the approved forest or simulating a complete ecosystem.

### R5: credible route/anatomy direction, incomplete environmental and asset proof

The [R5 dossier](../r4-r6-20261015/R5_ASCENT_ITEMS_UI.md) distinguishes the liked timber construction from the unsatisfactory global switchback layout. It preserves interaction identities and correctly makes the giant heart a whole-object replacement, not a small organ placed inside the old fork. Object-local censorship is treated separately from underlying anatomy. This is meaningfully better than 'scatter trees, import an organ and pulse its scale.'

The forest section nevertheless needed a site history, canopy/understory relationships, substrate and exposure, drainage and maintenance logic. Those are now expanded in the site dossier. A reference to coastal paths is not enough unless it changes where a landing, culvert, support or plant patch belongs.

MakeHuman/MPFB and HuBMAP are **foundations/reference leads**, not verified finished photoreal brain, eye and heart heroes. An anatomical segmentation may not have a useful exterior, deformation topology or production material. A realistic screenshot does not establish its texture rights. A procedural sine wave does not establish biological motion. The first organ still needs neutral-lit shape inspection, ordinary low-resolution game lighting, and a short uncensored motion inspection before the approved object-local treatment is applied. No new physiological simulation is required or implied. Eye saccades/holds, regional brain movement and asymmetric heart contraction remain authored behavior hypotheses to compare visually, not claims of measured physiology.

The sparse UI proposal is already suitably bounded. Do not inflate it into a new menu, inventory, save system or global post-process. Tiny text must remain readable at the actual viewport; a styled 4K mockup would not answer the question.

### R6: strong production-method research, listening and source gaps remain

The [R6 dossier](../r4-r6-20261015/R6_SOUND_DESIGN.md) recognizes the genuine existing SuperCollider instruments and contact-driven footstep variants. It avoids the inaccurate claim that all prior audio is simplistic synthesis. Its division between captured material identity, offline authored body/strain and game-state timing is sound. Frictional's [first-party SOMA sound account](https://frictionalgames.com/2015-09-soma-behind-the-sound/) supports the importance of real room, contact and underwater perspectives. It is a production reference, not an invitation to copy their recordings or their thousands-of-assets scale.

The missing sand bank, material-specific rain, independent quiet whispers and tissue recordings are real work, not solved by the Sonniss landing page. Existing preview MP3s are not original WAVs; custom library licenses are not CC0. No new sound was auditioned in either browser research pass. Thus KEEP the methods, HOLD source/admission and listening claims.

Treat proposed sub-bass ranges and pitch ratios as audition starting points, never acceptance criteria. A source can be massive without continuous sub-bass; a quiet whisper must not be normalized into a foreground voice. The test is whether source character, movement and silence communicate the intended event in the actual mix. R10 remains separate. Its external blind-listening dependency is still pending in the inspected Horror-Audio state, as detailed in the [R10 dossier](R10_SPATIAL_AUDIO.md).

### Nihei: substantial diagnostics, unresolved architectural conception

The [pinned design packet](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/e8557f45596292f4ce40ea42655f4cd8b3e6922e/docs/reviews/nihei-reveal-research-20261015/design.md) is valuable: exact C-envelope dimensions, semantic occlusion, mixed structural/service batches, historical draw inflation, and explicit asset gaps. Its proposed image-coverage and draw budgets are hypotheses, not achieved artistic results. The failure was not a lack of engineering measurements. It was assuming that a chamber designed inside one surviving envelope would automatically resolve the whole shaft's composition.

The reset correctly rejects that jump. Keep A/B/C negative evidence, the approved stairs/rails/contacts, and the requirement for two topology-led compositions. Add a plant-wide flow/load/maintenance graph before another module. The [architecture/map dossier](R3_R11_ARCHITECTURE_MAP.md) converts real cavern references into observable relationships: related spaces of unequal function, supported conduits, crane extraction clearance, thick civil openings and a coherent return view. It does not approve C, select a new cavity or authorize excavation.

## What now constitutes research completion for a task?

An agent must be able to answer: what specific observed relationship does this design reproduce; which existing owner/state controls it; what asset or technique was selected and why; what would falsify the choice in ordinary play; and what remains unverified? If the answer is still 'more props/fog/noise will probably help', the task is not ready for substantial implementation. Conversely, do not repeatedly reopen a settled technique merely to pad a research section. Resolve the actual uncertainty, build one convincing authorized sample, and stop for review.
