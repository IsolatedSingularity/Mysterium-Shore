# R5-A anatomical foundations, 23 October 2026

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
