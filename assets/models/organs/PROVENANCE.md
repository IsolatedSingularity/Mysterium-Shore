# Final user-directed R5-A revision, 23 October 2026, ART UNACCEPTED

This section supersedes the current-export claims in the historical record below.
Eye and brain rights and original source identities remain unchanged. The NIH
version-2 page was rechecked and still explicitly states Female v1.3 CC BY 4.0.

New editable derivatives: `art_source/r5a-final/eye.blend` and `brain.blend`.
Reproducer: `tools/r5a_final_anatomy.py`, existing Blender 4.5.14. Original Blender
files and the exact NIH workflow GLB remain untouched under `art_source/r5a-correction`.

Eye modifications: shorten the elongated posterior without changing the iris UVs,
author restrained posterior asymmetry and branching vascular vertex data, replace
the red appendage with a pale tapered fibrous dural sheath and local tension shape.
Brain modifications: collapse only connected tiny defective mesh regions (maximum
repair radius recorded in `geometry-report.json`), remove isolated wire edges,
recalculate cavity data, introduce unequal regional settling and three localized
pressure/twitch shapes. Sulcal topology outside those small defects is retained.
Both exports have stable rest coordinates in UV2/COLOR.b for object-local material
corruption that follows morph deformation. No third-party texture was added.

Independent Blender and exported GLB audits report zero boundary/nonmanifold edges
and zero degenerate exported triangles. Normals and attributes are finite. This
is a topology result, not anatomical accuracy or artistic acceptance. The source's
mirrored atlas structures remain disclosed; authored asymmetry is modest.
Runtime hashes: `hashes.json`. Exact audit and contact data live in the final review.

---

# R5-A anatomical foundations, 23 October 2026

## User-directed correction at baseline 50fc0e8d

The historical record below describes the rejected candidate. The new eye retains
the same CC0 MakeHuman front/UV texture, extends its actual boundary into a closed
posterior sclera, adds a modest opaque corneal contour and a capped optic remnant.
Both eye meshes have zero boundary/nonmanifold edges in the Blender source audit.
Editable derivative: `art_source/r5a-correction/eye.blend`; reproducible authoring:
`tools/r5a_correct_anatomy.py`. No third-party eye texture was added.

The current brain is a derivative of **Kristen Browne and Heidi Schlehlein,
3D Reference Organ for Brain, Female v1.3 (2023)**,
https://doi.org/10.48539/HBM425.NDKM.969 . NIH entry **3DPX-020959, version 2**,
https://3d.nih.gov/entries/3DPX-020959?version=2 , explicitly records the v1.3
license update to **CC BY 4.0**, https://creativecommons.org/licenses/by/4.0/ .
Retrieved 2026-10-23. This is distinct from the rejected male-v1.2 record below.

Exact downloaded NIH output: `3d-vh-f-allen-brain-nih3d.glb`, file 2107706,
submission 43469, run `659ad201-7b28-4897-b07d-dc67e31fe3e7`.
https://3d.nih.gov/api/submissions/43469/runs/659ad201-7b28-4897-b07d-dc67e31fe3e7/output-files/2107706
SHA256 `2c1156671e2762e4c23c7049dcbed32596c390a0f18234cd474b0fc088b66074`.
The retained file named `nih-3DPX-020959-v2-original.glb` is this unmodified
downloaded **NIH workflow output**, not the original HRA authoring file.
It contains 283 mesh nodes, one embedded binary buffer, no images or external
buffers. There is no texture-license dependency. Full downloaded entry metadata
and CC BY legal text are retained beside it. No license is embedded in the GLB;
the exact entry supplies the license and creator attribution.

