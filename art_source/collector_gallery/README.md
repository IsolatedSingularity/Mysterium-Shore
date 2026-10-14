# Collector gallery source

This is an unaccepted prototype, not approved foundation art. See the review packet.
`collector_gallery.blend` contains editable named objects and packed textures.
`vendor/` preserves the downloaded CC0 glTF, textures, API metadata, license page and hashes.
`PROVENANCE.json` identifies authors, rights, modifications and exact runtime files.
`art_source/.gdignore` keeps Blender and original vendor files out of Godot runtime import.

Rebuild with official portable Blender 4.5.14 LTS:

```powershell
& '<portable-blender>/blender.exe' --background --python tools/assets/model_collector_gallery.py -- $PWD
```

The script creates the editable blend and material-batched GLB. Godot 4.7.1 imports the exported `assets/models/collector_gallery/collector_gallery.glb`. Runtime does not require Blender. Meters, X tangent, Blender Y into hall and Z up; glTF Y up; origin is shaft radius 86 m at depth 86 m. Crane scale is exactly 1. UVs, normals and tangents are exported. No runtime Boolean operations or additional collision bodies.
