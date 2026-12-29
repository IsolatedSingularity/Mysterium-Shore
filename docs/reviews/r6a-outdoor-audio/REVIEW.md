# R6-A outdoor audio review

Status: AWAITING OWNER AUDIO REVIEW. R4/R5 holds are deferred for this sample only. No installation,
main integration, phase PASS or artistic acceptance. Owner authorization is the
attached outdoor-audio request of October 25, 2026.

## Scope and baseline

Hybrid work. BASELINE: R5-A `0915999997d8175bd38f11a56502324df9d46e5a`, clean and
idle at inspection. Remote main `3a63a68aa20b3ef8e73b4ac4c6410a58cdafcd90`;
merge base `941703f7bee4075e1a87e4822162bc35ccc9bccb`, 39 ahead / 3 behind.
Policy-only merge `212c018419871a1d74084f44bd23b2cb7ed92b62` retains both ancestors.
Task branch `r6-a-outdoor-audio-20261025` reuses the idle R5-A checkout; the
original R5-A branch is preserved. No new worktree. Publication hook activated;
author and committer remain the configured owner, Jeffrey Morais.

PRESERVE: four score performances, organ recordings, source assets, visuals,
weather simulation, ritual, underwater mix, siren scheduling and all installed
runtime/launcher/receipts. MODIFY: recorded material selection, impact positions,
source exposure and weather-driven gain. FORBID: propagation/DSP migration,
visual changes, installation, main changes and unapproved cleanup.
ACCEPTANCE: ordinary road/car approach, stationary yaw, departure, exterior rain
heard from cover, later shore/boat/forest after the roadside listening gate.
STOP: one candidate, at most one bounded artistic correction, owner audio review.
Zones: south_approach, coastal_spine, shore_threshold, nearshore_exploration;
forest edge comparison only. Contracts C0, C2, C3, C8, C9, C10.

## Storage and preservation

Initial read-only census: 7,884,518,674 bytes (7.343 GiB) in known QA and Godot
cache roots, including external registered worktrees. This is a lower bound,
not a claim that every historical artifact is disposable. C: free space was
392,552,947,712 bytes. Eight auxiliary worktrees predate this task; none removed.
Owner explicitly approved up to 1 GiB additional R6-A downloads/captures.
Scratch root: this checkout's `artifacts/r6a-outdoor-audio/`. New admitted source
bytes and cache growth also count against the allowance conservatively.
No archive or source duplication is planned. Existing files are preserved.

Installed verifier passed before edits: runtime
`0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5`, EXE SHA256
`747d315272d7d75715bf24bdcf08dba610527a24e983c33bb65363a8f30fa8ce`.
Root local main remains `b89caed071549b9dfa11ed9072eae7a78c07afd7`.

## Research consumed and consequences

The R6 dossier, R4 atmosphere dossier and R3-R6 audit distinguish recorded material
identity from spatial routing and require real listening. The current helper
selects camera-facing visual contacts, moves its looping voices toward them and
expires them after 0.65 s. It also attenuates exposed objects using listener
shelter. Implemented correction: bounded geometry-derived patches with stable
collider-local anchors and independent upstream exposure queries. Existing
collision `footstep_surface` metadata remains authoritative. No second weather
clock. First proof is the same roadside position during a full yaw rotation.

