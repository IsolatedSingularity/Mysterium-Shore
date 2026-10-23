# Mysterium Shore Roadmap

**Future-phase correction (2026-10-23):** [dated user decision](ROADMAP_AMENDMENT_2026_10_23.md) puts **R7 engineering/repository upkeep immediately after R6**, followed by **R8 Compatibility/Forward+ experiment** and the combined **R9 creature design/rig/animation/optional chase** milestone (R9-A foundation, R9-B pursuit after approval). R10–R12 are unchanged. R7 includes evidence-based retirement of abandoned worktrees, branches and local bloat with preservation/approval gates. R5-A continues separately; no future implementation phase is opened and the user-directed hiatus after R6 remains. [R7 upkeep research](research/R7_ENGINEERING_UPKEEP_2026_10_23.md). This future numbering supersedes dated 15 October phase labels, not frozen art, historical reports or local installed-build authority.

This roadmap keeps Mysterium Shore small enough to finish and deep enough to reward repeated exploration. It is a sequencing contract, not a feature wishlist. `roadmap_status.json` records the active phase and is the machine-readable gate between chats.

Current authority, 2026-10-16: `main` is the sole integration authority for the latest viable playable development version. Integration is not artistic acceptance or phase closure. The installed-equivalent A/Hydra runtime is `62b8e08a73742c7e4c6c0ff1046d95c30bea3875`; preserve its ocean/red water, lighthouse/Hydra, score, ritual/flood/reset and stairs/rails/collision. See `MAIN_CONSOLIDATION_2026_10_16.md` for provenance and verification.

R4-B `4b18999843cf1aef0eba1be479415f960f42e14f` remains excluded on TECHNICAL HOLD: repeatable first-use stalls up to 608 ms and a startup overlay error; puddles, drainage and wet-metal art remain incomplete. R4-A optical debt, reported boat visibility and stair/wall flicker remain unresolved. Nihei architecture is rejected. Architecture retry and elevator design wait until AFTER R6 and a new design review; only then may an elevator replace playable stairs. Preserve stairs and dependencies in Git and rollback evidence. Hydra is FOUNDATION FROZEN with refinement deferred. No R4-B repair or R5 implementation is authorized by this consolidation.

Sequence (2026-10-23 future amendment): R4 atmosphere; R5 ascent/organs/UI; R6 targeted audio; R7 engineering/repository upkeep; R8 renderer experiment; R9 creature. Historical acceptance records retain their original scope. Older canonical/browser/task branches and dated instructions below are historical or candidate evidence, not competing integration authorities.

Historical October 15 decisions and the scoped R0-R3 technical closures remain in their dated reports and Git history. Research across R4-R12 remains available in [the research index](research/README.md); it does not authorize implementation.

Development states: PROTOTYPE explores a system; FOUNDATION FROZEN preserves its
architecture/core design with a refinement backlog; PRODUCTION ACCEPTED requires
complete artistic, audio, interaction and technical acceptance. Deferred artistic
debt does not block separately authorized exploration. Dangerous mechanical or
downstream-breaking failures still block it.

## Working rule

**Before EACH Rn-A/B Codex prompt, Browser first reviews phase-specific research/source/constraints, asks up to three relevant clarifying questions and offers optional approaches, then waits for Jeff's direction; this consultation is not a third subtask.** The current [R4-B/R5/R6 research consultation](research/r4-r6-20261015/R4B_R5_R6_BROWSER_CONSULTATION_20261015.md) keeps source-backed performance and acoustic options distinct from implementation authorization.

**Maximum TWO substantive implementation passes per roadmap phase: Rn-A and Rn-B.** Each Astra High pass should deliver a coherent, ambitious half-phase objective with multiple related components as needed. Old letter-number work-item names in research dossiers are internal acceptance criteria, **not separate task dispatches**. Do not add many micro-handoffs, nor combine unrelated roadmap phases; if a half fails a real safety/art gate, STOP for Jeff rather than creating an automatic third attempt.

Each phase has an entry state, deliverable, evidence and exit gate. Do not begin the next phase while a blocking acceptance item remains open unless the item is explicitly documented as deferred and nonblocking.

Suggested model effort is a budget guide:
- **Astra Medium:** ordinary multi-file implementation, tests, cleanup and bounded refactors.
- **Astra High:** new spatial/visual architecture, difficult geometry, procedural animation, subtle rendering failures or independent review.
- **Low:** mechanical cleanup after the design is already fixed.
- Do not use Ultra/Max as the normal path.

## Research foundation and consumption

Read [docs/research/README.md](research/README.md) and the phase's linked dossier before substantial work. The [R3–R6 audit](research/deep-roadmap-20261015/AUDIT_R3_R6.md) retains the genuine source-level R4–R6 research while identifying unresolved spatial, ecological, asset and listening evidence. The new dossiers below extend the rest of the roadmap; they are implementation inputs, not implementation authorization.

In the existing task packet, briefly identify the pinned source/accepted reference, research actually used, observed causal relationship, chosen method and credible rejected alternative, concrete design consequence, first player-visible proof and remaining uncertainty. A list of links is insufficient. Reuse valid findings rather than doing a superficial new search; recheck version-sensitive APIs, actual site geometry and asset rights/bytes when needed. For asset selection use the [asset/evidence register](research/deep-roadmap-20261015/ASSETS_EVIDENCE.md). SOURCE-READ, PREVIEW-INSPECTED, ARCHIVE-INSPECTED, IMPORTED/RENDERED/AUDITIONED and ARTISTICALLY ACCEPTED remain distinct states.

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

