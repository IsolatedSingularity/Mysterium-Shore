# R4-B environmental believability, 17 October 2026

Codex / requested Astra High / NEW CHAT. Hybrid correction explicitly authorized
by the attached final-environmental-review request. This is the existing R4-B.

BASELINE: live remote rain-response and local main 940e745df781c57dcda8ae7674837a230cf96981;
installed runtime 7038f240b2276bb8623611228fb7170efd586430, EXE
fa4c0941c382d3f502d47af3a8d1a91363e98c3800166a2e36be6655b7584cd1.
Remote main verified 941703f7bee4075e1a87e4822162bc35ccc9bccb. Art unaccepted.

PRESERVE: R1/R2/R3, Hydra/eight towers, layout/forest, shared water/weather clocks,
particle pools, startup RNG transaction, shelter/immersion, score and ritual,
69 degree FOV, 480x270 Compatibility/Jolt, all owner worktrees and installation.
MODIFY: coupled weather presentation (regional mist, short rain/contact contrast,
coast Bayer 0.80 -> 0.96 with deep 1.08); one surveyed beach's real substrate and
shallow relief; existing wet materials/drainage; bounded spatial storm voices.
FORBID: new phase, global fog multiplier, water optics, lighthouse changes,
R5/R6 hero sounds, new renderer/dependencies, global erosion, cleanup.
ACCEPTANCE VIEWS: existing twelve fixed views plus standing beach/relief and
road-to-forest. Identical fixtures before/after, native motion and actual mix.
STOP CONDITION: one integrated preview and at most one bounded correction;
stop for Jeff's visual and headphone listening judgment. No artistic PASS.

Zones: south_approach, shore_threshold, coastal_spine, hill_branch, chasm_rim and
the existing shelter threshold. Contracts C0/C1/C3/C4/C5/C6/C8/C9/C10.
The explicit dither instruction supersedes C6's historical coastal 0.80 value.

## Research used

Read R4_ATMOSPHERE, R6_SOUND_DESIGN, FOREST_COAST_SITE and all four previous
review packets. Inspected retained original game images and three temporal
samples from each revision. Earlier coastal-continuation mist separates forest
depth better; latest contacts are more legible but near streaks are long bright
bars. Historical motion is not matched across all four: locations/clocks and
staging differ; the first atmosphere still fixture did not fully settle weather.
Do not claim an exact four-way A/B. Fresh current-source fixtures are retained.

[Met Office cloud formation](https://weather.metoffice.gov.uk/learn-about/weather/types-of-weather/clouds)
supports a bounded inland cloud layer; retain clear nearby route air and coastal
bank variability instead of increasing density everywhere. Change the existing
air integrator's forest envelope, not sample count or another fog owner.

[Lagarde wet-surface physics](https://seblagarde.wordpress.com/2013/03/19/water-drop-3a-physically-based-wet-surfaces/)
distinguishes porous absorption from reflective surface films. Preserve albedo
detail and place water sheen selectively; reject universal blackening or gloss.
Sky-only reflection remains an approximation without local reflected geometry.

The actual beach survey shows a sloping strip, roughly -2.5 m at x=-12 and
-4.0 m at x=-20 near z=28; the old coast camera floats above it. New acceptance
views are fixed at ordinary standing height before editing. Shallow relief
stays above the tidal boundary and is applied before common mesh/collision/ground
sampling. No shader-only displaced floor or new water-height authority.

Inspected actual 1K diffuse and GL-normal maps for Poly Haven coast_sand_01
(Rob Tuytel, 15 m), sand_02 (Charlotte Baglioni, 2.14 m), coast_sand_03
(Rob Tuytel, 3 m), plus roughness bytes verified against API MD5. Choose sand_02
for fine deposition and coast_sand_03 for adjoining coarse shingle, only at this
site. Reject coast_sand_01's broad 15 m tile here. Asset files are CC0 per
https://polyhaven.com/license; no website beauty render is admitted as an asset.

[Godot 4.7 spatial shader reference](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html)
and [AudioStreamPlayer3D](https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html)
checked against the installed 4.7.1 engine. Keep ordinary spatial players and
ambience-owned buses; max_distance and unit_size jointly affect attenuation.
Aggregate verified surface contacts into bounded material voices, not one audio
event per drop. Runtime capture, source hashes and listening remain separate gates.

Rain-on-metal (wlabarron 509113), rain-on-wood (SamsterBirdies 584267), and
pavement rain (Arctura 34069) source listings and preview bytes inspected.
The first two are CC0; pavement is CC BY 3.0. Metal was recorded indoors and
needs human fit review for an exposed car. Dedicated gravel/sand recordings
remain a sourcing gap. No numerical analysis will be described as listening.

## Single bounded correction after first native preview

First preview improved the sand substrate and reduced near-rain bars. Forest
mist and shallow relief remained too restrained; rail highlights remained weak.
One correction: persistent forest-only extinction floor (no coast/rim increase),
local deposition ridge amplitude 0.085 -> 0.14 m, and coated-metal Fresnel/edge
normal readability. No more artistic search follows. First preview retained.
First-use startup warmup reached 740.072 ms; do not hide it in warmed profiles.
