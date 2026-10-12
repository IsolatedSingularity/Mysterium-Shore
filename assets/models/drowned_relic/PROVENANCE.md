# Drowned relic

Original project-authored mesh, 2026-10-12. No downloaded mesh or copied texture.
Editable metre profile and deterministic export: `tools/assets/author_drowned_relic.py`.
Run `python tools/assets/author_drowned_relic.py` from Shore to reproduce the GLB
and `authored-profile.json`. The checked export is 324 triangles, one connected
closed surface; all topological edges have two incident faces. Flat face normals
split exported vertices at bevel boundaries; positional welding recovers topology.

Y up, 32 m total axial height, 14.1 m width, approximately 1.44 m maximum thickness.
No skeleton, animation, external image dependency, runtime Blender or new library.
UV0 normalized planar projection. Dedicated runtime shader uses local metre scale.
Godot wrapper applies material, collision, yaw/lean and binding; import scale is 1.
Nominal buried tang is 4 m. No cylinders, rings or boxes form this hero mesh.

Reference observation and asset rejections are recorded in
`docs/R2_DROWNED_CHAMBER_DESIGN_2026_10_12.md`. Museum reference photographs are
not included, copied into textures or redistributed. Incisions are fictional.
