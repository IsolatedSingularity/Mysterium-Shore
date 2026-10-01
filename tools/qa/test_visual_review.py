"""Synthetic infrastructure tests; no renderer or artistic acceptance is exercised."""
import contextlib
import copy
import io
import json
from pathlib import Path
import struct
import tempfile
import unittest
import zlib

import visual_review as vr


def image():
    def chunk(kind, data):
        return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 2, 1, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(b"\x00\xff\x00\x00\x00\xff\x00")) + chunk(b"IEND", b""))


def fixture():
    return {
        "schema_version": 1, "id": "synthetic-base", "baseline_id": None,
        "phase": "R1", "work_type": "hybrid",
        "source": {"commit": "a" * 40, "clean": True, "run_id": "synthetic-a", "captured_at": "2026-10-01T17:00:00Z"},
        "capture": {"engine": "fixture-only", "renderer": "synthetic", "viewport": [2, 1],
                    "recipe": "fixture-v1", "random_seed": 0, "time_policy": "synthetic frozen frame"},
        "properties": {"distance": 100, "silhouette": "synthetic-only", "crown": [1, 2, 3]},
        "scope": {"request": "Synthetic fixture, not a real user approval", "modify": [], "forbid": ["topology"]},
        "views": [{"id": "coast", "image": "view.png", "camera": {
            "transform": [1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.8, 0], "fov": 70, "near": 0.1, "far": 1000},
            "state": {"tick": 60}}],
        "technical": {"status": "cheap_pass", "evidence": "synthetic fixture only"},
        "visual": {"status": "accepted", "reviewer": "user", "decision_ref": "synthetic test only"}}


class VisualReviewTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / "view.png").write_bytes(image())
        self.base = fixture()
        self.candidate = copy.deepcopy(self.base)
        self.candidate.update(id="synthetic-candidate", baseline_id=self.base["id"])
        self.candidate["source"]["run_id"] = "synthetic-b"
        self.candidate["scope"]["modify"] = ["distance"]
        self.candidate["properties"]["distance"] = 105
        self.candidate["visual"] = {"status": "unreviewed", "reviewer": None, "decision_ref": None}

    def save(self, value, name="record.json"):
        path = self.root / name
        path.write_text(json.dumps(value), encoding="utf-8")
        return path

    def test_valid_record(self):
        self.assertEqual(vr.load(self.save(self.base)), self.base)

    def test_allowed_change(self):
        self.assertEqual(vr.compare(self.base, self.candidate), ["distance"])

    def test_reference_only_does_not_promote(self):
        self.base["visual"] = dict(self.candidate["visual"])
        with self.assertRaises(vr.ReviewError): vr.compare(self.base, self.candidate)
        self.assertEqual(vr.compare(self.base, self.candidate, True), ["distance"])
        self.assertEqual(self.base["visual"]["status"], "unreviewed")

    def test_reference_only_does_not_bypass_scope(self):
        self.candidate["properties"]["crown"] = [9, 9, 9]
        with self.assertRaises(vr.ReviewError): vr.compare(self.base, self.candidate, True)

    def test_duplicate_json(self):
        path = self.root / "bad.json"
        path.write_text('{"id":"a","id":"b"}')
        with self.assertRaises(vr.ReviewError): vr.load(path)

    def test_png_corruption(self):
        (self.root / "view.png").write_bytes(image()[:-6])
        with self.assertRaises(vr.ReviewError): vr.load(self.save(self.base))

    def test_missing_image(self):
        (self.root / "view.png").unlink()
        with self.assertRaises(vr.ReviewError): vr.load(self.save(self.base))

    def test_png_crc(self):
        data = bytearray(image()); data[29] ^= 1
        (self.root / "view.png").write_bytes(data)
        with self.assertRaises(vr.ReviewError): vr.load(self.save(self.base))

    def test_symlink_escape(self):
        with tempfile.TemporaryDirectory() as other:
            outside = Path(other) / "outside.png"; outside.write_bytes(image())
            link = self.root / "link.png"
            try: link.symlink_to(outside)
            except OSError as error: self.skipTest(str(error))
            self.base["views"][0]["image"] = "link.png"
            with self.assertRaises(vr.ReviewError): vr.load(self.save(self.base))

    def test_packet_is_embedded_escaped_and_nonmutating(self):
        self.candidate["scope"]["request"] = "<script>alert(1)</script>"
        paths = [self.save(self.base, "base.json"), self.save(self.candidate, "candidate.json")]
        before = [p.read_bytes() for p in paths]
        out = self.root / "review.html"
        vr.packet(paths, [vr.load(p) for p in paths], out)
        content = out.read_text()
        self.assertIn("data:image/png;base64,", content)
        self.assertIn("&lt;script&gt;", content)
        self.assertNotIn("<script>", content)
        self.assertIn("unreviewed", content)
        self.assertLess(content.index("<img"), content.index("<details>"))
        self.assertEqual(before, [p.read_bytes() for p in paths])
        with self.assertRaises(FileExistsError): vr.packet(paths, [self.base, self.candidate], out)

    def test_cli_preview_compare_check_and_errors(self):
        paths = [self.save(self.base, "base.json"), self.save(self.candidate, "candidate.json")]
        calls = [(["check", str(paths[0])], 0),
                 (["preview", str(paths[1]), "--out", str(self.root / "proposal.html")], 0),
                 (["compare", *map(str, paths), "--out", str(self.root / "pair.html")], 0),
                 (["compare", str(paths[1])], 2),
                 (["check", str(paths[0]), "--out", "wrong.html"], 2),
                 (["preview", str(paths[0]), "--reference-only"], 2)]
        with contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            for args, expected in calls:
                with self.subTest(args=args): self.assertEqual(vr.main(args), expected)


