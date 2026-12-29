# Third-Party Assets and Licensing

Third-party assets use the licenses recorded below. The surface footsteps include CC-BY 3.0 recordings; retain their attribution when distributing the game.

## R6-A outdoor audio sample (2026-10-25, unaccepted)

- **Rain on concrete, sound 1289**, Joseph Sardin / BigSoundBank:
  https://bigsoundbank.com/rain-on-concrete-s1289.html . CC0-1.0;
  https://bigsoundbank.com/licenses.html . Publisher-original mono 48 kHz,
  24-bit PCM/BWF retained in `art_source/r6a-outdoor-audio/1289-original.wav`.
  Exact download URL, hash, source metadata and license are in adjacent
  `provenance.json`. `assets/audio/weather/outdoor/road-detail.wav` uses source
  seconds 48-80, resampled to mono 44.1 kHz/16-bit PCM with a 0.4 s loop overlap.
  No EQ, compression, pitch shift or normalization. Concrete is a declared hard
  road proxy; this is not sand or exterior car Foley. Earlier near-full-scale
  source events are documented in the review. No subjective acceptance claimed.
- **Rain on puddle, sound 1290**, Joseph Sardin / BigSoundBank:
  https://bigsoundbank.com/rain-on-puddle-s1290.html . CC0-1.0.
  Publisher-original mono 48 kHz/24-bit PCM/BWF: `1290-original.wav` in the
  same source directory. Seconds 48-64 become `water-detail.wav`, a 15.6-second
  mono 44.1 kHz/16-bit loop with a 0.4-second overlap. Puddle detail is a declared
  near-water proxy, not a replacement ocean-wave recording.
- **Wind in tall grass, sound 0908**, Joseph Sardin / BigSoundBank:
  https://bigsoundbank.com/wind-in-tall-grass-s0908.html . CC0-1.0.
  Publisher-original stereo 48 kHz/16-bit PCM/BWF: `0908-original.wav`.
  Seconds 8-46 become `grass-wind.wav`, downmixed to mono for positioned native
  playback, resampled to 44.1 kHz/16-bit, with a 0.4-second overlap (37.6 s).
  Both additions use unity offline gain, no EQ, compression or pitch change.
  Exact source bytes, hashes and processing are in `provenance.json`,
  `tools/qa/r6a_audio_sources.py` and the review's `source-audit.json`.
- Existing roof-metal MP3-derived recording is retained provisionally. Its prior
  credit and source bytes remain unchanged. No 99Sounds library, interior-car,
  wheelbarrow or mast recording is admitted by this sample. Existing timber and
  forest recordings also remain provisional MP3-derived sources. Final owner
  listening is pending; the initial roadside comparison was preferred with reservations.

## Models

- **Ultimate Stylized Nature Pack** by Quaternius: https://quaternius.com/packs/ultimatestylizednature.html (CC0).
- **City Kit (Roads)** by Kenney: https://kenney.nl/assets/city-kit-roads (CC0). The roadside models depend on their colocated `Textures/colormap.png` atlas.
- **PSX Style Cars** by GGBotNet: https://opengameart.org/content/psx-style-cars (CC0). The runtime uses selected sedan, wagon, and burned vehicle variants under `assets/models/vehicles/psx/`.
- **Maritime buoy**: original generated low-poly asset, released with this project under CC0.
- **Lighthouse and abyss geometry**: generated procedurally at runtime by this project; no third-party lighthouse model is used.

## Sky and typography

- **Damp Sand** by **eye-candy.xyz**, Poly Haven: https://polyhaven.com/a/damp_sand
  (CC0 1.0). Unmodified 1K diffuse/OpenGL normal maps; license and provenance in
  `assets/textures/environment/sediment/`. The drowned relic GLB is original project
  authorship, with source/export in `tools/assets/author_drowned_relic.py`.

- **Cannon HDRI** by Greg Zaal, Poly Haven: https://polyhaven.com/a/cannon (CC0).
- **Space Grotesk** by Florian Karsten: https://github.com/floriankarsten/space-grotesk (SIL Open Font License 1.1).

