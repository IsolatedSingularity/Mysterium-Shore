# Bounded visual workflow

Process addendum to `ROADMAP.md` and C0/C4/C5/C6; not a new roadmap or runtime
configuration. `roadmap_status.json` remains the sole phase-status authority.
Read the current source and phase report when architecture prose is stale.

Current development policy (2026-10-14): authorized breadth-first sampling is
compatible with one bounded objective per pass. Deferred Hydra refinement does not
block a separately authorized sample. PROTOTYPE is exploration, FOUNDATION FROZEN
preserves a subsystem with explicit refinement debt, and PRODUCTION ACCEPTED requires
scoped user acceptance plus technical gates. Chasm-V2 is rejected; restored V1 is
still an unaccepted prototype. Neither sampling nor rollback implies acceptance.

Ordinary structures and equipment start with free, no-signup authored assets and
actual-preview research under `ASSET_STRATEGY.md`. Do not substitute crude procedural
models when sourcing fails. Produce one convincing sample in the actual renderer,
using intended materials and gameplay composition, before expansion. Review that
sample at the bounded visual gate; do not populate the whole environment first.

Version and accept subsystems separately. Record local HEAD, remote refs, preserved
subsystem source, candidate/revert commits, installed EXE SHA256 and embedded source.
A newer whole-EXE hash can reflect another subsystem's additions. Compare protected
owners/resources and inspect shared-file changes before judging a regression. Never
restore an older canonical runtime over newer Hydra/chasm work. Installation claims
require the root BAT's receipt check and appropriate bounded packaged probe; retain
mismatch evidence and stop before unapproved repair. Historical recipes below are
reference-only where their source anchors differ from the current subsystem.

## Classify the work, then choose its gate

| Work | Examples | Acceptance |
| --- | --- | --- |
| Deterministic | Input, state/reset, serialization, coordinate transforms, equations, tests, measured performance | Targeted objective checks. No user visual stop for genuinely behavior-preserving nonvisual work. |
| Perceptual | Silhouette, composition, thickness, material identity, mood, megalophobia | Comparable renderer views and explicit user judgment. Numbers can reject defects, not certify the art. |
| Hybrid | Gaze, placement, flood surfaces, stairs, motion, imported hero assets | Minimum safety checks, visual preview, user decision, then the remaining technical gate. Both must pass. |

A transform calculation is deterministic; whether its placement feels right is
not. A beam direction dot product proves optical aim, not that the head appears
to attend to the player. A flood-height test does not prove wall-to-wall water.
A performance result is tied to hardware, renderer and named views.

## The normal iteration

One player-visible objective, normally 2–4 coupled controls, one candidate. State
the source commit, scope, affected zones/contracts and stop condition first.
“Change distance and lateral placement while retaining the accepted mass” is one
composition pass. Adding new materials, topology, fog and animation is not.

1. Preserve the baseline. Inspect its actual frames, parameter values and user
   decision. Diff the owning files; use a separate branch/worktree when needed.
2. Make the bounded edit. Run parsing/import safety and the smallest relevant
   invariant checks needed to render without a known crash or corrupt state.
3. Capture 3–5 representative gameplay views from the actual candidate. Inspect
   them immediately beside the baseline. No auto-reframing or diagnostic-only win.
4. If visibly wrong, reject it now. At most one bounded correction within the same
   scope; then return the evidence and stop, rather than search indefinitely.
5. If plausible, present the pair and STOP at USER VISUAL REVIEW. No broad QA,
   exhaustive pose/temporal sweeps, polish, refactor or phase advance while pending.
6. After explicit acceptance, freeze that visual packet, run the remaining owning
   phase tests and update phase status only when both gates are satisfied. If QA
   forces a visible change, the new candidate must be reviewed again.

For gaze/motion, add one short acquisition or finale clip at this early gate;
static endpoint images cannot accept temporal behavior. Full route/cancellation,
coverage, performance and long temporal runs follow visual acceptance. Mechanical
faults may still require immediate targeted diagnosis; this is not permission to
skip minimum safety checks or claim an unrun test passed.

## Accepted means a specific decision about a specific packet

