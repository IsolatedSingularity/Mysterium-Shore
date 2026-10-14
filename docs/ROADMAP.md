# Mysterium Shore Roadmap

This roadmap keeps Mysterium Shore small enough to finish and deep enough to reward repeated exploration. It is a sequencing contract, not a feature wishlist. `roadmap_status.json` records the active phase and is the machine-readable gate between chats.

Current R3 gate: staircase structure approved; technical **PASS** after the local
entrance repair. See [closure](R3_ENTRANCE_SEAM_REPAIR_2026_10_12.md)
and [approved successor direction](ART_DIRECTION_ADDENDUM_2026_10_12.md).
Neither this record nor R3 PASS automatically authorizes R4 or those
successors. R4–R10 and their existing gates remain unchanged.

Current separately authorized objective: [industrial chasm revision](INDUSTRIAL_CHASM_V2.md).
CHASM V2 REJECTED BY USER: primitive construction is a visual regression.
Runtime reverted at `0dab9cd`; active source again matches the preserved V1
installation and passes the normal launcher identity check. No V2 push/install.
Disposition: REVISE current phase using licensed authored assets and materials.
Asset sourcing has begun; the main architectural kit remains unresolved.
Hydra remains FOUNDATION FROZEN. R4 remains NOT OPEN.

Development states: PROTOTYPE explores a system; FOUNDATION FROZEN preserves its
architecture/core design with a refinement backlog; PRODUCTION ACCEPTED requires
complete artistic, audio, interaction and technical acceptance. Deferred artistic
debt does not block separately authorized exploration. Dangerous mechanical or
downstream-breaking failures still block it.

## Working rule

One implementation chat gets **one primary phase objective**. Do not combine a lighthouse redesign, flood rewrite, stair rewrite and audio pass merely because the model can discuss all of them. A phase may include adjacent work required to make that objective correct, testable and coherent, but unrelated polish waits.

Each phase has an entry state, deliverable, evidence and exit gate. Do not begin the next phase while a blocking acceptance item remains open unless the item is explicitly documented as deferred and nonblocking.

Suggested model effort is a budget guide:
- **Astra Medium:** ordinary multi-file implementation, tests, cleanup and bounded refactors.
- **Astra High:** new spatial/visual architecture, difficult geometry, procedural animation, subtle rendering failures or independent review.
- **Low:** mechanical cleanup after the design is already fixed.
- Do not use Ultra/Max as the normal path.

## R0 — Baseline consolidation and design contracts

**Primary objective:** establish one authoritative project map, world-design vocabulary and regression contract on the latest known-good main baseline.

**Suggested effort:** Browser/Pro review first, then Astra Medium for implementation.

Work:
- Reconcile `PROJECT_MAP.json`, `docs/ARCHITECTURE.md`, this roadmap, `docs/WORLD_DESIGN.md`, `docs/CONTRACTS.md` and `docs/world_layout.json`.
- Preserve the current island, encounter, score, ritual and QA work. Do not broadly refactor runtime systems.
- Establish the exact approved Godot 4.7.1/Jolt/runtime baseline and clean-clone validation.
- Remove only conclusively obsolete handoff/scaffolding that is superseded by the roadmap or Git history.
- Record the current static, unit, smoke and key route baseline before structural implementation.

**Exit gate:** repository guidance has one consistent source of truth; static validation passes on a clean checkout; the core runtime baseline is reproducible; no player-facing redesign has slipped into this phase.

## R1 — Lighthouse articulation and megalophobia

**Primary objective:** make the principal lighthouse read as an impossible, articulated observer without self-intersection, crown squash or arbitrary thickness inflation.

**Suggested effort:** Astra High.

