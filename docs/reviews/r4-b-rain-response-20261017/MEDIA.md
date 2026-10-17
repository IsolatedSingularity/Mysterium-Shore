# R4-B rain-response review

All visuals below are native 480x270 game-renderer output. This candidate is UNACCEPTED; R4 remains open. The comparison retains the previous grounded-weather candidate on the left. Camera/lens/rain/daylight/film fixtures match; particles, shader TIME and unrelated clocks are not pixel deterministic. Candidate wind response intentionally changes. Static fixtures do not prove natural weather progression.

![Comparison 1](media/comparison-1.png)

![Comparison 2](media/comparison-2.png)

The following clips use continuously advancing 1x weather, actual game audio and ordinary controller movement where named. Location cuts between chapters are explicit. No clock, daylight, wetness or storage values are staged. MovieWriter is fixed to 30 fps for playback and is not performance evidence.

| Clip | What to review |
|---|---|
| [Opening](media/opening.mp4) | Original bleak style and rain presentation |
| [Ground rain and wind](media/ground-and-wind.mp4) | Short contacts, slanted airborne drops and road movement |
| [Rain on the sea](media/sea-impacts.mp4) | Nearby rings/splashes following the shared sea clock; ocean optics remain unresolved |
| [Windward screen rain](media/screen-rain.mp4) | Brief camera-relative beads and angled tails, without a permanent blur |
| [Puddle and drainage](media/puddle-drainage.mp4) | Visible bed/reflection, inlet, short walk and remaining artificial outline |
| [Wet rail](media/wet-metal.mp4) | Flat dark metal remains a limitation |
| [Storm toward lull](media/storm-to-lull.mp4) | Continuous 25-second natural weather interval |
| [Shelter crossing](media/shelter-crossing.mp4) | Continuous controller movement into cover and exposed-rain suppression |
| [Timber and rock](media/timber-rock.mp4) | Preservation and material contrast |

![Temporal samples inspected by the agent](media/motion-samples.png)

The agent inspected native stills and extracted temporal samples. Full continuous human viewing and subjective headphone listening are not claimed. The sky-only wet reflection does not contain local tree/rail reflections. The sea shader still has the pre-existing transparency/gap/mesh-interpolation limitations; this packet does not mark that separate optical correction complete.

See [camera comparisons](evidence/camera-comparison.json), [natural state](evidence/natural-motion.json), [clip provenance](evidence/media-provenance.json) and [report](REPORT.md). Reference photographs were inspected in the browser, not admitted as assets or republished.