Changes: unify segmented structures into a game exterior at 8 mm voxel spacing
for the 2.10 m oversized discovery; decimate, recalculate normals, bake geometric
cavity into vertex colour, author three bounded pressure/twitch blend shapes,
apply original object-local damp tissue shading and corruption. Minor topology
repair remains incomplete: final audit reports 22 boundary and 31 nonmanifold
edges in Blender; the exported position-welded audit reports 22 boundary and 24
nonmanifold edges. Neither representation passes. No claim of watertightness or
medical accuracy. The source atlas mirrors
structures; natural specimen asymmetry is not established. No endorsement implied.
The former CC0 brain and its editable source remain in history, original
`art_source/r5a-anatomy`, and the exact baseline test fixture for comparisons.

New preparer: `tools/r5a_correct_anatomy.py`, then
`tools/r5a_finalize_brain.py`; Blender 4.5.14. No new dependency installed.
`hashes.json` describes the current runtime exports. This candidate remains
ART UNACCEPTED; licensing eligibility is separate from its incomplete mesh gate.

## Historical rejected candidate

Review candidate only. Neither photoreal quality nor artistic acceptance is claimed.
Runtime GLBs are reproducible with Blender 4.5.14 and
`tools/r5a_prepare_anatomy.py`; selected editable sources are in
`art_source/r5a-anatomy`. That directory is excluded from Godot import and export.

Eye: MakeHuman system high-poly eye and brown eye map, source revision
`a8bc2d54ff0ac92e78ff71431b1023eda42bf482`. Asset headers credit Data Collection AB,
Joel Palmius and Jonas Hauquier, September 2020. Core asset license is CC0;
no MakeHuman application code is included. Selected interior globe, applied
transform, 1.10 m width, subdivision 2, opaque wet material. A separate curved
optic attachment was authored for this candidate. The source outer shell alone
failed the iris proof and is not in the candidate. The final rear view exposes
an open back on the selected interior surface. This is an unresolved asset
assembly defect; the eye is not admitted as a finished exposed anatomical hero.

- https://static.makehumancommunity.org/assets/assetpacks/makehuman_system_assets.html
- https://static.makehumancommunity.org/about/license.html
- https://github.com/makehumancommunity/makehuman/tree/a8bc2d54ff0ac92e78ff71431b1023eda42bf482/makehuman/data/eyes

Brain: **Drummyfish**, *Brain and Skull*, published 14 April 2026, CC0.
The creator describes a hand-made model based on their own MRI scans. Original
download contains brain, skull, jaw, face and eyes; only the brain is exported.
Original brain has 3398 vertices. No source textures or UVs; the candidate uses
an object-space material. Applied transforms, centred, 2.10 m width, subdivision
2. No anatomical accuracy beyond the artist's description is asserted.

- Asset/license: https://opengameart.org/content/brain-and-skull
- Direct original: https://opengameart.org/sites/default/files/head_1.blend
- Original SHA256: `ddee9c98f76f0a661a6c500b885900472872acf54d76a67c4209853c154d2b83`
- CC0: https://creativecommons.org/publicdomain/zero/1.0/

**Rejected source:** HRA Allen male brain v1.2, DOI
https://doi.org/10.48539/HBM946.SSFX.636. The exact asset record explicitly excepts
it from the repository's CC BY license and points to Allen Institute terms.
Those terms do not establish permission for this game's commercial
redistribution. Original and derived research bytes are quarantined under
ignored `artifacts/r5a-review/rejected-hra`, not admitted, staged or exported.
Creators are Kristen Browne and Heidi Schlehlein. The dataset mirrors a half
brain; it must not be represented as a naturally asymmetric complete specimen.

Golden Light is a visual reference only. Its media/assets/code are not imported.
Observed exposed eye texture and broken dark shading informed local opaque
patches. No published exact shader implementation was established. Our shader
uses rest-position cells, slow patch migration and opaque depth; it never reads
the screen texture or changes the game's global dithering. The candidate masks
too much anatomy in situ and remains on artistic HOLD.

- Developer: https://mrpinkdev.itch.io/golden-light-demo
- Inspected image: https://cdn2.unrealengine.com/golden-light-2-1920x1080-2c0fcdb1540b.jpg