Design:
- Keep camera-relative/scaled-space rendering unless evidence shows a better approach.
- Decouple nominal height, radial thickness, distance, lantern size and apparent screen occupancy.
- Replace the single giant continuous bend with an articulated hierarchy: foundation/lower body, a small number of spine sections, neck/upper articulation, rigid lantern/crown, explicit optical `WatchOrigin`, beam.
- The **lantern room itself** is the head. It tilts/rotates toward the player. The beam originates from the optical center, not the roof tip.
- Crown local proportions stay rigid through every watch/finale state. No shrink, squash, shear or “hammered-flat” silhouette.
- During the ritual, the lighthouse may dominate a very large fraction of the visible sky. Megalophobia is intentional. Do not make it politely building-sized.
- The finale may bring the lantern toward/over the chasm, but should articulate into the view rather than translate a huge chunk of the upper tower through the shaft.
- The giant beam can become overwhelming and fill much of the frame when intentionally staged; it should not be an accidental geometry/clipping bug.

Evidence:
- Unit checks for rigid crown dimensions/orientation basis and CPU/GPU articulation agreement.
- Multiple real renderer reference views across watch states and player positions.
- A human-approved “megalophobia reference set” becomes the visual baseline. Screen occupancy is then measured against those frames rather than inferred from adjectives.
- Moving-player beam/WatchOrigin alignment remains tested.
- Performance remains within the existing target on the target machine.

**Exit gate:** approved frames make the player feel ant-scale; crown never deforms; beam originates from the lantern; no self-clipping or culling artifacts in tested views.

## R2 — Chasm flood as a real water volume

**Closure, 2026-10-12: R2 PASS.** The user explicitly accepts the revised skyline
and complete R2 artistic presentation. `R2_TECHNICAL_CLOSURE_2026_10_12.md`
records fresh integrated journey, cancellation, input and performance checks,
plus exact-source reuse of water/optical/audio/skyline evidence. Runtime unchanged.
R3 is next-authorized, **NOT OPEN**, pending Browser coordinator verification
and safe canonical fast-forward. Gallery architecture, supports, rails and cables
belong to R3; minor artistic refinements and 144-fps stretch are nonblocking.
All prior candidate/blocking statements below are historical and superseded.

**Destruction/aftermath revision, 2026-10-12:** `R2_DESTRUCTION_AFTERMATH_2026_10_12.md`
records the successor candidate, new stone recordings and irregular skyline.
The principal lighthouse and liked aftermath scale stay frozen. User visual/audio
review, the obscured blackened identity and integrated closure remain open.
No R2 PASS or R3.


**Integrated climax candidate, 2026-10-12:** the user explicitly unlocks ritual
mix/timing, both water undersides, authored masonry release and twelve aftermath
proxies. `R2_CLIMAX_2026_10_12.md` records the single candidate and review gate.
Principal R1 geometry, 69-degree FOV, chamber and wave/boundary equations remain
frozen. No R2 PASS or R3; gallery coherence and full integrated closure remain blocking.


**Water-response revision, 2026-10-12:** the user provisionally preserves the
reconstructed chamber and unlocks ascent/carrier response, first-frame immersion,
constant 69-degree FOV and camera-depth dithering. This successor stops at visual
review. Authored finale break-off and aftermath megalophobia are explicitly
reconfirmed OPEN/BLOCKING alongside the other R2 gates.

**User-authorized scope expansion, 2026-10-12:** reconstruct the drowned chamber
as deep sediment, submerged maintenance stairs, a buried monumental relic and
playable underwater presentation with fading hints. This candidate stops at
visual review. Water realism/flood pacing and existing mix suppression, upstream
architectural coherence, authored finale wall break-off, aftermath-tower scale,
and subsequent integrated closure remain **OPEN/BLOCKING before R2 PASS**.
See `R2_DROWNED_CHAMBER_DESIGN_2026_10_12.md`. Earlier water approval is a rollback
reference; the latest user direction reopens realism/pacing. R3 retains its separate
traversal/safety identity; no later phase is opened by this expansion.

**Primary objective:** replace the visual impression of a rising square tarp with wall-to-wall water filling the actual chasm chamber.

**Suggested effort:** Astra High for design/first implementation, Medium for follow-through.

