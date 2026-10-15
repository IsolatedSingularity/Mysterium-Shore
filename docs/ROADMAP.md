# Mysterium Shore Roadmap

This roadmap keeps Mysterium Shore small enough to finish and deep enough to reward repeated exploration. It is a sequencing contract, not a feature wishlist. `roadmap_status.json` records the active phase and is the machine-readable gate between chats.

Current gate, 2026-10-15: R0–R3 retain their recorded technical PASS and scoped
artistic approvals, but the **Nihei-inspired chasm architectural successor to R3
is ARTISTIC HOLD, and blocks authorization of R4 implementation**. Its three
placement trials did not achieve both safety and convincing real-camera reveal.
No local diagnostic commit or artwork is admitted by this documentation update.
See [the 2026-10-15 decision](ROADMAP_DECISION_2026_10_15.md), the historical
[R3 closure](R3_ENTRANCE_SEAM_REPAIR_2026_10_12.md) and
[the earlier direction](ART_DIRECTION_ADDENDUM_2026_10_12.md).
This 2026-10-15 supersession governs future ordering; historical descriptions
inside R0–R3 remain as dated evidence, not current gates.

**User-approved sequence from here:** R4 whole-island atmosphere, R5 forest
staircase/uncanny collectibles/minimalist UI, R6 targeted horror sound design,
R7 Compatibility versus Forward+ experiment, R8 creature rig, R9 chase,
R10 advanced spatial audio, R11 island expansion, R12 release.

**Immediate research:** R4, R5 and R6 only. R7–R12 research is explicitly
postponed to a later session, not forgotten. The user hopes to reach a
resumable R6 checkpoint on 2026-10-15 before a hiatus; no calendar target
overrides art approval, engineering safety, one-objective-per-pass or
the Nihei pre-R4 gate.

## Working rule

One implementation chat gets **one primary phase objective**. Do not combine a lighthouse redesign, flood rewrite, stair rewrite and audio pass merely because the model can discuss all of them. A phase may include adjacent work required to make that objective correct, testable and coherent, but unrelated polish waits.

Each phase has an entry state, deliverable, evidence and exit gate. Do not begin the next phase while a blocking acceptance item remains open unless the item is explicitly documented as deferred and nonblocking.

Suggested model effort is a budget guide:
- **Astra Medium:** ordinary multi-file implementation, tests, cleanup and bounded refactors.
- **Astra High:** new spatial/visual architecture, difficult geometry, procedural animation, subtle rendering failures or independent review.
- **Low:** mechanical cleanup after the design is already fixed.
- Do not use Ultra/Max as the normal path.

## Global artistic and production rules (2026-10-15)

The intended experience is one implied machine–flesh–lighthouse phenomenon,
with ambiguity and minimal exposition. Build tension through believable
environmental cause/effect, scale, spatial transitions, restraint and silence,
not generic horror props, a collectible checklist or explanatory lore.

**Asset-first and research-first:** before building recognizable props, industrial
assemblies, biological organs, stairs or machinery, inspect actual professional
existing meshes/kits, PBR textures, trim sheets and materials. Check author, URL,
exact downloadable version, compatible license, texture rights and attribution.
Use proven construction/rendering/sound methods and Godot 4.7 documentation.
Geometry generation suits continuous terrain, topology and bespoke connectors,
not primitive placeholders passed off as finished architecture.

**One representative slice before replication:** in each perceptual pass, state
BASELINE, PRESERVE, MODIFY, FORBID, ACCEPTANCE VIEWS and STOP CONDITION.
Show matched actual-renderer 270p/360p screenshots and short clips for animation;
audio needs retained headphone-listening evidence. Tests measure engineering
constraints, not horror or material quality. One candidate, at most one bounded
artistic correction, then STOP for explicit user judgment. Freeze only the
properties the user actually accepts.

**No forced completion:** authorized breadth-first sampling can yield
PROTOTYPE, APPROVED FOUNDATION or explicit DEFER without implying phase PASS.
Continue to later work only if blocking gates have actually been met or the
user expressly approves a scoped, nonblocking deferral. Keep positive and
negative evidence and a resumption packet before any hiatus.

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

## R4 — Whole-island atmosphere and material realism

**Primary objective:** make all currently explorable areas feel like one
physically credible storm-soaked, decaying island. This is a VISUAL/ENVIRONMENTAL
phase on the existing Godot Compatibility renderer, not R7's renderer test or
R6's sound-design phase.

**Suggested effort:** Astra High for initial water/atmosphere technique and
visual judgments; Medium for bounded follow-ups.

