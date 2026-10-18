# Current root-launch installation: actual switchbacks and coastal correction

17 October 2026 second follow-up. The original root `Launch_Mysterium_Shore.bat` now launches the actual previewed lower switchback geometry connected to a complete road-to-lookout ascent. The prior update retained the old centerline with new materials; that mismatch is corrected here. Upper reversals use wide turning platforms with separate flight portals. Fog is 25% denser than the previous install, buoy dimensions are about 2.31 times larger, boat/buoy separation is 114.07 m rather than 74.97 m, and the buoy has a faint amber glow. FOV remains 71 degrees.

Producing source: `0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5`. EXE SHA256: `747d315272d7d75715bf24bdcf08dba610527a24e983c33bb65363a8f30fa8ce`. Unchanged identity verifier checks the nominated source, configuration, receipt, binary and 340 root runtime files.

Verification: complete actual-scene spawn-to-lookout-and-back, including witness observation/withdrawal, passed headless and in the real renderer. Assertions verify the production switchback, buoy scale/separation, FOV and fog range. The exported executable's built-in captures passed for the lower flight, turn and buoy; images were inspected. The original root BAT then captured the installed switchback, exited 0 and logged the matching producing identity. This directly verifies launcher-to-geometry correspondence. Evidence: `artifacts/root-r5a-geometry-install-20261017/`; route logs and images: `artifacts/r5a-geometry-correction-20261017/` and its `artifacts/qa/geometry-correction/` directory.

The initial external-script attempt was ignored by the release executable; it is not capture evidence. Four new fixed cameras use the existing packaged capture interface. They only set viewpoints, never insert, replace or hide staircase geometry. Initial terrain/landing traversal failures are retained in candidate logs; neither movement tolerances nor player physics were relaxed. Updated final checks pass. Initial package shader-cache warmup took about 13.5 seconds; existing startup/cache debt remains, and no broad performance clearance is claimed.

Rollback: `artifacts/root-r5a-geometry-install-20261017/rollback/` and `rollback-sha256.json` preserve the prior EXE, receipt, nomination, BAT, inventory and replaced files. `promotion.json` lists changed and newly introduced files. All 58 pre-existing untracked owner files remain unchanged. Previous source worktrees and earlier rollback packets remain intact. No push or upload.

Disposition: playable REVIEW / REVISE R5. The staircase is now the actual new construction, but trestle/support appearance, some foliage occlusion and subjective fog/glow composition remain for user review. Figures/organs and remaining R5 work are not implemented. See [correction scope](reviews/r5-a-uncanny-ascent-20261017/GEOMETRY_CORRECTION.md). Future playable updates must pass the same root BAT installation and identity/capture gate before handoff.

## Previous installation record (historical)

# Current root-launch installation: timber, fog and FOV

17 October 2026 follow-up: the original root `Launch_Mysterium_Shore.bat` now launches the latest playable review. Timber boards, member-aligned grain and continuous flight rails are integrated on the existing full hill route; LOOKOUT signage is removed. Existing R4 weather remains, with air fog density +6%; gameplay FOV is 71 degrees rather than 69.

Producing source: `854223d959c826f4731a9a991581a23b2ebe8bc8`. Installed EXE SHA256: `f2c663088727ce69229d1a2b350e1bb099de2fa355a83afc8f1f543dd776749c`. The unchanged verifier checks nominated source, receipt, executable and all 340 root runtime files. Local source and installation only; no publication.

Verification: actual configured scene rendered and walked continuously from spawn to lookout and back, including the existing witness encounter (`HILL_ROUTE_PASS`). Entry, rising flight and upper landing images inspected. Exported executable headless smoke passed. The original root BAT graphical smoke exited 0 and logged the new source identity plus `SMOKE_PASS`. Evidence: `artifacts/root-r5a-install-20261017/`; route images: `artifacts/r5-a-uncanny-ascent-20261017/artifacts/qa/root-install/`.

Rollback: `artifacts/root-r5a-install-20261017/rollback/` retains the prior EXE, receipt, nomination, BAT, inventory and replaced source. All 58 pre-existing untracked owner files were verified unchanged. Prior R4 source worktree and historical rollback remain preserved. To roll back, restore those recorded files together and remove only the newly introduced runtime files listed in promotion.json, then rerun Verify-InstalledBuild.ps1. Do not mix receipts or binaries from different installations.

Limitations: the isolated sample was not substituted for the full playable route. This bounded integration preserves the old centerline and collision; long trestle spans, junction appearance and full R5 natural site-fit remain under review. Rails add visible construction, not new collision barriers. Figures/organs remain unimplemented. No phase PASS or artistic acceptance. See [scope](reviews/r5-a-uncanny-ascent-20261017/ROOT_INSTALL.md).

