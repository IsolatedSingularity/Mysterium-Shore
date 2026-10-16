# Read-only storage audit

Census: **52,969,029,418 logical bytes (52.969 decimal GB)** in the root project, before new repair media/export. External managed worktrees are separately inventoried in [storage.json](storage.json). This is logical file size, not allocated/resident OneDrive space. Folder rows overlap and must not be summed. No deletion, GC, cleaning, reset, worktree removal or OneDrive mutation occurred.

| Folder | Bytes | GB | Disposition |
|---|---:|---:|---|
| `artifacts` | 27,970,441,872 | 27.970 | PROTECTED: mixed active worktrees, evidence and backups |
| `.tools` | 22,896,710,885 | 22.897 | KEEP / PROTECTED: tools and audio authoring workspace |
| `.git` | 1,111,565,068 | 1.112 | PROTECTED: repository history and object store |
| `docs` | 669,821,639 | 0.670 | KEEP: durable review and baseline evidence |
| `artifacts/qa` | 6,307,715,451 | 6.308 | ARCHIVE-CANDIDATE: select historical diagnostics only |
| `artifacts/recovery` | 1,341,303,770 | 1.341 | PROTECTED: rollback copies |
| `artifacts/releases` | 994,620,116 | 0.995 | PROTECTED: current and historical exports |
| `.tools/horror-audio-source` | 20,643,397,335 | 20.643 | PROTECTED: authoring source and research outputs |

All located `.godot` caches together total **2,377,911,051 bytes** (overlapping project scopes excluded at file level). REGENERABLE after each owner's explicit inactivity/approval check; currently PROTECTED for active worktrees. Worktree path, dirty/untracked output and census errors are retained in the JSON. Ownership beyond this chat's attachments is not inferred from age. Original R4A and baseline-evidence worktrees remain attached; root and other workers' checkouts remain intact.

Largest individually reviewable archive candidates:

- `artifacts/hydra-v4-worktree/artifacts/qa/hydra-v4/candidate-safety.log`: 2,515,769,736 bytes. Preserve a diagnostic summary and provenance before any separately authorized archival/removal.
- `artifacts/qa/r3-seam-localized.log`: 299,632,809 bytes. Historical diagnostic; same archival rule.
- `.tools/blender/blender-4.5.14-windows-x64.zip`: 398,661,046 bytes. Installer/archive candidate after confirming the extracted tool remains usable.
- `artifacts/r4a-integrated-20261015/package/MysteriumShore.exe`: 201,231,240 bytes, SHA256-identical to the current installed EXE. Candidate redundant export copy only after preserving the installed source receipt and current rollback strategy. Do not remove the installed EXE or recovery copies.

These four candidates represent **3,415,294,831 bytes (3.415 GB)** of possible future reclamation, not approved deletions. Up to 2.378 GB of generated caches is a separate conditional opportunity after ownership checks. Do not add overlapping cache/worktree/QA totals blindly. Accepted baselines, rejected evidence, Git objects, uncommitted files and rollback packets remain protected.

The 20.643 GB `.tools/horror-audio-source` contains 7.774 GB `workspace/undercroft`, 6.175 GB `rack-ambience`, 2.074 GB `rack-study`, and 1.435 GB `sc-campaign`. These are not classified as disposable caches or verified duplicates of the separate Horror Audio project. Their source, assets, provenance and outputs require their owner's review. The current scan found no `.git/lfs` directory; do not infer missing Git objects or perform GC.

Recommended separately authorized housekeeping: review the two giant logs, the downloaded Blender archive and the exact duplicate export first; approve specific paths and preserve diagnostic provenance; then audit inactive caches/worktree ownership. No broad 50 GB cleanup is safe from size alone.