Research actual coastal storms, rain/wet-surface response, fog layering,
underwater optics and strong published renderer examples before choosing effects.
Work in small independent slices rather than replacing all systems together.

- Ocean and red water: from above, nearby submerged forms must remain partially
  legible with depth-dependent translucency, restrained moving highlights and
  distortion while deeper water stays threateningly dark. Crossing the rendered
  surface with the CAMERA should be immediate and stable, including repeated
  crossings; reuse the established single water-state/optics ownership.
- Rain: physically coherent distant streaks, nearby impacts, wet contact response,
  camera/lens effects and shelter behavior. No indiscriminate rain deep in the chasm.
- Fog/weather: coherent moving coastal banks, localized attenuation at chasm rim,
  enclosed galleries and red basin, near-ground readability and oppressive scale.
  Preserve the established pixel/dither character and focal silhouettes.
- Materials: rock, rusted industrial metal, vegetation, road, sand, wetness and
  water margins should have correct authored texture scale, roughness, geometry
  transitions and believable response at walking distance.

**PRESERVE:** approved R1/R2 art and ritual, R3 protected staircase/rails,
route/collision, water physics/containment, 69-degree FOV, approved 0.80 coast
dither and 480x270 presentation. Do not redesign architecture, collectibles,
UI, audio or lighthouse behavior in this phase.

**Initial proof:** before global roll-out, show one strong island coastal
weather/material slice plus matched dry/sheltered/chasm/water-crossing views as
applicable. Measure nearby foot visibility and performance; compare real
motion captures. Human artistic approval precedes broad application.

**Exit gate:** coherent atmosphere throughout all existing island zones, no
black-tarp or pasted material effect, no boundary/shelter artefacts, accepted
gameplay views and retained technical constraints. Do not mark PASS merely because
a shader compiles or a renderer test reports success.

## R5 — Forest ascent, uncanny collectibles and minimalist UI

**Primary objective:** improve the player-scale journey, interaction legibility
and memorable discoveries without adding a conventional HUD or formal menu.
Split this milestone into independently reviewable forest-route, biological
relic and interface/title candidates. Do not bundle them into one Codex pass.

**Suggested effort:** Astra High for route composition and photorealistic hero
assets; Medium for bounded UI/interaction implementation.

Forest ascent: keep the existing individual wooden stair model/style where it
already looks good, but revise the unnaturally rigid diagonal up-and-back
route to trace plausible mountain contours and use credible hillside
construction. Study real steep coastal paths, switchbacks, anchors, stringers,
landings and handrails. Prevent routine edge falls and the current punitive
fall-to-bottom retrace; do not hide a teleport or alter unrelated R3 chasm
stairs. Add contextually justified local support/erosion/maintenance elements,
not arbitrary dressing. Acceptance requires ordinary player ascent AND descent,
edge/corner behavior and fixed on-foot screenshots.

Three existing pickup roles receive new anatomical **hero objects**:
- Near the shore, a clearly recognizable, oversized, subtly miscolored brain.
- On the boat, an exposed photorealistic human eye with violent, irregular
  searching gaze and pulsing. Do not encase it in glass or a radio.
- At the bottom of the chasm, replace the entire monumental buried relic
  silhouette with one gigantic living collectible heart that visibly contracts
  and swells. The heart is the object itself, not a small item inside the
  previous monolith.

All three MUST retain deliberate, heavy **object-local moving dithering /
uncanny censorship**, without making their silhouette unreadable or spreading
the effect across the screen. Source professionally authored anatomy/material
where compatible; do not promote crude primitives or smooth blobs as hero art.
Support one discoverable pickup each, preserving existing interaction reach,
ownership, ritual binding, flood timing, resets and progression; use restrained
diegetic lighting rather than loot beacons. Audio beyond necessary provisional
interaction feedback is assigned to R6.

Interface: no opening movement tutorial, generic inventory screen, permanent
HUD, settings menu, save/load system or conventional main/pause menu is
authorized. Rework existing brief lower-screen hints to use small animated
dither/flicker entrances and readable fades without visual clutter. A small
floating font-consistent outlined/ASCII-style E cue appears only near a
genuinely interactable and reachable object. Water/SPACE hints should be
minimal, roughly 0.75–1 second once, not every boundary crossing. Preserve
truthful obstruction feedback. Aesthetic inspiration may draw from
Eclipsium's restraint, without copying proprietary interface art.

