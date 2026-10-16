# R6 dossier: material-grounded horror sound and interactive restraint

Research date: 2026-10-15. Disposition: RESEARCH PROPOSAL FOR REVIEW. No audio assets, runtime changes, installations, artistic approvals or phase openings are made here. R10 HRTF/SAF work remains deferred. This dossier recommends sound craftsmanship and use of the existing game-audio architecture, not a replacement DSP stack.

Read the [cross-phase synthesis](README.md), [R4 atmosphere dossier](R4_ATMOSPHERE.md) and [R5 living-object dossier](R5_ASCENT_ITEMS_UI.md). All implementation cards below need separate authorization and a freshly verified working baseline.

## 1. What already exists and must not be overwritten

Canonical source baseline: [63aa608f9a22f7d206b29caf70f3de867fe94b6e](https://github.com/IsolatedSingularity/Mysterium-Shore/tree/63aa608f9a22f7d206b29caf70f3de867fe94b6e), `agent/roadmap-baseline`. Source facts:

| Inspected owner | Consequence for R6 |
| --- | --- |
| [ambience_director.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/audio/ambience_director.gd) | Owns environmental/score arbitration, spatial surf/siren/metal, ritual hush, depth filtering and shelter attenuation. Shelter is largely depth-derived. Improve context without creating a competing bus-gain owner. |
| [surface_footsteps.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/src/audio/surface_footsteps.gd) | Already has four recorded variants per asphalt, gravel, metal, water, grass and wood, with immediate-repeat avoidance and contact-based selection. There is no dedicated sand bank. Preserve the displacement/contact clock. |
| [horror_sound_design.scd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/tools/assets/horror_sound_design.scd) | Genuine SuperCollider formant/noise excitation, low-frequency pressure, inharmonic steel modes and scored NRT renders already exist. It is inaccurate to characterize this entire baseline as Python beeps. The remaining question is audible material quality and event fit. |
| [THIRD_PARTY_NOTICES.md](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/63aa608f9a22f7d206b29caf70f3de867fe94b6e/THIRD_PARTY_NOTICES.md) | Records selected field recordings, individual footstep licenses, original synthesis and the user's four score performances. Preserve these credits and immutable selected source files. |

The four selected score pieces, Counterweight Vault, Listening Membrane, Lacuna Relay and Dead Letter Circuit, are not being replaced. Preserve their recorded context/crossfade/resume behavior. The ritual remains the progression owner; main remains reset coordinator. R6 cannot redesign accepted lighthouse movement, organ animation, flood pacing or R4 weather to make an audio demonstration easier.

### Blue-aftermath branch dependency

Remote `codex/aftermath-hydra-v6-duet` was inspected at [5ff70028d58b885caa1935cd8581b558ed26bfa2](https://github.com/IsolatedSingularity/Mysterium-Shore/tree/5ff70028d58b885caa1935cd8581b558ed26bfa2). Compared with canonical it is diverged, 20 commits ahead and 11 behind, with merge base `0c1edd9e0bd76395917418bc0344c327e86a06b2`. This is not an installed-build or integration claim.

Its [hydra_vocals.gd](https://github.com/IsolatedSingularity/Mysterium-Shore/blob/5ff70028d58b885caa1935cd8581b558ed26bfa2/src/audio/hydra_vocals.gd) already maps each head's vocal intention, effort, held tension, braking, emergence and interruption into phrases and silence. Sources are projected to a 70-metre listener-relative bearing proxy. Preserve the intention owner; do not replace it with an independent random audio timer. Resolve the actual working/integration baseline before blue-aftermath implementation. Do not cherry-pick the whole Hydra controller into canonical under an audio task.

No audio file was auditioned in this research pass. Source pages, code and production methods were inspected; none of the listed recordings is declared subjectively excellent, appropriate in the mix or artistically accepted. No fresh audio archive, runtime recording, clipping measurement or headphone test was completed.

## 2. Production method: recorded identity, designed scale

Frictional's [SOMA sound-production account](https://frictionalgames.com/2015-09-soma-behind-the-sound/) is the strongest relevant first-party example. It describes location-specific footstep work, hydrophone/contact recordings and re-recording voices through physical playback objects. The transferable principle is to capture the material/source behavior before processing it. Its linked production media are useful audition references, not licensed sources for this game; they were not listened to here.

Start with a dry recording containing authentic friction, contact, fluid or breath detail. Add a body/strain layer and a separate sparse low-frequency component. Keep at least some original attack information: simply slowing a recording far down can erase the transient that tells the listener what moved. Let the listener hear a weight-bearing structure start, strain and settle, not a continuously playing ominous pad unrelated to motion.

For future recording sessions, use a close microphone for detail and a separate room/contact perspective where appropriate. Record isolated takes with silence before and after, different force/speed and useful material variations. Record clean ambience separately rather than trying to remove heavy wind from every transient afterward. [DPA's wind/rain-protection guidance](https://www.dpamicrophones.com/mic-university/technology/the-audio-consequences-of-using-wind-rain-and-virus-protection-on-microphones/) and [RØDE's outdoor-wind guidance](https://rode.com/en-ca/about/news-info/audio-for-film-101-ways-to-reduce-wind-noise-when-recording-outside) explain the tradeoff between protection and spectral coloration. Capsule buffeting is not a substitute for audible coastal wind moving through grass, rails and structures.

A proposed acquisition format is 24-bit, with 96 kHz useful when an actual recording chain supports substantial pitch manipulation. Upsampling a compressed preview does not restore missing information. Keep original files and floating-point working renders; export at the verified game's chosen sample rate rather than introducing an unnecessary global audio-rate change. Never peak-normalize every whisper and large structural event to the same apparent force.

### SuperCollider and DAW division of labor

Use the existing offline SuperCollider authoring route for reproducible synthesis and score-driven variants. The official [NRT guide](https://doc.sccode.org/Guides/Non-Realtime-Synthesis.html) describes Score/buffer-based rendering. [GrainBuf](https://doc.sccode.org/Classes/GrainBuf.html) can extend recorded strain using controlled positions/rates/windows; preserve coherence rather than making a random granular chatter bed. [DynKlank](https://doc.sccode.org/Classes/DynKlank.html) provides inharmonic resonances excited by recorded friction or impacts. Its documented sample-rate sensitivity means that changing the render rate requires a new level/timbre comparison.

The DAW/offline editor should handle take selection, repair, transient preservation, layering, automation, loop-boundary checks and loudness-matched comparisons. No particular new paid DAW/plugin is required or approved. Original scripts, source hashes, processing parameters and dry/wet stems should remain reproducible. SuperCollider is an offline tool here; do not introduce a live synthesis server into the game.

| Approach | Quality, maintenance, performance and decision |
| --- | --- |
| Field recording plus restrained offline layering | Preferred for material identity. Source acquisition and editing cost are real, but game playback stays simple and reproducible. |
| Existing SC synthesis driven by real excitation and selected recordings | Preferred for impossible scale/body, with separate transients. Avoid over-processing everything into the same throat/drone. |
| Unmodified commercial-library one-shot | Useful audition ingredient, not automatic final art. Usually wrong duration, perspective or movement envelope without adaptation. |
| Generic oscillator/noise beep, indiscriminate pitch lowering or repetitive loop | Reject as the principal material voice. Can supply an inaudible/quiet supporting component, not replace the recording's identity. |
| New spatial middleware/HRTF/DSP backend | Outside R6. Source craft, positions and ordinary Godot mixing come first; R10 stays deferred. |

## 3. Concrete source shortlist and license gates

### Reuse-first sources already recorded in the repository

The following identities and licenses are recorded in the pinned notices and adjacent provenance. That is stronger than an anonymous marketplace lead, but it does not establish that this browser inspected every raw waveform or that a compressed source is an original WAV.

| Source | Exact author/original page/rights | Proposed use and limitation |
| --- | --- | --- |
| `rockfall2a.wav` | AlanCat, [Freesound 389303](https://freesound.org/people/AlanCat/sounds/389303/), CC0 | Real cliff rockfall; weight/failure transients. Existing repository source is a public HQ MP3 preview, not an archive-verified original WAV. Preserve accepted R2 use. |
| `Stone,Block,Drag,Wood,Grind.wav` | Mediaman57, [347149](https://freesound.org/people/Mediaman57/sounds/347149/), CC0 | Granite scraping ingredient for initial lighthouse sliding. Source recording dates to 2005; retained derivative/source hashes should be reused, not overwritten. |
| `20180315_Rock grinding.wav` | cabled_mess, [565110](https://freesound.org/people/cabled_mess/sounds/565110/), CC0 | Friction texture and upper material detail; author describes NT5/NT2000/Zoom H6 and RX editing. Existing public preview limits extreme stretching. |
| [Footsteps on different surfaces](https://opengameart.org/content/footsteps-on-different-surfaces) | Mastered by congusbongus, published 2021-12-17; pack lists CC BY 3.0 and individual credits | Existing base and a no-signup public ZIP lead. The research ZIP download failed; do not claim archive inspection. Preserve source-specific terms. |
| [Rain (1).ogg](https://commons.wikimedia.org/wiki/File:Rain_(1).ogg) | ezwa/PDSounds; repository records public-domain dedication | Existing broad rain bed, not a sufficient library of surface impacts or shelter perspectives. |
| [Sea and River Wave Sounds](https://opengameart.org/content/sea-and-river-wave-sounds) | RandomMind, CC0 in repository notices | Retain as an environment ingredient; verify the chosen file and current edits before any replacement. |

Existing footstep credits are not interchangeable: swuing concrete [38873](https://freesound.org/people/swuing/sounds/38873/), grass [38874](https://freesound.org/people/swuing/sounds/38874/) and wood [38876](https://freesound.org/people/swuing/sounds/38876/), Eelke aluminium-ladder [462598](https://freesound.org/people/Eelke/sounds/462598/), and EminYILDIRIM water [608663](https://freesound.org/people/EminYILDIRIM/sounds/608663/) carry recorded CC BY 3.0 obligations. Gravel uses Ali_6868's [pack 21608](https://freesound.org/people/Ali_6868/packs/21608/), recorded CC0. A concrete take labelled asphalt and an aluminium ladder labelled steel are useful current proxies, not proof of exact material matching. Record/select better material matches only where the comparison demonstrates a need.

### New professional-library leads, not admitted files

[Sonniss's 2026 GDC bundle page](https://gdc.sonniss.com/) identifies Part 9, 347+ files, approximately 7.47 GB across five public ZIPs. Public download links were inspected; no archive was downloaded. The [published track list](https://docs.google.com/spreadsheets/d/1MkoGwA6FfgNXhye9wLnY0gNLvjEp4H2iYXM1YxMI6Qs/edit?usp=sharing) exposes concrete audition targets. Only a portion of the list was inspected, not all 347 files:

| Exact listed filename | Supplier/library | Audition hypothesis |
| --- | --- | --- |
| `METLFric_Large Metal Box, Drag, Geofon_344 Audio_Extreme Winds Vol 1.wav` | 344 Audio / Extreme Winds Vol 1 | Contact/friction material for structural strain. The name suggests a useful perspective; audible quality and archive membership still need verification. |
| `WINDDsgn_EXT, Eye Of The Storm_344 Audio_Extreme Winds Vol 1.wav` | 344 Audio / Extreme Winds Vol 1 | Compare against real coastal wind; lower priority if its predesigned character is too generic or dominates quiet space. |
| `ice, movement, ice drift, ice field cracking up, initial, wide-001.wav` | Alexander Kopeikin / 100kHz Designed Ice | Potential irregular stress gestures for impossible structure, not literal ice in the world. Library name is not a verified sample-rate claim. |
| `ice, crack, ice block snapping-001.wav` | Alexander Kopeikin / 100kHz Designed Ice | Sparse crack ingredient; reject obvious ice identity or oversized cinematic hits when it contradicts the material. |

Current [Sonniss GDC license](https://sonniss.com/gdc-bundle-license/) is version 2.0, effective 2026-08-27. It permits commercial modification/synchronization without attribution, finished-project distribution and sharing within the project's own team. It prohibits supplying the recordings as sound effects, including redesigned derivatives, and restricts AI training/development uses. It is not CC0. The published license on the acquisition date governs new downloads; earlier acquisitions retain their applicable earlier version. Preserve that date and text, and do not place raw or redesigned library files in a publicly reusable asset pack/source distribution without permission. No audio upload to an external generative service is proposed.

The public-domain/CC0 route is simpler for openly redistributable source media. Sonniss may offer better recorded material but adds distribution obligations and a large download. Do not fetch gigabytes merely to populate an inventory; inspect the relevant archive manifest first when authorized. There is no established archive-part mapping for the filenames above in this research.

[Kenney Impact Sounds](https://kenney.nl/assets/impact-sounds), CC0, is a utility lead, not a selected hero voice. Generic impacts cannot supply convincing anatomical life, coastal footsteps and monumental motion on their own. Freesound's public MP3 previews are not equivalent to unrestricted, no-signup original-WAV downloads.

**Unresolved source gaps:** dedicated convincing sand steps, material-specific rain impacts, five distinct quiet whisper performances, and anatomical wet motion have not been archive-verified or auditioned. Prefer bounded original recording sessions or a separately vetted source, not a claim that these gaps are already solved by a library page.

## 4. Sound design and event mapping by source

The ranges below are initial audition hypotheses, not accepted mix values or claims about a physically realistic giant lighthouse.

### Initial giant lighthouse slide/look

Build three distinguishable layers: dry stone/steel friction onset, a longer irregular load/strain body, and quiet low-frequency weight. Keep some original-speed transients while evaluating slower body layers, approximately 0.25–0.55 playback rate where source quality tolerates it. A separate roughly 25–60 Hz body with audible upper harmonics can imply mass without turning the entire mix into bass. Reject DC, uncontrolled sub energy and a tone whose only virtue is that a meter registers it.

Drive onset/strain/release from actual authored motion or load information, not player camera rotation. A stationary listener should hear motion happen; a moving listener should not manufacture a structural event merely by looking around. Let acceleration/loading open the material, held stress occasionally catch, and movement termination settle into silence. Preserve the accepted impossible scale mapping; do not infer realistic acoustic travel time from its fictional offshore distance.

### Blue aftermath

Retain per-head intention, effort, held tension, black-state interruption and yielding behavior from the verified working controller. Replace or improve source craftsmanship without making both heads share one pitch curve, envelope or repeated phrase. Allow very deep motion response, but retain distinct material/transient registers and long pauses. Any visible motion change belongs to its separate art owner.

The existing 70-metre bearing proxy is not a physical propagation measurement. Do not let proxy/listener repositioning generate false Doppler. Verify source bearings while turning and walking, then assess front/back/elevation perceptually without claiming HRTF. Local blue-source work remains blocked until the actual successor branch/build is identified.

### Footsteps: asphalt, sand, water, steel, wood and grass

Keep footsteps tied to actual displacement/contact, including stopping against obstacles. Add a dedicated sand classification/bank rather than routing the shore indefinitely through gravel. Prefer explicit collider/surface metadata over growing pathname guesses. For the first revision record/select a small set of distinct contacts on only one or two demonstrably weak surfaces; do not replace every existing bank at once.

Asphalt should carry hard sole contact and fine grit; sand a softer displacement/grain tail; shallow water a contact plus displaced liquid; steel a local strike and structure-dependent ring; wooden stairs a hollow board/stringer body; grass a soft contact with vegetation movement. Use several genuine takes, restrained gain variation and movement-appropriate force. Do not synthesize six identities by pitching one click. Near footsteps can remain dry with a separate enclosure response, preserving contact location and transient clarity.

### Rain and wind

Maintain a broad environmental bed, then add a bounded number of nearby located impacts on the visible materials. Do not trigger one audio voice for every graphical drop. Metal, wood, water and sand need different impact character; water rings do not justify identical metallic ticks. A shelter should reduce exterior rain while roof-edge drips remain near their actual source.

Coastal wind should include exposed air and surf interaction; hill wind should move through vegetation and exposed rails; sheltered interiors should lose broad exterior detail while retaining sparse local airflow/resonance. Reuse future approved R4 exposure/zone weights as read-only context. The ambience director remains the single mix authority. Neither R4 nor R6 should maintain competing copies of an independently evolving weather state.

### Red chasm and whispers

Separate isolated drips, small liquid motion and longer metallic responses. Keep the direct transient local and the diffuse tail subordinate. Reverberation must not erase the silence between events or make every drip a trailer impact.

Use at least five genuinely distinct quiet whisper/nonverbal performances, from consenting performers with explicit recording rights. Independent timing means different phrases, durations, positions and refractory periods, not five synchronized instances of one loop. A proposed starting design allows at most one or two foreground whispers at once, with long irregular gaps, initially on the order of 20–60 seconds for audition. Do not turn these numbers into mandatory ambience density before listening. Place voices at believable recesses/vents or uncertain distant positions, not glued to the listener's ears. Avoid intelligible explanatory lore and repetitive reversed-speech tricks.

### Brain, eye, heart and pickup

Brain: restrained moist contact/film movement and an occasional internal pressure gesture, not a comedy squelch on every pulse. Eye: small taut tissue movement with sparse wet detail, not the same bass heartbeat pasted onto a globe. Heart: asymmetric contraction/release, with two distinct material events where the accepted visual motion supports them; a continuously repeating stock heartbeat does not establish the giant object's scale.

Read the accepted R5 motion phase; do not create an independent audio beat clock that drifts from deformation. Pickup should terminate the living source exactly once and deliver a small material release appropriate to that object. Preserve the authoritative collection/ritual event. Avoid a bright achievement chime and do not play the red pickup twice when the ritual awakens.

## 5. Game mixing without a backend replacement

Use existing AudioStreamPlayer3D sources for located direct sound and the existing buses for broad beds/enclosure responses. The [4.7 AudioStreamPlayer3D class](https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html) documents attenuation, directionality, filtering, Doppler and voice limits; hiding a node is not a substitute for stopping its playback. Mono direct stems generally simplify a stable point-source image; broad stereo beds should not masquerade as precisely localized objects.

Keep a small explicit voice budget per class, stop inaudible/finished sources correctly and preserve tails only where intentional. Do not expose high-cost per-particle audio or an unbounded stack of whisper players. Crossfade context through the existing director and avoid adding reverb twice to sources that already contain long baked tails. Distinguish dry, baked spatial and fully mixed assets before routing them.

The existing SC scripts render 44.1 kHz/16-bit outputs. Retain that history. A new float master is useful for editing, but changing the delivery format or sample rate is a separate measured choice, not a claim of automatically improved fidelity. No live SC, SAF, HRTF middleware or custom convolution backend is proposed.

## 6. Recommended first tasks, controls and listening gates

Use NEW Codex chats for separate source families. Astra High fits the first sound-craft/motion integration; Medium fits a fixed bank/routing follow-through. All are future authorized work only.

**R6-L1: one initial-lighthouse motion phrase.** BASELINE: exact accepted motion plus existing recorded-material sources and mix. PRESERVE movement, timing, selected score and ritual ownership. MODIFY four controls: transient/body ratio, strain time/pitch treatment, low-frequency weight and motion-to-envelope sensitivity. FORBID new motion, continuous drone replacement, DSP migration and unrelated footsteps. Evidence: actual-game coast and rim recordings with stillness, movement onset, sustained load, stop and a later silence; retain dry stems and mixed output. STOP after one candidate and at most one correction for explicit listening review.

**R6-F1: one material transition.** Start with the most audible weak pair, likely current shore sand versus hard road, or wood versus steel if user playback identifies that defect. Controls: contact/body ratio, variation set, gait-force mapping and enclosure send. Preserve the contact clock and route. Show normal walk, sprint, blocked movement, stop and return with material metadata recorded. No whole-library replacement before the first comparison.

**R6-W1: one exposed-to-sheltered rain threshold.** Depends on an accepted R4 shelter representation. Controls: exterior-bed attenuation, local-impact density, material balance and enclosure tail. Listen on both sides and while crossing. Reject exterior rain centered inside the shelter, a silent visible drip, or repeated close impacts without matching surfaces.

**R6-C1: one chasm listening pocket.** Controls: event density, direct/tail balance, whisper spacing and foreground voice cap. Retain a long enough actual-game capture to expose repetition and silence, not only a carefully edited highlight reel. Five-minute listening evidence is a proposed review window, not a new expensive automatic test suite. No new architecture to hide source-placement problems.

**R6-O1 and R6-B1: anatomy, then blue aftermath as separately selected passes.** Organ sound waits for accepted R5 motion/binding. Blue sound waits for verified working-branch/build integration. Preserve their existing state owners and use the source-family controls above. Never bundle all creatures, organs, weather and footsteps into L1.

Before listening review: import/stream sanity, expected event contributions, bounded voice counts, reset/cancel checks and actual recorded output. Retain a lossless master capture at the real output rate, a synchronized gameplay clip, event timestamps, source paths/hashes and bus settings. A source WAV alone is not evidence of the in-game mix.

Artistic acceptance requires Jeff to hear credible material attacks, depth without a generic bass wash, meaningful movement correlation, believable source direction, distinct organ identities and uncomfortable quiet. Compare candidates at matched perceived level so louder does not automatically win. Check headphones, mono sum and a modest speaker presentation; do not claim binaural front/back localization from left/right RMS differences.

Engineering acceptance is separate: no clipping/DC, bounded post-master peaks, no accumulating voices, no duplicate pickup, no audio from cancelled phases and exact restoration of bus/filter state. A proposed working true-peak ceiling of -1 dBTP is a conservative candidate check, not an established project master specification; confirm it against the actual capture/export chain. Existing `audio_mix_test.gd`, `polish_audio_test.gd`, `score_transitions_test.gd` and relevant motion/audio traces are starting points, not proof of quality. Broader QA follows artistic acceptance.

Rollback retains immutable selected score/accepted R2 files, original recordings, license texts, source hashes and per-family mappings. New stems get new identities; revert only the chosen source/routing change, not the visual controller or another agent's branch. No sound is marked ARTISTIC ACCEPTANCE until the corresponding actual-game listening decision exists.