[Frictional's SOMA production account](https://frictionalgames.com/2015-09-soma-behind-the-sound/)
uses recorded perspective and space to distinguish environments. Consequence:
reject interior car resonance as an unmodified exterior panel sound; keep room
reverb out of the outdoor solution. The
[Godot 4.7 player documentation](https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html)
describes listener-relative attenuation, filtering and panning. Use native players
and smooth gains; no claim of HRTF or measured propagation. Local 4.7.1 is the
runtime authority. The requested audio-index URL was inaccessible to web retrieval.

| Candidate | Evidence and decision |
| --- | --- |
| [99Sounds Rain](https://99sounds.org/rain-and-thunder/) | Advertised stereo 24-bit/44.1 kHz, 659 MB unpacked; urban recordings include traffic. No download. |
| [99Sounds Nature](https://99sounds.org/nature-sounds/) | Field-recording library by Free To Use Sounds. No download. |
| [99Sounds license](https://99sounds.org/license/) | Finished-project use allowed; separate/raw redistribution prohibited. Neither collection is admitted to this source repository. |
| [BSB 1289 concrete](https://bigsoundbank.com/rain-on-concrete-s1289.html) | Joseph Sardin, outdoor small concrete slab, advertised mono 48 kHz/24 bit, CC0. Candidate for hard road detail, explicitly a concrete proxy for asphalt. |
| [BSB 1290 puddle](https://bigsoundbank.com/rain-on-puddle-s1290.html) | Joseph Sardin, drops on small puddles, CC0. Admitted publisher-original PCM; near-water detail, not a surf replacement. |
| [BSB 1291 wheelbarrow](https://bigsoundbank.com/pluie-sur-brouette-s1291.html) | Filled with water. Reject as a dry car panel substitute. |
| [BSB 1294 car roof](https://bigsoundbank.com/big-rain-on-car-roof-s1294.html) | Joseph Sardin, mono 48 kHz/24 bit, recorded INSIDE car. Reject unchanged exterior use. |
| [BSB 0908 grass](https://bigsoundbank.com/wind-in-tall-grass-s0908.html) | Joseph Sardin, stereo 48 kHz/16 bit, outdoor Tascam DR-40 recording, CC0. Admitted publisher-original PCM; located grass, not generic air. |
| [BSB 2444 masts](https://bigsoundbank.com/masts-whistling-2-s2444.html) | Dorian Clair, mono 48 kHz/24 bit, CC0. Requires actual matching structure; not automatically a motor-launch sound. |

Existing five material originals are retained MP3 previews. Their recipe uses
70 Hz high-pass, 12 kHz low-pass, mono conversion, 0.5 s overlap and source-specific
gain up to about 21 dB, then Vorbis. These are not lossless originals and have no
documented subjective audition. Sand has no dedicated rain recording. Broad rain
is the existing public-domain Ogg; surf is MP3; wind is the existing CC0 loop.
No source is described as premium solely from its codec, metadata or measurements.

## Owner listening and one correction

The owner heard the initial roadside baseline/candidate comparison, preferred the
candidate and explicitly authorized expansion. He described the unchanged footsteps
as shallow, wrong-material/generic and low quality, and part of the mix as resembling
pouring water. This is permission to continue, not artistic acceptance. The one
bounded correction reduced road detail from -5 to -8 dB and from six to four
concurrent asphalt patches. No further artistic search or footstep overhaul.

The agent inspected source metadata, decoded signals, runtime measurements and actual
renderer frames; it did not perform subjective headphone listening. The original
recordings were not individually auditioned by the owner in this chat. The final
water/grass additions, corrected mix and localization still require owner listening.

## Listen and watch

Start with the 16-second, static-gain loudness comparison (same 4-20 s route window):
[baseline](baseline-sync-matched.wav) and
[final candidate](final-roadside-sync-sync-matched.wav), -39.09/-39.08 LUFS.
Only attenuation was applied; neither file was compressed or dynamically normalized.
Playback volume may need raising equally for both.

| Actual runtime take | Preview | Lossless post-master + video | What it demonstrates |
| --- | --- | --- | --- |
| Road/car, 32 s | [MP4](final-roadside-sync.mp4) | [MKV/FLAC audio](final-roadside-sync-lossless-audio.mkv) | Approach 4-7.4 s, stationary full yaw 11-19 s, departure 23-26.4 s. |
| Shore/boat, 64 s | [MP4](expanded.mp4) | [MKV/FLAC audio](expanded-lossless-audio.mkv) | Shore 0-20 s and boat 20-40 s, declared location cut and ordinary player physics. The forest cut after 40 s intersects geometry and is NOT valid shelter evidence. |
| Forest edge, 32 s | [MP4](forest-edge.mp4) | [MKV/FLAC audio](forest-edge-lossless-audio.mkv) | Replaces invalid forest cut: begin on road, walk toward existing forest at 4-5.2 s, return 20-21.2 s. No invented roof or visual changes. |
| Lull to heavy weather, 32 s | [MP4](weather.mp4) | [MKV/FLAC audio](weather-lossless-audio.mkv) | Diagnostic jump of the authoritative weather clock from lull to clock 70 at 10 s, then its natural building/squall/gust progression. |

Each take also has `NAME-Master.flac`, `NAME-RainContacts.flac`, `NAME-Rain.flac`
and `NAME-Wind.flac`. For example [road impacts](final-roadside-sync-RainContacts.flac),
[forest wind](forest-edge-Wind.flac), [weather wind](weather-Wind.flac).
Master is actual post-limiter PCM before the device-only mute, with Master fader
at 0 dB. Child-bus stems are diagnostic, post-effects but pre-bus-fader and before
Environment arbitration; they are not final isolated audible contributions.
MP4 uses AAC preview audio; MKV and FLAC retain the 16-bit/48 kHz recorded PCM.
Publisher originals and authored mono 44.1 kHz/16-bit loops are separate artifacts.
WASAPI reported 48 kHz; project settings remain unchanged.

Runtime uses real clocks, native 480x270/FOV71 presentation, timestamped 12 Hz
screenshots and ordinary player input. No fixed-fps simulation, audio time stretching
or camera presentation changes. These screenshots add frame cost. Final roadside
and forest audio lengths equal 32 s; weather differs by one 512-sample block
(10.67 ms), expanded by 10.67 ms. This bounds total duration agreement, not a
sample-accurate device/display sync calibration. First images occur about 22 ms in.
Final video recordings precede only the later retry-cache clock-reset fix, which
changes rediscovery after reset, not gains, sources, mixing or weather design.

## Source and implementation inventory

Three originals were acquired, retained and hash-verified: concrete `1289` (mono
48 kHz/24-bit, 11,632,858 bytes), puddle `1290` (mono 48 kHz/24-bit, 11,227,960 bytes),
and grass `0908` (stereo 48 kHz/16-bit, 16,341,632 bytes), all Joseph Sardin/CC0.
[Provenance](../../../art_source/r6a-outdoor-audio/provenance.json) records full hashes,
URLs and embedded publisher metadata. [Source audit](source-audit.json) covers the
three existing broad beds, five existing MP3 originals and five Ogg derivatives,
plus these originals and their three derivatives. Existing source hashes match.

Selections are concrete 48-80 s, puddle 48-64 s, grass 8-46 s; a 0.4 s overlap
produces loops of 31.6, 15.6 and 37.6 s. Mono conversion for positioned playback,
resampling and 16-bit quantization are disclosed. No offline gain, EQ, compression,
pitch change or blanket normalization. WAV import compression is disabled.
Early concrete/puddle source events reach near-full scale; a first concrete
selection also overshot after resampling. Those negatives are retained in the
source/audit record; the later continuous selection avoids them, not a limiter.

Changed runtime owners: `src/audio/ambience_director.gd`, `weather_contacts.gd`,
new `outdoor_rain_patches.gd` and `foliage_wind.gd`. Rain patches use real collider
metadata/local anchors; moving hulls carry their sounds, ocean patches track wave
height at fixed XZ. Source exposure is independent of listener cover and yaw.
Retirement fades complete before recycling. Four foliage voices use existing
MultiMesh grass/pine sites and directional cover. Structural ticks keep their
existing source/schedule but use nearby stationary rail geometry. Siren scheduling,
score, ritual arbitration, bus graph and master settings remain unchanged.
New files are the three source WAVs/provenance, three runtime WAVs/import settings,
three focused integration scripts, three QA authoring/capture scripts and this
review packet. Attribution/audio README are updated. [File manifest](changed-files.json)
lists exact paths, lengths and hashes relative to the policy-merged baseline.

## Verification and limits

- Godot 4.7.1 parser/import and native runtime captures completed. New source hashes
  and all five prior material source/derivative hashes verified. `git diff --check`
  passed. [Preservation](preservation.json): 119 protected files match R5-A,
  including all score/organ assets, weather/world/Hydra, main and footsteps.
- [Collision fixture](patch-contract.json) passes yaw stability, moving car anchor,
  independent listener/source shelter, submerge/emerge, fade/release, voice/query
  caps and rediscovery after weather-clock reset. Mixer teardown now waits a block
  before freeing nodes; its earlier immediate-exit playback leak is retained in logs.
- [Real-game state checks](runtime-checks.json) pass weather routing, ritual hush
  and cancellation, underwater suppression, reset recovery and bus ownership.
  Full Hydra/organ encounters and wider route/reset QA were not replayed; unchanged
  source/assets are preservation evidence, not full encounter certification.
- Hard cap is 12 rain + 4 foliage sources. Observed maximum: 7 rain + 4 foliage.
  At most 4 rain rays per 0.08 s update plus 1 foliage ray per 0.25 s update.
  Roadside yaw displacement is 0 m. Shore sources move vertically with ocean waves,
  intentionally; this is not camera-driven drift.
- The valid forest-edge walk remains exposed (listener rain/wind exposure 1.0).
  It demonstrates located foliage and approach/departure, not deep forest shelter.
  Independent cover behavior is proven by the collision fixture. The invalid
  earlier forest cut's 0-1 exposure change is not admitted as gameplay shelter proof.
- [Isolated timing](isolated-performance.json): uncapped normal renderer, no recording
  or encoder work, 4 s first/warm walks after startup. Frame p95 10.34/10.67 ms,
  p99 11.84/11.46 ms, maxima 19.45/12.56 ms. Patch scheduling p95 about 0.57/1.40 ms
  (sampled last-update values, not mixer CPU). One >16.7 ms frame remains; stable
  60 fps and the 144 fps stretch are not certified. Normal first startup was 26.84 s,
  later cached startup about 10-11 s; historical cold/cache-disabled debt remains.
- [Thread probe](thread-cpu.json) sampled the actual Godot process: 39 threads,
  12 CPU seconds over 9.01 wall seconds. No thread names were exposed, so audio
  thread CPU could not be identified. This total is not an audio-cost estimate.
  The earlier console-wrapper-only result is retained and excluded.
- The broad static validator still fails the unchanged `src/core/main.gd`
  538-line count against its 520-line limit. No threshold or unrelated source was
  changed. Legacy R4 checks still reference the removed one-voice-per-material
  helper internals and were not claimed passing. An attempted migration of those
  assertions was rejected by automatic approval review as weakening acceptance
  criteria; both tests remain unchanged. The new R6 checks supplement, not replace,
  those historical gates.

[Final measurements](final-sync-measurements.json): roadside -39.23 LUFS,
-18.85 dBTP; weather -40.89 LUFS/-18.69 dBTP; forest -39.62 LUFS/-18.91 dBTP.
Road/forest/weather correlation is 0.87-0.89, DC below 0.00010, and mono RMS is
within about 0.3 dB of stereo. The expanded take reaches -5.15 dBTP and -26.02 LUFS
with the preserved contextual mix; no recorded sample/true-peak clipping.
These are short-scene measurements, not a loudness target or a headphone-quality pass.

Retained negatives: initial loudness comparison used an incorrectly placed excerpt
trim (corrected v2 and final comparisons use filter-side trim); initial corrected
roadside recording had a 0.64 s duration shortage (replaced by `final-roadside-sync`);
initial forest teleport intersected geometry (replaced by ordinary walking).
Earlier media/reports remain labeled historical and are not final acceptance evidence.

## Remaining judgment and rollback

Dedicated damp-sand/gravel rain is absent and deliberately not mapped to concrete.
Exterior car panel, timber and pine/forest beds still use provisional MP3-derived
sources; broad rain/wind/surf are retained lossy beds, not newly acquired lossless
field masters. Concrete/asphalt and puddle/ocean proximity are declared proxies.
Footsteps remain exactly as criticized. Structural tick source is provisional.
The siren received no gain increase without evidence of masking. No claims of
premium material identity, headphone localization or excellent quality follow from
these measurements. One bounded correction is complete; stop for owner listening.

No install, EXE export, main merge or phase promotion. To roll back review source,
use preserved R5-A `0915999997d8175bd38f11a56502324df9d46e5a`, or policy-merged
`212c018419871a1d74084f44bd23b2cb7ed92b62` (identical runtime foundation).
The installed root launcher requires no rollback because it was untouched.
Publication/identity/storage completion is recorded in the final receipt below.


## Completion receipt

Known QA/cache roots now total 8,495,267,536 bytes; conservatively adding admitted
source/runtime/review files gives **8,669,045,375 bytes (8.074 GiB lower bound)**.
Task additions including cache growth are about 784.5 MB. Reserving a second full
uncompressed copy of new tracked media plus 2 MiB for Git gives **960.4 MB
(0.895 GiB)** against the explicitly approved **1 GiB temporary allowance**.
This is not a claim that the pre-existing 5 GiB aggregate policy is satisfied.
No existing files/worktrees were deleted. [Storage census](storage.json) records
exact roots and caveats; free drive space changed from 392,552,947,712 to
390,949,498,880 bytes (other activity is not attributed to this task).

Final installed verifier passed with the same runtime and EXE hash recorded above.
Root local main remains `b89caed071549b9dfa11ed9072eae7a78c07afd7`; fresh remote
verification still reports main `3a63a68aa20b3ef8e73b4ac4c6410a58cdafcd90` and R5-A
`0915999997d8175bd38f11a56502324df9d46e5a`. The review branch contains both via
policy-only merge `212c018419871a1d74084f44bd23b2cb7ed92b62`. Publication destination
is only `r6-a-outdoor-audio-20261025`, with owner author/committer and active
`.githooks/pre-push`. The exact pushed tip is recorded in the final owner delivery
and is inspectable on that branch. No main integration or installed release.