Future completion gate: export and install every authorized playable update behind this same root BAT, verify both source and EXE identity, then run the BAT itself before handoff. A source-only preview or worktree launch does not satisfy installation. Retain rollback and report any blocker explicitly.

## Previous installation record (historical)

# Latest root-launch review installation, 17 October 2026

Jeff explicitly requested that the normal root launch always expose the latest completed playable update. This standing preference is recorded in AGENTS.md. The existing `Launch_Mysterium_Shore.bat` now launches the environmental-believability candidate; no artifacts-folder navigation is required.

- Producing runtime: `cae41933b42b4fd07699f33a40b7ad4ad07c72f0`.
- Integrated review/evidence tip: `ca68cb4fb705af65d73b3762ce15fe2504cef220`.
- Installed EXE SHA256: `0a7a86215453abf0a08a863be71776f4fe71347ecd7247e9957ff0bc24123e42`.
- Root source, all 337 runtime files, receipt and nomination are verified by the unchanged `tools/Verify-InstalledBuild.ps1`.
- Prior BAT, EXE, receipt, nomination, runtime inventory and installation instructions are backed up under `artifacts/root-believability-install-20261017/rollback/`; `before.json` binds their hashes and 58 owner files. The previous producing runtime was `7038f240b2276bb8623611228fb7170efd586430` and its source remains in Git at `940e745df781c57dcda8ae7674837a230cf96981`.
- Installation verification and actual root-BAT smoke evidence: `artifacts/root-believability-install-20261017/`.

Status: **PLAYABLE REVIEW / ART UNACCEPTED / R4 OPEN**. This local installation supersedes the previous packet's historical "root unchanged" disposition. It does not accept visuals/audio or close R4. Dark metal/car surfaces, weak drainage readability, restrained beach relief, absent dedicated sand/gravel rain, listening uncertainty and disclosed startup/transition stalls remain. See the [candidate report](reviews/r4-b-believability-20261017/REPORT.md) and [media](reviews/r4-b-believability-20261017/MEDIA.md).

Local main advances to the review source plus installation metadata only. Remote main and other owner worktrees remain untouched; no executable upload. All previous historical rollback packets remain preserved. Future authorized playable updates should update this same root entry point after verification, retaining rollback and explicitly reporting any installation blocker.

## Previous installation record (historical)

# Verified playable review installation, 17 October 2026

The ordinary root `Launch_Mysterium_Shore.bat` now launches the rain-response continuation, including the earlier grounded-weather changes. Local main was fast-forwarded without changing remote main. This supersedes the October 16 installed identity only; all earlier evidence and rollback remain retained.

- Producing source: `7038f240b2276bb8623611228fb7170efd586430`.
- EXE SHA256: `fa4c0941c382d3f502d47af3a8d1a91363e98c3800166a2e36be6655b7584cd1`.
- Root receipt/nomination and 323-file runtime inventory verified; normal BAT startup smoke passed.
- Independent pre-task rollback startup smoke passed. Two historical archives, 550 rollback entries, 58 original untracked files and 12 preserved source owners verified unchanged. Four protected files were intentionally replaced: BAT, EXE, receipt and nomination. Exact pre-promotion copies remain retained.

Read the [review report](reviews/r4-b-rain-response-20261017/REPORT.md), [visual comparisons and clips](reviews/r4-b-rain-response-20261017/MEDIA.md), and [reproduction/rollback instructions](reviews/r4-b-rain-response-20261017/REPRODUCE.md). They distinguish source profiles, final embedded-content profiles, actual release-EXE opening checks and warmup stalls. The unchanged static main-file line-count failure is disclosed.

Status: **REVISE current phase; PLAYABLE REVIEW / ART UNACCEPTED / R4 OPEN**. Wind, rain contacts and shallow wetness changed within Jeff's approved direction. Puddle/drainage geometry and wet-metal readability remain weak; water transparency/gaps/shoreline optics are a separately requested next correction. Historic first-use/cache-disabled stalls, boat visibility and stair/wall flicker remain debt. No audio acceptance or R4 phase PASS is implied.

Hydra remains FOUNDATION FROZEN, the eight distant towers and playable stairs are preserved, Nihei architecture remains rejected, and architecture/elevator work waits until after R6 and a new design review. Sequence remains R4, R5, R6, R7.

Publication authority is limited to the two named review branches and evidence at `https://github.com/IsolatedSingularity/Mysterium-Shore`. Remote main and binary upload are excluded. Browser / SAME CHAT: review the final media before further artistic changes; the local candidate is not an accepted baseline.