Design:
- `ShoreRedSeaState` remains the single physical height/state owner.
- Introduce a water-volume representation whose visible perimeter follows the excavated shaft/chamber cross-section at the current height.
- The surface may be procedurally generated from the existing chasm geometry; do not duplicate a second unrelated shaft equation.
- Rising water must remain visually sealed against the walls over the full flood range without obvious square boundaries, dry wedges or external spill.
- Preserve player transport, free look, cancellation, reset, swimming and the ritual's one-owner state machine.
- Underwater presentation and material mapping must remain stable while the surface rises. No UV stretching, texture swimming or sudden lighting-space errors.
- The lighthouse finale is staged against this volume, not used to conceal flood defects.

Evidence:
- Sample perimeter/seal checks at several flood heights.
- Existing ordinary-input ritual journey plus cancellation phases.
- Fresh above-water, surface-crossing and underwater captures throughout the rise.
- Human review of the full sequence, not only endpoint screenshots.

**Exit gate:** the chamber visibly fills; player is carried as intended; perimeter/materials remain coherent through the rise; reset is exact.

## R3 — Descent traversal and stair architecture

**Architectural candidate, 2026-10-12:** R3 opened from canonical `1133bcb`.
`R3_ARCHITECTURE_2026_10_12.md` records the gallery framing, cable route and
terminal connection candidate. REVISE pending USER VISUAL REVIEW; full technical
closure follows approval. No R3 PASS or R4 work.

**Transferred from R2 by user decision, 2026-10-12:** resolve remaining gallery
and structural coherence of supports, landings, rails and cables as part of this
stair architecture/traversal objective. Preserve the accepted R2 destruction and
climax while doing so. This transfer does not open R3 before the R2 closure gate.

**Primary objective:** make the 112 m descent feel like credible, safe industrial architecture while retaining smooth horror pacing.

**Suggested effort:** Astra Medium.

Direction:
- Prefer **smooth traversal** over forcing the player to physically bump over hundreds of individual risers.
- The visible staircase must still read as real treads, landings, stringers, brackets and continuous guards.
- The hidden/support collision may remain smooth if it faithfully follows the authored route and does not create visible floating, shortcuts or fall hazards.
- Increase safety/readability where the current route is frustrating. Intentional exposed moments are allowed, accidental easy falls are not.
- Keep the route's overall identity and return path.

Evidence:
- Ordinary-input down/up traversal, center and edge lanes, sprint and bounded jump-spam where relevant.
- No snagging, tunnelling, unintended falls or footstep/head-bob desynchronization.
- Renderer review from walking height, especially turns and landings.

**Exit gate:** full descent and return are boringly reliable mechanically and still oppressive visually.

## R4 — Forward+ rendering experiment

**Primary objective:** determine whether Forward+ materially improves fog/water/chasm presentation without sacrificing the established low-resolution aesthetic or target performance.

**Suggested effort:** Astra Medium.

This is an **A/B experiment, not a migration**.

Compare the same project/cameras under Compatibility and Forward+:
- outdoor coast/fog,
- chasm rim,
- deep gallery,
- red sea,
- flood climax,
- lighthouse watch,
- 270p and 360p presentation.

Investigate only features that matter here, especially volumetric FogVolume and SSR/reflection behavior. Preserve dithering/tonal treatment as the artistic baseline.

**Promotion gate:** Forward+ must produce a clear visual benefit in reviewed frames, introduce no unacceptable dithering/pixel-style regression, and remain compatible with the existing 144 fps stretch target in representative views on the target machine. Otherwise close the experiment and keep Compatibility.

## R5 — Water, fog and chasm material cohesion

**Primary objective:** make the existing world surfaces feel materially related and physically convincing.

**Suggested effort:** Astra Medium.

Work may include:
- ocean/red-water shading and near-shore transitions,
- fog zoning between coast, mouth, gallery, basin and future tunnels,
- rock/metal/wetness scale consistency,
- reflection/normal response,
- artifact cleanup where procedural geometry meets authored props.

Do not expand the map during this phase.

