# Subsystem rollback packet

Baseline: `66c0e5fe56c87f88c5e3bc7d3344f9fce81466d6`.
Correction parent: `50fc0e8d4e91becf0622268cc54cc12c5ed7292b`.
Installed producing source: `0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5`.
No installed file was replaced, so installation needs no rollback.

Do not reset, switch, clean or restore another worker's checkout. For comparison,
create a detached disposable worktree from the preserved baseline:

```powershell
git worktree add --detach artifacts/r5a-final-baseline-review 66c0e5fe56c87f88c5e3bc7d3344f9fce81466d6
```

Subsystems and dependencies:

| Subsystem | Paths | Rollback unit |
|---|---|---|
| Permanent strip and two road spikes | `src/core/main.gd`, `src/world/prop_field.gd` | Presentation commit in IDENTITY.md; independently reversible |
| Organ anatomy, material, anchor, animation and local sound | `assets/models/organs`, `shaders/environment/living_organ.gdshader`, `src/world/living_organ.gd`, `src/world/ocean_system.gd`, `src/systems/shore_exploration.gd`, `src/audio/organ_voice.gd`, `assets/audio/organs` | Organ implementation commit in IDENTITY.md, revert as a unit in a separate writable review branch |
| Editable art and provenance | `art_source/r5a-final`, model/audio provenance, `THIRD_PARTY_NOTICES.md` | Keep as historical evidence; original `art_source/r5a-correction` and `r5a-anatomy` remain unchanged |
| Evidence | `docs/reviews/r5a-final-20261023`, new `r5a_final_*` tools/tests | Keep; earlier packets are not overwritten |

The new shader depends on authored UV2/COLOR.b rest coordinates; do not combine it
with the old GLB as a runtime rollback. Old animated grounding and the new fitted
anchor also belong to different implementations. Restore their coherent baseline
or revert the organ commit, rather than mixing asset/anchor generations.

To test a rollback without touching an owned worktree, create a new branch/worktree
at the final review HEAD, then revert only the recorded implementation commit(s).
Do not force-push this review branch or modify main. The baseline history retains
exact original GLBs, Blender sources, licenses and all previous review packets.
Local raw AVI, first-candidate/failed-check logs, Blender backups and intermediate
exports remain in the current isolated worktree, excluded from the compact publication.
