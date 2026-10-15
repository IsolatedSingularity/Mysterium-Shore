# Review protocol and reproduction

## Declared gate

**HYBRID:** deterministic topology/ownership/camera checks support a perceptual architectural comparison. They cannot accept architecture.

- **BASELINE:** collector worktree commit `d2ab015fcf9047a1c5485ebadac3a768d16b2737`; historical accepted R3 geometry fixture; canonical and browser authority identities in README. Collector art remains unaccepted.
- **PRESERVE:** existing route, rails, collars, bearing contacts, ritual, throat, industrial service batches, water seal, presentation, light ordering, source and installation. Keep other worktrees and evidence unchanged.
- **MODIFY:** isolated diagnostic scene only. Hide the unaccepted collector, show A or B temporary noncolliding masses. A controls: chamber envelope, unequal side compartment, corbel/support placement and north opening. B controls: principal spine, secondary web, court elevations and pressure connections.
- **FORBID:** production art/geometry edits, service-batch removal, changing traversal or water, camera/FOV/fog manipulation, R4, installation, push or canonical merge.
- **ACCEPTANCE VIEWS:** original rim, middle landing, lower stair, across-shaft; historical C-facing .75/.78/.81/.84; ordinary tangent .37/.585/.75/.78/.81/.94/.985 plus returning .585/.81/.94. The lower views provide gallery and basinward context. Continuous selected .735 to approximately .85 and return uses ordinary movement inputs, no hero aiming. This is a fixed scripted route-following sample, not a human free-play session or whole-route certification.
- **STOP:** one comparative study and one bounded artistic correction, then Jeff chooses A, B or neither. Only A's north opening was artistically corrected. Measurement and protocol failures were repaired transparently without a new design search.

## Evidence interpretation

`native/` contains 72 unchanged 480x270 gameplay PNGs and their manifests. Comparison sheets place external labels around native pixels. Walk videos have a 30-pixel external label above the native 480x270 view and are encoded at 15 fps. Their MP4 encoding is lossy; the raw PNG sequences remain in ignored `artifacts/qa/`. Temporal sample sheets use half-size thumbnails and are labelled accordingly.

`survey.json` and `atlas-data.json` retain measured coordinates, contacts, owners and proposal bounds. `plan.png`, `sections.png` and `axonometric.png` are diagnostic drawings, not renderer captures. Projected route lines in sections are explicitly distinguished from cut geometry. Proposed cylinders use enclosing boxes in fit tests and diagrams. A box flag on a cylinder is conservative. Actual box/triangle overlaps are more decisive. No structural load calculation, hydraulic simulation or water-seal validation is implied.

`measured-geometry.zip` preserves the raw binary triangle exports, original detailed survey and corrected atlas. Its raw wall-ring list is the superseded grid-derived diagnostic; use `reconstructed-atlas.json` for actual section coordinates. Binary arrays are little-endian float32 XYZ vertices; inventory offsets are bytes. This archive preserves evidence without requiring another game run.

Existing industrial assemblies dominate several corridors, and both layouts have unresolved contact conflicts. The historical C reproduction changes visible facing only and leaves collision unchanged; it is labelled rejected evidence. No passing technical check approves its cavity.

## Reproduction in this isolated checkout

Use the already installed Godot 4.7.1 executable and bundled Python with NumPy and Pillow. No package installation is required. Fresh output directories must not already exist: the harness refuses to overwrite them. Set `COMPOSITION_MODE` to `baseline`, `C`, `A`, `B` or `survey`, and `COMPOSITION_OUT` to a unique `res://artifacts/qa/...` path.

```powershell
$env:COMPOSITION_MODE = 'A'
$env:COMPOSITION_OUT = 'res://artifacts/qa/composition-A-review-new'
& 'C:/Users/hunkb/OneDrive/Documents/Embryo/Shore/.tools/godot/Godot_v4.7.1-stable_win64_console.exe' --path . --resolution 480x270 --fixed-fps 60 --script tests/integration/nihei_composition_study.gd --log-file "$PWD/artifacts/A-review-new.log"
```

For continuous movement, use a different fresh output directory and append `-- --walk`. A/B both read the committed `concepts.json`. The script is never loaded by the production game. Reproduction is optional and does not reopen the artistic gate.

For full survey regeneration, export `survey` to `composition-survey-detailed`; retain its `wall.bin`, `protected.bin` and `atlas.json`. Initialize a fresh `composition-survey` directory with those files, then run `repair_composition_survey.py` to reconstruct sections from actual triangles. Do not infer visible-facing triangle topology from the throat grid. The raw evidence from this run is retained locally; do not overwrite it to reproduce.

The Python tools under `tools/qa/` respectively author proposals, diagnose their fit, build diagrams/native comparison sheets and encode motion evidence. Their named input paths document this study's evidence lineage. `composition_identity.py` is a local audit helper that depends on the prior research packet's `audit.py`; it is not a portable game dependency. Identity snapshots record preserved worktrees independently from the study.

All tests here concern the bounded study. They are neither a production test suite nor admission tests for the proposed architecture. No broad technical-closure campaign was performed.
