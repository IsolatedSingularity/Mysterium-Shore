# Startup evidence, not atmospheric acceptance

Runtime/test commit `1e77a1d80ee1db4ac7466ad0ffede23abd310752`. `media/command.json` records exact runtime SHA256 values, matching `source-identity.json`. Godot 4.7.1 Compatibility, native 480x270, FOV 69, intended atmosphere. Normal engine-started main scene with the existing observer autoload; no replacement scene. Temporary observer configuration is retained in media and removed from the worktree.

- [Movement/startup clip](media/startup.mp4): 12.833 seconds, 480x270 H.264, 30 fps, AAC stereo preview.
- [Lossless game mix](media/startup.flac): 48 kHz stereo, 16-bit FLAC from the MovieWriter PCM track, no gain adjustment.
- [Loading cover](media/frame-0015.png), [first ready view](media/frame-0101.png), [walking view](media/frame-0221.png): native renderer PNGs.
- `media/manifest.json`: readiness, sampled input position, voice identity/pause/position and warmup report. Cover clears at frame 101. Retained wind/rain playback IDs resume and advance. MovieWriter frame number is not real-time startup latency.

Actual inspection: these three native PNGs were viewed. The loading cover is present; the ready view returns to the road; subsequent input approaches the parked vehicle. A conspicuous sharp vertical boundary appears in the right-hand sky/fog region in both gameplay frames. This is unaccepted and its cause is not attributed here. No matched prior-source visual comparison or Stage Two artistic review occurred.

Audio signal verification: complete clip mean -49.1 dBFS, peak -23.0 dBFS; quiet loading time is included. These are signal measurements only. **No subjective audition occurred.** No claim of atmospheric quality, localization or weather/shelter listening acceptance follows. Playback continuity is independently covered by rendered startup tests.

MovieWriter uses a fixed timestep and is excluded from performance results. Shader TIME, particle state and wall-clock scheduling are not asserted pixel-identical to ordinary real-time execution. The raw native AVI remains in ignored local `artifacts/qa/r4b-corrective-20261016/production-media/native.avi`; the compact clip and lossless mix are published here, with raw-source hash in `media/inspection.json`.

The nine Stage Two views and weather-context samples were not produced because the technical gate failed. There is no staged or installed review build for this repair.