Title treatment: produce TWO actual in-game renderer candidates, (A) giant
spatial lettering integrated into the lighthouse scene and (B) transient
cinematic flat title overlay, with a restrained onset sound concept. Compare
composition and legibility; choose a recommended direction with user review.
No conventional splash menu or delayed forced tutorial.

**Exit gate:** forest path looks and traverses credibly; all three items are
recognizable, disturbing, animated and visually accepted; interactions and
ritual remain valid; sparse UI/title read naturally in actual play and do not
distract or mislead. Freeze accepted traits independently.

## R6 — Targeted horror audio craftsmanship

**Primary objective:** close specifically identified acoustic gaps using
convincing recorded/constructed sounds, intentional spatial cues and mix
restraint before the later advanced R10 headphone-localization phase.
Treat each source family as a separate bounded recording/design/listening pass.

**Suggested effort:** Astra High for sound-source research and design, Medium
for bounded integration and runtime verification.

Priority sources:
- Deep physically credible strain, sliding mass and articulation when the
  principal lighthouse initially descends/turns to observe the player.
- Stronger, deeper movement/state-correlated blue-aftermath lighthouse voices
  and structural responses, not arbitrary one-shot noise.
- Rain hitting road, soil, timber, metal and other context-appropriate ground
  surfaces, with convincing close/remote and shelter transitions.
- Material/contact-sensitive footsteps: asphalt road, sand, water/wading,
  industrial steel steps, wooden forest stairs and grass. Real player contact
  and motion must drive triggering, not raw movement input when blocked.
- Natural wind beds shaped by open coast, hillside and enclosed spaces.
- Chasm red-liquid drips, subtle slosh and intermittent resonance. At its
  bottom, several distinct low-level whisper layers with independent timings,
  varied proximity and long uncomfortable silent gaps, not a repetitive sample.

The new brain, eye and heart merit individual animated near-field/collection
sound signatures, matched to their actual biological motion and interaction.
These may start as source/character design, then be finalized here after R5.

**Audio source bar:** search inspectable professional free, no-signup compatible
field recordings and established recording/synthesis methods before designing.
Keep precise file/version/author/rights/provenance and preserve attribution.
When authored synthesis is justified, use a proper toolchain (for example,
SuperCollider), modulation and multiple spectral/material layers; never
treat a seconds-long narrow-band Python tone or a generic bad sample as
finished sound.

Use existing spatial/audio-state ownership and restrained gain; R10 remains
the separately gated HRTF/SAF integration, not automatically included.
For each sound family, provide dry/reference samples, isolated listening
stem, actual post-limiter in-game stereo capture, spectrum/clipping checks,
event timing and subjective headphone review. Tests cannot declare scary audio.

**Exit gate:** all identified hero and surface sounds are professionally
convincing in gameplay, avoid tiresome loops and mask neither movement nor
the intended silence; user expressly accepts the audible result.

## R7 — Compatibility versus Forward+ rendering experiment

**Primary objective:** AFTER R4–R6 are reviewed, determine whether Forward+ materially improves fog/water/chasm presentation without sacrificing the established low-resolution aesthetic or target performance.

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

**Sequencing:** no Forward+ research or production migration in the immediate R4–R6 research sprint. Compare against R4's accepted Compatibility presentation, not an earlier/unfinished atmosphere candidate. Record promotion or rejection without forcing a renderer switch.

## R8 — Encounter asset admission and creature rig, phase 1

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

## R9 — Creature locomotion/chase, phase 2

**Primary objective:** only after R8 is accepted, allow the creature to locomote through selected island spaces after a deliberate trigger such as contact/close encounter.

**Suggested effort:** Astra High.

Use procedural foot targets/joint constraints and navigation appropriate to the authored spaces. Do not build a generic combat AI. The chase should preserve horror pacing and never require procedural legs to solve arbitrary terrain they were not designed for.

**Exit gate:** selected route chase is stable and frightening in playtest; no obvious foot skating, impossible self-collisions or navigation thrash.

## R10 — Spatial audio hero-source integration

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

## R11 — Dense island expansion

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

## R12 — Release hardening

**Primary objective:** distribution correctness after the experience is worth packaging.

**Suggested effort:** Astra Medium/Low.

Includes clean export, attribution, exact engine/runtime checks, resource/package audit, fresh QA evidence, performance views and launcher/export verification.

**Hiatus preparation:** before a user-directed pause after R4–R6 or any later point, preserve a short accurate resumption packet: canonical and active remote SHAs, local/unpushed work reported but not verified by browser, installed build identity, accepted artistic traits, rejected candidates, open gates, QA limits, asset provenance, research deferred and exact next safe bounded objective. This does not imply R12 release closure.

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
