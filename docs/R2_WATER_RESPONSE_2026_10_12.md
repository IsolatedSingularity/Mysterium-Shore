# R2 water response candidate

**R2 WATER RESPONSE CANDIDATE / USER VISUAL REVIEW. REVISE current phase.**
Codex / Astra High requested / SAME CHAT. No R2 PASS, canonical merge or R3 start.

Starting HEAD: `2f4a25af612a0df2ed44df11e7d9c490ad87e5f4`.
Successor: `codex/r2-water-response`. Implementation: `c67414ef1a7f7c5147c2355a22af42e48bf09876`.
Final publication SHA/equality are reported in the closing chat.
Canonical remains `938ab18311e022e41d515f27e45b22e002ea0081`. Earlier checkpoints
and evidence remain intact.

Launch unchanged: `C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\Launch_Drowned_Chamber_Review.bat`.
Normal WASD/mouse, Space jump/swim, E and R recovery. Same Shore root.

## Causes and changes

The baseline jump's first submerged rendered eye is **0.003343 m below the wave**,
but filtered depth and red fog are zero; body contact is already true. The 12/s
depth filter, 0.005 m cutoff and subsequent 0.3 m blend delay immersion. Camera
classification now samples the shared surface at pre-draw, after head motion and
water updates. Both optical consumers receive that state. Red optics activate
on the first submerged frame and clear on exit. Existing refraction, extinction,
crimson scattering and ocean controls remain; no opaque overlay is added.

The old smoothstep spreads 24 m over 26.429 s. The new water-only envelope pauses
until **1.25 s**, then smoothly reaches 24 m at **14 s**. Its analytic velocity
feeds the carrier plus clearance feedback, with 0.9 s onset response and the
unchanged 6.2 m/s ceiling. Dramatic pressure, wave agitation, lighthouse staging
and audio retain their old schedule. Total ritual remains **37 s**. Pre-draw
publication also prevents water uniforms lagging updated height by a physics tick.

| Measured from E onset | Before | Candidate |
|---|---:|---:|
| Real upward speed exceeds 0.5 m/s | 3.933 s | 1.533 s |
| Player rises 1 m | 4.567 s | 2.067 s |
| Player rises 10 m | 10.200 s | 4.433 s |
| Surface rises 1 m | 6.783 s | 2.833 s |
| Surface rises 12 m | 16.750 s | 7.633 s |
| Full 24 m surface rise | 29.952 s, analytic | 14.000 s |
| Maximum observed upward speed | 4.056 m/s | 4.432 m/s |

No recorded lift ceiling collision. Candidate eye clearance after 8 s is
0.424–0.772 m; maximum vertical acceleration is 8.487 m/s². Transport uses continuous
move-and-slide, without position snaps. The route covers 18 s after interaction.

The influence-driven 69-to-55 zoom is removed: **69 throughout** route/recovery
and deterministic aftermath checks. Matched eye/pose views show the consequence:
55-to-69 projection makes objects about **24.3% smaller linearly** on screen.
No lighthouse scale, position, gaze or geometry compensation.

Dither uses `smoothstep(0,122.5,-camera_y)` with a smooth radial mask, full inside
98 m and zero at 108 m from the chasm center. The endpoint uses existing resting
level minus nominal sediment depth. Amplitude interpolates 0.80 to **1.08** through
`deep_dither_amplitude`, independent of time/traversal. Measured mid/deep-gallery
amplitudes are **0.939 / 1.068**. Coast/ocean remain 0.80; viewport, stationary Bayer
matrix and tonal steps are unchanged. Zones: rim, descent gallery, red chamber;
contracts C2/C3/C5/C6, with C4 preserved.

## Evidence and verification

[Immersion pairs](reviews/r2-water-response/immersion-comparison.png),
[isolated dither pairs](reviews/r2-water-response/depth-dither-comparison.png),
[lighthouse FOV pairs](reviews/r2-water-response/lighthouse-comparison.png).
[Jump](reviews/r2-water-response/jump-crossing.mp4) and
[binding/lift/recovery](reviews/r2-water-response/binding-lift.mp4) clips: left before,
right candidate, silent. Only route start is relocated; subsequent motion uses
InputMap physics. Pre-interaction positions/clocks and named comparison eyes match.
178 intermediate transit frames differ in orientation by up to 0.231 degrees,
consistent with retained playback-dependent warning tremor; they are not pixel-matched.
Later cameras differ because transport changed. Fixed relocations are diagnostics.

Godot 4.7.1 Compatibility/OpenGL3, AMD Radeon 860M, Jolt. PASS: parser; 3,701 envelope
samples/analytic derivative; 124 depth samples; FOV/cancellation/37 s ownership;
ordinary jump/E/lift/R; existing boundary; **9,600 GPU probes at unchanged 0.001 m**;
ocean/red dive/session checks; pixel-identical dry/ocean shader controls. Render
traces show zero red optical-depth/water-uniform error, two actual crossings and
no spurious above-water red treatment. Static validation and diff checks accompany
the packet. Still comparisons and decoded keyframes from both encoded clips were inspected.
No artistic correction was used.

Retained harness failure: the initial jump landed on stairs, so later walking
entry could not prove jump immersion. It was corrected to jump diagonally clear
using unchanged controls before capturing both versions.

[Design/references](R2_WATER_RESPONSE_DESIGN_2026_10_12.md) records exact Godot 4.7
sources. Changed owners: player, main, weather, experience, ritual, red-sea state,
basin uniform publication and postprocess, plus focused tests. Geometry/material
owners, launcher, wave/boundary equations and all 12 user files are preserved.
Logs, hashes and full render traces are retained with the compact packet.

## Limits and stop

No full performance/temporal/cancellation campaign or audio listening. The existing
local-plane optical approximation remains. True wave crossings still change medium.
Wider-FOV landmark impact, earlier ascent against unchanged audio and dither need
user judgment. Chamber geometry is provisionally preserved, not universally approved.

All **OPEN/BLOCKING**: broader water realism/mix suppression; upstream architecture;
authored finale masonry break-off; aftermath-tower megalophobia; integrated R2
visual/technical closure. No autonomous backlog work follows this candidate.
