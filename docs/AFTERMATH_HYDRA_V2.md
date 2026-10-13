# Hydra v2: breathing, opposing pull and local playtest

**CANDIDATE AWAITING USER VISUAL/AUDIO REVIEW.** Codex / requested Astra High /
SAME CHAT. R0-R3 remain PASS; R4 remains NOT OPEN. Disposition: **REVISE current
artistic phase through user review**, not automatic artistic acceptance.

Starting HEAD `3d8d43a92e89abf5e9bb9da890af85f4ab66b591` on
`codex/aftermath-hydra-revision`. Motion/audio implementation is `93c62c9`;
the final packaged runtime, adding explicit playtest/verification options, is
`629bdb745efa5408c825a07818b2598d17e6a78e`. The evidence commit follows it.
Canonical `0c1edd9` and old candidate `3c163b7` remain untouched.

## Bounded hybrid revision

- BASELINE: preceding Hydra packet; user liked its motion but had launched the old root checkout.
- PRESERVE: primary vertex buffers/dimensions, taper, rigid crown, fixed root, slouch,
  ritual/recovery, once-per-session trigger, R/P, island, water, forest, stairs,
  eight distant towers, Compatibility, FOV69 and 480x270.
- MODIFY: continuous breathing and joint inertia; secondary outward curve and
  limited gaze; deeper layered voices. Restore the cylindrical static the user
  preferred when playing, superseding the earlier glass/interior treatment.
- FORBID: primary reconstruction/scaling, camera compensation, canonical merge,
  new production dependencies, unrelated roadmap work.
- ACCEPTANCE VIEWS: unchanged road, coast, rim and preserved principal cameras,
  plus the same live recovery/walking capture.
- STOP CONDITION: one candidate, one bounded correction, then user review.

Zones: lighthouse_landmark, coastal_spine, chasm_rim. Contracts C0/C2/C3/C4/C6/C8.
The supplied Dancer video was inspected through actual frame sequences. Its held
extensions, rapid releases, delayed extremities and circulating movement informed
the 5.2-second staggered breath. Rigid sections carry angular velocity in a fixed
120Hz damped spring update; local pulses propagate across the junction. Larger
events recur every 6.5-9 seconds while breathing continues. This is procedural
section articulation, not individual-brick fracture or a physical tearing simulation.

Secondary pitch runs 70-136 degrees through five members, with outward yaw
0.25-1.15 radians and a further 14-degree opposing pull. The single correction
reversed the splay progression after it hid the branch behind the primary.
The head rotates on its curved seat with a 12-degree nod limit instead of bending
the neck to force gaze. Its wider arc leaves the old fixed frames: free-look
composition and the full secondary silhouette still require human review.

Eight original voices now layer buried/throat drones, guttural roars and muffled
strained calls. Fundamentals span 29-91Hz; drones lead the mix and calls sit lower.
Breath and opposing strain drive their envelopes. Existing buses/limiter remain.
No subjective listening is claimed.

## Evidence and checks

- [55-second live motion/audio clip](reviews/aftermath-hydra-v2/hydra-walk-growth.mp4),
  [lossless mix](reviews/aftermath-hydra-v2/Master-review.flac),
  [fixed views](reviews/aftermath-hydra-v2/fixed-comparisons.png),
  [motion frames](reviews/aftermath-hydra-v2/motion-keyframes.png).
- 2,569 bounded safety assertions PASS: exact primary meshes, connected branch,
  30/60Hz angular state agreement, crown-seat limit, trigger and R/P semantics.
  No whole-body quiet window exceeded the speed threshold in the sampled 20s.
- 73s live GPU/WASAPI capture: 2,190 distinct frames, 29.997fps; all eight voices
  playing, zero clipped samples or dropped audio, Master peak -11.09dBFS.
- Pre-climax pairs were exact in coast/rim; road/principal differed at 4/21 pixels.
  Do not describe the whole image as pixel-identical.
- Import/export, installed-EXE startup, main-BAT GPU rendering, explicit packaged
  Hydra verification and direct playtest startup PASS. The external `--script`
  attempt did not execute in the release binary; the built-in verification replaced it.
- Static checks: 7/8 PASS. Existing architecture size debt remains: main is
  526 lines (baseline 524) and lighthouse is 572 (baseline 571), versus 520.
  The validator was not weakened; this is not a clean full static gate.
- [Measurements](reviews/aftermath-hydra-v2/measurements.json),
  [source/build provenance](reviews/aftermath-hydra-v2/provenance.json).
  No broad performance campaign or subjective audio/localization certification.

## Actual user launch and cleanup

The root `Launch_Mysterium_Shore.bat` now prefers
`artifacts/releases/windows/MysteriumShore.exe`, rebuilt from the runtime above.
This installs the isolated candidate for local testing without switching or merging
the root source checkout. The root BAT is intentionally a local tracked change.
The legacy archived EXE is not the current release. Build identity and SHA-256 are
beside the new EXE and in the retained packet.

Normal double-click preserves the full game. For direct testing from the root:

```powershell
.\Launch_Mysterium_Shore.bat -- --review-hydra
```

This stages only the final ritual tick, runs natural recovery, then leaves normal
controls live. Walk toward the chasm after recovery: the existing grounded z75
crossing starts the 26-second growth after at least 8m of forward approach.

Cleanup removed 16 duplicate/superseded qualification movies and, after explicit
user approval, 24,510 old raw capture frames/WAVs. Another 2,189 raw files from
this task's rejected first attempt were removed: **3.571 GiB total**. All approved
baselines, review packets, supplied references, logs and measurements remain.
Deletion manifests remain under root `artifacts/qa`; the retained
[cleanup receipt](reviews/aftermath-hydra-v2/cleanup.json) identifies them.
The new compact packet is about 17.8 MiB. No raw frame directory was committed.
