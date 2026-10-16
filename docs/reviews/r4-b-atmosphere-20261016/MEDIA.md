# R4-B native motion and audio, UNACCEPTED / TECHNICAL HOLD

The integrated recordings use the configured production scene. Each has 480x270 video at 30 fps and the actual stereo game mix.
MP4 is a review transcode; FLAC preserves the movie PCM losslessly. Original AVIs remain local.
No subjective listening is claimed. Signal measurements do not certify sound quality or localization.

[Intended video](media/intended-integrated.mp4) · [Conservative video](media/conservative-integrated.mp4)

[Intended mix](media/intended-integrated-mix.flac) · [Conservative mix](media/conservative-integrated-mix.flac)

Both runs use identical chapter starts, targets, FOV 69 and requested weather-clock samples (110 s squall, 5 s lull).
Clocks then advance at 1x. Progression is held at zero and daylight at 0.26 for comparison. Wetness/film are explicitly staged at each chapter.
Shader TIME, particles and evolving water are not pixel deterministic. Walking/swimming use normal controller input, so these trajectories are not exact frame matches.
Fixed movie cadence does not demonstrate real-time smoothness. See PERFORMANCE.md for independent wall-clock measurements.

| Chapter | Start (s) | Duration (s) | Input |
|---|---:|---:|---|
| coast-squall | 2.93 | 16 | fixed camera |
| coast-lull | 18.90 | 8 | fixed camera |
| material-contact | 26.90 | 6 | fixed camera |
| forest-walk | 32.90 | 8 | normal movement |
| hill | 40.90 | 6 | fixed camera |
| rim | 46.90 | 8 | fixed camera |
| gallery-walk | 54.90 | 8 | normal movement |
| red-water | 62.90 | 5 | fixed camera |
| shore-swim | 67.90 | 7 | normal movement |

Measured full-mix audio:

| Setting | Peak dBFS | RMS dBFS | Full-scale samples |
|---|---:|---:|---:|
| intended | -5.08 | -26.92 | 0 |
| conservative | -5.08 | -26.95 | 0 |

Chapter levels and live source gain/exposure measurements are in media-measurements.json. These include the complete game mix, not isolated weather stems.
The generic-scene recordings under artifacts/qa/r4b/media-intended and media-conservative are invalid for integrated comparison and remain local; they were not silently overwritten.
Static baseline-views-02 and candidate-views-02 use the same seven camera definitions. Their weather setter freezes clock labels without fully settling the profile; use the integrated clips for actual squall/lull evidence.
The first material candidate is retained as candidate-views-01. One tint correction followed. No human acceptance is recorded.
Native end frames and sampled movement frames were inspected. Coast visibility remains limited; the material junction is dark, hill framing is canopy-heavy and these clips do not prove a continuous exposure-to-roof threshold crossing.
No further visual/audio adjustment was made after the technical stop.
