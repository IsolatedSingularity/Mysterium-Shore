"""Cheap stdlib regression tests for static metadata gates, not Godot acceptance."""
from __future__ import annotations

import copy
import importlib.util
import json
import struct
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

SPEC = importlib.util.spec_from_file_location("validate_project", Path(__file__).with_name("validate_project.py"))
assert SPEC is not None and SPEC.loader is not None
qa = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(qa)


def project_map() -> dict:
    return {
        "schema_version": 1,
        "engine": {"version": "4.7.1", "renderer": "gl_compatibility", "physics_backend": "Jolt Physics"},
        "start_here": ["AGENTS.md"], "tuning": "src/tuning.gd",
        "roadmap": "docs/ROADMAP.md", "roadmap_status": "docs/roadmap_status.json",
        "world_design": "docs/WORLD_DESIGN.md", "player_contracts": "docs/CONTRACTS.md",
        "design_topology": "docs/world_layout.json", "categories": {"src": "runtime"},
        "systems": {"core": {"owner": "src/main.gd", "related": [], "checks": ["tests/check.gd"]}},
        "contracts": ["Human visual acceptance is separate."],
    }


def status() -> dict:
    return {
        "schema_version": 1, "source_runtime_baseline": "a" * 40,
        "current_phase": "R0", "state": "READY_FOR_REVIEW", "next_phase": "R1",
        "next_phase_allowed_when": "R0 disposition is PASS", "next_phase_authorized": False,
        "completed_phases": [], "blocking_issues": [],
    }


def world() -> dict:
    return {
        "schema_version": 1, "authority": "design_topology",
        "scope": {"world": "single_island", "topology": "spine_with_branches",
                  "puzzle_gated_progression": False, "new_islands": False},
        "zones": [
            {"id": "a", "label": "A", "role": ["spine"], "status": "current",
             "runtime_owner": "src/a.gd", "connects": ["b"]},
            {"id": "b", "label": "B", "role": ["branch"], "status": "current",
             "runtime_owner": "src/b.gd", "connects": ["a"]},
        ],
        "current_routes": [{"id": "out_and_back", "zones": ["a", "b", "a"]}],
        "future_capacity": [{"id": "new_islands", "allowed": False}],
    }