**Performance and resource-efficiency across R4–R6:** treat *in-game walking/audio motion* frame pacing, CPU/GPU cost, draw calls, transparency/overdraw, expensive native shader paths and power/thermal symptoms as first-class evidence, not a side effect of static p95 checks. Preserve at least a stable 60-fps target with no repeatable visible spikes on the target hardware while optimizing toward 144 fps. Profile before modifying source; prefer small coherent shared-state/data designs, cache/bound work, and reuse shaders/approved assets over duplicated owners and giant refactors. Frame caps and vsync require a comparative smoothness/power/latency check before user-visible defaults change. File/QA housekeeping must start with a read-only footprint and preservation plan; never delete tracked/untracked/active worktree or rollback evidence without exact approval.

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

**October 15 OLD B direction and exhausted trial:** Jeff selected the OLD B shaft-integrated buttress silhouette from [the published comparison](https://github.com/IsolatedSingularity/Mysterium-Shore/tree/0f9abe18382e8dddfcb8797fe3d00d478895b8cd/docs/reviews/nihei-composition-20261015), not its finished model. The one authorized rock-integrated trial was implemented and [published for review](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/7b4d85fc1e48e35333f3a416fd06142c4005259a/docs/reviews/old-b-integrated-20261015/PUBLICATION.md). Rock/PBR/support improved, but machinery remains poorly visible during ordinary descent and no safe route-to-maintenance link is authored. A subsequent local-only court-interface repair reportedly failed. **ARTISTIC HOLD; no third autonomous R3 variation and no integration/installation by this decision.** See [scoped deferral](R3_NIHEI_SCOPED_DEFERRAL_R4_R6_2026_10_15.md).

**Architectural successor, 2026-10-15: ARTISTIC HOLD.** The existing collector looks scattered, box-like and disconnected in actual chasm captures. The packet's C-envelope side-nave recommendation is **REVISE / not approved for implementation**; its visibility and budget numbers are proposed, not demonstrated. [R3 Nihei architecture reset](R3_NIHEI_ARCHITECTURE_RESET_2026_10_15.md) documents the source/occlusion analysis and next **design-only** gate: map the actual shaft, landings, collars, service roles and sightlines; compare two coherent macro-space compositions in true fixed game cameras; keep all blockout explicitly provisional. No further arbitrary asset placement, service hiding, or cheap primitives masquerading as final; the R3 ARTISTIC HOLD is not lifted by separately authorized R4–R6 sampling. This successor is separate from R3's scoped technical PASS.

**Research extension:** [architecture and island topology](research/deep-roadmap-20261015/R3_R11_ARCHITECTURE_MAP.md) derives plant-wide flow, load and maintenance relationships from real cavern references. Survey the actual shaft before choosing another envelope; design supported conduits, unequal connected voids, civil thickness, working/lifting clearance and a coherent return view. A crane or factory facade is a component, not a solved hero. The [audit](research/deep-roadmap-20261015/AUDIT_R3_R6.md) preserves the diagnostic value of the C packet without approving its spatial conception. No complete suitable free pressure-cavern kit was verified; bounded custom hero authorship still waits for the user's topology choice.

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

**LATEST 2026-10-16 USER DECISION (supersedes the previous strict B block):** Jeff explicitly defers unresolved **R4-A waterline/red-water artistic defects** as nonblocking debt solely for **R4-B atmospheric sampling** and wants the normal root `Launch_Mysterium_Shore.bat` to open the newest **viable, QA-checked development review build** after B export. The rejected `e989698` A repair remains excluded; R4-B starts from the previously installed integrated **A+Hydra** source reference `62b8e08`, with actual local source/build hash reverified by Codex. New B installation is now narrowly authorized after minimum QA, source/rollback/Hydra verification; no user approval of B art is implied. Preserve old review build rollback, root worktree source changes, R3 artistic HOLD and full R4 phase gate. Severe first-use stutter remains an EARLY B PERFORMANCE STOP, not automatically deferred. Jeff selected **dynamic oppressive wind gust/lull, synchronized audible/visual wind, subtle lens drops and advected fog banks with intermittent lighthouse/landscape reveals**, plus ONE review build with conservative/intended QA variants. See [scoped B authorization and one-launcher policy](R4_B_AUTHORIZED_SCOPED_ATMOSPHERE_2026_10_16.md).

**Independent latest review (2026-10-16):** Pushed direct repair `65691b4` (runtime `e989698` built on integrated R4-A+Hydra source `62b8e08`) remains **ARTISTIC REJECT / R4-A REVISE**. Shallow red stair visibility modestly improves but repeated sea crossings retain a wide dark horizontal band. Warm 60fps sample gates pass, walking p95 is slightly worse and 134–139ms first-use stalls remain unexplained. The installed original R4-A+Hydra build is unchanged. [Review, evidence, 52.97GB storage audit and conditional 3.415GB cleanup candidates](R4_A_REJECTED_REPAIR_STORAGE_REVIEW_2026_10_16.md). **R4-B NOT DISPATCHED:** Jeff must explicitly defer remaining A optical/cold-start debt for isolated B sampling, or keep the strict A gate. No canonical merge, install or deletion authorized.


**Post-install user judgment, 2026-10-15 (later than earlier remote-only assessment):** Jeff has had Codex update local review launcher/EXE and reports Hydra preserved; exact installed producing hash/identity is **not independently available** to Browser. The revised ocean now looks *better*, but occasional actual walking stutter, high fan/GPU load, persistent low-relief distant water, weak red-water visual change, remaining immersion bands and limited shore realism keep **R4-A ARTISTIC HOLD / REVISE**. Jeff authorizes **one SAME-CHAT focused R4-A repair** prioritizing dark wind-driven macro chop and breakers, true shallow transmission, instant render-camera immersion, and measured **motion frame pacing** with 60-fps hard minimum and 144-fps stretch. Read [new repair scope, measured source hazards, read-only 50 GB disk audit gate](R4_A_POST_INSTALL_PERFORMANCE_REPAIR_2026_10_15.md). This is direct A continuation, not a third A/B phase or R4-B dispatch. No unapproved install, branch merge, destructive cleanup or unrelated refactor.


**Independent R4-A assessment (2026-10-15):** pushed optics source `48ee94c983109c0c79c6450a184e54f1f4e040b7`, evidence head `5936698516fd7645ba7adae09bcf3ec50ddc1805`, **NO installed EXE/normal BAT update**. Jeff's locally played revision may be the old installed review build. Published staged R4-A captures improve red stair transmission but still look too planar from above; slow 0.3 m ocean immersion blend and sharp waterline band remain. **R4-A ARTISTIC HOLD / REVISE, R4-B NOT DISPATCHED.** Full [source/evidence/research review](R4_A_REMOTE_VISUAL_REVIEW_2026_10_15.md) requires decision on direct A repair versus larger B scope and verified candidate playback before any new implementation prompt.


### Research-backed R4 execution and quality decisions (2026-10-15)

**Required source and rationale:** [R4 atmosphere/water/material dossier](research/r4-r6-20261015/R4_ATMOSPHERE.md), with inspected water/interface/weather/fog owners, Godot 4.7 Compatibility documentation, established water and wet-surface techniques, asset provenance, comparative options and named acceptance views. This dossier is an input to the phase, **not** an admission or technical/artistic PASS. Research was completed separately; R4-W1 alone is now authorized as a bounded sample under the scoped deferral. Full R4 opening and phase PASS remain ungranted.

**Research extension:** [forest/coast/site processes](research/deep-roadmap-20261015/FOREST_COAST_SITE.md) connects exposure, substrate, drainage, saturation, wet films and material aging. Use those causes to place effects rather than adding independent global noise masks. The [renderer/physics dossier](research/deep-roadmap-20261015/R7_RENDERING_PHYSICS.md) adds exact-runtime depth canaries and preserves current Jolt/wave abstractions. Its R7 experiment remains later; reading it does not authorize a renderer or simulation migration.

**Ocean AND red-chasm liquid must acquire genuine partial above-surface transmission.** The current `water.gdshader` and `red_tide.gdshader` retain six shared wave components and an opaque top to provide depth for `coastal_fog.gdshader`; `water_interface.gd` screen-transmits only the underside before the fog layer. Both surfaces currently lack the requested nearby above-surface visibility of actual submerged forms. First audit screen/depth render order and interface ownership, then evaluate physically motivated per-channel Beer–Lambert transmission/scatter over the **actual underwater ray segment**, with angle-dependent Fresnel, restrained micro-normal/refraction, broken highlights and deep-water extinction. The visible object must really be behind the surface, not a painted pseudo-transparency pattern. A naïve `ALPHA` write can break depth/fog, cause sorting artifacts and omit other transparents from screen copies; a second camera/buffer is an explicitly costed fallback, not the default. Preserve the accepted shared wave, rising red boundary, containment and camera-immersion timing. Immediate camera-based entry, repeated crossings, occluder edges and red-water swim/ritual are blocking optical checks. This belongs to **R4, not R3**.

**Method shortlist:** retain existing coherent GPU waves and a low-frequency normal/detail split (GPU Gems water model); extend current 16-step world-space fog with smooth coast/hill/rim/gallery/basin envelopes rather than replacing it with unavailable native volumetrics; retain 1,400 pooled rain particles and the 96-instance impact/strike batches while improving windward shelter exposure, surface-typed impacts and bounded roof-drip/streak behavior. Wet materials need distinct absorption, roughness/film and normal response instead of one shiny or dark tint. At 480×270 favor broad readable edges and stable highlights, not subpixel glitter, billboard curtains or excessive screen effects.

**Reusable authored material leads, CC0 Poly Haven:** already admitted [Damp Sand](https://polyhaven.com/a/damp_sand), [Rock Face 03](https://polyhaven.com/a/rock_face_03), [Metal Grate Rusty](https://polyhaven.com/a/metal_grate_rusty); candidate [Seaside Rock](https://polyhaven.com/a/seaside_rock), [Asphalt 02](https://polyhaven.com/a/asphalt_02), [Wood Planks Grey](https://polyhaven.com/a/wood_planks_grey) and [Pine Bark](https://polyhaven.com/a/pine_bark). Preserve material metre scale and rights of embedded textures; these **new candidate archives were not verified or imported** by research. Reject texture stretching, universal wet-gloss, wholesale foliage redesign and assets that look good only in marketplace previews. Follow `ASSET_STRATEGY.md` for exact archive hashes/author/maps before production admission.

**TWO half-phase implementation passes, NOT separate W1/W2/M1/R1/F1 Codex chats:**
1. **R4-A (AUTHORIZED, Astra High): BOTH ocean and red-water optics together, including Jeff's additional zoomed-out-ocean/shore-transition complaint.** Real depth-dependent transmission of submerged rock/stairs through each surface, shared render/depth/fog media handling, separate color/extinction, Fresnel/moving highlights, refraction/foreground rejection, immediate camera immersion and repeated crossing. Preserve six-wave physics, red rising/perimeter/cancellation/reset, and accepted R2/R3 presentation. Show shore and chasm ordinary views before and during the red flood. Complete both water proofs, not an ocean-only canary. Waterline wetness or rain contact directly coupled to the water may be included if already coherent, but does not replace either water requirement.
2. **R4-B (NOW AUTHORIZED as isolated atmosphere REVIEW candidate; root review installation authorized after QA): atmospheric environment, INCLUDING VISUAL AND AUDIO WIND, rain/lens behavior, moving coastal/hill/chasm fog and wet PBR/material realism together.** **Jeff's selected weather character is dynamic oppressive storm cycles with meaningful gusts and quiet lulls**. Sync foliage/loose-prop movement, wind gusts, rain direction and contextual wind/rain beds with one existing weather state; make open/sheltered transitions physically credible. Improve directional shelter exposure, varied surface-specific streak/contact splash/roof runoff, **subtle, short-lived refractive screen droplets and streaks, Jeff's selected look** (upgrade existing 16-drop postpass, no persistent smear or readability loss), differentiated rock/wood/metal/sand/road absorption/film response and texture scale; preserve lighthouse and chasm visibility. Use real asset/provenance evidence, representative site comparisons and accepted R4-A optics. This is one ambitious environment half, not many later M/R/F microtasks. Jeff has answered the wind/storm, lens and acoustic-pathing questions; Browser must now **inspect actual R4-A code and game captures before pinning and issuing the R4-B Codex handoff**. See [current research and options](research/r4-r6-20261015/R4B_R5_R6_BROWSER_CONSULTATION_20261015.md).
Inside each half, retain individual proof views and technical gates; only Jeff can accept a slice or authorize advancing to B or full phase closure.

**Visual gate:** matched real 480×270 and labelled 360p frames, identical camera and water/weather/fog clocks, short motion and underwater crossings, readable footing/landmarks and physically believable red/blue surfaces from above. **Engineering gate:** first minimum parser/import, shared surface/depth, foreground/transparent-order, collision/shelter and reset checks, then after visual approval route, flood seal, cancellation and target-machine performance; retain 16.67 ms p95 60-fps minimum distinct from the 6.94 ms 144-fps stretch. Stop after one candidate and at most one bounded correction for Jeff's artistic decision. Roll back optical, rain, fog and material passes separately; no renderer migration or R7 implementation.

**Primary objective:** make all currently explorable areas feel like one
physically credible storm-soaked, decaying island. This is a VISUAL/ENVIRONMENTAL
phase on the existing Godot Compatibility renderer, not R8's renderer test or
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

### Research-backed R5 execution and quality decisions (2026-10-15)

**Required source:** [R5 forest/ascent, anatomical heroes and sparse interface dossier](research/r4-r6-20261015/R5_ASCENT_ITEMS_UI.md), with actual inspected `hill_route.gd`, `maritime_relics.gd`, `shore_exploration.gd`, anatomical asset leads, object-local censorship and technique comparisons. **No archive-verified photoreal organ was admitted by the research.**

**Research extension:** [forest, coast and maintenance](research/deep-roadmap-20261015/FOREST_COAST_SITE.md) supplies the missing environmental causes: exposed edge versus sheltered canopy, gaps, nurse/deadwood relationships, wet hollows and maintained route margins. These are references for preserving and improving the existing forest, not approval of a new biome. Survey one switchback's support and runoff, place major plant layers conditionally on its real site, and show the maintenance/decay history through construction. Reject uniform tree scattering, a floating repeated stair ribbon and detail props used to conceal missing foundations. Inspect principal tree/organ candidates through the [asset register](research/deep-roadmap-20261015/ASSETS_EVIDENCE.md) before replication.

**Forest:** preserve the existing liked generated timber treads/posts/stringers and concealed smooth footing; the problem is the global path's repeated rigid diagonals, high unsupported sections, absent continuous grasp rail and falls/retrace. Author one terrain-following switchback using realistic survey contours, landings, anchored stringers, continuous guards and local erosion/support at real scale. Prove safe ascent and descent, outside/inside edge, corners and return without hidden teleport or touching R3 chasm stair geometry. Do not swap the forest for a generic kit or restructure the whole island.

**Three distinct anatomy heroes grouped into TWO R5 half-phase passes, preserving the same three session-local pickup identities:** shore **oversized subtly discolored brain**, boat **exposed photoreal searching/pulsing eye**, bottom-chasm **giant whole living heart replacing the ENTIRE fork GLB, associated fork-specific collision and silhouette**. The eye needs actual sclera/iris/cornea and irregular rapid saccades/holds; the brain needs unmistakable hemispheres/folds and restrained regional tissue movement; the heart needs asymmetric chambers/apex/vessels, rooted contact and authored local contraction/relaxation, not uniform sphere pulsing. The interaction anchor and ritual semantics stay reachable and unchanged, including the red binding, water/return and reset. Keep the anatomy optically legible in ordinary low-resolution in-game light.

**Sourcing:** inspect a specific [MakeHuman/MPFB eye foundation](https://github.com/makehumancommunity/mpfb2) and [HuBMAP CCF anatomical reference library](https://github.com/hubmapconsortium/ccf-3d-reference-object-library) as licensing/geometry leads only. Their component completeness, per-asset rights, editable exterior, material realism and actual Godot import are unresolved; no anatomical model is yet a verified finished hero. Authored Blender work is justified where accurate deformable anatomy is not available as a suitable licensed complete asset. Preserve source textures/rights and reproducible glTF/GLB exports; no blob/capsule placeholder becomes production art.

**All three objects must carry substantial moving *object-local* censorship.** Prefer stable/rest-space opaque quantization/mask/darkened patch treatment borne by the deforming mesh, preserving global 0.80 static Bayer, object depth and readable silhouette. Test against shader alpha sorting, shadow/culling, water crossings and camera motion; do not use global post-process distortion or a static blur to disguise incomplete geometry. Give each hero restrained diegetic illumination, never a loot beacon. R6 owns rich organ sound; R5 owns the visual beat/motion event data for later reuse.

**Interface/title:** reuse the existing 2.5 m facing/range owner, session-local hint flags and `Space Grotesk` OFL font; show a compact reachable-only E keycap near the item, lightly animated low-screen text and a single 0.75–1-second swim/SPACE hint, keeping true obstruction feedback. No spawn controls tutorial, HUD, menu or save system. Compare **two separate renderer previews** for the lighthouse title, one genuinely spatial world-integrated treatment and one short cinematic overlay; preserve original lighthouse pose/scale and let Jeff select one. Eclipsium informs restraint, not copied media.

**Future TWO-half packaging (not dispatched):** **R5-A** forest ascent and first two organ hero demonstrations (shore brain and boat eye), with actual route/anatomy/motion/censorship evidence; prioritize the eye as the initial anatomical quality benchmark. **R5-B** giant full chasm heart, pickup/interface and contextual keycap/swim hint, plus two candidate title treatments; red-water legibility depends on accepted R4 optics. Preserve detailed anatomy/asset/license/interaction/fall-safety checks per component within each half, without turning them into extra Codex sessions. If sourcing blocks quality, report HOLD and preserve the incomplete item instead of masking it.

**Artistic gate:** native 270p/labelled 360p on-foot route and item comparisons, neutral-lit anatomy check, real boat/shore/basin shots, short irregular motion and local censorship clips, full-heart silhouette/footprint visible; user approval per frozen trait. **Technical gate:** checked mesh/archive licenses, GLB/material/UV/deformation and collision, real up/down route/edge cases, one pickup per item, ritual and reset/cancel semantics, prompt range/facing, stable underwater reach and actual performance. Tests do not certify realistic tissue or unsettling motion. Preserve old item wrappers/mesh and route implementation for subsystem-scoped rollback.

**Primary objective:** improve the player-scale journey, interaction legibility
and memorable discoveries without adding a conventional HUD or formal menu.
Deliver this milestone in only the two R5 half-phase bundles above, each with independently reviewable route/anatomy/interface evidence. Do not create a third microtask pass.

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

### Research-backed R6 execution and quality decisions (2026-10-15)

**Required source:** [R6 targeted horror audio dossier](research/r4-r6-20261015/R6_SOUND_DESIGN.md), covering real recorded source identities/licensing, SOMA production methodology, SuperCollider NRT/DAW editing, state mapping and listening evidence. **No new recordings were auditioned or admitted by research.** This phase is sound-source craftsmanship, not R10 HRTF/SAF or a new DSP stack.

**Research audit:** [R3–R6 findings](research/deep-roadmap-20261015/AUDIT_R3_R6.md) retain this production method but keep sand, multi-material rain, whispers and anatomical recordings as unresolved source work. Pitch ratios/sub-bass ranges are audition hypotheses, not quality targets. A filename or library preview does not establish material identity in the actual mix. The [R10 dossier](research/deep-roadmap-20261015/R10_SPATIAL_AUDIO.md) verifies that the separate Horror-Audio blind-localization gate remains pending; do not conflate R6 craft approval with spatial-backend acceptance.

**Reuse the actual architecture:** `ambience_director.gd` owns buses, context, score and depth/shelter arbitration; `surface_footsteps.gd` already selects four recorded variations for six materials using contact, but **dedicated sand is absent** and concrete/aluminium ladder are proxies for road/steel. `horror_sound_design.scd` already has real SuperCollider formant/noise/inharmonic/low-frequency instruments. Keep the user's four selected score performances and all CC-BY footstep obligations. On separate remote `codex/aftermath-hydra-v6-duet` at `5ff70028d58b885caa1935cd8581b558ed26bfa2`, blue vocal decisions already depend on each head's intended phrase, measured effort, held tension and interruptions; do not replace them with an independent timer or assume that divergent branch is installed.

**Production method:** derive material truth from field/contact/mic recordings of sliding stone/steel, drops, impacts, moving water, footsteps and wind, then layer selected dry transients with an irregular structural/biological body and carefully bounded 25–60 Hz weight **with audible harmonics**. Offline SuperCollider NRT (including appropriate controlled resonators/granular layers) and DAW take editing/mixing are preferred; preserve dry sources, stem hashes, timing, rights, processing settings and variation. Massive sound is a correlated onset, strained movement and decay into real silence, not continuous dark noise, generic one-shot packs, narrow-band oscillator tones or rhythmic loops. Do not peak-normalize whispers into foreground shouts.

**Source shortlist and rights:** reuse repository-attributed CC0 AlanCat rockfall, Mediaman57 granite drag, cabled_mess rock grinding, public-domain rain and existing credited surface recordings first. The professionally recorded [Sonniss GDC 2026 Part 9](https://gdc.sonniss.com/) and specific listed metal-friction/wind/ice-stress files are **unverified audition leads**; the [Sonniss license v2.0](https://sonniss.com/gdc-bundle-license/) is **not CC0** and limits redistribution of raw/redesigned effects even when finished-game use is permitted. Do not import large archives or distribute their raw samples without a separate rights/source gate. Sand, multi-material rain, five independently performed quiet whispers and tissue-motion recordings remain sourcing gaps, not completed sounds.

**Event mapping:** source physical lighthouse initial slide/look from actual pose velocity/load; blue aftermath from each head's existing agency and motion rather than random alarms; rain/wind from R4-exposure context and nearby surface; footsteps from true terrain/collision and displacement; chasm drips, slosh, resonant steel and **at least five independently timed whisper voices** from believable discrete positions, carefully varied/rare with long silences; brain/eye/heart from accepted R5 actual motion phases and unique pickup events. Keep ordinary Godot spatial sources and existing bussing; R10 HRTF development stays deferred.

**Future TWO-half packaging (not dispatched):** **R6-A** foundational physical/structural audio: main lighthouse movement plus blue-aftermath transitions (only where source identity is reconciled), and material-true footsteps. **R6-B** environmental and biological soundscape: characterful rain/wind/shelter, red-water/chasm resonance and rare independently timed whispers, plus distinct brain/eye/heart responses sourced to accepted R5 motion. Jeff also requests realistic **geometry-aware acoustic occlusion, reflections, reverberation and plausible sound routes around openings/corners**. **Jeff selected bounded Godot acoustic room/portal connectivity with focused physics ray checks** for the R6 sound-propagation proof; compare path coherence, material absorption and reflection/tails using actual game listening. Native baked pathing is a higher-cost alternative, **not** currently authorized. Do not equate a ray count with full sound-wave pathfinding. Minecraft [Sound Physics Remastered](https://github.com/henkelmax/sound-physics-remastered) is a **GPL-3.0 algorithm/reference study**, not licensed production code to copy. Preserve R10 HRTF lab gate and do not add an unapproved native backend. [Consultation and sourced alternatives](research/r4-r6-20261015/R4B_R5_R6_BROWSER_CONSULTATION_20261015.md). Perform matched in-game listening and focused performance measurements inside the assigned half, not six extra Codex chats; unresolved sources remain HOLD.

**Listening gate:** actual game synced video and lossless post-master output, movement onset/stop/standing silence, matched-loudness A/B stems on headphones and modest speakers, audible transients/sub-bass, context and source character; user explicitly judges quality, tension and non-fatigue. **Engineering gate:** import/event routing and cancels/resets, bounded polyphony, no duplicate pickup or stuck loop, clipping/DC/true-peak checks on actual capture, mono compatibility and distinct 60/144-fps performance if affected. A numerical RMS or pan difference does not certify horror or perceptual localization. Preserve prior media plus hashes and rollback only the chosen source family.

**Primary objective:** close specifically identified acoustic gaps using
convincing recorded/constructed sounds, intentional spatial cues and mix
restraint before the later advanced R10 headphone-localization phase.
Treat each source family as an internal listening and evidence component within just two substantial R6 implementation passes, not a separate agent handoff.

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

## R7 — Engineering upkeep, worktree/branch retirement and QA consolidation

**Primary objective:** remove accumulated operational scaffolding, redundant tests, obsolete outputs and demonstrable architectural complexity while leaving **the same accepted playable Mysterium Shore** intact. This is one coherent, substantial *maintenance phase*, not a new creative pass or a blanket reduction in code/test counts.

**Sequence:** directly after R6's reviewed checkpoint (which may be followed by a user-directed hiatus), **before the R8 renderer comparison** and consolidated R9 creature work. This phase is **PLANNED ONLY**. Roadmap publication does not itself authorize installation, local file removal, branch deletion or an architectural rewrite.

**Suggested effort:** Astra Medium for inventory, test consolidation, manifest/architecture cleanup and verification; High only for a demonstrated difficult high-risk runtime ownership/refactoring problem. No new framework for its own sake.

**Required research and exact boundaries:** [R7 engineering and repository upkeep dossier](research/R7_ENGINEERING_UPKEEP_2026_10_23.md), plus [R12 packaging and evidence](research/deep-roadmap-20261015/R12_RELEASE.md), [actual project architecture](ARCHITECTURE.md), [player contracts](CONTRACTS.md) and [project owner/test map](../PROJECT_MAP.json). Research draws on current Godot 4.7 scene/project organization/export guidance, incremental behavior-preserving refactoring, test pyramid/hourglass practices and official Git worktree/pruning safety. Codex must re-inventory **its own latest local and installed state**, which Browser cannot inspect. These proposals do not establish file redundancy, freshness or local deletion rights.

**R7-A: inventory and a justified reduction plan.** In one focused, initially read-only pass, recover the actual selected baseline (remote branch, dirty/untracked work, active worktrees, stashes, local-only commits, source/build identity, original root BAT/EXE and rollback). Categorize filesystem and Git-object size, source/assets, optional cache, QA generators, accepted visual/audio packets, old failure evidence, export contents, media rights and local user-owned material. Produce a compact owner/test dependency map and ranked refactor/removal candidates with exact paths, bytes, hashes, source dependencies, rebuildability, preservation risk and realistic benefit. **Enumerate every linked/unlinked worktree and local/remote branch** with owner, HEAD, merge-base, unique/unpushed commits, dirty/untracked state, lock status and whether it backs an active installed/review candidate. Identify duplicates and stale references before proposing retirement. Mark `UNKNOWN` instead of inventing unused files. Avoid generating another sprawling audit ecosystem.

**R7-B: bounded, measured consolidation.** Act on demonstrated high-payoff targets approved from A, **including actual retirement of verified abandoned worktrees/branches and redundant local bulk**, not just an inventory. Relevant code hypotheses include orchestration/QA burden in `src/core/main.gd`, obsolete/failing static assumptions such as the fixed 520-line threshold, superseded capture harnesses, redundant scene sweeps, duplicated local review copies, resource-import/export/path confusion and cold startup/warmed performance regressions. Preserve `shore_world.gd` and existing legitimate system ownership; use small reversible extractions/branch-by-abstraction where appropriate, with deterministic comparison against the pinned producing build. Do not replace working caching, audio bussing, water ownership or shader systems on speculation.

**Local worktree, branch and disk cleanup is an explicit deliverable:** Codex owns Windows-local actions; Browser owns canonical/remote branch disposition. Inventory `git worktree list --porcelain`, `git branch -avv`, tracked/untracked deltas, active agent ownership, Git refs/reflogs/stashes, linked worktree locks and true on-disk size. Distinguish a genuinely disposable clean superseded checkout from a local-only commit, an untracked source/asset, a recovery archive, a separate Horror-Audio repository or the live root installation. Protect every unique commit with verified surviving refs and an independently readable backup/bundle; protect dirty/untracked files separately because a Git bundle does not contain them. For each candidate present path/ref, owner, HEAD, reachable/unique commits, files and bytes, backup hash/location, disposition and rollback/restore recipe. Once exact destructive scope is approved, remove only inactive clean linked worktrees through ordinary `git worktree remove` (never force), remove truly merged safe local branches through `git branch -d`, repair stale metadata instead of blindly pruning, consolidate duplicate exports/logs/caches without touching the last valid installation, and report real before/after reclaimed disk space. Escalate unmerged branches, locked/active worktrees, ambiguous owners and any remote ref deletion for Browser/user decision. **No remote branch deletion, force operations, blanket prune or Git history rewriting by an autonomous cleanup script.**

**QA economy:** retain fast parser/schema/owner-focused coverage for source edits, relevant in-game controller/visual/audio checks for perceptual changes, and a limited full journey/release suite after acceptance. For every test retired, identify its existing contract, the replacement or proof it was duplicative, time saved, last producing source and explicit regression risk. Repair tests encoding *rejected* art rather than preserving that rejected look. Never delete the sole water-seal, ritual/reset, traversability, pickup, input/focus, Hydra/lighthouse, source identity or real-export guard because it is expensive. Keep immutable approved references and negative evidence without routinely rerunning all old campaigns.

**Assets, history and destructive changes:** a cache or redundant generated preview is not equivalent to accepted media, provenance, local-only commits or a recovery archive. Preserve original Horror-Audio data, source recordings, licensed assets, user files, active worktrees and build backups. Verify usage including dynamically constructed resource paths and license dependencies before removing any tracked media. Do not rewrite Git history, remove another worker's state, change renderer/physics, force-push, run aggressive prune, or delete contested files. Any consequential cleanup class requires a named dry-run manifest and **separate explicit approval**; this phase designation itself is not permission.

**Acceptance:** before/after owner/QA map, exact files/hashes and rollback; measured reduction in actual duplication/cost or clearer bounded ownership; matching runtime source and user-visible behavior; real 480x270 cameras and motion/audio evidence wherever the touched subsystem could affect art; relevant parser/import, playback, cancellation/reset, ocean/red flood, movement, sound routing and performance gates; cold/warm frame pacing where affected; and a fresh verified original root BAT/EXE install when explicitly authorized. Favor one convincing architectural improvement over a mass rewrite. Stop on any preserved-art mismatch or unresolved owner conflict. A green test count is not artistic approval.

**Exit gate:** Codex demonstrates materially lower maintenance burden **and verifiably reduced stale-worktree/branch/local-file bloat where safely approvable**, with no lost accepted art, audio, history or functionality, and user signs off on affected perceptual behavior. Document deliberately deferred items; pass only after evidence, not after deleting a certain number of files.

## R8 — Compatibility versus Forward+ rendering experiment

**Primary objective:** AFTER R4–R6 are reviewed and R7 upkeep has established a stable, verifiable baseline, determine whether Forward+ materially improves fog/water/chasm presentation without sacrificing the established low-resolution aesthetic or target performance.

**Suggested effort:** Astra Medium.

**Required research:** [rendering experiment and physics boundaries](research/deep-roadmap-20261015/R7_RENDERING_PHYSICS.md), a historical research filename now serving **R8**. First compare feature-equivalent renderers, then one added fog/reflection feature. Validate exact-runtime depth reconstruction, screen-copy/transparent ordering, moving-light volumetric history and off-screen reflection failure. Preserve current Jolt, water clocks, scaled-space lighthouse and smooth route collision; no new fluid, ragdoll or large-world simulation is implied. Matched warmed frame-time evidence and native-resolution motion matter more than a feature list or average FPS.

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

**Sequencing:** R8 renderer research is available; experiment execution and production migration remain separately gated **after R7 upkeep**. Compare against R4's accepted Compatibility presentation, not an earlier/unfinished atmosphere candidate. Record promotion or rejection without forcing a renderer switch.

## R9 — Creature design, rigging, constrained animation and selected-route chase

**Renumbering, 23 October 2026:** former R8 (asset admission and restrained witness rig) and former R9 (locomotion/chase) are consolidated into ONE large creature milestone, **R9**, with two internal stages. Keep the full creature design, rig, physically intelligible animation and possibility of chase; do not compress their artistry into one unreviewed autonomous implementation. The earlier dossier filename remains unchanged for stable links and its sections are now interpreted as R9-A/R9-B: [creature research and constraints](research/deep-roadmap-20261015/R8_R9_CREATURE.md).

**Primary objective:** advance the existing unsettling forest witness from purposeful stillness to a coherent anatomical character, then, **only after scoped user approval of that foundation**, prove optional pursuit in selected authored spaces without turning Mysterium into generic combat horror.

**Suggested effort:** Astra High for art direction, anatomical asset selection, rig, behavioral animation and locomotion; Medium for isolated import/contract corrections.

**R9-A: asset admission and restrained creature motion.** Search actual free/no-signup compatible anatomical/rigged foundations, inspect their files/rights, skinning, bind pose, UV, materials and actual Godot appearance before admission. Keep the figure's distinctive long-limbed proportions and forest encounter rules. Separate intention, pose and world-ground contact. Prefer a small authored pose vocabulary combined with meaningful constrained procedural correction, delayed head/limb recognition, weight shifting, stillness and unseen repositioning. Verify Godot SkeletonModifier, LookAt/TwoBoneIK ordering and real joint limits against the installed runtime. Avoid generic stock humanoids, stretched primitive tubes, independent random bone noise, full active ragdoll or premature AI. First prove a believable planted recognition/correction/hold cycle at ordinary viewing distance, neutral-lit and in the real forest with short motion. Stop for Jeff's visual judgment.

**R9-B: optional selected-route locomotion/chase, gated by R9-A approval.** Choose one actual corridor/turn/vertical transition and one explicit trigger. Keep root/collision ownership, navigation route, committed swing-foot targets, planted stance contacts and pose correction separate. On player/player-facing stairs, inspect visible treads rather than assuming a smooth hidden collision ramp is an acceptable foot surface. Define bounded stopping, turns, obstruction and recovery; no foot skating, impossible limb stretching, rail-climbing or navigation thrash. Test only authored reachable routes; do not build a global terrain solver, combat/death/save mechanics or a many-NPC AI framework. A terrifying one-scene encounter outranks a broadly functional but unconvincing chase.

**Preserve:** original witness timing/trigger, island layout, audio/lighthouse/creature coherence, accepted surrounding lighting, R5 trail and R7-stabilized runtime contracts. Neither R9-A technical tests nor R9-B locomotion checks certify uncanniness. Show actual captured camera-relative movement and player input, then stop for explicit artistic approval. If the rig foundation fails, HOLD R9-B rather than manufacturing a cheap chase.

**Exit gate:** a credible distinctive figure with convincing bounded body language and, if individually authorized and approved, stable frightening pursuit over the selected route. Preserve per-stage rollback and report explicitly if chase is deferred.

## R10 — Spatial audio hero-source integration

**Primary objective:** integrate genuine headphone localization only after Horror-Audio produces a perceptually convincing renderer.

**Suggested effort:** High for the integration boundary; Medium afterward.

**Required research:** [spatial audio boundary](research/deep-roadmap-20261015/R10_SPATIAL_AUDIO.md). Horror-Audio remote `102a922477e87c3e0f0115d5a7e3e4aa9fc8711b` records the latest blind proof's localization/externalization as pending; numerical and UI progress do not close it. After listener selection, compare one mono hero through a narrow native adapter against ordinary panning. Preserve stereo score/beds, prevent double spatialization/attenuation, verify coordinate conventions, buffering/latency and reset tails, and pin enabled library modules plus dataset rights. Steam Audio's SDK is a later propagation candidate, not a verified Godot integration. No new external campaign is authorized here.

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

**Required research:** [architecture and island topology](research/deep-roadmap-20261015/R3_R11_ARCHITECTURE_MAP.md), with [site ecology/construction](research/deep-roadmap-20261015/FOREST_COAST_SITE.md) where relevant. Design one branch from the actual world graph, with discovery, functional history, orientation, entry/reveal/return and a distinct spatial/acoustic purpose. Prefer a bounded authored interior/terrain opening over a whole-world voxel migration when sufficient. Preserve water-state/route ownership and distinguish height-field ground from stacked cave/interior geometry. A near-origin lighthouse interior needs a reversible player/listener/state transition, not physical travel to the nominal giant distance. Blockout approval is not finished architecture.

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

**Required research:** [release and resumption evidence](research/deep-roadmap-20261015/R12_RELEASE.md). Bind producing source, engine/templates, preset, included resources/native libraries and exported hashes; then verify the actual launcher and installed artifact when deployment is authorized. A PCK-only export, clean checkout or successful command is not a playable-installation proof. Audit dynamic resources, non-resource filters and shipped notices without broad asset deletion. Begin with a separate clean test location; preserve the installed build, accepted art and historical negative evidence. No late renderer/physics upgrade under packaging.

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