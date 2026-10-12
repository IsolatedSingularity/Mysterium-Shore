# R2 water motion successor, 2026-10-11

Codex / Astra High requested / SAME CHAT. Hybrid, one bounded R2 revision.
Starting HEAD `87a3b5f6e3a049a093ee155541df20c1b8e2147b`; successor branch
`codex/r2-water-motion-revision`. Original experimental branch remains intact.
Implementation: `598049a1fc42bca4cc93432f0e71a597f404dd4c`; final HEAD is the
packet closure commit reported in the handoff. Local commits only.

The user confirmed playing `Shore\Launch_Mysterium_Shore.bat`. A diagnostic
invoked through that exact batch launcher loaded the sole Shore root using the
bundled GUI Godot 4.7.1 executable, Compatibility/OpenGL3 and Jolt. Runtime values:
37 s ritual, CPU/GPU gain 1.02, 25,281 water vertices, 161x63 wall data texture,
0.08 m seal, mid-ritual upflow 5.3187 m/s and actual peak velocity 5.2183 m/s.
It carried the character 2.814 m in 75 physics ticks and reset cleanly. The loaded
source hashes match the named commit. No game process was running before the
diagnostic; this verifies the confirmed launch path now, not a recording of a
previously closed play session. There is no evidence of a stale deployment.

The user rejects the prior intensity result as underwhelming. Boundary appearance
remains accepted; no acceptance of the intensity packet is inferred.

BASELINE: `87a3b5f`, `docs/reviews/r2-flood-intensity/` and fresh matched captures.
PRESERVE: amplitude 1.02, 37 s phases, 24 m rise, physical state owner, fixed mesh,
wall triangles/contour, all authored geometry/collision, lighthouse/motion,
postprocess/dither 0.80, camera/FOV, Compatibility, ocean and user files.
MODIFY: ritual six-wave phase speed 0.67 -> 1.05 through a two-second integrated
ramp after awakening, preserving idle phase; second harmonic coefficient
0 -> 0.18 times agitation for steeper crests and analytic normals; wave-aligned moving
surface detail/crest response; seal padding 0.08 -> 0.09 m.
FORBID: geometry redesign, camera relocation, test relaxation, broad refactors,
trident/towers/ocean/R3/renderer work, canonical promotion or force push.
ACCEPTANCE VIEWS: same standing chamber, early and middle gallery rise,
near-surface surge and underwater; short actual wave and player-rise samples.
STOP CONDITION: inspect first rendered pairs before containment/GPU QA; one
candidate and at most one bounded correction, then USER VISUAL REVIEW.
Zones: red_chamber and descent_gallery contact; C0/C2/C3/C5/C6, C4 preservation.

The wave design retains the same six directions, wavelengths and amplitudes.
The previous dominant-wave period was about 9 s and much of the visible surface
detail drifted independently and slowly. Surface-following swimming further
reduces the apparent vertical displacement. Sharper crests and coherent normal/
texture travel address motion cues rather than another amplitude multiplier.

Exact production edits: `src/world/red_sea_state.gd` owns the revised wave
equation; `shaders/environment/chasm_water_boundary.gdshaderinc` mirrors its phase
and height, and `shaders/environment/red_tide.gdshader` mirrors displacement and
derivatives, advects surface detail, and adds crest response plus broken wall
froth within 0.85 m of the actual wall. `src/world/chasm_basin.gd` binds the two
controls. `src/world/chasm_water_boundary.gd` changes only seal padding by 1 cm.
`src/systems/shore_exploration.gd` corrects the ceiling-contact hint. Additional
files are diagnostic/capture tools, this record, status and evidence.

The actual baseline interaction lifted the player 16.745 m in the sampled 21 s;
the final waveform lifted them 15.822 m. This is not a stronger transport claim.
The separate overhead reproduction hits `ChamberBedrockFloorCollision` from
below at roughly y=-114.64. Ordinary input moved 3.616 m during the three-second
probe; this does not establish complete escape. The prompt now says "Blocked
above. Swim clear." while ceiling contact prevents lift. The runtime probe
observed that correct hint for 269 frames. No floor, route, controller or camera
edit was made to conceal the obstruction.

One candidate and one corrective iteration were used. The first candidate passed
the seal but failed unchanged startup clearance (0.074 m) because the faster
idle wave met the floor underside. The correction restores original idle
displacement and gates the new speed/waveform to awakening/agitation. Final
startup clearance is 0.505 m. An earlier explicit-type parser error was repaired
before valid rendering; its log is retained. No further artistic iteration.

Five native 480x270 pairs were inspected before containment/GPU testing, then
the corrected pairs were inspected again. Surface detail travels coherently and
crest bands are easier to distinguish, but the fixed mid-rise still remains
dark; the improvement is principally temporal and is not human approval. The
underwater treatment is unchanged apart from the moving surface overhead.

[Five paired stills](reviews/r2-water-motion-revision/comparison.png),
[6.07 s paired wave clip](reviews/r2-water-motion-revision/waves-paired.mp4),
[10.07 s paired actual-rise clip](reviews/r2-water-motion-revision/player-rise-paired.mp4).
Baseline is left, candidate right. Stills match camera/FOV, ritual age, mean rise,
agitation and water clocks; shallow-view immersion differs (0.131 versus 0.330 m)
because the waveform differs. Still pairs and temporal keyframes were inspected.
Clips are actual production simulation, sampled every
four physics ticks at 60 Hz, not animated screenshots; player trajectories may
differ with the waveform. Raw frames remain in `artifacts/qa/visual/r2-motion-revision-20261011/`.

Unchanged wall test: **PASS**, 148,825 checks; sampled overlap 18.080 to 150.876 mm
(required >=0 and <160 mm), 6 m minimum 25.141 mm, worst solve residual 0.0407 mm.
Fixed mesh: 25,281 vertices, 49,920 triangles, 640 perimeter edges. Production
vertex GPU readback: **PASS**, 9,600 radius/height probes within 1 mm. Startup,
actual interaction, lift, repeated resets and contact hint checks pass. Static
validation passes 8/8. No full journey, long temporal sweep, performance campaign,
new Python suite or audio listening was run. OpenGL reports an unavailable shader
cache folder; real rendering and readback completed.

Packet receipts preserve source hashes, settings, failures and commands.
The first valid candidate is preserved in a hash-verified `first-candidate.patch`.
`preservation.json` binds the final captured source to the implementation commit,
verifies all 12 user files, and records protected-path checks. Wall triangles,
R1, chamber/relic/pier construction, collision/traversal, 37 s/24 m progression,
free look, underwater postprocess/dither 0.80, renderer, ocean and previous
evidence remain unchanged. Original branch and canonical are unmodified.

Disposition: **REVISE current phase / USER VISUAL REVIEW**. The sampled seal
blocker is resolved; the prior intensity result is user-rejected and this
successor awaits visual approval. No R2 PASS, full technical closure or R3.

References checked: [Godot 4.7 spatial shaders](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html)
for vertex/normal spaces, and [GPU Gems water simulation](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models)
for summed waves, analytic derivatives and geometric versus surface-detail scales.

Staged requests remain explicit and unimplemented: monumental partly buried
occult iron trident/sediment/lighting/proximity audio; twelve megalophobic aftermath
towers; outdoor ocean/material improvement under R5. No roadmap phase advance.
