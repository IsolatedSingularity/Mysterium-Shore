# R3 old-B integrated trial: publication for independent review

**R3 ARTISTIC HOLD. R4 BLOCKED.** This is a documentation-only publication of the completed trial, not a new candidate, installation, rollback or approval. The publication commit has canonical `9ff104303091cc69119d3c4fca4bb26f2d6fb4e6` as its only parent. Its changes are confined to this evidence directory; candidate runtime commits are not merged.

**Read this page on the exact commit URL.** The repository is private and requires authorized GitHub access. Every original packet file is retained byte for byte, including native images, full clips and failed attempts. [Publication hashes](publication/SHA256SUMS.json) cover all files except the hash list itself; [original hashes](packet-integrity.json) remain untouched. The archived [trial report](README.md) describes the prior local session; its statement that no push occurred is historical.

## What failed

The valve is poorly framed and obscured in ordinary views. The rear maintenance landing has no connection to the protected staircase. These are essential architectural failures, not finishing debt. One candidate and one correction were exhausted. No additional iteration is authorized by this publication.

## Old B versus the actual installed candidate

Each original image is **480×270**. Open an image for its original pixels. These three pairs have identical camera pose and lens, but their capture timelines differ; they are **not matched-clock comparisons**. [Explicit mapping](publication/oldB-installed-camera-mapping.json). Do not infer an isolated material or lighting effect from them.

| Fixed view | Old B source | Actual installed EXE, normal BAT |
|---|---|---|
| Approach .81: valve behind the foreground civil spine | ![Old B approach](old-B-480/approach-0.810.png) | ![Installed obscured valve](installed-bat-probe/approach-0.810.png) |
| Ordinary forward .81: valve crowded against the right edge | ![Old B forward](old-B-480/forward-0.810.png) | ![Installed forward](installed-bat-probe/forward-0.810.png) |
| Lower-gallery upward return .94 | ![Old B return](old-B-480/return-0.940.png) | ![Installed return](installed-bat-probe/return-0.940.png) |

## Broader fixed source-camera comparisons

All 18 old-B/source-candidate still cameras match the recorded pose, lens and physics tick. The candidate uses the geometry/materials exported in the installed build. These are source captures, not extra packaged-EXE captures. [Camera verification](camera-equivalence.json).

| View | Old B | Candidate source |
|---|---|---|
| Ordinary .75 | ![Old .75](old-B-480/forward-0.750.png) | ![Candidate .75](candidate-480/forward-0.750.png) |
| Ordinary .78 | ![Old .78](old-B-480/forward-0.780.png) | ![Candidate .78](candidate-480/forward-0.780.png) |
| Lower gallery .94 | ![Old lower](old-B-480/forward-0.940.png) | ![Candidate lower](candidate-480/forward-0.940.png) |
| Basin approach .985 | ![Old basin](old-B-480/forward-0.985.png) | ![Candidate basin](candidate-480/forward-0.985.png) |

[Rim, sixth landing, across-shaft and remaining native views](route-comparison-native.png). [Original 640×360 diagnostics](candidate-360-DIAGNOSTIC) remain separately labelled.

## Missing access, support contacts, materials and lighting

The existing close view below shows the machine's service landing and ladder. It does **not** frame both the landing and the nearest protected-stair endpoint clearly enough to prove the whole missing connection visually. No dedicated two-endpoint close-up was captured in the completed trial; none was invented or newly rendered for publication. [Access audit](access-gap.json) records the absent connection and the 12.498857 m ledge-corner-to-route-center proxy, including coordinates. This is not a walkable-clearance measurement.

![Existing maintenance landing close view](candidate-detail-DIAGNOSTIC/DIAGNOSTIC-saddle.png)

The unchanged paired diagnostic compares the prior pale primitives against the candidate's concrete, aged steel, saddles and local practical lighting. Both cameras are off-route and cannot establish gameplay legibility. The broader image shows the civil mass, machine and nearby route; no image is retouched.

![Original material, lighting and contact comparison](DIAGNOSTIC-contact-comparison.png)

[Sampled saddle triangle offsets](machine-triangle-contacts.json) are approximately -14 mm, not the former 0.42/0.61 m air gaps. This supports sampled contact only, not structural engineering certification. [Asset provenance](publication/asset-provenance.json) and [import inspection](asset-inspection.json) identify sources, maps, scale and limitations.

## Actual source versus packaged EXE

These three fresh source-default-scene/installed-BAT captures match cameras **and pixels** on the tested machine. This is distinct from the earlier 18-view staging protocol. [Parity](installed-parity.json), [actual BAT command](installed-bat-command.json), [runtime log](logs/installed-bat-runtime.log).

![Source left; installed EXE right](installed-comparison-native.png)

## Walking comparison

Original silent clips, native 480×270, 15 captured fps, approximately 73 seconds each:

- [Old B ordinary down/up walk](oldB-walk-native-480x270.mp4?raw=true)
- [Candidate ordinary down/up walk](candidate-walk-native-480x270.mp4?raw=true)

Review corresponding 0–20 s and 40–65 s intervals for a shorter comparison. These are the original complete files, not edited excerpts. [Six paired walking frames](walk-comparison-native.png). Both traversals completed with zero airborne ticks and identical position traces; [eleven orientation discrepancies](walk-comparison.json) remain disclosed. No listening claim.

## Identity, QA and rollback

- Original evidence: `562833e3f1a9e642ff25fa6eb392f7555ae083e0`.
- Installed source: `ea8ce4dd687535701927480d1ae5bcb6312d231c`.
- Installed EXE SHA256: `88972ca97c282740f5f6f4c487f6f69ebdd482fc4baaf8ef5d0fcd67fd4be02f`.
- [Build/source inventory](installed-identity.json), [actual launcher hashes](installation.json), [launcher snapshot](publication/launcher.bat.txt), [nomination](publication/active-preview.json), [verifier snapshot](publication/verifier.ps1.txt).
- [Capsule/protected checks](checks/final-candidate-checks.json): 1,926 samples, zero overlap/sweep hits; 1,565 protected identities unchanged. [Route/bearings](checks/integrated-safety.json), [water/reset](checks/integrated-water.json), [startup/chamber entry](launcher-smokes.json).
- [Bounded performance](performance.json): candidate p95 5.791 / 5.043 / 8.609 ms; minimum 60-fps checks pass, return view misses the 144-fps stretch target.
- **Pre-existing lighthouse validation failure:** 580 lines against the 520-line limit. [Baseline classification](publication/lighthouse-baseline-classification.json) verifies identical Git blobs at old-B baseline and installed source; [original failure log](logs/static.log) is retained. No threshold or owner changed.
- [Known failures and hiatus](HIATUS_HANDOFF.txt), [rollback receipt](publication/rollback-receipt.json), [guarded rollback script snapshot](publication/rollback-script.py.txt). Rollback was not executed. Backups and the installed state remain local and unchanged.

The original HTML viewer is retained for local use; GitHub displays its source. This Markdown page is the browser review entry. The archived report's provenance link points outside this evidence-only branch; use the publication provenance link above instead.

Handoff: **Browser independent inspection; Codex / GPT-6 family, exact model and effort unavailable / SAME CHAT** for follow-up. No phase advancement.