## Audio

- **Civil-defense-siren-waver.ogg** by Techtonic, recorded in St. Paul, Minnesota: https://commons.wikimedia.org/wiki/File:Civil-defense-siren-waver.ogg (public domain, PD-self). Downloaded unchanged as `assets/audio/maritime/civil_defense_siren.ogg`; the runtime excerpts, fades, spatializes and low-pass filters it.
- **Rain (1).ogg** by ezwa / PDSounds: https://commons.wikimedia.org/wiki/File:Rain_(1).ogg (public domain, PD-author). Downloaded unchanged as `assets/audio/weather/rain_field.ogg`; looped as the foreground rain bed.

- **Sea and River Wave Sounds** by RandomMind: https://opengameart.org/content/sea-and-river-wave-sounds (CC0).
- **Wind Whoosh Loop** by SketchMan3: https://opengameart.org/content/wind-whoosh-loop (CC0).
- **Loopable Dungeon Ambience** by JaggedStone: https://opengameart.org/content/loopable-dungeon-ambience (CC0).
- `hazard_relay.wav`, `foghorn_echo.wav`, `wire_wind.wav`, `engine_tick.wav`, `creepy_drone.wav`, `abyss_wind.wav`, and `earth_groan.wav` are original synthesized assets released with this project under CC0.
- Guardrail ticks remain synthesized. Surface footsteps now use the recordings listed below.

## Original assets added for shore exploration

- Morrow motor-launch geometry is authored procedurally in `src/world/motor_launch.gd`.
- `boat_wear.png`, `water_howl.wav`, and `signal_pickup.wav` are original generated assets. Reproduction scripts are `tools/assets/generate_boat_texture.py` and `tools/assets/generate_water_audio.py`; no third-party boat or audio downloads are used.

## September atmosphere and sound pass

- `recorded_car_alarm.wav`: **Car Alarm MUS 152.mp3** by **ja20208**, https://freesound.org/people/ja20208/sounds/570218/ (CC0 1.0). Source: public HQ preview https://cdn.freesound.org/previews/570/570218_12756793-hq.mp3 ; converted to mono PCM and normalized.
- Surface footsteps are selected from **Footsteps on different surfaces**, mastered by **congusbongus**, https://opengameart.org/content/footsteps-on-different-surfaces . Four variations per material were converted to PCM with short edge fades and level normalization. Individual credits also accompany the assets in `SOURCE.txt`.
  - Asphalt: **footstep-concrete.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38873/ (CC-BY 3.0).
  - Grass: **footstep-grass.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38874/ (CC-BY 3.0).
  - Wood: **footstep-wood.wav**, **swuing**, https://freesound.org/people/swuing/sounds/38876/ (CC-BY 3.0).
  - Metal: **fboots on aluminum ladder 01**, **Eelke**, https://freesound.org/people/Eelke/sounds/462598/ (CC-BY 3.0).
  - Water: **Water Footsteps**, **EminYILDIRIM**, https://freesound.org/people/EminYILDIRIM/sounds/608663/ , mixed with swuing's concrete recording above (CC-BY 3.0).
  - Gravel: **Gravel Footsteps**, **Ali_6868**, https://freesound.org/people/Ali_6868/packs/21608/ (CC0 1.0).
- CC-BY 3.0 terms: https://creativecommons.org/licenses/by/3.0/ . CC0 terms: https://creativecommons.org/publicdomain/zero/1.0/ .
- `water_belches.wav`, `lighthouse_pressure.wav`, `metallic_chasm.wav`, `anchor_pickup.wav` and `lens_pickup.wav` are original SuperCollider performances, released with this project under CC0. Editable instruments and scores: `tools/assets/horror_sound_design.scd`; mastering: `tools/assets/prepare_horror_audio.py`.
- SuperCollider 3.14.1 is an offline authoring tool, downloaded from https://github.com/supercollider/supercollider/releases/tag/Version-3.14.1 . Its executable is excluded from the game and repository. No Vital or Surge instrument/preset is used in these renders.

## September 2026 stair material and Horror Audio selections

