"""Static release-gate validation for Mysterium Shore.

This intentionally validates architecture and references rather than claiming
visual correctness from file existence alone. Visual and runtime checks remain
the responsibility of the Godot smoke/capture suites.
"""

from __future__ import annotations

import json
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]

REQUIRED_FILES = (
    "project.godot",
    "scenes/main.tscn",
    "src/core/main.gd",
    "src/core/resource_catalog.gd",
    "src/player/player_controller.gd",
    "src/audio/ambience_director.gd",
    "src/systems/weather_director.gd",
    "src/systems/chasm_progression.gd",
    "src/world/shore_world.gd",
    "src/world/terrain_builder.gd",
    "src/world/ocean_system.gd",
    "src/world/prop_field.gd",
    "src/world/abyss_system.gd",
    "src/world/lighthouse_system.gd",
    "tests/integration/smoke_test.gd",
    "tests/unit/test_progression.gd",
    "tests/unit/test_resource_catalog.gd",
    "assets/models/vehicles/psx/sedan/Car2.obj",
    "assets/models/vehicles/psx/wagon/Car.obj",
    "assets/models/vehicles/psx/burned/Car6.obj",
    "docs/WORLD_DESIGN.md",
    "docs/world_layout.json",
    "docs/CONTRACTS.md",
    "docs/.gdignore",
    "tools/.gdignore",
)

FORBIDDEN_RUNTIME_PATTERNS = (
    "GLTFDocument.new",
    "append_from_file",
    "Image.load_from_file",
    "AudioStreamOggVorbis.load_from_file",
    "AudioStreamMP3.load_from_file",
    "get_file_as_bytes",
)

RES_PATH = re.compile(r'"(res://[^"\n]+)"')


