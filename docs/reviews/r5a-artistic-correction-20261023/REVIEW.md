# R5-A correction: HOLD, art unaccepted

One bounded hybrid correction is complete for review. **Do not install or advance
R5-B.** Eye closure and stair framing improved. Posterior tissue remains plain,
brain readability and topology remain deficient, and strict every-frame 60 fps
was not met. No artistic acceptance is inferred.

## Identity and preservation

Baseline: `50fc0e8d4e91becf0622268cc54cc12c5ed7292b`.
Owned branch: `codex/r5a-artistic-correction-20261023`; commit in `COMMIT.md`.
Cached remote-main: `941703f7bee4075e1a87e4822162bc35ccc9bccb`;
prior review: `dccfbda0ace0202c4fa62d1af63eeb31cd7f7aca`.
Exact local references are in `checks/identities.txt`; no remote refresh claimed.

Installed producing source remains `0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5`;
EXE SHA256 `747d315272d7d75715bf24bdcf08dba610527a24e983c33bb65363a8f30fa8ce`.
Root verifier passed again. BAT, EXE, receipts and prior rollback are untouched.
No candidate export/install/normal-launch claim. No push or main integration.

All 3,508 inventoried dirty/untracked owner files hash unchanged. Four stale
worktrees were unavailable and are recorded. Missing UIDs were recovered and new
harness UIDs retained; no duplicate sidecar UID found.

## Bounded scope

**BASELINE:** rejected mask/open eye, CC0 brain, connected timber route.
**PRESERVE:** R1-R4, Hydra/towers, terrain/forest, boat/buoy, 480x270/FOV71,
weather/postprocess, collision tolerances, pickup persistence and audio.
**MODIFY:** organ anatomy/local materials/regional motion and surveyed framing.
**FORBID:** global changes, hidden defects, heart/UI/title, R5-B/R6 production.
**ACCEPTANCE VIEWS:** uncensored four-view diagnostics; matched game approach/pickup;
stair entrance/side/profile/turn/upper/witness/return; 270p and labelled 360p.
**STOP:** this candidate and bounded correction only; HOLD for Jeff.
Zones: nearshore exploration and hill branch/witness. Contracts C0/C1/C2/C3/C6/C9/C10.

## Changes and research

NEI anatomy and [saccade research](https://pmc.ncbi.nlm.nih.gov/articles/PMC7880984/)
informed posterior closure, corneal contour, capped optic remnant, bounded
minimum-jerk gaze, unequal holds and independent tension. Existing CC0 MakeHuman
front/texture retained. Eye and nerve exports have zero boundary/nonmanifold
edges and finite unit normals. Rear tissue remains plain; closure does not prove
convincing anatomy or attachment.

Actual Golden Light imagery informed tactile identity, not an inferred shader.
Sparse object-local quantization is selected for review over the rejected black
mask and blotchy alternative. Iris remains visible but dark in boat light.
Godot 4.7 opaque depth/backface culling avoids transparent ordering; no ALPHA,
screen sampling or global dithering changes. No ordering defect appeared in views.

The [exact NIH version-2 entry](https://3d.nih.gov/entries/3DPX-020959?version=2)
licenses Browne/Schlehlein's female brain v1.3 under CC BY 4.0. Downloaded workflow
output SHA256: `2c1156671e2762e4c23c7049dcbed32596c390a0f18234cd474b0fc088b66074`.
283 meshes, no external textures/buffers. Original bytes, metadata, legal text,
Blender files and [provenance](../../../assets/models/organs/PROVENANCE.md) retained.
Voxel union/decimation, cavity colour and three regional blend shapes improve the
neutral-lit exterior. In-game detail remains too dark; natural asymmetry is not
established. Mesh gate FAIL: Blender reports 22 boundary/31 nonmanifold edges;
exported position-welded audit reports 22/24. Different representations, no pass.

R5/forest-coast dossiers and TCL Innes boardwalk imagery favor terrain-linked
load paths. Surveyed uphill raking bents, selective knee braces and larger stringers
replace repetitive lattice. Bearings: 316 to 268; maximum exposed vertical height:
13.177 to 6.793 m; minimum corner embed: 0.350 m. 102 guards, zero uncovered sampled
edges. Route, landings, guards and hidden walking mesh are exactly preserved.
The elevated framing still requires artistic review, not engineering certification.

## Verification

Godot 4.7.1 Compatibility, Radeon 860M. Import/parser passed. Ordinary-input
spawn-to-witness/return passed. Shore/boat pickup, range, facing rejection,
persistence and two basic resets passed. Motion: 76 bounded events, fixed brain
ground height. Brain morph maxima: 18/18/15 mm, zero basal displacement; nerve:
19 mm. Export normals pass. No audio changes or subjective listening claim.

| Window | First encounter p95 | Warm p95 | Warm maximum |
|---|---:|---:|---:|
| Eye | 2.795 ms | 2.792 ms | 18.909 ms |
| Brain | 5.203 ms | 5.558 ms | 19.503 ms |
| Walking | 10.766 ms | 10.381 ms | 12.529 ms |

Normal existing cache, uncapped native270p, no readback during timing. All p95
windows meet 60 fps; organs meet p95 144 stretch, walking does not. **Strict 60 fps
minimum fails on organ outliers.** Virgin/cache-disabled first use is unverified.
Misleading p95-only `minimum60` labels were corrected without changing measurements.

General validator fails unchanged baseline `main.gd`: 556 lines versus 520 limit.
No tolerance weakened; no exhaustive ritual sweep or broad optimization.
Sandbox crashes and early harness errors remain in negative evidence. Successful
renderer runs used desktop permissions. Reset checks run after swim assertions
to preserve their preconditions.

## Evidence and event contract

[Eye comparison](evidence/eye-comparison.png),
[eye anatomy](evidence/eye-anatomy.png),
[brain neutral](evidence/brain-neutral-comparison.png),
[brain game](evidence/brain-comparison.png),
[stairs](evidence/stair-comparison.png).
Matched rejected panel uses the original shader on repaired anatomy;
[historical rejected eye](evidence/historical-rejected-eye.png) shows the actual
prior candidate and is explicitly unmatched. Full 270p/360p captures and camera
manifests accompany boards. No game pixels retouched.

[Eye](evidence/amber.mp4) and [brain](evidence/green.mp4): 8.04-second silent renderer
clips. [Continuous ascent/return](evidence/walk.mp4): 96.96 seconds. Timestamped VFR
preserves wall time; readback limits organ sampling to roughly 15-17 fps, so clips
cannot resolve every 35-105 ms saccade. Camera motion also partially crops the
organs in these clips; they do not establish full anatomical motion quality.
Capture timing is not performance. Fixed full-organ stills remain the anatomy proof.

`phase_event(phase: StringName, region: int, strength: float)` emits
`gaze_onset/gaze_stop`, `tension/release`, `pressure_onset/pressure_release`,
`pickup/cessation`. Regions 0/1 are pressure regions, 2 twitch, -1 gaze/pickup.
Pickup and cessation fire once and stop visual physics. Ocean retains range,
state and persistence. R6 may subscribe source-locally; no new audio manager.

**Next: Browser, SAME CHAT, review only; model/effort selected by Jeff.**
Judge eye treatment, posterior tissue, brain game readability and framing separately.
Preserve accepted pieces before authorizing unresolved corrections. No R5-B packet
or phase PASS. Supply this local evidence packet explicitly to Browser.

