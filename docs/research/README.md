# Research foundation and implementation entry point

**2026-10-23 corrected future research order:** [R7 engineering, QA, worktree/branch and disk cleanup](R7_ENGINEERING_UPKEEP_2026_10_23.md) follows R6's reviewed checkpoint (potentially after hiatus). [R8 Compatibility/Forward+ renderer comparison](deep-roadmap-20261015/R7_RENDERING_PHYSICS.md) then precedes unified R9 creature design/rig/animation/chase. The renderer dossier's **R7 filename is historical**, not the current phase number. R10–R12 remain unchanged. This research does not open future phases or authorize destructive cleanup. [Dated decision](../ROADMAP_AMENDMENT_2026_10_23.md).

Updated 2026-10-15, following Jeff's authorization to audit R4-R6 and research the rest of the roadmap. This is the current research-scope authority, read with [ROADMAP](../ROADMAP.md) and [phase status](../roadmap_status.json). It supersedes older instructions to postpone R7-R12 **research**, including those in dated briefs, dossiers and the Nihei reset. It does not supersede phase order, frozen art, or implementation gates. R3 Nihei remains an artistic HOLD; R4 is not open. No model, audio, dependency, renderer change or gameplay implementation is admitted by this research.

## Read the relevant argument, not just its links

The existing [R4-R6 synthesis](r4-r6-20261015/README.md) and its three dossiers remain substantive foundations. The new material audits them and fills the landscape, architectural, technical and future-phase gaps. Recommendations are project-specific design proposals unless explicitly identified as source facts. A citation verifies a source, not the proposed game's quality.

| Roadmap area | Required research | Decision it supports |
| --- | --- | --- |
| Existing R3-R6 research | [Audit and remaining uncertainty](deep-roadmap-20261015/AUDIT_R3_R6.md) | Distinguish useful research from unresolved sourcing, spatial composition and perceptual proof. |
| R4 atmosphere and R5 forest ascent | [Forest, coast and maintenance](deep-roadmap-20261015/FOREST_COAST_SITE.md), plus [R4](r4-r6-20261015/R4_ATMOSPHERE.md) and [R5](r4-r6-20261015/R5_ASCENT_ITEMS_UI.md) | Site-conditioned growth, drainage, exposure and construction, rather than uniform tree or prop scattering. |
| R3 Nihei and R11 expansion | [Architecture and island topology](deep-roadmap-20261015/R3_R11_ARCHITECTURE_MAP.md) | Functional plant relationships, connected voids, sightline staging and meaningful same-island branches. |
| R6 sound craft | [R6](r4-r6-20261015/R6_SOUND_DESIGN.md) and the audit | Recorded material identity, motion/state causality, quiet intervals and actual listening. |
| R7 engineering, Git and storage upkeep | [Research-backed refactoring, QA consolidation and branch/worktree/local disk retirement](R7_ENGINEERING_UPKEEP_2026_10_23.md) | Safely retire verified abandoned worktrees/branches and real local bloat, plus proven code/QA duplication, without losing local-only history, art or rollback. |
| R8 renderer; preservation of R1–R4 physics | [Renderer experiment and physics boundaries](deep-roadmap-20261015/R7_RENDERING_PHYSICS.md) | Historical R7 filename now serves R8; compare feature-equivalent renderers, depth/fog/transparency, motion and performance without assumed migration. |
| R9 unified creature | [Creature admission, constraints and locomotion](deep-roadmap-20261015/R8_R9_CREATURE.md) | R9-A purpose-built rig and planted behavior; R9-B selected-route locomotion only after explicit artistic acceptance. |
| R10 | [Spatial audio boundary](deep-roadmap-20261015/R10_SPATIAL_AUDIO.md) | Pending external listening gate, smallest realtime integration, licenses and perceptual evaluation. |
| R12 and any hiatus | [Release and resumption evidence](deep-roadmap-20261015/R12_RELEASE.md) | Verify the actual exported/installed artifact without inventing artistic completion. |
| All asset-bearing phases | [Asset and source register](deep-roadmap-20261015/ASSETS_EVIDENCE.md) | Exact candidates, suitability, rights, missing verification and admission sequence. |

## Required consumption record for a substantial implementation task

Put a short **Research used** section in the task's existing design/review packet, not a new bureaucracy or test suite. It must identify: the pinned working source and accepted reference; the relevant dossier sections and original sources actually inspected; the observed real-world or technical relationship being reproduced; the chosen approach and one credible rejected alternative; how that choice changes geometry/material/state ownership or audio; the first player-visible proof; and the remaining uncertainty/stop condition. For assets add exact files, authors, rights, hashes and inspection status. A list of URLs or 'researched Godot' does not satisfy this requirement.

Reuse still-valid research instead of performing a perfunctory fresh search. Recheck version-sensitive API behavior, downloadable contents and current acquisition terms at implementation. For a new site, inspect its actual terrain and cameras even when its technique is already researched. If evidence contradicts a dossier, record the conflict and prefer the actual pinned source/runtime; do not silently build a workaround around obsolete assumptions.

The task contract still declares BASELINE / PRESERVE / MODIFY / FORBID / ACCEPTANCE VIEWS / STOP CONDITION. One representative slice, minimum sanity checks, genuine game captures, at most one bounded artistic correction, then human review. Engineering PASS and artistic acceptance remain separate. The dossiers' proposed first experiments are not authorization to run them together or to bypass the phase gates.

## Evidence vocabulary and limits

**SOURCE-READ:** inspected code, official documentation or primary research. **PREVIEW-INSPECTED:** examined a source's image, not its production mesh. **ARCHIVE-INSPECTED:** obtained exact bytes and inspected contents. **IMPORTED/RENDERED/AUDITIONED:** require corresponding local evidence. **ARTISTICALLY ACCEPTED:** requires Jeff's explicit judgment. These states are not interchangeable or implied by one another.

This browser pass read remote repository files, public primary references and selected actual reference/asset previews. It did not run Godot, inspect new complete asset archives, listen to new audio, rebuild, install or verify local worktrees. A container download of the crane metadata failed; the public metadata remained web-readable. Existing Nihei archive/capture reports remain historical evidence with their own producing identities. Do not relabel them as new inspections.

## Branch and integration policy

Research extends the existing `browser/roadmap-nihei-r4-r6-20261015` documentation line; no new branch is required. At the audited baseline, `c7f6fc3f481818babdfdf9180b826ec005dd9e0e` was ten documentation-only commits ahead of canonical `agent/roadmap-baseline` at `63aa608f9a22f7d206b29caf70f3de867fe94b6e`. The older research line at `011174405905e1e8b40ff39ebd3d18a02ec9435d` was already an ancestor of that documentation head. These are baseline observations, not permanently current HEADs.

Publish the consolidated documentation through a verified non-forced fast-forward when canonical ancestry and the docs-only diff still permit it. Do not merge the divergent Hydra runtime line merely to share research. Keep the Nihei evidence packet pinned at `e8557f45596292f4ce40ea42655f4cd8b3e6922e`; its copied runtime files are not canonical source. Historical branch deletion and local worktree cleanup require separate ownership checks/authorization. Other workers must inspect their local state and merge normally; never reset them to make a browser record true.
