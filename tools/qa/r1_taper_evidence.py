"""Prepare and assemble the bounded lower-taper comparison. No runtime synthesis."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "artifacts/qa/r1-taper"
BASELINE = "3a32d5d4a1dfa67833359b7745f6a6664ac335ec"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def prepare():
    (OUT / "history").mkdir(parents=True, exist_ok=True)
    owner = git("show", f"{BASELINE}:src/world/lighthouse_system.gd")
    (OUT / "history/baseline_lighthouse.gd").write_text(
        owner.replace("class_name ShoreLighthouse", ""), encoding="utf-8")
    views = json.loads((ROOT / "tests/fixtures/lighthouse_taper_views.json").read_text())
    (OUT / "views.json").write_text(json.dumps(views, indent=2))
    record()


def record():
    paths = ["src/world/lighthouse_system.gd", "tests/unit/test_lighthouse_taper.gd", "tests/unit/test_lighthouse_heavy_taper.gd",
             "tests/integration/lighthouse_taper_evidence.gd",
             "tools/qa/r1_taper_evidence.py", "project.godot"]
    hashes = {p: hashlib.sha256((ROOT / p).read_bytes()).hexdigest() for p in paths}
    source = {"baseline": BASELINE, "head": git("rev-parse", "HEAD"),
              "branch": git("branch", "--show-current"), "source_sha256": hashes,
              "baseline_loaded_sha256": hashlib.sha256((OUT / "history/baseline_lighthouse.gd").read_bytes()).hexdigest()}
    (OUT / "source.json").write_text(json.dumps(source, indent=2))


def assemble(run):
    from PIL import Image, ImageChops, ImageDraw
    folder = OUT / run
    data = json.loads((folder / "manifest.json").read_text())
    rows = data["frames"]
    views = list(dict.fromkeys(r["view"] for r in rows if r["kind"] == "still"))
    sheet = Image.new("RGB", (960, len(views) * 294), "#11151a")
    checks = {}
    for y, name in enumerate(views):
        pair = [next(r for r in rows if r["view"] == name and r["variant"] == v) for v in ["before", "after"]]
        for key in ["camera", "fov", "near", "far", "influence", "acquisition", "pressure", "ritual_age", "flood_rise", "spine_angles", "head", "optical", "landmark_position", "apparent_scale", "render_scale"]:
            assert pair[0][key] == pair[1][key], (name, key)
        images = [Image.open(folder / r["file"]).convert("RGB") for r in pair]
        for x, img in enumerate(images):
            assert img.size == (480, 270)
            sheet.paste(img, (480*x, y*294+24))
            ImageDraw.Draw(sheet).text((480*x+8, y*294+6), f'{(["BEFORE", "HEAVY TAPER"] if BASELINE.startswith("a8f221f") else ["PREVIOUS CANDIDATE", "JOIN REPAIR"] if BASELINE.startswith("d833086") else ["REVIEWED", "TAPER CANDIDATE"])[x]} / {name}', fill="white")
        diff = ImageChops.difference(*images)
        checks[name] = {"changed_pixels": sum(p != (0,0,0) for p in diff.getdata()), "difference_bbox": diff.getbbox(), "matched_state": True}
    sheet.save(folder / "comparison.png")
    detail = Image.new("RGB", (960, 2*324), "#11151a")
    for y, name in enumerate(["02-coast-junction", "03-road90-acquiring"]):
        for x, variant in enumerate(["before", "after"]):
            # Identical crop and exact nearest-neighbor enlargement, no retouching.
            crop = Image.open(folder / f"{variant}-{name}.png").crop((120,80,360,230))
            detail.paste(crop.resize((480,300),Image.Resampling.NEAREST),(x*480,y*324+24))
            ImageDraw.Draw(detail).text((x*480+8,y*324+6),f'{variant.upper()} / {name} / 2x pixel crop',fill="white")
    detail.save(folder / "junction-detail.png")
    for variant in ["before", "after"]:
        a = Image.open(folder / f"{variant}-02-coast-junction.png")
        b = Image.open(folder / f"{variant}-repeat-rest.png")
        assert ImageChops.difference(a,b).getbbox() is None
    checks["repeated_rest_identical"] = True
    if (OUT / "probe01/manifest.json").exists():
        probe = OUT / "probe01"
        checks["baseline_socket_ablation_identical"] = ImageChops.difference(
            Image.open(probe / "before-02-coast-junction.png"),
            Image.open(probe / "before-sockets-hidden-rest.png")).getbbox() is None
        checks["baseline_probe_repeat_identical"] = ImageChops.difference(
            Image.open(probe / "before-02-coast-junction.png"),
            Image.open(folder / "before-02-coast-junction.png")).getbbox() is None
    (folder / "comparison-checks.json").write_text(json.dumps(checks, indent=2))
    print(json.dumps(checks, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["prepare", "record", "assemble"])
    parser.add_argument("--run", default="candidate01")
    parser.add_argument("--revision", action="store_true", help="Compare the join repair against d833086")
    parser.add_argument("--silhouette", action="store_true", help="Compare the heavy taper against a8f221f")
    args = parser.parse_args()
    if args.revision:
        OUT = ROOT / "artifacts/qa/r1-taper-revision"
        BASELINE = "d83308634baf62a60cda12440587628131e381e9"
    if args.silhouette:
        OUT = ROOT / "artifacts/qa/r1-heavy-taper"
        BASELINE = "a8f221f0f6637284aa1985c40c12531452da5275"
    if args.action == "prepare": prepare()
    elif args.action == "record": record()
    else: assemble(args.run)
