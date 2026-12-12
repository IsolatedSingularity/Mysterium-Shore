# Chasm-V2 rollback preservation audit, 2026-10-14

**PASS for bounded preservation and installed Hydra verification.** This is not
artistic acceptance, a full gameplay test, or permission to start asset implementation.
No runtime edits, rebuild, reinstall, reset, branch/worktree change, deletion, merge
or push occurred in this audit. Current workflow documentation alone was reconciled.

## Identities

| Role | Verified identity |
| --- | --- |
| Live canonical remote `agent/roadmap-baseline` | `0c1edd9e0bd76395917418bc0344c327e86a06b2` |
| Live development remote `codex/aftermath-hydra-v6-duet` | `5ff70028d58b885caa1935cd8581b558ed26bfa2` |
| Local HEAD on that development branch | `a865f1caac1af1bfd30ef087e7b9f1ee9e8b2a03` |
| Preserved V5 ancestor | `428e0271cda5deb7e9bee07ca019ddeaa0c0ac4b` |
| Pre-chasm V6-derived root runtime | `edaf49e53ec58cf5a746e3cf4e9c0573af537a84` |
| Installed source and runtime content | `bdd75a72df8954cec34034d2e9c0461a76130241`, industrial-chasm-prototype |
| Rejected V2 runtime | `ca8bdd31e3ede5fdd1c353a27db517449d53bfe3` |
| Exact inverse revert | `0dab9cda69b08da009775bf1c06cd28a1797250a` |

Remote refs were read live with `git ls-remote`; a sandbox DNS failure required a
read-only elevated retry. All named canonical/V5/Hydra/V1 baselines are ancestors
of local HEAD. Neither live remote contains the local V2 advances. Historical
V2 evidence remains at `c6f6cd7` and `docs/reviews/industrial-chasm-v2/`.

Installed EXE: `artifacts/releases/windows/MysteriumShore.exe`.
SHA256: `648C7655BA4BAE22F254EFB2CD75D8928DDCC3AD32D30DDCACABA8122C98E464`.
Its newer hash differs from the prior Hydra EXE as expected after V1 additions;
that difference alone is not a Hydra regression.

## Exact rollback and protected content

The revert restores all nine V2-touched paths to their pre-V2 Git content: the two
temporary review BATs, `PROJECT_MAP.json`, `abyss_system.gd`, `industrial_chasm.gd`,
the added `chasm_excavation.gd`, and three `chasm_v2_*` integration harnesses. The
temporary BATs, excavation helper and three harnesses were removed by that earlier
revert, not by this audit. No Hydra file was in its scope. Current runtime, renderer
configuration, root BAT and verifier have no Git diff from pre-V2 `daaccc6`.

Compared with the pre-chasm Hydra receipt, 264 of 267 entries are byte-identical,
including Hydra geometry, controllers, voices, presentation, staircase/rails, water,
renderer configuration and player controls. The three changed shared owners were
reviewed in [shared-files.diff](shared-files.diff):

- `main.gd`: delegates the identical command-line collection loop and registers
  industrial acoustics and the L developer toggle. Hydra probe dispatch is unchanged.
- `shore_ritual.gd`: adds an explicit developer-completed snapshot. Existing ritual
  and Hydra progression functions are unchanged; the new method is called only by
  the developer state request, not an ordinary fresh launch.
- `abyss_system.gd`: adds the V1 industrial child after building the existing route.
  Route, bearing, excavation and water algorithms are unchanged.

The V1 preservation receipt retains passing 1,920 rays/484 bearings and route,
support, guards, collars, excavation and water hashes. Those historical mechanical
checks were inspected, not rerun. Full per-file SHA256s, ancestry, receipt hashes,
rollback path list and starting user-owned file hashes are in
[preservation-audit.json](preservation-audit.json).

Starting Git status reports `industrial_chasm.gd` modified, but its Git content
diff is empty and LF working bytes match the installed receipt. It was not rewritten
or normalized. Pre-existing untracked notes/UIDs were preserved.

## Launcher and packaged probe

`Launch_Mysterium_Shore.bat` invokes `tools/Verify-InstalledBuild.ps1`, then the
exact EXE above with fullscreen and forwarded arguments. The verifier checks the
EXE hash, all 275 receipt entries, and inventory of 273 resources; the other two
entries are project configuration files. All pass. The prior receipt similarly
contains 265 resources plus two configuration entries.

Fresh command: `Launch_Mysterium_Shore.bat --verify-hydra`. The packaged runtime
prints embedded source `bdd75a72df8954cec34034d2e9c0461a76130241`, then
`EXE_HYDRA_PASS`: junction 1, birth 5.2 s, states pull/brace, full growth,
eight inertial joints and eight voices. Launcher exit is 0. Raw evidence:
[installed-hydra.txt](installed-hydra.txt), [launcher-exit.txt](launcher-exit.txt),
[installed-verifier.txt](installed-verifier.txt), [installed receipt](installed-build.json).
The probe stages aftermath through the existing packaged owner. It is not a natural
ritual walkthrough, audio audition, visual approval or exhaustive regression test.
The sandbox reports unavailable shader-cache writes; rendering and the probe complete.

## Documentation and disposition

Only AGENTS, ASSET_STRATEGY, VISUAL_WORKFLOW, ROADMAP, roadmap_status and
MASTER_CONTEXT were reconciled, with this new evidence packet. Historical reports
are unchanged. Guidance now distinguishes subsystem versions, prototype/foundation/
acceptance, authorized breadth-first sampling, free/no-signup authored assets first,
actual-preview research, no crude procedural fallback, and one convincing in-engine
sample before expansion. Rollback/install claims require exact provenance.

Hydra refinement remains **DEFER nonblocking issue**. Chasm-V1 remains an unaccepted
PROTOTYPE; V2 remains REJECTED. R4 is NOT OPEN. No new art or broad QA was attempted.
Handoff: **Codex / requested Astra High / SAME CHAT**; requested setting, not a
verified model identity. Stop at completed audit and documentation reconciliation.