class MetadataTests(unittest.TestCase):
    def test_checked_in_metadata_schema(self):
        # Actual checked-in JSON; existence/contents of its referenced assets are
        # checked only by the full validate_project.py command in a real checkout.
        checks = [
            ("PROJECT_MAP.json", qa.project_map_references),
            ("docs/world_layout.json", qa.world_layout_references),
        ]
        if (qa.ROOT / "docs/roadmap_status.json").is_file():
            checks.append(("docs/roadmap_status.json", qa.roadmap_status_references))
        for path, check in checks:
            with self.subTest(path=path):
                check(qa.read_json(path))

    def test_valid_metadata_does_not_mutate_inputs(self):
        for make, check in ((project_map, qa.project_map_references),
                            (status, qa.roadmap_status_references), (world, qa.world_layout_references)):
            data = make()
            original = copy.deepcopy(data)
            check(data)
            check(data)
            self.assertEqual(data, original)

    def test_malformed_roots_fail_cleanly(self):
        for check in (qa.project_map_references, qa.roadmap_status_references, qa.world_layout_references):
            for value in (None, [], "object", True):
                with self.subTest(check=check.__name__, value=value), self.assertRaises(AssertionError):
                    check(value)

    def test_schema_version_is_an_integer(self):
        for make, check in ((project_map, qa.project_map_references),
                            (status, qa.roadmap_status_references), (world, qa.world_layout_references)):
            for version in (2, True, 1.0, "1"):
                data = make()
                data["schema_version"] = version
                with self.subTest(version=version), self.assertRaises(AssertionError):
                    check(data)

    def test_engine_target_drift(self):
        for key, value in (("version", "4.6"), ("renderer", "forward_plus"), ("physics_backend", "DEFAULT")):
            data = project_map()
            data["engine"][key] = value
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.project_map_references(data)

    def test_map_collection_shapes(self):
        for key, value in (("start_here", "AGENTS.md"), ("systems", []), ("categories", []),
                           ("contracts", "contract"), ("systems", {}), ("start_here", [])):
            data = project_map()
            data[key] = value
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.project_map_references(data)

    def test_map_owner_and_check_requirements(self):
        for key, value in (("owner", None), ("related", "src/a.gd"), ("checks", []), ("checks", [None])):
            data = project_map()
            data["systems"]["core"][key] = value
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.project_map_references(data)

    def test_duplicate_map_entries(self):
        data = project_map()
        data["start_here"] *= 2
        with self.assertRaisesRegex(AssertionError, "unique"):
            qa.project_map_references(data)

    def test_unsafe_metadata_paths(self):
        for name in ("/etc/passwd", "../outside", "docs/../../outside", "C:/outside", "docs\\file",
                     "docs//file", "./file", ".", "", "docs/\x00bad"):
            data = project_map()
            data["tuning"] = name
            with self.subTest(name=name), self.assertRaises(AssertionError):
                qa.project_map_references(data)

    def test_commit_sha_is_hex_not_just_length(self):
        for sha in ("g" * 40, "A" * 40, "a" * 39, 40):
            data = status()
            data["source_runtime_baseline"] = sha
            with self.subTest(sha=sha), self.assertRaises(AssertionError):
                qa.roadmap_status_references(data)

    def test_extended_roadmap_research_scope_cannot_drop_phases(self):
        data = status()
        data["roadmap_revision"] = {
            "phase_order": list(qa.PHASES[4:]),
            "phase_titles": {p: "Planned" for p in qa.PHASES[4:]},
            "research_now": ["R4", "R5", "R6"],
            "research_later": list(qa.PHASES[7:]),
            "decision_date": "2026-10-15",
            "decision_record": "docs/ROADMAP_DECISION_2026_10_15.md",
            "research_brief": "docs/RESEARCH_BRIEF_R4_R6_2026_10_15.md",
        }
        qa.roadmap_status_references(data)
        for key, mutation in (
            ("phase_order", lambda v: v.pop()),
            ("research_now", lambda v: v.append("R7")),
            ("research_later", lambda v: v.remove("R12")),
        ):
            candidate = copy.deepcopy(data)
            mutation(candidate["roadmap_revision"][key])
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.roadmap_status_references(candidate)

    def test_artistic_hold_cannot_authorize_next_phase(self):
        data = status()
        data["state"] = "PASS"
        data["next_phase_authorized"] = True
        data["artistic_successor_gate"] = {
            "id": "R3-NIHEI-ARCHITECTURE",
            "classification": "ARTISTIC HOLD — BLOCKS R4 IMPLEMENTATION",
            "human_accepted": False,
            "preserve": ["approved stair geometry"],
            "forbidden": ["changing bearing contacts"],
        }
        with self.assertRaises(AssertionError):
            qa.roadmap_status_references(data)

    def test_invalid_phase_and_state(self):
        for key, value in (("current_phase", "R13"), ("state", "ACCEPTED"), ("state", [])):
            data = status()
            data[key] = value
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.roadmap_status_references(data)

    def test_pass_and_deferred_cannot_hide_blockers(self):
        for disposition in ("PASS", "DEFERRED"):
            data = status()
            data.update(state=disposition, blocking_issues=["Runtime unverified"])
            with self.subTest(disposition=disposition), self.assertRaisesRegex(AssertionError, "blocking"):
                qa.roadmap_status_references(data)

    def test_revise_requires_a_precise_blocker(self):
        data = status()
        data["state"] = "REVISE"
        with self.assertRaisesRegex(AssertionError, "prerequisite"):
            qa.roadmap_status_references(data)
        data["blocking_issues"] = ["Exact-runtime baseline has not run."]
        qa.roadmap_status_references(data)

    def test_next_phase_cannot_skip(self):
        data = status()
        data["next_phase"] = "R2"
        with self.assertRaisesRegex(AssertionError, "successor"):
            qa.roadmap_status_references(data)

    def test_authorization_must_match_disposition(self):
        for state, authorization in (("READY_FOR_REVIEW", True), ("DEFERRED", True),
                                     ("READY_FOR_REVIEW", "false")):
            data = status()
            data.update(state=state, next_phase_authorized=authorization)
            with self.subTest(state=state, authorization=authorization), self.assertRaisesRegex(AssertionError, "authorization"):
                qa.roadmap_status_references(data)

    def test_pass_may_withhold_successor_authorization(self):
        data = status()
        data.update(state="PASS", next_phase_authorized=False)
        qa.roadmap_status_references(data)

    def test_r1_cannot_open_without_prior_pass_record(self):
        data = status()
        data.update(current_phase="R1", next_phase="R2", state="IN_PROGRESS")
        with self.assertRaisesRegex(AssertionError, "Earlier phases"):
            qa.roadmap_status_references(data)
        data["completed_phases"] = ["R0"]
        qa.roadmap_status_references(data)

    def test_terminal_phase_has_no_successor(self):
        data = status()
        data.update(current_phase="R12", next_phase=None, state="PASS", completed_phases=list(qa.PHASES[:12]))
        qa.roadmap_status_references(data)

    def test_pass_can_record_current_phase_without_opening_successor(self):
        data = status()
        data.update(state="PASS", completed_phases=["R0"], next_phase_authorized=True)
        qa.roadmap_status_references(data)
        data["completed_phases"].append("R1")
        with self.assertRaises(AssertionError):
            qa.roadmap_status_references(data)

    def test_unpassed_current_phase_cannot_be_completed(self):
        data = status()
        data["completed_phases"] = ["R0"]
        with self.assertRaises(AssertionError):
            qa.roadmap_status_references(data)

    def test_blockers_are_strings_in_an_array(self):
        for blockers in ("runtime", [None], [""], ["runtime", "runtime"]):
            data = status()
            data["blocking_issues"] = blockers
            with self.subTest(blockers=blockers), self.assertRaises(AssertionError):
                qa.roadmap_status_references(data)

    def test_zone_shapes_and_status(self):
        for key, value in (("status", "present"), ("runtime_owner", None), ("role", "spine"),
                           ("connects", "b"), ("label", "")):
            data = world()
            data["zones"][0][key] = value
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.world_layout_references(data)

    def test_future_zone_can_have_no_owner(self):
        data = world()
        data["zones"].append({"id": "later", "label": "Later", "role": ["future_branch"],
                              "status": "future", "runtime_owner": None, "connects": []})
        qa.world_layout_references(data)

    def test_duplicate_zone_ids(self):
        data = world()
        data["zones"].append(copy.deepcopy(data["zones"][0]))
        with self.assertRaisesRegex(AssertionError, "Duplicate world zone"):
            qa.world_layout_references(data)

    def test_invalid_connections(self):
        for connections in (["missing"], ["a"], ["b", "b"]):
            data = world()
            data["zones"][0]["connects"] = connections
            with self.subTest(connections=connections), self.assertRaises(AssertionError):
                qa.world_layout_references(data)

    def test_duplicate_route_ids(self):
        data = world()
        data["current_routes"] *= 2
        with self.assertRaisesRegex(AssertionError, "Duplicate current route"):
            qa.world_layout_references(data)

    def test_disconnected_route_step(self):
        data = world()
        data["zones"][0]["connects"] = []
        with self.assertRaisesRegex(AssertionError, "Disconnected route step"):
            qa.world_layout_references(data)

    def test_route_cannot_enter_future_or_landmark(self):
        for state in ("future", "current_nontraversable"):
            data = world()
            data["zones"][1]["status"] = state
            with self.subTest(state=state), self.assertRaisesRegex(AssertionError, "nontraversable/future"):
                qa.world_layout_references(data)

    def test_malformed_and_unknown_routes(self):
        for route_zones in ("ab", ["a"], ["a", "missing"]):
            data = world()
            data["current_routes"][0]["zones"] = route_zones
            with self.subTest(route_zones=route_zones), self.assertRaises(AssertionError):
                qa.world_layout_references(data)

    def test_scope_and_capacity_cannot_reenable_forbidden_worlds(self):
        for key in ("new_islands", "puzzle_gated_progression"):
            data = world()
            data["scope"][key] = True
            with self.subTest(key=key), self.assertRaises(AssertionError):
                qa.world_layout_references(data)
        for name in ("new_islands", "planet_or_level_hopping", "puzzle_chains"):
            data = world()
            data["future_capacity"] = [{"id": name, "allowed": True}]
            with self.subTest(name=name), self.assertRaises(AssertionError):
                qa.world_layout_references(data)

    def test_capacity_shape_and_boolean(self):
        for capacities in (None, [{"id": "x", "allowed": 1}], [{"id": "x", "allowed": False}] * 2):
            data = world()
            data["future_capacity"] = capacities
            with self.subTest(capacities=capacities), self.assertRaises(AssertionError):
                qa.world_layout_references(data)