Use `docs/visual_baselines/<id>/record.json` with selected PNGs and, for motion,
a retained clip/sequence referenced by the decision. The v1 format and commands
are in `visual_baselines/README.md`. Temporary candidates stay in fresh ignored
`artifacts/qa/visual/<run-id>/` directories. Never overwrite an accepted directory.
Keep accepted captures small and available in Git; do not commit whole QA trees.
Larger motion evidence needs a durable accessible archive, not an ephemeral path.

A visual packet is immutable after acceptance. Create a successor with a new ID
and `baseline_id` rather than editing history. Freeze all named properties unless
listed in MODIFY. Record exact control values, source owner locations and readable
visual invariants (silhouette/profile, crown proportions, surface identity, etc.).
The coordinator checks that the declared unlocks match the user's actual request.
Partial approval freezes only explicitly approved dimensions; preserve that exact
scope in a decision note. Do not mark the entire packet `accepted` until its full
stated scope/views are approved. A direction bracket is reference-only.

No approval is inferred from “tests pass”, an agent recommendation, silence, or
an old screenshot. If the requested baseline cannot be recovered, record that
limitation and submit an initial proposal; never silently substitute the latest
candidate. Rollback means restoring the visual owner's scoped changes from the
accepted source or reverting this candidate on its isolated branch, not a global
reset that erases another agent's work. Unrelated fixes can remain.

**Coupling rule:** moving an object farther naturally changes projection. Unlock
that requested composition dimension, but keep shape/material/camera frozen.
Do not compensate with scale or geometry unless those are explicitly unlocked.
If the requested combination cannot fit the preserved constraints, show the
bounded result and the conflict rather than secretly degrading another property.

## Prompt grammar

The coordinator translates everyday language into this short card. Proposed
numbers below are examples, not new approvals or replacements for user values.

```text
LOCATION / MODEL / CHAT: Codex / Astra High / NEW CHAT
PHASE / TYPE: R1 / hybrid, one bounded composition change
BASELINE: <accepted packet ID + source commit; otherwise REFERENCE ONLY>
PRESERVE: silhouette, physical dimensions/mass, crown ratios, surface treatment,
          current articulation mechanism, ritual timing, camera and renderer
MODIFY: <2–4 named controls, before -> proposed after, units/coordinate frame>
FORBID: topology/taper edits, new neck-like bending, vein deformation,
        automatic rescaling, camera/FOV compensation, unrelated cleanup
ACCEPTANCE VIEWS: <named fixed gameplay views + short clip if motion changes>
STOP CONDITION: one preview packet; at most one correction; stop for user review;
                no full QA, polishing or phase promotion yet
```

“Move it right” becomes: in the accepted coast camera, translate the landmark
along that camera's horizontal right vector (projected into the island XZ plane).
Do not infer +X, change yaw, or turn a requested lateral move into an offshore
move. Define distance from a fixed island anchor separately; show the achieved
screen displacement. A proposed 3% frame-width shift is a preview hypothesis,
not a universal tolerance or automatic acceptance rule.

“Make it look at me” becomes: rotate the rigid lantern/crown using the existing
nominal attention mapping toward the live player eye. Preserve body silhouette,
existing broad-body motion, crown dimensions and timing; keep optical residual
aim separate. Review coast/rim, deep-before and finale plus a short movement
sample. If the existing rig cannot do that without a new mechanism, document the
missing degree of freedom and stop; do not invent an extreme upper-body bend.

“Make it slightly smaller” becomes: declare which dimension is changing. For
an ambiguous screen-size request, preview a conservative proposed 5% change to
apparent scale only, preserving all local dimensions, distance and camera. Never
reinterpret it as radial slimming or a several-fold distance change. An explicit
user percentage overrides this example. “Skinnier” instead unlocks radial controls,
not height, crown or distance; show the original alongside it.

“Keep it megalophobic” becomes: preserve the selected perceived mass/scale cues
in named gameplay frames, with visible ocean/context where requested. Occupancy
measurements are descriptive guards calibrated only after approval. No universal
occupancy threshold, automatic multiplier or head-size compensation is authorized.

For R2: PRESERVE chamber walls, route/collision, free look, reset and red-sea height
ownership; MODIFY only flood boundary/visual containment; FORBID camera changes,
wall widening or lighthouse posing to hide gaps. Compare identical flood heights
above, at and below the surface. R3 similarly separates visible stair architecture
from the accepted smooth support route. This does not authorize R2/R3 now.