**Exit gate:** key materials survive close inspection and transitions without “tarp”, pasted-texture or mismatched-scale impressions.

## R6 — Encounter asset admission and creature rig, phase 1

**Primary objective:** establish a reusable encounter/character path, then improve the forest witness without turning it into a full enemy.

**Suggested effort:** Astra High for the first rig/behavior design; Medium after the architecture is proven.

Rules:
- For ordinary recognizable assets such as humanoids, chairs, crates or mine props, search approved CC0/compatible sources before constructing crude primitives.
- Record source/license/provenance before runtime admission.
- Custom shaders/material treatment may unify an admitted asset with Mysterium's visual language.
- Bespoke impossible architecture and alien forms can remain procedural.

Witness phase 1:
- Build/admit a simple skeleton suitable for constrained procedural motion.
- Use Godot IK/skeleton modifiers where appropriate rather than hard-coded animation clips for every pose.
- First behavior is subtle: delayed head/limb correction, contortion, weight shift and unseen repositioning.
- It remains primarily an encounter, not a chasing NPC.

**Exit gate:** motion is unsettling, bounded, physically legible and does not look like random bone noise.

## R7 — Creature locomotion/chase, phase 2

**Primary objective:** only after R6 is accepted, allow the creature to locomote through selected island spaces after a deliberate trigger such as contact/close encounter.

**Suggested effort:** Astra High.

Use procedural foot targets/joint constraints and navigation appropriate to the authored spaces. Do not build a generic combat AI. The chase should preserve horror pacing and never require procedural legs to solve arbitrary terrain they were not designed for.

**Exit gate:** selected route chase is stable and frightening in playtest; no obvious foot skating, impossible self-collisions or navigation thrash.

## R8 — Spatial audio hero-source integration

**Primary objective:** integrate genuine headphone localization only after Horror-Audio produces a perceptually convincing renderer.

**Suggested effort:** High for the integration boundary; Medium afterward.

Order:
1. Finish the blind SAF/HRTF listening decision in Horror-Audio.
2. If accepted, expose the smallest realtime source-to-ears boundary.
3. Integrate exactly one Mysterium hero source first, such as witness/monster breathing.
4. Verify moving front/rear/left/right/elevation/near-field behavior with the actual game listener.
5. Consider Steam Audio or geometry-aware propagation only if mines/tunnels need occlusion, transmission and reflections beyond the narrow SAF path.

Do not claim spatial success from stereo level differences alone.

**Exit gate:** with eyes closed on the intended headphones, the listener can repeatedly localize the hero source well enough to justify production use.

## R9 — Dense island expansion

**Primary objective:** add depth to the same island without turning the project into a sprawling game.

**Suggested effort:** Medium for established modules; High for a new traversal/encounter architecture.

Candidate spaces: mines, service tunnels, buried chambers, elevated interiors, nearshore/underwater routes and eventually a lighthouse interior. A lighthouse interior may use a near-origin interior representation/transition while remaining fictionally the same lighthouse and island.

Every new branch must declare:
- how it is discovered,
- whether it reconnects or ends in a memorable reveal,
- its visual/acoustic identity,
- which existing landmark anchors orientation,
- its traversal contract,
- why the space exists without relying on a filler puzzle.

No new islands, planets or generic level-select worlds.

## R10 — Release hardening

**Primary objective:** distribution correctness after the experience is worth packaging.

**Suggested effort:** Astra Medium/Low.

Includes clean export, attribution, exact engine/runtime checks, resource/package audit, fresh QA evidence, performance views and launcher/export verification.

## Moving between phases

At the end of each implementation chat, record:
- baseline commit,
- final commit,
- what changed,
- exact checks run,
- fresh visual/audio evidence where applicable,
- human decisions that became authoritative,
- remaining limitations,
- explicit disposition: **PASS to next phase**, **REVISE current phase**, or **DEFER nonblocking issue**.

Never infer acceptance from a green test when the acceptance criterion is perceptual. Never make ten unrelated improvements in one prompt to “use” a stronger model.
