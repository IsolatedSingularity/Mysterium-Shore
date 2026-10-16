# R12 and hiatus: preserve and ship the artifact that was actually reviewed

2026-10-15. Research/operating design only. No export, installation, deletion, release publication or new packaging dependency occurred. R12 begins after the experience is worth distributing; a hiatus packet can be made earlier without claiming release closure.

## The build is not the branch name

Mysterium already has independent remote planning, runtime-development, local-worktree and installed-build histories. A canonical documentation fast-forward does not reinstall the game or establish which runtime Jeff is seeing. Treat source identity, export identity and installed artifact as separate evidence. A clean checkout is useful, but not evidence that a launcher points to its new EXE.

For a future release, retain a compact manifest binding source commit, relevant dirty/untracked source inputs if intentionally included, engine executable/version/hash, export template identity, preset, native libraries, resource inventory, output files/hashes and producing command/environment. A timestamp or an EXE's filename is not a source identity. The embedded build identity and runtime log should be compared with the launched artifact, not merely printed by a separate build script. These are acceptance requirements, not a proposal for a general build platform.

Use the actual approved Godot runtime and compatible templates. An engine upgrade, new physics backend or late renderer conversion is a separate task with its own acceptance. Preserve the original producing source and accepted visual/audio packet; a later rebuild must not quietly replace them with a different shader, asset or library.

## Export contents and clean-machine risk

Godot's [export documentation](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html) distinguishes a playable export from a resource-only PCK/ZIP, requires an export preset/templates, and describes filters for non-resource files such as JSON/CSV. Dot-prefixed paths are excluded. Review these rules against actual dynamically loaded resources and metadata rather than assuming everything used in the editor will be present in an export.

Inspect `export_presets.cfg`, the resource catalog, dynamic string loads, third-party native libraries and the launch scripts. Keep confidential export credentials outside committed source and distribution. Do not package `.godot`, local tools, raw acquisition archives, rejected candidates or personal receipts simply because they are available in the worktree. Conversely, removing a seemingly unused source asset without checking its dynamic lookup can break the installed game. Prefer explicit required-content and prohibited-content checks over blanket cleanup.

The fresh-user test must not rely on the developer's editor cache, current working directory, absolute local paths or ignored media. Extract/copy the candidate to a separate non-development location, start the actual user-facing launcher and verify its resolved process path and pack. Preserve Unicode/spaces in realistic paths when testing launch behavior. Test focus loss, minimization, close and mouse release using the existing contracts. Do not change operating-system security policy or silently install dependencies to make the package work.

## Licenses belong to the shipped files

Godot's [license guidance](https://docs.godotengine.org/en/4.7/about/complying_with_licenses.html) distinguishes its MIT notice from included third-party components and notes that a desktop distribution can carry accompanying license files. Mysterium need not gain a conventional menu solely for credits. Include appropriate notices with the actual distribution and preserve model, texture, recording, music, font and native-code obligations.

The [asset register](ASSETS_EVIDENCE.md) is an acquisition guide, not the final shipped inventory. Audit each admitted derivative against its own source terms and keep modification/attribution records where required. CC0 assets can be redistributed, but a provider's preview artwork may have different rights. A library that permits sound in a finished game may prohibit distributing the raw or redesigned effects as a reusable source pack. A private repository does not by itself resolve those obligations. No claim of legal clearance is made for uninspected archives.

Do not add speculative credits for assets that were researched but never included. Do not remove older credits solely because an apparent visual role was replaced; inspect whether any texture, sound or derivative remains. Retain the selected score and its existing provenance unchanged unless Jeff authorizes a replacement.

## QA sequence and economy

Begin with parser/import sanity, required-resource presence, exact runtime identity and the minimum startup/launcher test. Inspect the actual export visually and audibly before expensive route sweeps. A black screen, missing material or wrong installed executable should stop the pass immediately, not generate a larger test report.

After accepted art and a viable package, run the established representative journey, cancellation/reset, route, water-crossing, input/focus and target-machine performance checks affected by the release. Preserve exact evidence reuse where source/configuration/asset correspondence is proved; do not claim reused tests are fresh. Keep the 60-fps minimum distinct from the 144-fps stretch and record which one each view satisfies. Late compression or LOD changes require a new native-resolution visual comparison, not only smaller file-size statistics.

The final installation requires explicit deployment authorization. Before replacing anything, record existing launcher/shortcut targets and hashes and retain a scoped rollback copy. Compare the installed EXE/pack with the candidate bytes and launch through the actual user entry point afterward. Do not delete another worktree, reset a developer branch, overwrite local personal files or force-push to make the release history look tidy.

## Hiatus packet, without false completion

Use one concise resumption record in the existing documentation, not a new set of overlapping roadmaps. Include verified canonical/active remote heads; Codex-reported local HEAD, worktree and unpushed changes marked as reported; current installed artifact identity if verified; accepted traits and their exact reference packets; rejected candidates and rollback boundaries; open blocking gates and explicitly approved nonblocking deferrals; admitted assets/rights; relevant research entry point; and the next safe bounded objective.

A research-ready phase is not an implemented phase. A prototype is not a foundation approval, and a foundation approval is not full artistic acceptance. State the highest completed evidence level and what remains untested. Preserve negative evidence so the next agent does not repeat a failed C placement, an unwanted scale change or a localization method already rejected by the listener.

**First future R12 proof:** one clean playable candidate in a separate test location, with exact artifact identity, required contents/notices and ordinary launch/start/exit evidence. **PRESERVE:** accepted source/art/state and existing installed build. **MODIFY:** only necessary export/packaging defects. **FORBID:** deployment without approval, runtime redesign, broad deletion or unrequested dependency upgrades. Stop on an identity/content mismatch; diagnose before retrying. Release acceptance requires the real delivered artifact, not a successful export command.
