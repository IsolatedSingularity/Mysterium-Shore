# R5-A installed-source reconciliation, 17 October 2026

**R5-A REVISE. R5-B NOT STARTED.** Jeff accepts the corrected staircase direction as the artistic foundation to preserve, not as phase completion. This packet diagnoses the existing installation without changing art, gameplay, the root launcher or installed executable. The embedded build label still says ART UNACCEPTED; that historical label does not incorporate Jeff's later, narrower judgment.

## Identity and ancestry

|Authority|Full identity|
|---|---|
|Remote main, checked before publication|941703f7bee4075e1a87e4822162bc35ccc9bccb|
|Remote R4-B environmental review|ca68cb4fb705af65d73b3762ce15fe2504cef220|
|R4-B installed producing source|cae41933b42b4fd07699f33a40b7ad4ad07c72f0|
|Local root main, unchanged|b89caed071549b9dfa11ed9072eae7a78c07afd7|
|Original R5-A prototype|2ebee62c53e178bf78fec2eacedd6173fa37ab65|
|Original R5-A branch HEAD, unchanged|854223d959c826f4731a9a991581a23b2ebe8bc8|
|Corrected installed producing source|0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5|
|Installed EXE SHA256|747d315272d7d75715bf24bdcf08dba610527a24e983c33bb65363a8f30fa8ce|

The prototype and later material-only integration were on `codex/r5-a-uncanny-ascent-20261017`. Its only descendant after the prototype was 854223d959c826f4731a9a991581a23b2ebe8bc8. That update did not replace the old production route. The corrected geometry is committed separately on `codex/r5a-geometry-correction-20261017`, not an uncommitted invention:

```
d69c1a99c7023845453b54925f647da10067b7f9  R4 root installation
  -> c0a3615498de6865df4a17668c8f220c779f2a06  material-only root install
     -> b0d2282b3c054057ace876200858b76fd9c795c5  connected route/coastal correction
        -> 0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5  packaged capture presets
     -> b89caed071549b9dfa11ed9072eae7a78c07afd7  copied corrected root installation
d69c1a99c7023845453b54925f647da10067b7f9
  -> 2ebee62c53e178bf78fec2eacedd6173fa37ab65
     -> 854223d959c826f4731a9a991581a23b2ebe8bc8
```

This isolated review branch starts at exact 0ebd67e source. Two explicit `ours` merges record original R5-A and root installation ancestry while retaining the producing source tree unchanged: f0c481ca9b68f601c77285dffc17a598da2e1bca and dfbb59797c78dd609ab1d5a0f965e796ad08b506. Neither owner branch was switched, reset or rewritten. Subsequent review commits add only diagnostics/documentation. See [runtime equivalence](runtime-equivalence.json), [raw file hashes](file-identities.json), and [build receipt](receipts/build-manifest.json). Git blob comparisons account for checkout newline normalization; raw SHA256 values describe the actual owner files.

The existing root `Launch_Mysterium_Shore.bat` ran its existing verifier, then the 219,027,760-byte `artifacts/releases/windows/MysteriumShore.exe`. Fresh logs report embedded runtime `r5a-connected-switchbacks-coastal-correction-20261017`, source/runtime 0ebd67e, base c0a3615 and embedded inventory digest `1381ea03b142ad83175b2c9605b1be606d4fc5df3824a850f97121dc154d6b26`. The receipt's inventory representation is separate; do not equate different JSON encodings. Copied receipts are historical evidence, not portable nominations to install on another computer.

## What is actually installed

The production `src/world/hill_route.gd` now builds the corrected two-flight reversal, connecting approach and upper switchbacks, 13 level platforms and 308 terrain-sampled bearings. Its 37-point route is logged by the installed EXE. The previous production layout and LOOKOUT sign/post are absent from the active builder. Historical prototype files remain inspectable, but are not the production scene.