class FilesystemTests(unittest.TestCase):
    def setUp(self):
        self.directory = tempfile.TemporaryDirectory()
        self.addCleanup(self.directory.cleanup)
        self.root = Path(self.directory.name)
        self.root_patch = patch.object(qa, "ROOT", self.root)
        self.root_patch.start()
        self.addCleanup(self.root_patch.stop)

    def _configuration(self):
        project = ('[application]\nrun/main_scene="res://scenes/main.tscn"\n'
                   'config/features=PackedStringArray("4.7", "GL Compatibility")\n'
                   '[rendering]\nrenderer/rendering_method="gl_compatibility"\n'
                   '[physics]\n3d/physics_engine="Jolt Physics"\n')
        (self.root / "scenes").mkdir()
        (self.root / "scenes/main.tscn").write_text('res://src/core/main.gd')
        (self.root / "project.godot").write_text(project)
        return project

    def test_explicit_runtime_configuration(self):
        self._configuration()
        qa.validate_project_configuration()

    def test_commented_wrong_section_and_duplicate_pins_fail(self):
        project = self._configuration()
        for invalid in (project.replace('3d/physics_engine=', ';3d/physics_engine='),
                        project.replace('[physics]', '[other]'),
                        project + '3d/physics_engine="Jolt Physics"\n',
                        project.replace('"Jolt Physics"', '"DEFAULT"'),
                        project.replace('"4.7"', '"4.6"')):
            (self.root / "project.godot").write_text(invalid)
            with self.subTest(invalid=invalid), self.assertRaises(AssertionError):
                qa.validate_project_configuration()

    def test_runtime_feature_override_cannot_change_baseline(self):
        project = self._configuration()
        for override in ('[physics]\n3d/physics_engine.windows="GodotPhysics3D"\n',
                         '[rendering]\nrenderer/rendering_method.mobile="mobile"\n',
                         '[application]\nconfig/project_settings_override="custom.cfg"\n',
                         '[application]\nconfig/project_settings_override.windows="custom.cfg"\n'):
            (self.root / "project.godot").write_text(project + override)
            with self.subTest(override=override), self.assertRaises(AssertionError):
                qa.validate_project_configuration()

    def test_external_override_is_not_silently_accepted(self):
        self._configuration()
        (self.root / "override.cfg").write_text('[physics]\n3d/physics_engine="DEFAULT"\n')
        with self.assertRaisesRegex(AssertionError, "override.cfg"):
            qa.validate_project_configuration()

    def test_strict_json_rejects_duplicates_nonfinite_and_malformed(self):
        for text in ('{"a":1,"a":2}', '{"a":NaN}', '{"a":Infinity}', '{"a":-Infinity}', '{'):
            (self.root / "input.json").write_text(text)
            with self.subTest(text=text), self.assertRaises(AssertionError):
                qa.read_json("input.json")

    def test_missing_and_invalid_utf8_json_fail_cleanly(self):
        with self.assertRaisesRegex(AssertionError, "Cannot read JSON"):
            qa.read_json("missing.json")
        (self.root / "bad.json").write_bytes(b"\xff")
        with self.assertRaisesRegex(AssertionError, "Cannot read JSON"):
            qa.read_json("bad.json")

    def test_references_require_files_not_directories(self):
        (self.root / "directory").mkdir()
        for path in ("missing", "directory"):
            with self.subTest(path=path), self.assertRaises(AssertionError):
                qa._validate_files([path], "Fixture")
        (self.root / "file").write_text("fixture")
        qa._validate_files(["file"], "Fixture")

    def test_symlink_reference_cannot_escape_checkout(self):
        with tempfile.TemporaryDirectory() as outside:
            target = Path(outside) / "outside"
            target.write_text("outside")
            try:
                (self.root / "link").symlink_to(target)
            except OSError as error:
                self.skipTest(f"Symlink creation unavailable: {error}")
            with self.assertRaisesRegex(AssertionError, "escapes repository"):
                qa._validate_files(["link"], "Fixture")

    def test_structure_accepts_worktree_metadata_file(self):
        # Synthetic path-only fixture; no claim this is a runnable project.
        for relative in qa.REQUIRED_FILES:
            path = self.root / relative
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()
        with self.assertRaisesRegex(AssertionError, "Git metadata"):
            qa.validate_structure()
        (self.root / ".git").write_text("gitdir: ../fixture-gitdir\n")
        qa.validate_structure()
        (self.root / ".git").unlink()
        (self.root / ".git").mkdir()
        qa.validate_structure()

    def test_glb_validation_does_not_bulk_read_media(self):
        path = self.root / "assets/models/fixture.glb"
        path.parent.mkdir(parents=True)
        path.write_bytes(b"glTF" + struct.pack("<II", 2, 1024) + b"\x00" * 1012)
        with patch.object(Path, "read_bytes", side_effect=AssertionError("Unexpected bulk read")):
            qa.validate_models()
        path.write_bytes(b"glTF" + struct.pack("<II", 2, 100))
        with self.assertRaisesRegex(AssertionError, "length mismatch"):
            qa.validate_models()

    def test_only_test_artifacts_are_exempt_from_missing_resource_checks(self):
        for folder in ("src", "tests", "scenes"):
            (self.root / folder).mkdir()
        (self.root / "tests/fixture.gd").write_text('var output = "res://artifacts/qa/new.png"\n')
        qa.validate_resource_references()
        (self.root / "src/fixture.gd").write_text('var missing = "res://artifacts/qa/new.png"\n')
        with self.assertRaisesRegex(AssertionError, "Missing res://"):
            qa.validate_resource_references()


if __name__ == "__main__":
    unittest.main()
