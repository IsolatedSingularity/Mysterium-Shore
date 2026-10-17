# Source inspection, not production admission

All new downloads remain under ignored `artifacts/r5a/source-research/`. No new
production models, textures, dependencies, signup or purchase. Neutral 720x720
images are Blender source diagnostics, not gameplay. Exact original filenames,
repository commits, byte counts, URLs and SHA256 values are in the JSON ledgers
under `evidence/`; original license texts are retained with downloaded sources.

| Source | Verified contents and rights | Fit and remaining work |
| --- | --- | --- |
| HRA `VH_Female/v1.0/Allen_F_Brain_v1.0.glb`, 11,850,160 bytes | Kristen Browne; v1.0, published 2021-03-12; CC BY 4.0; DOI `10.48539/hbm438.xkjt.666`. Official [release metadata](https://apps.humanatlas.io/kg-explorer/ref-organ/brain-female/v1.0) inspected live. 282 meshes, 649,506 triangles, no UV layers, textures or morphs. | Convincing large folds and paired hemispheres. Source mirrors 141 structures from one hemisphere, so asymmetry is not established. Needs exterior selection, reduced draw/geometry cost, UV/material authorship and regional deformation. No wet in-game hero proof. |
| MakeHuman `data/eyes/high-poly/high-poly.obj`, 100,882 bytes | Core MakeHuman project/system asset under retained `LICENSE.ASSETS.md` (CC0). 2,040 triangles, one UV layer, no morphs or rig. `brown_eye.png` is 610,817 bytes, accompanied by its `.mhmat`. | Low-cost anterior eye foundation with physical bulge; raw pair must be separated and materials/export built. No finished exposed rear tissue, authored saccades or native import proof. |
| MakeHuman `data/3dobjs/base.obj`, 1,749,303 bytes | Same pinned core repository/CC0 asset license. 36,972 triangles, one UV layer; no armature or shape keys in this OBJ. Project attribution is MakeHuman contributors, not a verified individual sculptor credit. | Recognizable anatomical foundation, but raw OBJ includes helper/proxy surfaces. Helpers need deliberate extraction, then editable rig/pose, asymmetric anatomy and clothing authorship. Not a finished seated or tall manifestation. |
| HRA `VH_Female/v1.4/3d-vh-f-eye-l.glb`, 27,462,204 bytes | Repository/library CC BY 4.0 verified. 23 meshes, 346,630 triangles; one mesh has UVs, no textures/morphs. Release-specific individual creator credit still unresolved, so no admission. | Detailed internal medical segmentation is costly and does not itself supply a convincing wet external hero or posterior tissue. Neutral inspection shows a plain globe and corneal boundary. Prefer evaluating the much cheaper MakeHuman foundation first. Right eye was not downloaded. |

Pinned repositories: HRA `f1a3a63f110e27ff0736047d52d04dba5d3087f9`;
MakeHuman `a8bc2d54ff0ac92e78ff71431b1023eda42bf482`. Brain SHA256:
`a96d4343dfce3b22aef6cad1a7a6ac289d7d074e562fc4c73c72ebbb2d711f41`.
See the ledgers for every other full hash. Individual files were used instead of
the advertised 267 MB MakeHuman system pack. Source scripts were not executed.

Blender 4.5.14 already existed in `.tools`; its neutral inspector is reproducible.
The first HRA eye images were blank because its real ~25 mm size fell inside the
diagnostic camera's 0.1 m near clip. Corrected source diagnostics use scale-relative
clipping and retain the blank originals. This was not a gameplay camera change.
No Godot anatomy import/material/deformation test or in-game anatomical preview
has occurred, and no item/figure replacement is certified.

Existing **Wood Planks Grey**, Rob Tuytel / Poly Haven / CC0, supplies the sample
timber diffuse and roughness maps. Existing third-party notices remain the rights
record; those bytes are unchanged. Per-member UVs sample inside one board strip
and align grain to member length. End faces have a restrained generated cut
pattern. No website photograph was imported into the project.

Rejected shortcuts: primitive organs under a black mask, stock helper geometry as
finished figures, a whole asset-pack download, and medical per-part colours as wet
PBR art. The inspected sources justify further deliberate authorship using the
existing DCC, but do not remove the neutral/gameplay review and provenance gates.
