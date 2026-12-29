"""Static release-gate validation for Mysterium Shore.

This intentionally validates architecture and references rather than claiming
visual correctness from file existence alone. Visual and runtime checks remain
the responsibility of the Godot smoke/capture suites.
"""

from __future__ import annotations

import json
import re
import struct
from pathlib import Path, PurePosixPath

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
    # Git worktrees use a .git file; ordinary checkouts use a directory.
    require((ROOT / ".git").is_dir() or (ROOT / ".git").is_file(), "Git metadata is not rooted at the project")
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
        with path.open("rb") as stream:
            data = stream.read(12)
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
    # Inspect only baseline assignments, not Godot's complete Variant grammar.
    # Comments, wrong sections and feature overrides must not fake a valid pin.
    expected = {
        "application/run/main_scene": '"res://scenes/main.tscn"',
        "application/config/features": 'PackedStringArray("4.7", "GL Compatibility")',
        "rendering/renderer/rendering_method": '"gl_compatibility"',
        "physics/3d/physics_engine": '"Jolt Physics"',
    }
    found = {}
    section = ""
    for line in project.splitlines():
        line = line.strip()
        if line.startswith("[") and line.endswith("]"):
            section = line[1:-1]
        elif line and not line.startswith(";") and "=" in line:
            key, value = line.split("=", 1)
            key = section + "/" + key.strip()
            baseline_key = key.split(".", 1)[0]
            if baseline_key in expected:
                require(key not in found, f"Duplicate baseline setting: {key}")
                require(value.strip() == expected[baseline_key], f"Baseline setting drift: {key}")
                found[key] = value.strip()
            if baseline_key == "application/config/project_settings_override":
                require(value.strip() == '""', "External project settings override is not a verified baseline")
    require(expected.keys() <= found.keys(), f"Missing baseline settings: {sorted(expected.keys() - found.keys())}")
    require(not (ROOT / "override.cfg").exists(), "override.cfg is not part of the verified baseline")
    scene = (ROOT / "scenes/main.tscn").read_text(encoding="utf-8")
    require('res://src/core/main.gd' in scene, "Scene still references the obsolete script layout")


PHASES = tuple(f"R{i}" for i in range(13))
ROADMAP_STATES = {"READY_FOR_REVIEW", "IN_PROGRESS", "PASS", "REVISE", "DEFERRED"}


def _object(value: object, label: str) -> dict:
    require(isinstance(value, dict), f"{label} must be an object")
    return value


def _text(value: object, label: str) -> str:
    require(isinstance(value, str) and bool(value.strip()), f"{label} must be a non-empty string")
    return value


def _strings(value: object, label: str, *, nonempty: bool = False, unique: bool = True) -> list[str]:
    require(isinstance(value, list), f"{label} must be an array")
    require(not nonempty or bool(value), f"{label} must not be empty")
    result = [_text(item, label) for item in value]
    require(not unique or len(result) == len(set(result)), f"{label} must be unique")
    return result


def _schema(value: object, label: str) -> dict:
    data = _object(value, label)
    require(type(data.get("schema_version")) is int and data["schema_version"] == 1, f"Unknown {label} schema")
    return data


def _relative_file(value: object) -> str:
    name = _text(value, "File reference")
    path = PurePosixPath(name)
    require(not path.is_absolute() and ".." not in path.parts and name == str(path)
            and "\\" not in name and ":" not in name and "\x00" not in name,
            f"File reference must be a canonical repository-relative path: {name!r}")
    require(name != ".", "File reference must name a file")
    return name


def _unique_object(pairs: list[tuple[str, object]]) -> dict:
    result = {}
    for key, value in pairs:
        require(key not in result, f"Duplicate JSON key: {key}")
        result[key] = value
    return result


def _reject_constant(value: str) -> None:
    raise AssertionError(f"Non-JSON numeric constant: {value}")


def read_json(relative: str) -> object:
    try:
        return json.loads((ROOT / relative).read_text(encoding="utf-8"),
                          object_pairs_hook=_unique_object, parse_constant=_reject_constant)
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        raise AssertionError(f"Cannot read JSON {relative}: {error}") from error


def _validate_files(paths: list[str], label: str) -> None:
    for name in paths:
        path = ROOT / _relative_file(name)
        require(path.resolve().is_relative_to(ROOT.resolve()), f"{label} reference escapes repository: {name}")
        require(path.is_file(), f"{label} points to missing file: {name}")