- Stair tread diffuse/normal maps: **Metal Grate Rusty**, photography by Dimitrios Savva, processing by Rob Tuytel, Poly Haven, CC0. https://polyhaven.com/a/metal_grate_rusty . Original 1K JPG maps, used with material tiling and reduced normal strength. Stair geometry is authored for this route, informed by industrial stringer/handrail construction; no third-party stair mesh is bundled.
- Counterweight Vault, Listening Membrane, Lacuna Relay and Dead Letter Circuit are the user's selected Horror Audio performances, copied unchanged into `assets/audio/score/`. `provenance.json` identifies the original selected runs, durations, baked gains and checksums. Adjacent source JSON files preserve the lab's recorded-material credits and licenses. Playback gain/fades are applied in game; original WAVs are unchanged.
- Lacuna Relay's recorded spatial rendering uses **HUTUBS**, by Fabian Brinkmann, Manoj Dinakaran, Robert Pelzer, Jan Joschka Wohlgemuth, Fabian Seipel, Daniel Voss, Peter Grosche and Stefan Weinzierl, CC BY 4.0, https://doi.org/10.14279/depositonce-8487 . License: https://creativecommons.org/licenses/by/4.0/ . The lab's native SuperCollider rendering transforms and combines the response data with recorded materials; Shore reuses the resulting stereo performance.
- Dead Letter Circuit includes Vurca's CC0 **Running Gear**, https://freesound.org/people/Vurca/sounds/315753/ . Other admitted CC0 field-recording credits are retained in the adjacent source records.

### Chasm rock surface

Rock Face 03, Poly Haven, by Dario Barresi and Rico Cilliers, CC0.
Source: https://polyhaven.com/a/rock_face_03
The 1K diffuse and OpenGL normal maps are used in continuous triplanar mapping.
API metadata is retained in `assets/textures/environment/chasm/source.json`.

## Lighthouse polish

The transparent lighthouse logo was generated for this project using OpenAI image
generation; the ICO is a multi-resolution conversion of that PNG. The hooded
passenger and distant wreck are original procedural geometry. New mono horn,
climax and creature cues are generated from the project's original earth groan,
water belches and synthesized partials, without additional third-party recordings.
`assets/audio/maritime/polish/provenance.json` records their source hashes.

## Coherence refinement

The timber trail, chamber floor, lighthouse reef and twelve distant silhouettes
are original procedural geometry. The new files under `assets/audio/maritime/ritual/`
are original SuperCollider synthesis, released with this project under CC0.
Editable synthesis and mastering tools plus output hashes accompany the assets.
No new third-party model, texture, sample, instrument preset or runtime dependency
was added in this refinement. Existing scanned rock and recording credits remain.

## R2 destruction field recordings

CC0 1.0, retrieved 2026-10-12. Commercial use and adaptation permitted under
https://creativecommons.org/publicdomain/zero/1.0/ . Credits retained voluntarily:

- AlanCat, **rockfall2a.wav**: https://freesound.org/people/AlanCat/sounds/389303/ .
  Real cliff rockfall, Olympus LS-14; author removed background noise.
- Mediaman57, **Stone,Block,Drag,Wood,Grind.wav**:
  https://freesound.org/people/Mediaman57/sounds/347149/ . Granite scraped together,
  Sony Mini-Disc recording, 2005.
- cabled_mess, **20180315_Rock grinding.wav**:
  https://freesound.org/people/cabled_mess/sounds/565110/ . Rode NT5/NT2000, Zoom H6,
  author cutting and denoising in RX7.

Public HQ MP3 previews retained in `assets/audio/destruction/sources/`.
Project modifications: mono conversion, excerpts, bounded pitch changes, filtering,
fades and per-asset peak gain. Exact source hashes and edits are in
`assets/audio/destruction/provenance.json`; reproduction script is
`tools/assets/prepare_destruction_audio.py`. No license claim on site artwork.


## Collector gallery prototype, 2026-10-14

