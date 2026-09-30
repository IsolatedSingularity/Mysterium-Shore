# Player-Facing Contracts and QA Harness

These contracts exist to stop regressions without freezing the current implementation. Prefer observable player behavior over exact node counts, private fields or incidental construction details.

## Contract levels

### C0: boot and composition

The approved Godot version can import and start the project without parser, shader or missing-resource errors. The player, world and required runtime directors exist. A clean clone must not need ignored local folders created by hand before the static validator can pass.

### C1: traversal

Every intentional route can be entered, traversed and exited as designed. The player does not fall through seams, snag on ordinary joins, tunnel through intended blockers or become trapped by a branch that is meant to return.

Movement feedback follows actual movement. Holding movement into a solid obstacle must not continue locomotion footsteps or meaningful head bob while displacement is negligible.

Tests may sample exact geometry when the geometry itself is the contract, but should not require arbitrary collider or node counts merely because the current implementation happens to use them.

### C2: interaction and session state

Interactions must have clear range/facing rules, deterministic ownership and explicit reset behavior. Session-local discoveries remain session-local. One event should have one owner: fall recovery, pickup completion and similar state transitions must not race through independent reset paths.

### C3: world coherence

Systems representing the same phenomenon share one state where practical. The current sea clock drives rendered waves, swimmer height and boat flotation. Attached vehicle lights remain attached in model coordinates. Sheltered spaces suppress exterior weather effects according to the same spatial intent used by presentation and audio.

A coherent result matters more than preserving a particular internal class boundary.

### C4: presentation

Automated visual QA is a guard, not an art critic. A capture harness should verify that a fresh image was produced, dimensions are correct, the frame is non-empty/non-black and critical landmark regions are present where objective checks are reliable. Human review remains required for composition, horror effectiveness, material quality, fog, lighting and other subjective art decisions.

Captured artifacts need a fresh-run manifest or equivalent timestamp/baseline so old images cannot be mistaken for current evidence.

### C5: audio

Automated audio QA should prove required events actually contribute signal in expected windows, that routing/state transitions work and that the final mix does not clip. Subjective sound quality remains a listening test.

Future spatial-audio work should add localization acceptance rather than merely checking that stereo audio exists. A useful target is repeatable source-position identification under headphones across front/back, left/right, elevation and distance cases, using the actual runtime path.

### C6: performance

Performance claims are hardware- and viewpoint-specific. Measure representative road, shore, chasm rim and deep-gallery views. Track frame-time distributions and physics cost rather than only an average FPS. Refactor expensive geometry only after measurement shows material cost.

## Change protocol

For a non-trivial change:

1. Identify the affected zone(s) in `docs/world_layout.json` and the relevant contract levels above.
2. Read the owning runtime files before editing.
3. For established engine/rendering/physics/audio techniques, inspect exact Godot 4.7 documentation first and then a credible implementation or reference when useful. Do not substitute an invented approximation merely because it is easier to generate.
4. State the smallest player-visible acceptance criterion before implementation.
5. Run the cheapest relevant static/unit check first, then traversal/render/audio/performance harnesses only when they are relevant.
6. Report what was actually executed. Never promote a historical green result to current verification.

## Test design rule

A test may depend on an implementation detail only when that detail itself is intentionally part of the design or performance contract. Prefer statements like “every authored utility pole exposes valid conductor anchors” over “there are exactly 36 insulators,” unless the exact count is intentionally required.

The existing traversal, collision, swim, flotation and coherence tests are valuable and should be retained while assertions are gradually moved toward these contracts. Do not rewrite the whole suite in one pass.
