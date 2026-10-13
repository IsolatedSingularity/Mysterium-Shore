# Hydra aftermath candidate, 2026-10-12

Historical first candidate. Current user-directed revision and actual main
BAT/EXE playtest: [Hydra v2](AFTERMATH_HYDRA_V2.md). This packet is preserved.

**CANDIDATE AWAITING USER VISUAL/AUDIO REVIEW.** Codex / requested Astra High /
SAME CHAT. R0-R3 remain PASS; R4 remains NOT OPEN. No artistic acceptance is inferred.

## Scope and preserved baseline

HYBRID, one integrated two-headed lighthouse objective. Canonical was verified
at `0c1edd9e0bd76395917418bc0344c327e86a06b2`. The complete previous candidate
`3c163b7a935d153cb37a7b93909ed72229f169aa` (runtime `99d6c7164a2698f17ad4dbea976e943a6e196f2a`)
is the parent of isolated branch `codex/aftermath-hydra-revision`.
Runtime implementation: `a4763f99efb402ce64c38d3342ebac69316117f0`
(initial implementation `96d4fbe0def3cecbf09f10fe609d626dd2313184`; final follow-up
declares the same eight audio paths explicitly for static validation/export).
The evidence commit follows it; obtain the final branch head from Git/provenance.

- BASELINE: previous candidate is reference-only, not an accepted artistic packet.
  Accepted R1/R2/R3 packets were inspected and remain unchanged.
- PRESERVE: primary mesh dimensions/taper/crown, rootedness, 78-degree slouch,
  pre-climax behavior, 18.5-second ritual/recovery, eight distant towers,
  island/forest/chasm/water/stairs, R/P, FOV69, 480x270, Compatibility/dithering,
  audio buses and Master limiter.
- MODIFY: secondary branch/growth, coupled rigid contraction timing, spatial
  lantern contents, asynchronous original murmurs. New authored geometry lives
  in focused builders, not a generic rig framework.
- FORBID: primary reconstruction, camera compensation, independently rooted
  duplicate, whole-tower scaling, cloth, Forward+, new production dependencies.
- ACCEPTANCE VIEWS: fixed road z75, coast (-20,1,28), rim z139 and preserved
  spawn principal view, with old/new pre-climax and aftermath states; live walk.
- STOP CONDITION: one candidate and one bounded splay correction, then user review.

Affected zones: `lighthouse_landmark`, `coastal_spine`, `chasm_rim`; contracts
C0 ownership, C2 recovery/reset, C3 attachments, C4 rigid optics, C6 presentation,
C8 audio. No terrain, route, water or forest owner was edited.

## Implementation and controls

`lighthouse_hydra.gd` attaches to spine frame 4 at local (0,7000,12000), the
authored structural rear (+Z), independent of gaze. Five rigid tapered members
emerge through local reveal planes and moving closure faces over 26 seconds.
Opening corbels, full-width sockets and a distinct rigid crown share that root.
The single artistic correction changed only secondary splay from -0.60 to +0.25
radians: the first renderer candidate was hidden behind the primary tower.
Neither the primary geometry nor the fixed cameras changed for this correction.

`shore_ritual.gd` retains progression ownership. Natural visible recovery arms
growth; a grounded forward crossing of z75 requires at least 8m of valid approach
travel. Initialization, respawn and P teleport do not trigger it. Growth persists
through R/P, falls and recrossing, once per completed session.

`lighthouse_aftermath.gd` schedules local pulses and reciprocal propagation
through the shared junction, with 0.38s/link delay and 0.48 cross-branch gain.
A caught extension (local t0.50-1.05s) releases over 0.27s, then settles with a
damped response. Lateral follow-through, separated head response and quieter
corrections share this state; rigid member dimensions never animate.

| Artistic control | Default | Bounds / meaning |
|---|---:|---|
| `aftermath_impulse_degrees` | 5.5 degrees | 0-6, local primary impulse amplitude |
| `aftermath_head_recoil_degrees` | 6 degrees | 0-8, rigid primary crown recoil |
| `hydra_growth_seconds` | 26 seconds | 22-34, staged emergence duration |
| `aftermath_seed` | 711 | Repeatable event selection |

The frozen slouch remains 78 degrees. Secondary proportions and splay are authored
builder constants, not new public controls. Heads have distinct delay/departure
responses and actual moving optical origins.

`lighthouse_lantern.gd` places six physical lens rings and seven luminous volumes
inside each glass enclosure. Occlusion, depth and rigid motion replace UV-cell
television static. The primary exterior mesh is preserved; rare restrained red
and separate white fluctuations follow each head's state.