- **Overhead Crane** by Timothy3D. https://polyhaven.com/a/overhead_crane . CC0-1.0, https://polyhaven.com/license . Retrieved 2026-10-14.
- **Concrete Wall 007** by Dario Barresi, Rico Cilliers, Charlotte Baglioni. https://polyhaven.com/a/concrete_wall_007 . CC0-1.0, https://polyhaven.com/license . Retrieved 2026-10-14.
- **Rusty Metal Sheet** by Amal Kumar. https://polyhaven.com/a/rusty_metal_sheet . CC0-1.0, https://polyhaven.com/license . Retrieved 2026-10-14.

Used: unscaled overhead crane and 1K concrete/corroded-steel PBR maps in `assets/models/collector_gallery/collector_gallery.glb`. Crane placement/batching and material tint/UV scale adapted. CC0 permits modification and redistribution; attribution is not required. Full source, author roles, exact downloads, hashes, revisions and emitted imports: `art_source/collector_gallery/PROVENANCE.json` and `vendor/admission-downloads.json`. Research imagery is not a game asset.

## R4-B material sampling, 2026-10-16, unaccepted and not installed

- **Asphalt 02** and **Wood Planks Grey**, by Rob Tuytel, Poly Haven.
  https://polyhaven.com/a/asphalt_02 and https://polyhaven.com/a/wood_planks_grey .
  CC0-1.0, https://polyhaven.com/license . Six 1K JPG diffuse, OpenGL normal and
  roughness maps retrieved 2026-10-16. Source dimensions are 3 m and 1.5 m.
  Source preview photographs are not included. Exact URLs, authors, API metadata,
  MD5 download verification and SHA256 contents are retained in
  `assets/textures/environment/r4b/provenance.json`. Mipmaps are enabled; the
  normal imports are tagged as normal maps. Rights verification does not confer
  artistic admission. The existing admitted rock and damp-sand maps are reused.

## Old B integrated trial, 2026-10-15, unaccepted and not installed

- **Modular Industrial Pipes 01** by Jorge Camacho:
  https://polyhaven.com/a/modular_industrial_pipes_01 . CC0-1.0,
  https://polyhaven.com/license . Selected 1K glTF source and six maps retrieved
  and hash-verified. Only native-scale `pipe08` valve is used in this trial.
- Reuses the Concrete Wall 007 and Rusty Metal Sheet maps credited above.
  Custom metre UVs use 2.16 m concrete and 2 m metal repeats.

Exact source contents, author, rights, modifications and SHA256 records:
`art_source/old_b_integrated/PROVENANCE.json`. Custom civil and pressure geometry
is retained as an editable Blender scene. Reference photographs and website
previews are not game assets. This provenance does not confer artistic admission.

## R4-B environmental review assets, 17 October 2026

Sand 02 by Charlotte Baglioni, https://polyhaven.com/a/sand_02, 2.14 m;
Coast Sand 03 by Rob Tuytel, https://polyhaven.com/a/coast_sand_03, 3 m.
Six unchanged 1K JPG diffuse, OpenGL-normal and roughness maps in
assets/textures/environment/beach_review. CC0-1.0, https://polyhaven.com/license.
Exact file SHA256 and metadata in adjacent provenance.json.

- Gentle rain on metal roof by wlabarron, https://freesound.org/people/wlabarron/sounds/509113/, CC0-1.0.
- Rain on wood by SamsterBirdies, https://freesound.org/people/SamsterBirdies/sounds/584267/, CC0-1.0.
- AMBIENT - Rain - On Pavement (LOOP).mp3 by Arctura, https://freesound.org/people/Arctura/sounds/34069/, CC BY 3.0, https://creativecommons.org/licenses/by/3.0/.
- Rain on water lake by TRP, https://freesound.org/people/TRP/sounds/572429/, CC0-1.0.
- breeze.wav by keweldog, https://freesound.org/people/keweldog/sounds/181801/, CC0-1.0.

CC0 deed: https://creativecommons.org/publicdomain/zero/1.0/.
Public HQ MP3 previews retained in art_source/weather_believability, not original
recording WAVs. Changes: excerpt, mono downmix, 70 Hz high-pass/12 kHz low-pass,
0.5 s boundary crossfade, measured gain conditioning and Ogg Vorbis encoding.
Exact processing and hashes: tools/qa/r4b_believability_assets.py and provenance.json.
Runtime files: assets/audio/weather/materials/. Human headphone audition pending.