Camera FOV is **71 degrees**, up from 69, in both initialization and influence update. Fog density is **0.0192125Ã¢â‚¬â€œ0.04505**, exactly 25% above the preceding material-only installation and 32.5% above R4-B's 0.0145Ã¢â‚¬â€œ0.034. Weather interpolation and regional influence logic remain; fog changes feed the shared atmosphere treatment. This is source verification plus installed rendering, not new artistic acceptance of every weather state.

Buoy scale is **3.0**, previously 1.3, or **2.307692x** linearly. Its XZ anchor moved from (-62,-20) to **(-78,-60)**. The boat anchor stays **(-74,54)**. Nominal planar separation is **114.070154 m**, previously 74.966659 m; moving presentation is not a fixed instantaneous distance guarantee. Light energy is **0.47Ã¢â‚¬â€œ0.63** with slow sinusoidal modulation; the 4.5 m amber halo uses strength 0.22 and extinction 0.018. The former hard blink was removed.

Only the ten runtime paths listed in the equivalence receipt differ from R4-B producing source. Lighthouse, Hydra, ocean/chasm geometry, beach/dithering shaders and audio owners otherwise match that foundation. No anatomy, new figure art, audio work or R5-B implementation was added here.

## Construction diagnosis and research consumption

See the complete [flight/landing table](MEASUREMENTS.md) and [raw survey](construction-survey.json). The diagnostic instantiates the real configured scene and independently instruments its unchanged builder; route and bearing equality are asserted. Fresh rendered survey: 12 flights, 13 platforms, 308 supports. Individual rises range approximately **12.6Ã¢â‚¬â€œ189.7 mm** and going **156.6Ã¢â‚¬â€œ373.7 mm**. The tallest exposed timber is **13.177271 m**, exceeding the original prototype report's 6.09 m. Its 190 mm square section, sparse framing and large platform clearance explain the implausible support impression even though sampled feet penetrate the terrain.

