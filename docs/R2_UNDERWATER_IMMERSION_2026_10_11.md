# R2 underwater immersion, bounded review packet

**REVISE current phase / USER VISUAL REVIEW.** One candidate and one correction
are complete. Underwater visuals remain unaccepted; no R2 PASS, canonical
promotion, full C5 closure or R3. Continue in **Codex / Astra High requested /
SAME CHAT** after the user's visual decision. Actual model selection is not
independently exposed.

Implementation commit: `9fd2125ab28b71d3f56721c8e7e848815b19dbb1`.

Starting HEAD and verified remote wave branch:
`17271f6a4b5b3f9b4347c1ac11bb4ba57df7ef99`. Successor:
`codex/r2-underwater-immersion`, in the single Shore root. Canonical remains
`938ab18311e022e41d515f27e45b22e002ea0081`. The final HEAD is the local packet
closure commit reported in the chat; the successor has not been pushed and is
not remote-equal. The previous remote branches are unchanged.

The new [scoped decision](R2_WATER_ACCEPTANCE_2026_10_11.md) records explicit
acceptance of waves, boundary and transport while retaining underwater rejection.
All older decision/evidence files remain immutable.

Only three runtime files change:

- `shaders/effects/coastal_fog.gdshader`: red-only eye-to-surface extinction and
  scattering in the existing spatial fog pass. Final controls: density **0.10
  inverse metres**, scattering RGB **(0.20, 0.032, 0.038)** in shader space.
- `shaders/post/postprocess.gdshader`: replace double red attenuation and flat
  screen-pattern suspension with depth absorption **0.07 inverse metres**, fixed
  channel ratios (1, 3.6, 4.3), capped at 12 m. Existing refraction, blur and the
  complete ordered-dither block/intensity 0.80 remain unchanged.
- `src/systems/weather_director.gd`: bind the existing smoothed immersion and
  actual CPU waterline; tint existing world-space mineral motes as sediment with
  submerged alpha **0.42**. Dry/ocean material values restore exactly.

Additional changes are the two focused harnesses, evidence runner, scoped decision,
this report, roadmap gate metadata and the retained review packet. No new assets,
dependencies, renderer, audio system, geometry or movement mechanism.

Diagnosis: camera classification and rendered uniforms work. Released Space
genuinely dives; held Space resurfaces. The old treatment applied absorption by
camera depth equally to near and distant objects and lacked spatial extinction.
Double absorption also crushed nearby contours. No classification fix was needed.

Representative actual eye/water values in metres, identical before/after:

| View | Eye Y | Water Y | Geometric depth | Post depth |
| --- | ---: | ---: | ---: | ---: |
| Above | -114.0169 | -114.5220 | -0.5051 | 0 |
| Crossing | -114.4050 | -114.3448 | 0.0603 | 0.0209 |
| Shallow | -114.6215 | -114.2383 | 0.3832 | 0.3109 |
| Mid | -115.7059 | -114.2042 | 1.5017 | 1.4752 |
| Deep rise | -105.3923 | -99.0286 | 6.3637 | 6.6535 |
| Resurfaced | -114.0151 | -114.1819 | -0.1669 | 0 |

Red flag is 1 throughout those chamber samples, including above-water swimming;
zero depth disables treatment. Reset clears both uniforms and fog immersion.
The difference between geometric and post depth is the unchanged controller's
12/s smoothing, not an injected value. Every rendered sample matches the player's
filtered depth exactly. Genuine idle input reaches 2.501 m; ordinary ritual
interaction/sideways input reaches 1.237 m. A labelled supplemental placement above
the floor at ritual age 18 s initially reaches 9.900 m, then normal upflow resumes.
It is not evidence that the player can hold a deep dive against the accepted carrier.

[Eight matched comparisons](reviews/r2-underwater-immersion/comparison.png),
[9 s input dive/resurface clip](reviews/r2-underwater-immersion/dive-resurface-paired.mp4),
[3 s supplemental deep-rise clip](reviews/r2-underwater-immersion/deep-rise-paired.mp4).
Baseline left, final candidate right. Actual simulation at 60 Hz, captured every
four physics ticks; 597 exact camera/FOV/state/clock pairs. Stills and decoded
motion keyframes were inspected. The initial density 0.16/scatter (0.24,0.034,0.042)
obscured too much detail; the sole correction reduces those two controls. Its
comparison and hash-verified source snapshot remain in the packet. The final deep
view is still very murky: floor/landmark readability and convincing immersion need
the user's judgment, not an automated artistic PASS.

Mechanical evidence: Godot **4.7.1.stable.official.a13da4feb**, real Compatibility/
OpenGL3 on AMD Radeon 860M; import/parser exit 0 and shader execution completed.
Preview activation/resurfacing/repeated reset PASS. Unchanged swimming PASS:
1,831 swimming frames, clearance 0.34–0.89 m, both signals and dry return. Unchanged
ritual startup PASS: clearance 0.505 m, age 4.517 s, rise 0.099 m. Static validation
8/8 and diff checks pass. No full temporal/performance/route/cancellation campaign
or listening was performed. Boundary/CPU-GPU wave tests were not rerun because
their complete owners/bindings are unchanged.

Independent-run inactive controls: 350/416 pixel-identical. The first packaging
identity assertion failed and is not reported as a pass: eight binding frames
vary by at most 139 pixels, 58 ocean frames by at most 10 pixels, consistent with
particle variation. The separate frozen same-state shader A/B is pixel-identical
for dry and submerged ocean, confirming no shader-treatment change there.

Limits: depth comes from opaque geometry; upward water-path clipping uses a local
waterline plane, not full wave-ray intersection or multiple scattering. This is
supported Compatibility rendering, not Forward+ volumetric fog. The pre-existing
idle swim position encounters the floor underside during ascent, limiting those
views; no collision edit conceals it. The deep-rise start avoids that underside.
Sandbox user-data/shader-cache warnings remain. Import also logged two asset-MD5
file-read errors while exiting 0, with no script/parser errors. Generated metadata
changes were restored; the final real-render control smoke passes after import.

[Preservation receipt](reviews/r2-underwater-immersion/preservation.json) verifies
all other tracked runtime/shader sources, wave gain/speed/sharpness, 0.09 m seal,
37 s/24 m ritual, lift, camera/FOV, lighthouse and dithering, plus all 12 original
untracked user files. [Review metadata](reviews/r2-underwater-immersion/review.json)
and [compressed full traces](reviews/r2-underwater-immersion/runtime-traces.zip)
retain values, hashes and controls. Raw PNGs remain under
`artifacts/qa/visual/r2-underwater-20261011/`.

References checked: [Godot 4.7 depth reconstruction](https://docs.godotengine.org/en/4.7/tutorials/shaders/advanced_postprocessing.html),
[screen/depth limitations](https://docs.godotengine.org/en/4.7/tutorials/shaders/screen-reading_shaders.html),
and [PBRT transmittance](https://pbr-book.org/4ed/Volume_Scattering/Transmittance).