def negative_record(name, mutate):
    def test(self):
        mutate(self.base)
        with self.assertRaises((vr.ReviewError, ValueError)): vr.load(self.save(self.base))
    setattr(VisualReviewTests, "test_record_rejects_" + name, test)


def negative_pair(name, mutate):
    def test(self):
        mutate(self.candidate)
        with self.assertRaises(vr.ReviewError): vr.compare(self.base, self.candidate)
    setattr(VisualReviewTests, "test_comparison_rejects_" + name, test)


for name, mutate in {
    "dirty_source": lambda r: r["source"].update(clean=False),
    "missing_decision": lambda r: r["visual"].update(decision_ref=None),
    "agent_acceptance": lambda r: r["visual"].update(reviewer="agent"),
    "no_safety_checks": lambda r: r["technical"].update(status="not_run"),
    "unknown_field": lambda r: r.update(approved=True),
    "bad_version": lambda r: r.update(schema_version=True),
    "nan": lambda r: r["properties"].update(distance=float("nan")),
    "unknown_control": lambda r: r["scope"].update(modify=["invented"]),
    "duplicate_views": lambda r: r["views"].append(copy.deepcopy(r["views"][0])),
    "wrong_resolution": lambda r: r["capture"].update(viewport=[480, 270]),
    "path_traversal": lambda r: r["views"][0].update(image="../view.png"),
    "windows_absolute_path": lambda r: r["views"][0].update(image="C:/view.png"),
    "bad_camera": lambda r: r["views"][0]["camera"].update(transform=[0]),
    "naive_timestamp": lambda r: r["source"].update(captured_at="2026-10-01T17:00:00"),
}.items(): negative_record(name, mutate)

for name, mutate in {
    "shape_change": lambda r: r["properties"].update(silhouette="twig"),
    "crown_change": lambda r: r["properties"].update(crown=[0.2, 2, 3]),
    "new_control": lambda r: r["properties"].update(new=1),
    "wrong_parent": lambda r: r.update(baseline_id="other"),
    "reused_run": lambda r: r["source"].update(run_id="synthetic-a"),
    "reframing": lambda r: r["views"][0]["camera"].update(fov=100),
    "state_change": lambda r: r["views"][0].update(state={"tick": 100}),
    "view_omission": lambda r: r.update(views=[]),
    "renderer_change": lambda r: r["capture"].update(renderer="other"),
    "removed_prohibition": lambda r: r["scope"].update(forbid=[]),
    "phase_change": lambda r: r.update(phase="R2"),
}.items(): negative_pair(name, mutate)


if __name__ == "__main__":
    unittest.main()