def project_map_references(value: object) -> list[str]:
    """Validate schema-1 metadata and return references; no runtime/visual claim."""
    data = _schema(value, "project map")
    engine = _object(data.get("engine"), "Project map engine")
    require(engine.get("version") == "4.7.1", "Project map must retain approved Godot 4.7.1")
    require(engine.get("renderer") == "gl_compatibility", "Project map must retain Compatibility baseline")
    require(engine.get("physics_backend") == "Jolt Physics", "Project map must retain verified Jolt baseline")
    paths = _strings(data.get("start_here"), "Project map start_here", nonempty=True)
    for key in ("tuning", "world_design", "player_contracts", "design_topology"):
        paths.append(_text(data.get(key), f"Project map {key}"))
    for key in ("roadmap", "roadmap_status", "baseline_review"):
        if key in data:
            paths.append(_text(data.get(key), f"Project map {key}"))
    categories = _object(data.get("categories"), "Project map categories")
    require(bool(categories), "Project map needs categories")
    for name, description in categories.items():
        _relative_file(name)  # Category directories may be ignored/generated.
        _text(description, f"Category {name}")
    systems = _object(data.get("systems"), "Project map systems")
    require(bool(systems), "Project map needs systems")
    for name, value in systems.items():
        _text(name, "System name")
        system = _object(value, f"System {name}")
        paths.append(_text(system.get("owner"), f"System {name} owner"))
        paths += _strings(system.get("related"), f"System {name} related")
        paths += _strings(system.get("checks"), f"System {name} checks", nonempty=True)
    _strings(data.get("contracts"), "Project map contracts", nonempty=True)
    return [_relative_file(path) for path in paths]


def roadmap_status_references(value: object) -> list[str]:
    """Check disposition consistency, not the truth of reported test evidence."""
    data = _schema(value, "roadmap status")
    phase = _text(data.get("current_phase"), "Roadmap phase")
    state = _text(data.get("state"), "Roadmap state")
    require(phase in PHASES, "Invalid roadmap phase")
    require(state in ROADMAP_STATES, "Invalid roadmap state")
    for key in ("source_runtime_baseline", "roadmap_contract_commit", "reviewed_branch_head"):
        if key == "source_runtime_baseline" or key in data:
            sha = data.get(key)
            require(isinstance(sha, str) and re.fullmatch(r"[0-9a-f]{40}", sha) is not None,
                    f"Roadmap {key} must be a full lowercase hexadecimal commit SHA")
    gate = _text(data.get("next_phase_allowed_when"), "Roadmap phase gate")
    require("PASS" in gate, "Roadmap phase gate must require PASS")
    index = PHASES.index(phase)
    next_phase = PHASES[index + 1] if index + 1 < len(PHASES) else None
    require(data.get("next_phase") == next_phase, "Roadmap next_phase must be the immediate successor (or null after R10)")
    completed = _strings(data.get("completed_phases", []), "Completed phases")
    allowed_completed = [list(PHASES[:index])]
    if state == "PASS":
        allowed_completed.append(list(PHASES[:index + 1]))
    require(completed in allowed_completed, "Earlier phases must have recorded PASS; only PASS may also complete the current phase")
    blockers = _strings(data.get("blocking_issues"), "Blocking issues")
    require(state not in {"PASS", "DEFERRED"} or not blockers, f"{state} cannot retain blocking issues")
    require(state != "REVISE" or bool(blockers), "REVISE must name a blocking prerequisite")
    authorized = state == "PASS" and next_phase is not None
    if "next_phase_authorized" in data:
        require(type(data["next_phase_authorized"]) is bool and (not data["next_phase_authorized"] or authorized),
                "Next-phase authorization requires PASS and a successor")
    _strings(data.get("nonblocking_debt", []), "Nonblocking debt")
    extra_references = []
    if "roadmap_revision" in data:
        revision = _object(data["roadmap_revision"], "Roadmap revision")
        order = _strings(revision.get("phase_order"), "Future phase order", nonempty=True)
        require(order == list(PHASES[4:]), "Future phase order must cover R4 through R12 in order")
        titles = _object(revision.get("phase_titles"), "Future phase titles")
        require(list(titles.keys()) == order, "Future phase titles must follow phase order")
        for item in order:
            _text(titles[item], f"Phase title {item}")
        now = _strings(revision.get("research_now"), "Active research scope", nonempty=True)
        later = _strings(revision.get("research_later"), "Deferred research scope")
        require(set(now).isdisjoint(later) and set(now + later) == set(order),
                "Research scope must account for every future phase exactly once")
        require(_text(revision.get("decision_date"), "Decision date") != "",
                "Roadmap decision date required")
        extra_references += [_relative_file(revision["decision_record"]),
                             _relative_file(revision["research_brief"])]
    if "artistic_successor_gate" in data:
        successor = _object(data["artistic_successor_gate"], "Artistic successor gate")
        _text(successor.get("id"), "Artistic successor ID")
        disposition = _text(successor.get("classification"), "Artistic successor disposition")
        approved = successor.get("human_accepted")
        require(type(approved) is bool, "Artistic successor human_accepted must be boolean")
        require(not (disposition.startswith("ARTISTIC HOLD") and data.get("next_phase_authorized") is True),
                "Artistic HOLD cannot authorize the successor phase")
        _strings(successor.get("preserve"), "Artistic successor PRESERVE", nonempty=True)
        _strings(successor.get("forbidden"), "Artistic successor FORBID", nonempty=True)
        if "local_diagnostic_commit" in successor:
            require(re.fullmatch(r"[0-9a-f]{40}", successor["local_diagnostic_commit"]) is not None,
                    "Local diagnostic SHA must be full lowercase hex")
    if "review_report" in data:
        extra_references.append(_relative_file(data["review_report"]))
    return extra_references


