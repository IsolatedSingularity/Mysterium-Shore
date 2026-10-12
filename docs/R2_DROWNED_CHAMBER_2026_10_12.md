# R2 drowned chamber candidate

**R2 DROWNED-CHAMBER CANDIDATE / USER VISUAL REVIEW. REVISE current phase.**
No R2 PASS, canonical integration, R3, or autonomous backlog execution.
Handoff: **Codex / Astra High requested / SAME CHAT** for the visual decision.
Actual model/effort is not independently exposed.

## Source and launch

Actual starting/base HEAD: `5db828ddd541a75d58ca419f7bfcef0cc90d92a1`.
Successor: `codex/r2-drowned-chamber`. This is a descendant of published
`17271f6a4b5b3f9b4347c1ac11bb4ba57df7ef99`, not a replacement of that branch.
The previously unpublished three-commit underwater checkpoint was inspected,
preserved intact and published as `codex/r2-underwater-immersion` before branching.
Its reports, source and evidence remain; its visuals were never presumed accepted.
Canonical remains `938ab18311e022e41d515f27e45b22e002ea0081`.

Implementation commit: `74e711afeb18b335134dbe568420ddca35b5498f`, also
recorded in the packet's `preservation.json`;
the final publication HEAD and remote equality are recorded by the closing chat.

Live review: `C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\Launch_Drowned_Chamber_Review.bat`.
Ordinary road start: `C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\Launch_Mysterium_Shore.bat`.
Both launch the same root and bundled Godot 4.7.1. Review starts on the last dry
landing, with normal WASD/mouse/E/Space, production physics and clocks. R retains
the ordinary road recovery. No duplicate game directory or frozen review camera.

## What changed

- Removed the observation pier, pier guards, swim-access ramp and raised
  entrance-to-relic causeway. A continuous closed sediment volume follows the
  actual excavated wall mesh. Two 24-tread flights, 3.2 m wide, with a 2.8 m
  submerged landing, continuous rails/stringers, braced bed-anchored columns and
  a routed lamp cable replace the basin connection. Upstream descent is unchanged.
- Before: nominal pool bed 1.75 m below water; the relic's causeway was 0.65 m
  **above** water. After: nominal 8 m depth, measured **7.526 m** at the relic bed;
  ordinary camera submersion reaches **7.853 m**. Water still rests at Y=-114.5.
  Broad sediment accumulation rises near walls, with closed sides/bottom below.
- The old 25.62 m rod/collar fork is replaced with one authored, closed, connected
  **32 m by 14.1 m** GLB. Actual leaned vertical height **31.783 m**; buried
  **4.064 m (12.79%)**, visible **27.719 m**. Its above-water portion projects to
  **34.51 by 43.95 pixels** from the recorded 480x270 last-landing view (natural
  FOV 69 at this early local entry). This is measured composition, not acceptance.
  Dimensions use actual imported vertices; the component log's transformed AABB
  is a looser enclosing box and must not substitute for those measurements.
  The low binding is reached by diving. No dry path or relic shelf remains.
- Retained the local underwater spatial pass. Sole optical correction changes
  murk extinction 0.10 to 0.06/m and eye-depth absorption 0.07 to 0.018/m; local
  work/bed light energies become 7.0/4.5. Near sediment and iron remain separated
  from the distant crimson volume. Final dither, water motion and forces stay fixed.
- Swimming text is exactly **Hold SPACE to rise**. Both it and the lift hint
  appear once for two seconds and fade for one. Actual ceiling obstruction and
  E prompts remain separate. Reset clears pending presentation without rearming
  tutorials on wave bob or re-entry.

Inspected sources and design decisions: [reference record](R2_DROWNED_CHAMBER_DESIGN_2026_10_12.md).
The U-DIVE submerged stair photograph informed disappearing rails/sediment contact;
K60 informed load paths; a Science Museum iron trident informed continuous forged
branches/taper. Inspected Poly Pizza candidates were rejected as small stylized
weapons. The hero has editable project-owned profile/export source, no downloaded
mesh. Poly Haven Damp Sand by eye-candy.xyz supplies verified original CC0 1K
diffuse/OpenGL-normal maps, with license, hashes and provenance beside them.

## Evidence and decisive checks