## R5-A anatomical models and provisional organ audio

- **3D Reference Organ for Brain, Female v1.3 (2023)** by **Kristen Browne and Heidi Schlehlein**: https://doi.org/10.48539/HBM425.NDKM.969 , NIH 3D entry **3DPX-020959 (version 2)**: https://3d.nih.gov/entries/3DPX-020959?version=2 (**CC BY 4.0**, https://creativecommons.org/licenses/by/4.0/ ). Derivative game exterior in `assets/models/organs/brain.glb` (unified exterior mesh, decimated, vertex cavity shading, localized pressure/twitch morph targets; no endorsement implied).
- **MakeHuman / MPFB2 Eye** front mesh and iris texture (CC0 1.0), extended into closed posterior sclera and optic sheath in `assets/models/organs/eye.glb` and `assets/models/organs/eye-albedo.png`.
- **25 CC0 mud sfx** by **rubberduck**: https://opengameart.org/content/25-cc0-mud-sfx (CC0 1.0).
- **8 wet squish, slurp impacts** by **Independent.nu** (submitted by **qubodup**): https://opengameart.org/content/8-wet-squish-slurp-impacts (CC0 1.0). Derived mono organ voice clips live in `assets/audio/organs/`.

## R6-A outdoor rain and foliage audio

- Outdoor rain/foliage recordings by **Joseph Sardin** (BigSoundBank, CC0 1.0): *Rain on concrete* (`s1289`), *Rain on puddle* (`s1290`), and tall-grass wind recordings, converted to seamless PCM loops under `assets/audio/weather/outdoor/` (`road-detail.wav`, `water-detail.wav`, `grass-wind.wav`).

## R5-A anatomical correction, 23 October 2026, ART UNACCEPTED

- Eye: MakeHuman high-poly system eye and brown eye map, Data Collection AB,
  Joel Palmius and Jonas Hauquier; CC0. Original source and license remain in
  art_source/r5a-anatomy/makehuman. Changes: closed posterior, corneal contour,
  capped optic remnant, local shading and bounded gaze/tension.
- Brain: Kristen Browne and Heidi Schlehlein. 2023. 3D Reference Organ for
  Brain, Female v1.3. https://doi.org/10.48539/HBM425.NDKM.969 .
  NIH 3DPX-020959 version 2: https://3d.nih.gov/entries/3DPX-020959?version=2 .
  CC BY 4.0: https://creativecommons.org/licenses/by/4.0/ . Retrieved 2026-10-23.
  Modified exterior, scale, topology, vertex material and regional blend shapes.
  No endorsement implied. Exact bytes, license evidence and incomplete topology
  gate are recorded in assets/models/organs/PROVENANCE.md.
- Historical comparison brain: Drummyfish, Brain and Skull (2026), CC0,
  https://opengameart.org/content/brain-and-skull . Kept as a test fixture and
  original editable source. No source texture dependency.

## R5-A final user-directed derivatives and provisional sound, 23 October 2026

MakeHuman eye (CC0) and Browne/Schlehlein Female Brain v1.3 (CC BY 4.0) now have
additional bounded anatomy/topology, rest-coordinate and localized motion edits.
Original authors, links and licenses above remain applicable; no endorsement.
Current modification record: assets/models/organs/PROVENANCE.md.

Recorded organ-foley sources: rubberduck, 25 CC0 mud sfx,
https://opengameart.org/content/25-cc0-mud-sfx ; Independent.nu (submitted by
qubodup), 8 wet squish, slurp impacts,
https://opengameart.org/content/8-wet-squish-slurp-impacts . Both CC0-1.0,
https://creativecommons.org/publicdomain/zero/1.0/ . Rate changes, filtering,
mono downmix, envelopes and gain edits. Source bytes, rights evidence and exact
processing: assets/audio/organs/PROVENANCE.md and processing.json. PROVISIONAL,
not final R6 artistic audio.