Reference consumed: [USFS Trail Construction and Maintenance Notebook (2007)](https://www.fs.usda.gov/t-d/pubs/pdfpubs/pdf07232806/pdf07232806dpi300.pdf), printed p.119, PDF p.129, Figure 81. The inspected drawing/text relates stable footing to usable tread depth and consistent rise: approximately 150Ã¢â‚¬â€œ200 mm rise, 254Ã¢â‚¬â€œ305 mm going, and 635Ã¢â‚¬â€œ686 mm for twice-rise-plus-going. These are diagnostic guides, not a building-code certification or automatic geometry gate. The diagram's metric/inch labels are not internally consistent; metric guidance is used here.

Observed causal relationship: choosing count as max(ceil(run/0.38), ceil(rise/0.19)) caps each dimension independently. Shallow stretches become tiny risers while steep stretches become narrow treads. Terrain maximum fitting lifts entire platforms above the low side, producing long posts. Chosen approach in this pass: measure these effects and preserve geometry. Rejected: silent count changes, terrain edits, railing additions, tree removal or a fresh artistic search. A future authorized correction belongs to hill_route's flight/platform/support layout and its path exclusion contract; first proof must be ordinary entrance/ascent/return views. Dynamic wind occlusion and structural believability remain uncertain.

All sampled post corners embed 0.0788Ã¢â‚¬â€œ0.5212 m. No sampled tread tops or undersides penetrate terrain, but that does not validate unsupported spans or full solid contacts. Guard/portal coverage is tabulated per landing; sloped spans have side guards, flat connectors do not automatically receive them. Rest-pose, alpha-tested pine geometry blocks **16/204** route sightlines: seven ascent, nine return, among 294 nearby trees. Wind displacement and whole-screen obstruction are not modeled.

## Evidence and limitations

Fresh images below are genuine native **480x270** output from the installed EXE launched by the actual root BAT. Each corresponding text log records identity, successful normal-cache renderer warmup and CAPTURE_PASS. Godot 4.7.1, Compatibility/OpenGL, AMD Radeon 860M.

|Installed preset|Evidence|What it proves / limits|
|---|---|---|
|switchback|[image](installed/installed-switchback.png), [log](installed/installed-switchback.txt)|First reversal approach, side supports and branch occlusion|
|switchback-turn|[image](installed/installed-switchback-turn.png), [log](installed/installed-switchback-turn.txt)|Corrected turn and tall structural supports|
|buoy|[image](installed/installed-buoy.png), [log](installed/installed-buoy.txt)|Enlarged buoy and faint lamp; daylight contrast limits halo visibility|
|coast-buoy|[image](installed/installed-coast-buoy.png), [log](installed/installed-coast-buoy.txt)|Coastal fog and buoy; boat is not legible in this composition|
|trees-watch|[image](installed/installed-trees-watch.png), [log](installed/installed-trees-watch.txt)|Upper structure from a diagnostic camera with forced influence=1; NOT ordinary witness approach|

**Missing evidence is explicit:** no continuous ordinary-input ascent/return clip. Jeff authorized publication with that omission. Installed presets also do not furnish a proper road-to-mountain entrance, ordinary upper/witness approach, downhill return, or legible boat-and-buoy composition. Those views remain incomplete; source frames are not substituted as installed evidence. No cut or edited clip is presented. The nearby coast view does not prove both objects visually separated.

The [source-supplement folder](source-supplement) retains earlier exact corrected-source route renders, including entrance, lower/upper steps and witness. They are historical automated source-scene captures, not new installed-EXE evidence and not matched weather/camera comparisons. They support review only.

Focused checks: parser/import completed; fresh [ascent/return collision test](checks/route.log.txt) passed from normal spawn with player input actions, including witness discovery/withdrawal, FOV, buoy scale/separation and fog bounds. This is source-side automated physics, not the missing ordinary-input installed clip. [Rendered construction survey](checks/survey-render.log.txt) passed. Initial diagnostic parse inference and headless foliage enumeration were corrected only in the survey; final foliage results require the normal renderer. No exhaustive artistic QA or audio listening was claimed.

## Preservation, rollback and disposition

Before/after audit verified **627 protected files and 26 owner worktrees unchanged**, including root HEAD/status, owner tracked diffs and untracked bytes, historical archives, both rollback packages and Horror Audio material. Only the owned publication worktree has new review work. Root installation and verifier were not replaced. See [preservation receipt](preservation.json).

Immediate rollback is preserved locally at `artifacts/root-r5a-geometry-install-20261017/rollback/`: producing source **854223d959c826f4731a9a991581a23b2ebe8bc8**, EXE SHA256 **f2c663088727ce69229d1a2b350e1bb099de2fa355a83afc8f1f543dd776749c**. Earlier R4 rollback at `artifacts/root-r5a-install-20261017/rollback/` retains source **cae41933b42b4fd07699f33a40b7ad4ad07c72f0**, EXE SHA256 **0a7a86215453abf0a08a863be71776f4fe71347ecd7247e9957ff0bc24123e42**. EXEs and binary archives are not uploaded.

Publication scope is this single review branch. Remote main is excluded. Remaining R5-A work: coherent rise/going and landing transitions, credible hillside framing and support proportions, flat-edge guard review, branch visibility in both directions, and the disclosed installed evidence gaps. Preserve the corrected direction and all accepted foundation properties. **R5-A REVISE; R5-B NOT STARTED.**

This is a completed Codex verification/publication report in the SAME CHAT, not a new implementation handoff. Runtime model/effort metadata was not exposed to this report; no model identity is invented.

Reproduction: import this project with Godot 4.7.1, then run `Godot --path . --script res://tests/integration/r5a_construction_survey.gd` with the normal renderer. Run `Godot --headless --path . --script res://tests/integration/r5a_installed_route.gd` for the automated route check. The survey writes under `artifacts/reconciliation`; the packaged JSON is its final rendered result. Evidence inventory hashes use committed LF-normalized blobs, while file-identities explicitly records raw installed-source bytes.
