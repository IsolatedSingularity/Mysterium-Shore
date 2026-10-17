# Native motion and actual game mix

[61.63-second review video](media/review.mp4) and [lossless game mix](media/review-mix.flac).
No synthetic images/audio, external soundtrack or generated reference frames.
Video is H.264 review encoding at 480x270/30 fps; its AAC track is for convenience.
FLAC decodes byte-for-byte to the selected original 48 kHz stereo 16-bit PCM.
Integer sample peak -6.755 dBFS, RMS -26.600 dBFS, zero full-scale samples.
This is sample clipping analysis, not intersample true-peak or subjective audition.

| Review time | Actual source chapter |
|---|---|
| 0.00-8.97 s | Normal opening and production-input road movement |
| 8.97-18.97 s | First natural squall, weather clock about 105-115 s |
| 18.97-28.97 s | Same coast camera during natural lull, about 200-210 s |
| 28.97-40.97 s | Rain-fed pocket and short walking-distance inspection |
| 40.97-53.63 s | Continuous input-driven descent collar crossing and sheltered hold |
| 53.63-61.63 s | Existing forest, shared weather wind |

The source ran continuously for more than 240 simulated seconds at 1x weather
speed. No weather/film/saturation jumps were used. The full retained raw AVI is
247.433 seconds including loading/teardown. Location cuts between chapters are
explicit; the full road-to-shelter journey is not a continuous capture.
Source frame/sample ranges, raw local path/hash and transcode command are in
[evidence/media-source.json](evidence/media-source.json). The raw AVI remains
local; review clips, PCM, native stills and manifests are published here.

[evidence/natural-motion.json](evidence/natural-motion.json) records real camera
transforms, rain/gust/exposure, pool level/flow and audio playback/gain every
second, twice per second during the threshold. The crossing completed without
route failures. Exposure drops from 1 to approximately 0 at weather clock 224.5 s;
existing rain gain falls from about -26 to -45 dB. The pool rises from -1.080 to
-1.064 m and crosses its measured -1.069717 m outlet. These are objective events,
not proof that the drainage is legible or the sound is artistically convincing.

MovieWriter uses its Dummy capture driver. A separate normal production boot
uses WASAPI / Default, with Speakers (Realtek Audio) and WH-CH720N headphones
available. Existing rain/wind voices resume and advance, master mute is false.
The physical default endpoint, headphone localization and subjective listening
were not independently verified. The inherited observer manifest incorrectly
labels its limits as fixed-30-fps MovieWriter; that raw text is retained and
corrected by [production-context.json](evidence/production-context.json).

Inspected actual stills and temporal samples in [motion-samples.png](media/motion-samples.png),
plus the [eleven-view native comparison](media/matched-sheet.png). Squalls can
still become dense and the tiny pool/film lacks sufficient contrast; the close
walk also reveals pre-existing grass obscuring the pocket. The wet rail remains
dark. These negative results are why the packet is REVISE. No further tuning or
camera concealment followed the one bounded correction.