def world_layout_references(value: object) -> list[str]:
    """Check declared topology; route adjacency is not a collision/traversal test."""
    data = _schema(value, "world layout")
    require(data.get("authority") == "design_topology", "World layout authority must be design_topology")
    scope = _object(data.get("scope"), "World scope")
    require(scope.get("world") == "single_island", "World scope changed from single_island")
    require(scope.get("new_islands") is False, "New islands are outside the current design contract")
    require(scope.get("puzzle_gated_progression") is False, "Puzzle-gated progression is outside the current design contract")
    _text(scope.get("topology"), "World topology")
    zones = data.get("zones")
    require(isinstance(zones, list) and bool(zones), "World layout needs a non-empty zones array")
    by_id = {}
    paths = []
    for value in zones:
        zone = _object(value, "World zone")
        zone_id = _text(zone.get("id"), "World zone id")
        require(zone_id not in by_id, f"Duplicate world zone id: {zone_id}")
        by_id[zone_id] = zone
        _text(zone.get("label"), f"Zone {zone_id} label")
        _strings(zone.get("role"), f"Zone {zone_id} roles", nonempty=True)
        status = _text(zone.get("status"), f"Zone {zone_id} status")
        require(status in {"current", "current_nontraversable", "future"}, f"Unknown zone status: {status}")
        owner = zone.get("runtime_owner")
        if status != "future" or owner is not None:
            paths.append(_relative_file(owner))
        _strings(zone.get("connects"), f"Zone {zone_id} connections")
    for zone_id, zone in by_id.items():
        for connected in zone["connects"]:
            require(connected in by_id and connected != zone_id, f"Invalid zone connection: {zone_id} -> {connected}")
    routes = data.get("current_routes")
    require(isinstance(routes, list) and bool(routes), "World layout needs a non-empty current_routes array")
    route_ids = set()
    for value in routes:
        route = _object(value, "Current route")
        route_id = _text(route.get("id"), "Current route id")
        require(route_id not in route_ids, f"Duplicate current route id: {route_id}")
        route_ids.add(route_id)
        route_zones = _strings(route.get("zones"), f"Route {route_id} zones", unique=False)
        require(len(route_zones) >= 2, f"Incomplete route: {route_id}")
        for zone_id in route_zones:
            require(zone_id in by_id, f"Unknown route zone: {route_id} -> {zone_id}")
            require(by_id[zone_id]["status"] == "current", f"Current route {route_id} enters nontraversable/future zone: {zone_id}")
        for left, right in zip(route_zones, route_zones[1:]):
            require(right in by_id[left]["connects"], f"Disconnected route step: {route_id}: {left} -> {right}")
    capacities = data.get("future_capacity")
    require(isinstance(capacities, list), "Future capacity must be an array")
    capacity_ids = set()
    for value in capacities:
        capacity = _object(value, "Future capacity")
        capacity_id = _text(capacity.get("id"), "Future capacity id")
        require(capacity_id not in capacity_ids, f"Duplicate future capacity id: {capacity_id}")
        capacity_ids.add(capacity_id)
        require(type(capacity.get("allowed")) is bool, f"Future capacity {capacity_id} needs a boolean allowed flag")
        if capacity_id in {"new_islands", "planet_or_level_hopping", "puzzle_chains"}:
            require(capacity["allowed"] is False, f"Future capacity contradicts world scope: {capacity_id}")
    return paths


def validate_project_map() -> None:
    _validate_files(project_map_references(read_json("PROJECT_MAP.json")), "Project map")


def validate_roadmap_status() -> None:
    if not (ROOT / "docs/roadmap_status.json").is_file():
        return
    _validate_files(roadmap_status_references(read_json("docs/roadmap_status.json")), "Roadmap status")


def validate_world_layout() -> None:
    _validate_files(world_layout_references(read_json("docs/world_layout.json")), "World layout")


def main() -> None:
    checks = (
        ("structure", validate_structure),
        ("project map", validate_project_map),
        ("roadmap status", validate_roadmap_status),
        ("world layout", validate_world_layout),
        ("source architecture", validate_source_architecture),
        ("resource references", validate_resource_references),
        ("model headers and OBJ structure", validate_models),
        ("project configuration", validate_project_configuration),
    )
    for label, check in checks:
        check()
        print(f"[PASS] {label}")
    print(f"VALIDATION_PASS checks={len(checks)} scope=static_only")


if __name__ == "__main__":
    main()