def require(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def validate_structure() -> None:
    require((ROOT / ".git").is_dir(), "Git metadata is not rooted at the project")
    for relative in REQUIRED_FILES:
        require((ROOT / relative).exists(), f"Missing required path: {relative}")
    root_generated = [
        path.name
        for path in ROOT.iterdir()
        if path.is_file() and (path.name.startswith("qa_") or path.suffix.lower() in {".exe", ".pck", ".log"})
    ]
    require(not root_generated, f"Generated files leaked into project root: {root_generated}")
    require(not (ROOT / "scripts").exists(), "Obsolete scripts/ directory remains")


def validate_source_architecture() -> None:
    sources = sorted((ROOT / "src").rglob("*.gd"))
    require(len(sources) >= 10, "Expected modular source tree")
    for path in sources:
        text = path.read_text(encoding="utf-8")
        for pattern in FORBIDDEN_RUNTIME_PATTERNS:
            require(pattern not in text, f"Runtime cache bypass '{pattern}' in {path.relative_to(ROOT)}")
        line_count = len(text.splitlines())
        require(line_count <= 520, f"Source module is too large ({line_count} lines): {path.relative_to(ROOT)}")
    world_text = (ROOT / "src/world/shore_world.gd").read_text(encoding="utf-8")
    for module in ("TerrainScript", "OceanScript", "PropFieldScript", "AbyssScript", "LighthouseScript"):
        require(module in world_text, f"World composition missing {module}")
    prop_text = (ROOT / "src/world/prop_field.gd").read_text(encoding="utf-8")
    require("MultiMeshInstance3D" in prop_text, "Nature is not batched")
    require("ShoreResourceCatalog.instantiate_model" in prop_text, "Props bypass the resource catalog")


def validate_resource_references() -> None:
    scanned = list((ROOT / "src").rglob("*.gd"))
    scanned += list((ROOT / "tests").rglob("*.gd"))
    scanned += list((ROOT / "scenes").rglob("*.tscn"))
    missing: list[str] = []
    for path in scanned:
        text = path.read_text(encoding="utf-8")
        for match in RES_PATH.finditer(text):
            resource_path = match.group(1)
            # Directory constants are deliberately concatenated at runtime.
            if resource_path.endswith("/"):
                continue
            local = ROOT / resource_path.removeprefix("res://")
            if not local.exists():
                missing.append(f"{path.relative_to(ROOT)} -> {resource_path}")
    require(not missing, "Missing res:// references:\n  " + "\n  ".join(missing))


def validate_models() -> None:
    for path in (ROOT / "assets/models").rglob("*.glb"):
        data = path.read_bytes()[:12]
        require(len(data) == 12 and data[:4] == b"glTF", f"Invalid GLB header: {path.relative_to(ROOT)}")
        version, declared_length = struct.unpack("<II", data[4:12])
        require(version == 2, f"Unsupported GLB version: {path.relative_to(ROOT)}")
        require(declared_length == path.stat().st_size, f"GLB length mismatch: {path.relative_to(ROOT)}")
    for path in (ROOT / "assets/models/vehicles/psx").rglob("*.obj"):
        text = path.read_text(encoding="utf-8", errors="strict")
        vertices = sum(line.startswith("v ") for line in text.splitlines())
        faces = sum(line.startswith("f ") for line in text.splitlines())
        require(vertices >= 100 and faces >= 100, f"Vehicle mesh unexpectedly sparse: {path.relative_to(ROOT)}")
        mtl_name = next((line.split(maxsplit=1)[1] for line in text.splitlines() if line.startswith("mtllib ")), "")
        require(mtl_name and (path.parent / mtl_name).exists(), f"OBJ material library missing: {path.relative_to(ROOT)}")



def validate_world_design() -> None:
    path = ROOT / "docs/world_layout.json"
    payload = json.loads(path.read_text(encoding="utf-8"))
    require(payload.get("schema_version") == 1, "Unsupported world-layout schema")
    require(payload.get("authority") == "design_topology", "World layout must declare design_topology authority")

    zones = payload.get("zones", [])
    require(isinstance(zones, list) and zones, "World layout has no zones")
    zone_ids = [zone.get("id") for zone in zones]
    require(all(isinstance(zone_id, str) and zone_id for zone_id in zone_ids), "Every world zone needs an id")
    require(len(zone_ids) == len(set(zone_ids)), "World zone ids must be unique")
    known = set(zone_ids)

    for zone in zones:
        owner = zone.get("runtime_owner")
        require(isinstance(owner, str) and owner, f"Zone {zone.get('id')} has no runtime_owner")
        require((ROOT / owner).exists(), f"Zone {zone.get('id')} owner does not exist: {owner}")
        for connection in zone.get("connects", []):
            require(connection in known, f"Zone {zone.get('id')} references unknown connection: {connection}")

    routes = payload.get("routes", [])
    route_ids = [route.get("id") for route in routes]
    require(len(route_ids) == len(set(route_ids)), "World route ids must be unique")
    for route in routes:
        route_zones = route.get("zones", [])
        require(isinstance(route_zones, list) and len(route_zones) >= 2, f"Route {route.get('id')} is incomplete")
        for zone_id in route_zones:
            require(zone_id in known, f"Route {route.get('id')} references unknown zone: {zone_id}")

    scope = payload.get("scope", {})
    require(scope.get("world") == "single_island", "World scope must remain single_island")
    require(scope.get("puzzle_gated_progression") is False, "Puzzle-gated progression is not a default world contract")
    require(scope.get("new_islands") is False, "New islands are outside the current world contract")

def validate_project_configuration() -> None:
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    require('run/main_scene="res://scenes/main.tscn"' in project, "Main scene is not configured")
    require('renderer/rendering_method="gl_compatibility"' in project, "Compatibility renderer is required")
    scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
    require('res://src/core/main.gd' in scene, "Scene still references the obsolete script layout")


def main() -> None:
    checks = (
        ("structure", validate_structure),
        ("source architecture", validate_source_architecture),
        ("resource references", validate_resource_references),
        ("model integrity", validate_models),
        ("world design", validate_world_design),
        ("project configuration", validate_project_configuration),
    )
    for label, check in checks:
        check()
        print(f"[PASS] {label}")
    print(f"VALIDATION_PASS checks={len(checks)}")


if __name__ == "__main__":
    main()
