# Runtime models

- `environment/nature/`: Quaternius trees, grass, rocks, and their colocated textures.
- `props/roadside/`: Kenney road furniture. Keep `Textures/colormap.png` beside this group because the GLB files reference it relatively.
- `props/maritime/`: The low-poly buoy.
- `vehicles/psx/`: Selected GGBotNet sedan, wagon, and burned-car OBJ/MTL/PNG sets.

Models are loaded once through `ShoreResourceCatalog`. Nature surfaces are extracted into shared meshes and rendered in eight `MultiMeshInstance3D` batches; authored props and cars are instantiated from cached scenes/meshes. Replaced generated vehicles and the small historical lighthouse live under `legacy/generated_assets/`, outside the runtime import path.

See the root `THIRD_PARTY_NOTICES.md` for provenance.
