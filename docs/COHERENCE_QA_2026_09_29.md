# Coherence refinement, 29 September 2026

User-approved follow-up to the earlier polish. Godot 4.7.1, GL Compatibility,
AMD Radeon 860M, Windows. Changes remain unstaged and uncommitted. The checkout
already contained substantial earlier work; this pass was compared against the
source snapshot in `artifacts/qa/refinement-baseline`, not attributed wholly to
the Git HEAD diff.

## Implemented direction

- A marked timber switchback reaches the tall hill witness from the road. Treads,
  posts, stringers and sign are solid triangle meshes; continuous footing avoids
  capsule snagging. Only 41 corridor trees were omitted. The remaining 819 pine
  roots sample the actual terrain triangles, retaining the existing forest style.
- Visible colliding rockfall closes the road behind spawn. An inland rock face
  protects the unfinished backdrop, and coastal currents contain offshore travel.
- The main lighthouse moved from about 132 km to 263 km in artistic world units,
  retaining its body dimensions. The rigid crown is 50% taller. A broken reef with three branching fissures
  replaces the flat foundation silhouette. Upward fog preserves distant scale.
- The bottom has a continuous chamber-wide bedrock floor, shallow red channels,
  a raised approach and a 25.6 m embedded fork with an accessible low binding.
  Macro strata and wetness enrich the walls. Local depth shading preserves the
  outdoor rim; directional moonlight is restricted at the underground water.
- Six shared geometry waves plus smaller normal detail animate the ocean and
  red sea. CPU/GPU heights, water bounds, undersides and camera-depth blending
  are kept consistent. Foam and broken moon reflections retain the pixel style.
- A 42-second free-look ritual raises water 24 m, physically carries the player,
  brings the crown into the shaft and escalates alarms and bounded shake. Recovery
  leaves wet footsteps, a red primary beacon and twelve staged distant towers.
  Those towers have no collision, full rigs, shadow lights or individual beams.
- The passenger has stronger independent head, hand and body tremors. The hill
  encounter briefly hushes weather and moves its withdrawing breath behind the
  listener. Warning cooldowns replace repetitive sirens; rain and wind remain.
- New original offline SuperCollider performances provide a 42-second climax,
  22-second warning and 26-second underwater loop. Deep foundation, decays and
  audible bass harmonics replace the short cues. Four existing score WAVs remain
  unchanged. Generated media includes source hashes and measurement provenance.

`PROJECT_MAP.json` indexes categories, system owners, contracts and checks.
`docs/ARCHITECTURE.md` explains cross-system boundaries. Exact ground sampling,
timber route, basin floor and distant towers now have separate focused builders;
`src/core/experience.gd` owns authored timing and scale. Ambience alone arbitrates
mix gains, avoiding competing ritual/score writes.

## Verification

Evidence is under `artifacts/qa/refinement/` unless another location is named.
Ordinary-input tests use the actual controller and InputMap; isolated camera
probes supplement them. These are automated scene runs, not human playtesting.

- Full spawn-to-hill-and-return passed without jumping, with witness discovery
  and withdrawal. Full spawn-to-gallery-to-binding-to-recovery passed in both
  headless and graphical runs. Graphical lift measured 23.44 m for a 24 m flood.
- Repeated E produced one response/recovery. Reset passed in hush, flood, lift
  and overwhelm at 1, 10, 24 and 37 seconds. Dry galleries stayed out of water.
- Actual swim/return routes, red-pool dive/resurface, six footstep surfaces, rain
  exposure, moving beam alignment, two-way descent and score transitions passed.
  All four unit scripts and all six static validation categories passed.
- Renderer captures cover road, trail, witness, boat, rim, fork, crown, above and
  below both water states, maximum flood and aftermath. No surface disappearance
  was observed in the tested flood views. Earlier white glare at the bottom was
  corrected and recaptured.
- A complete 62.368-second post-limiter ritual mix passed. Peak: -5.16 dBFS.
  Measured climax RMS: -18.84 dBFS; hush: -62.02 dBFS. Passenger headings reverse
  approximately 6 dB of ear separation. Climax spectral energy: 54.89% at 20–35 Hz,
  27.06% at 35–70 Hz and 10.88% at 70–160 Hz. See `audio-verification.json` and
  `climax-mix.wav`. Measurements do not establish subjective headphone quality.

