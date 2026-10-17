# Review media

All game frames are native 480x270 at FOV 69. Contact sheets place native frames
side by side without rescaling. No exposure/contrast correction was applied.

- [Opening, squall, road-to-forest, forest and hill](media/final-comparison-1.png)
- [Standing beach, relief, drainage, metal and rim](media/final-comparison-2.png)
- [Coast, car and shelter](media/final-comparison-3.png)
- [Temporal samples at five locations](media/final-motion-samples.png)
- [Historical stills](media/historical-views.png) and [motion samples](media/historical-motion.png)
- First candidate remains in `media/candidate-comparison-1.png` and `-2.png`.
- Individual originals: `media/baseline/` and `media/final/`.

[Fixture audit](evidence/comparison-fixtures.json) records the tiny wind-bearing
mismatch; other specified still fixtures match. Historical media differ in
camera, simulation phase and early weather settling, so they are qualitative
references. Sources: the four preceding review packets named in PLAN.md.

## Audiovisual captures

- [Whole natural-weather capture](media/natural-weather.mp4), 4:29.6, 30 fps.
- [Standing beach and ordinary controller walk](media/walking-beach.mp4), 11 s.
- [Car, timber and sea rain contacts](media/rain-materials.mp4), 24 s; location cuts are explicit.
- [Uninterrupted storm-to-lull](media/storm-lull.mp4), 45 s.
- [Uninterrupted shelter crossing and sheltered hold](media/shelter-crossing.mp4), 12.67 s.

MovieWriter advances real weather at 1x simulation time with fixed 30 fps. It
rendered faster than wall-clock time; this is not a performance measurement.
The full video includes explicit teleports between chapters. The walk and
shelter crossing use production movement input; shelter traversal has no cuts.
The natural capture uses the actual progressing daylight, unlike the fixed .26
daylight stills. No weather clock, film or saturation is staged in the movie.

MP4 uses H.264 CRF 16 and AAC 192 kb/s; it is a review proxy. Original MJPEG/PCM
AVI is retained locally at `artifacts/believability/natural.avi` (135 MB).
[Movie chapters and per-second state](evidence/motion.json) retain exact frame
numbers, camera/player positions, exposure, source gains and siren telemetry.
[Material events](evidence/material-events.json) retain actual weather time,
physical position, material, source and bus; [analysis](evidence/audio-analysis.json)
binds source hashes and per-chapter levels. Observations are aggregated and
throttled to one per material/second, not a full log of every particle.

## Headphone review required

- [Full game mix, lossless FLAC](media/game-mix-full.flac), aligned with the whole movie.
- [Master diagnostic stem](media/Master.flac)
- [Rain](media/Rain.flac), [wind](media/Wind.flac), [shore](media/Shore.flac)
- [Local material impacts](media/RainContacts.flac), [maritime siren](media/Maritime.flac)

FLAC preserves recorded 16-bit 48 kHz stereo samples without normalization,
gain changes or added effects. Diagnostic stems start at movie frame 100,
approximately 3.333 s; they stop before the clean-quit tail. Audio-block/frame
boundaries permit small alignment uncertainty. Use the original game mix for
authoritative audiovisual synchronization. Child stems precede Environment and
master processing; summing them will not reconstruct the master.

The installed-build audit used its embedded PCK with the matching full engine
and actual WASAPI output, then the actual root BAT/EXE was separately smoke-tested.
Its 30-second audit and this long changing-location recording are not a controlled
loudness comparison. Duplicated runtime streams have empty resource paths, so
source identity is joined through unchanged owner code, length and the source
hash ledger in `evidence/existing-audio-sources.json`.

No subjective listening has been performed. Assess whether rain on car/wood/water
is distinct and appropriately located, whether coast/forest wind and surf remain
audible through lulls, whether sirens carry without dominating, and whether
shelter/submersion sound credible. Metal-roof reverberation, source compression,
weak siren/forest levels and absent sand/gravel rain remain explicit concerns.
Inspect rain/contact flicker and foliage/wet-shore dithering in motion; sampled
frames alone cannot certify temporal quality. Stop here for Jeff's judgment.