## Fixed-view recipe and capture migration

At reset anchor `8ff2b10`, `lighthouse_visual_loop.gd` already names coast,
acquisition, rim, descent, deep-before, ritual-start, mid-rise and finale views.
Reuse those names and gameplay positions. Initial preview: coast, rim,
deep-before, finale; add acquisition/descent when affected. Final R1 acceptance
covers all relevant states, not just a flattering view. Diagnostic oblique/isolated
views may explain a defect, but never substitute for playable views.

Current concrete seeds: coast feet (-20,1,28); rim at `road_center(139),0.85,139`;
descent uses `route_point(0.55)`; deep causeway feet (60,-110,245); ritual samples
age 0/19/37 through the production ritual owner. These are recipe seeds, NOT a new
physics map. Record the actual resulting eye transform, FOV/near/far and state.
Do not recompute a look-at camera from a changed landmark for comparative captures.

After Astra relinquishes these files, migrate the existing harness in one preserving
pass: add explicit view selection and unique output directory; read the production
candidate's settings rather than reconstructing hard-coded D950/A4.8 variants;
export numeric camera transforms and all resolved properties; record source commit,
clean source tree, engine/renderer, viewport, seed, clocks and deterministic ticks.
Keep existing comparison experiments separately named as diagnostic variants.

Freeze or explicitly drive weather, shader TIME, scan/pose, water and ritual clocks;
seed alone or `--fixed-fps` alone does not establish reproducibility. Capture after
post-draw, record the real eye and repeat one identical view to check stability.
Keep lens rain/postprocess settings fixed. Do not claim pixel determinism across
GPU drivers. If clocks/cameras are not controlled, label historical captures
non-comparable; the offline tool does not repair or infer missing metadata.

## Art-direction controls: concrete migration, not a new runtime owner

Use the current `ShoreLighthouse` exports before adding infrastructure. Keep the
pose -> fictional world -> render chain single-owned. A future thin per-object
Resource/preset may expose placement, proportions, gaze, deformation and material
groups; it must read/write the owner, not duplicate constants in docs or the map.

| Intent | Existing control/owner at reset anchor | Locked unless explicitly requested |
| --- | --- | --- |
| Offshore/lateral placement | `landmark_position` in `lighthouse_system.gd` | Local mesh dimensions, `apparent_scale`, `render_scale` |
| Apparent size | `apparent_scale` | Body/crown local proportions and camera |
| Body width/height | `foundation_radius`, `lower_body_radii`, `upper_body_radii`, `body_radius_scale`; `spine_length`, `foundation_height` | Independent crown dimensions, topology and placement |
| Crown proportion | `lantern_radius_scale`, `lantern_axial_scale`, gallery/roof parameters | Runtime crown rigidity and optical attachment |
| Attention/broad lean | Existing attention anchors, pose functions and player-eye mapping | No invented direct control or new articulated-neck mechanism |
| Surface treatment | Owning materials/monolith shader | No geometry edits to imitate a material change |

The first migration copies current defaults exactly, snapshots before/after resolved
values, and proves identical representative renders before exposing new art choices.
Do not change topology, materials and control architecture together. Prefer a small
preset over a global editor UI, generic rig framework or second configuration owner.
Each control documents units, coordinate space, legal range, affected properties and
whether it needs a rebuild. Extending the property inventory is a separately reviewed
migration, not an excuse for the comparison tool to ignore unknown changes.

## Roadmap integration and handoffs

R1–R3 use hybrid previews followed by their existing technical exits. R4 uses the
same camera/state recipe but separate renderer-labelled proposals: the strict
same-renderer regression comparator deliberately rejects a renderer change. R5/R6/R7
require material/motion review, with sourcing in `ASSET_STRATEGY.md`. R8 retains its
listening gate rather than substituting pictures for audio. R9 admits one scoped
branch/reveal at a time. R10 does not silently restyle accepted content.

No phase is opened or passed by a preview packet. After a visual decision, use the
same Codex chat for the bounded technical close when context is still clean; use a
NEW CHAT for another primary objective or stale/overloaded context. Every handoff
states Browser/Codex, chosen model/effort and SAME/NEW CHAT explicitly. Do not spend
a Pro turn asking the user to restate an already documented scope.