`generate_aftermath_audio.py --hydra` creates eight original 19-second mono
formant/aspiration murmurs with no words or external audio. Four sources per head
follow its rendered optical bearing at a bounded 70m listener radius. Local
strain, junction load, optics, independent source offsets and pitch separate
their performances. Structural loops remain underneath. Runtime evidence exposed
an inherited compressed-byte/PCM-frame loop-bound error; the aftermath sources
now use decoded length times sample rate. Existing unrelated sources are unchanged.

## Evidence and decisive checks

- [Fixed comparisons](reviews/aftermath-hydra/fixed-comparisons.png),
  [growth stages](reviews/aftermath-hydra/growth-stages.png),
  [live keyframes](reviews/aftermath-hydra/motion-keyframes.png).
- [Synchronized walk/growth video](reviews/aftermath-hydra/hydra-walk-growth.mp4)
  and [lossless runtime mix](reviews/aftermath-hydra/Master-review.flac).
  No audio gain normalization. Full source capture remains in ignored artifacts.
- [Measurements](reviews/aftermath-hydra/measurements.json),
  [provenance](reviews/aftermath-hydra/provenance.json),
  [numeric camera/motion/audio traces and fixed PNGs](reviews/aftermath-hydra/evidence-traces.zip).

Focused safety passes 2,135 assertions: exact primary mesh-buffer hashes against
3c163b7, fresh/recovery/R/P/teleport/crossing/once-only state, complete rigid growth,
bounded joints, attachment precision, sampled cross-body clearance, optical
origins, eight routed voices, decoded loop length and 30/60Hz state agreement.
This is neither exhaustive collision certification nor a performance gate.

Final live evidence captures 2,190 distinct frames at 29.9996 fps (median interval
33.34ms, p95 38.72ms, maximum 72.26ms). All eight voices remain playing after
growth; finite stereo 48kHz audio peaks at -11.73 dBFS after the existing limiter,
with zero clipped samples and zero discarded capture frames. The real crossing
occurs at wall 28.164s, z75.057, after 33.058m of valid approach travel. In the
55-second review clip it occurs about 10.16s in; emergence completes about 36.2s in.
Video/audio alignment uses the shared recording-start wall clock, with normal
audio-block latency, not a sample-exact audiovisual synchronization claim.

Godot 4.7.1 Compatibility renders compile successfully. Pre-climax coast/rim
comparisons are pixel-identical; road/spawn differ by 4/20 pixels respectively.
Those tiny differences are retained, not called exact preservation. Primary
vertex/index/normal/UV data are byte-identical; unrelated owners are unchanged.

Seven of eight independently executed static checks pass, including explicit
audio resource references. The aggregate static validator does **not** pass:
its 520-line module limit already fails
on unchanged baseline `main.gd` (524 lines); baseline lighthouse was 542 and this
candidate is 571. No tolerance was changed or unrelated refactor attempted.
The old candidate test also rejected its obsolete 5.1-degree departure/zero-quiet
expectations before its report-path failure. It was not relabeled a pass.
Early harness failures, one shader uniform-name error and the first audio-loop
failure were diagnosed and corrected. A sandbox-only headless launch crashed
before engine startup; the real-renderer run succeeded with normal host access.
Generated `.import` stat changes compare equal after line-ending normalization
and are excluded from the commits; unrelated generated UID files remain untracked.

## Reference, review limits and next decision

The supplied Janice Dublin Animation Dancer clip was sampled at 0.25s intervals
for the idle pulse and as an overview. It shows arcs interrupted by held extension,
staggered release and delayed extremities. This informs timing, not elastic stone.
The user's local video is reference-only and is not copied into the repository;
its path, SHA256 and inspected intervals are in provenance.

Implementation references: [Godot 4.7 Basis](https://docs.godotengine.org/en/4.7/classes/class_basis.html),
[spatial shaders](https://docs.godotengine.org/en/4.7/tutorials/shaders/shader_reference/spatial_shader.html),
[spatial audio](https://docs.godotengine.org/en/4.7/classes/class_audiostreamplayer3d.html),
[WAV sample/codec semantics](https://docs.godotengine.org/en/4.7/classes/class_audiostreamwav.html),
and [damped springs](https://theorangeduck.com/page/spring-roll-call).

Rendered growth and temporal frames were inspected. Both heads are visible after
the splay correction, but the rear branch remains foreshortened and its earliest
opening/junction is partly hidden by the main body from these views. Whether
the connection, weight and Dancer-like interruption read strongly enough is an
explicit unresolved artistic question. Small internal lights are also constrained
by the preserved 480x270 presentation. No more autonomous artistic iteration.

No subjective listening or spatial-localization acceptance is claimed. Review
the actual mix, both head performances, progressive emergence and quiet/spasm
contrast before integration. Future rain/water, industrial chasm, relic/context
instructions and R4-R10 work remain outside this pass.

Disposition: **CANDIDATE AWAITING USER REVIEW; REVISE current artistic objective
if the rear growth or motion remains insufficient.** No phase promotion.