[Six gameplay views](reviews/r2-drowned-chamber/six-views.png),
[silent ordinary-input route](reviews/r2-drowned-chamber/ordinary-input-route.mp4),
[supplemental surface relic](reviews/r2-drowned-chamber/diagnostic-surface-relic.png),
[supplemental sediment contact](reviews/r2-drowned-chamber/diagnostic-sediment-contact.png).
Supplemental images use explicitly relocated safe starts, with live classification;
they are not route evidence. The continuous route relocates only to the initial
dry landing, then uses production InputMap through dive, E, initial lift and R.

Real renderer: **4.7.1.stable.official.a13da4feb, Compatibility/OpenGL3,
AMD Radeon 860M, JoltPhysicsDirectSpaceState3D, 480x270**. Still frames, final
sequence and decoded motion keyframes inspected. No audio listening performed.

- `drowned_chamber_test.gd`: PASS, 333 floor rays, 320 wall-sector seam checks,
  upward normals (minimum Y=0.9925), single imported mesh, ordinary stair descent
  and dry return, transient hint expiry and idempotent reset.
- `drowned_chamber_preview.gd`: PASS, real 7.853 m camera depth, reachable E
  binding, initial lift and physical R recovery. Both hints last 3.0 s and fade.
- `drowned_relic_diagnostics.gd`: PASS, actual camera/red-water classification
  equals postprocess uniforms at `RenderingServer.frame_pre_draw`. Per-tick route
  traces include pre-process samples and must not be mistaken for rendered state.
  Pass order remains opaque geometry/water, spatial fog (priority -100), canvas
  absorption and final dither (layer 20), then HUD (21/22). OpenGL NDC reconstruction
  is exercised in the actual Compatibility renderer.
- Existing boundary PASS; unchanged production GPU test PASS, **9,600 probes,
  original 0.001 m tolerance**. Startup, red-sea flotation/fall/return and dive/relic/
  session-reset PASS. Same-state dry/ocean shader controls are pixel-identical.
- Live review entry smoke PASS. Static validator and diff checks recorded in
  the packet; all eight static checks pass. The 324-triangle authored GLB export
  was reproduced byte for byte. Full-journey harness was migrated to the submerged binding contract
  and parsed, not executed. No full performance/temporal/cancellation campaign.

Failures retained: initial GDScript type inference errors were fixed before the
first renderer candidate. A sandbox check-only launch crashed natively; the same
check succeeded through the real local runtime. First return test found the ramp
starting 0.6 m inside the old slab, creating an ascent lip; aligning the join and
its collision winding fixed it. The old flotation test began measuring before
ascent from the deeper bed finished; its wait now derives from depth/2.6 m/s plus
settling, with all clearance limits unchanged. First rendered underwater treatment
was too dark; one bounded optical correction is retained beside it. First/final
route cameras are **not pixel-comparable** after the entry seam repair and correction
of a capture timing error (stair view read before the requested look applied).

Frozen runtime hashes cover upstream descent/island owners, lighthouse, camera/
swimming, water boundary/wave owners, ritual timing/rise and audio arbitration.
The complete dither tail is identical; all 12 original untracked user files retain
their hashes. No listening or perceptual PASS is inferred from these checks.

## Remaining gate

Every pre-closure delivery remains **OPEN/BLOCKING**: water realism and decisive
pacing (including existing mix suppression); upstream architectural coherence;
authored finale wall break-off; aftermath-tower scale/composition; integrated R2
closure after visual approval. R3 keeps its traversal/safety gate. Outdoor ocean
overhaul and new lighthouse/ambient/proximity audio remain separately staged.

Limits: the chamber remains deliberately dark/crimson; legibility, monumental
scale and water appearance need user review. Underwater extinction reads opaque
depth and clips upward rays at a local plane, not exact wave intersections or
multiple scattering. No artistic search beyond the single correction was run.

## Reproduction

From the Shore root, use the bundled `Godot_v4.7.1-stable_win64_console.exe`
with `--path . --rendering-method gl_compatibility --rendering-driver opengl3
--audio-driver Dummy --script res://tests/integration/NAME.gd` for the named
checks above. Component/startup/red-sea/dive checks can additionally use
`--headless`; preview, GPU and uniform checks require the real renderer.
For either new capture harness, set `SHORE_FLOOD_OUT` to a **new nonexistent**
directory, preserving this packet. The route capture uses seed 711, 60 physics
ticks/s and one frame per four ticks. Its MP4 contains 625 frames, 41.667 seconds
at 15 fps, scaled 2x by nearest neighbour. It is silent.
