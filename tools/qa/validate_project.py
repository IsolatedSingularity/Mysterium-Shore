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
    "docs/ROADMAP.md",
    "docs/roadmap_status.json",
    "docs/WORLD_DESIGN.md",
    "docs/CONTRACTS.md",
    "docs/world_layout.json",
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
            if resource_path.endswith("/") or (path.is_relative_to(ROOT / "tests") and resource_path.startswith("res://artifacts/")):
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


def validate_project_configuration() -> None:
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    require('run/main_scene="res://scenes/main.tscn"' in project, "Main scene is not configured")
    require('renderer/rendering_method="gl_compatibility"' in project, "Compatibility renderer is required")
    scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
    require('res://src/core/main.gd' in scene, "Scene still references the obsolete script layout")


def validate_project_map() -> None:
    data = json.loads((ROOT / 'PROJECT_MAP.json').read_text(encoding='utf-8'))
    require(data['schema_version'] == 1, 'Unknown project map schema')
    paths = data['start_here'] + [data['tuning'], data['roadmap'], data['roadmap_status'], data['world_design'], data['player_contracts'], data['design_topology']]
    for system in data['systems'].values():
        paths += [system['owner']] + system['related'] + system['checks']
    for name in paths:
        require((ROOT / name).is_file(), f'Project map points to missing file: {name}')




def validate_roadmap_status() -> None:
    data = json.loads((ROOT / "docs/roadmap_status.json").read_text(encoding="utf-8"))
    require(data.get("schema_version") == 1, "Unknown roadmap status schema")
    require(data.get("current_phase") in {f"R{i}" for i in range(11)}, "Invalid roadmap phase")
    require(data.get("state") in {"READY_FOR_REVIEW", "IN_PROGRESS", "PASS", "REVISE", "DEFERRED"}, "Invalid roadmap state")
    baseline = data.get("source_runtime_baseline", "")
    require(isinstance(baseline, str) and len(baseline) == 40, "Roadmap source baseline must be a full commit SHA")
    require(data.get("next_phase_allowed_when"), "Roadmap status must state its phase gate")


def validate_world_layout() -> None:
    data = json.loads((ROOT / "docs/world_layout.json").read_text(encoding="utf-8"))
    require(data.get("schema_version") == 1, "Unknown world layout schema")
    require(data.get("authority") == "design_topology", "World layout authority must be design_topology")
    scope = data.get("scope", {})
    require(scope.get("world") == "single_island", "World scope changed from single_island")
    require(scope.get("new_islands") is False, "New islands are outside the current design contract")
    require(scope.get("puzzle_gated_progression") is False, "Puzzle-gated progression is outside the current design contract")

    zones = data.get("zones", [])
    require(isinstance(zones, list) and zones, "World layout has no zones")
    ids = [zone.get("id") for zone in zones]
    require(all(isinstance(zone_id, str) and zone_id for zone_id in ids), "World zones need non-empty ids")
    require(len(ids) == len(set(ids)), "World zone ids must be unique")
    known = set(ids)
    for zone in zones:
        status = zone.get("status", "current")
        owner = zone.get("runtime_owner")
        if status == "future":
            require(owner is None or (ROOT / owner).is_file(), f"Future zone owner missing: {zone.get('id')} -> {owner}")
        else:
            require(isinstance(owner, str) and (ROOT / owner).is_file(), f"Current zone owner missing: {zone.get('id')} -> {owner}")
        for connected in zone.get("connects", []):
            require(connected in known, f"Unknown zone connection: {zone.get('id')} -> {connected}")

    for route in data.get("current_routes", []):
        route_zones = route.get("zones", [])
        require(len(route_zones) >= 2, f"Incomplete route: {route.get('id')}")
        for zone_id in route_zones:
            require(zone_id in known, f"Unknown route zone: {route.get('id')} -> {zone_id}")


def main() -> None:
    checks = (
        ("structure", validate_structure),
        ("project map", validate_project_map),
        ("roadmap status", validate_roadmap_status),
        ("world layout", validate_world_layout),
        ("source architecture", validate_source_architecture),
        ("resource references", validate_resource_references),
        ("model integrity", validate_models),
        ("project configuration", validate_project_configuration),
    )
    for label, check in checks:
        check()
        print(f"[PASS] {label}")
    print(f"VALIDATION_PASS checks={len(checks)}")


if __name__ == "__main__":
    main()