Performance measured independently, 1920×1080 fullscreen, 240 warmup and 1,440
sample frames per view. No fixed FPS or simultaneous benchmark processes.

| View | 270p p95 / maximum | 360p p95 / maximum |
| --- | --- | --- |
| Watching crown | 2.29 / 5.80 ms | 2.96 / 4.51 ms |
| Red sea | 3.79 / 10.33 ms | 4.68 / 6.71 ms |
| Full climax | 4.67 / 7.63 ms | 5.25 / 8.00 ms |
| Twelve-tower aftermath | 5.22 / 10.91 ms | 5.25 / 10.78 ms |

All sampled p95 values met both the 60 fps floor and 144 fps stretch target.
These are view-specific measurements on this machine, not a universal guarantee.

## Diagnosed failures and remaining limits

Initial route probes caught buried flight edges, entry/landing snagging and tiny
concave collision seams. Raising full-width flights and continuous collision
spans resolved them before the final ordinary-input traversal. The final geometry probe also verifies all
819 pine roots within 0.18 m of their triangle surface, rear jump spam, 19 inland
collision rays and both offshore containment currents.

The full music recording passed at 196.523 seconds, with a -5.07 dBFS Master
peak and -8.23 dBFS environmental-bus peak. All eight start/resume segments
matched their original sources at greater than 0.999 correlation, with late
passages above 0.998 and measured drift of 0 ppm. Matching is constrained to the
event time so a later repeat cannot masquerade as an earlier segment. A close
surf gain cap corrected environmental bus overload found during this check.

Four 4-second motion probes save 120 actual renderer frames each at 30 fps,
plus GIFs and sampled-frame sheets in `motion/`. Samples were inspected for
passenger movement, water continuity and moving-camera crown stability. The
BAT was also launched and verified at 1920x1080 fullscreen, with the active
camera and all three signal objects.

Dummy audio recordings lost 4–5 seconds under DSP load. Godot's Dummy driver
sleeps after processing each buffer, whereas WASAPI follows the hardware clock.
The acceptance duration was retained. WASAPI produced the complete passing mix;
an amplifier after the recorder silences physical output during QA. Earlier
failed logs remain as evidence. Do not use fixed FPS for audio tests.

Older test destinations and dimensions were updated only for approved changes:
the floor is now visible, the binding is accessible from the causeway, the crown
is taller, the tower farther away and weather more audible. Music waveform/tail
and drift criteria were retained. The Windows certificate-store warning is an
environment warning; rendering/audio tests do not use HTTPS.

Headphone audition on the user's WH-CH720N remains subjective acceptance. No
headphone-specific EQ response is claimed. Temporal captures and scene tests
cannot establish that every player will find the experience frightening.

## Reference basis

- [NVIDIA GPU Gems water simulation](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models): geometry waves, derivatives and independent fine normal detail.
- [Godot rendering limits](https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html) and [large world coordinates](https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html): Compatibility, bounds and the tower's compressed render representation.
- [Godot spatial shader reference](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html): explicit normal spaces and directional/local lighting distinction.
- [Godot visibility ranges](https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html): simplified distant representations; this implementation needs no complex LOD framework.
- [SuperCollider offline synthesis](https://doc.sccode.org/Guides/Non-Realtime-Synthesis.html) and [envelopes](https://doc.sccode.org/Classes/Env.html): long authored modulation/decay without runtime synth cost.
- [Frictional Games' horror lessons](https://frictionalgames.com/2019-10-9-years-9-lessons-on-horror/): anticipation, consistency and player-driven uncertainty informed pacing.
- [Godot Dummy audio implementation](https://github.com/godotengine/godot/blob/master/servers/audio/audio_driver_dummy.cpp): explanation of the recording-clock diagnosis, independently verified by local clock probes.

Existing licensed rock textures were reused; no additional third-party asset or
production dependency was introduced. Procedural additions and generated audio
are documented in `THIRD_PARTY_NOTICES.md` and `assets/audio/README.md`.
