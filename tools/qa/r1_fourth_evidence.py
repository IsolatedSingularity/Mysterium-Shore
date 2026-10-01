"""Prepare historical controls, assemble R1 review media, and seal fresh evidence.

Run from the repository root. Pillow/numpy are QA-only and available in the
Codex bundled Python. No runtime assets or production dependencies are added.
"""
import argparse
import hashlib
import json
import math
import re
from datetime import datetime, timezone
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "artifacts/qa/r1-fourth"
BASE = "4728c775e1ac1d0bee3130d9a2ec70663bcde229"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def prepare():
    target = OUT / "history"
    target.mkdir(parents=True, exist_ok=True)
    for source, name in [
        ("src/world/lighthouse_system.gd", "historical_lighthouse.gd"),
        ("shaders/environment/lighthouse_monolith.gdshader", "historical_monolith.gdshader"),
    ]:
        code = git("show", f"{BASE}:{source}") + "\n"
        if name.endswith(".gd"):
            code = code.replace("class_name ShoreLighthouse\n", "")
            code = code.replace("res://shaders/environment/lighthouse_monolith.gdshader",
                                "res://artifacts/qa/r1-fourth/history/historical_monolith.gdshader")
            code = code.replace("ShoreResourceCatalog.get_resource(MONOLITH_SHADER_PATH)",
                                "load(MONOLITH_SHADER_PATH)")
        (target / name).write_text(code, encoding="utf-8")


def assemble():
    from PIL import Image, ImageDraw, ImageFilter
    import numpy as np

    comparisons = json.loads((OUT / "comparison/selected/manifest.json").read_text())
    for view in {row["view"] for row in comparisons}:
        assert len({(row["camera"], row["fov"]) for row in comparisons if row["view"] == view}) == 1, view

    def sheet(name, folder, rows, columns, filename):
        result = Image.new("RGB", (480 * len(columns), 294 * len(rows)))
        draw = ImageDraw.Draw(result)
        for y, row in enumerate(rows):
            for x, col in enumerate(columns):
                label = filename(row, col)
                result.paste(Image.open(OUT / folder / (label + ".png")), (480*x, 294*y+24))
                draw.text((480*x+6, 294*y+5), label, fill="white")
        result.save(OUT / name)

    sheet("human-framing.png", "comparison/selected",
          ["spawn", "horizon", "acquisition", "watch", "descent", "chasm", "finale"],
          ["E8-history", "E16-history", "E14-D105"], lambda row, col: f"{col}-{row}")
    sheet("intermediate-bracket.png", "comparison/selected",
          ["spawn", "horizon", "watch", "finale"],
          ["E11-D105", "E12-D105", "E13-D105", "E14-D105"], lambda row, col: f"{col}-{row}")
    sheet("proportions.png", "presentation", ["rest", "watch", "finale"],
          ["whole", "joint", "neck-crown"], lambda row, col: f"candidate-{row}-{col}")
    sheet("proportion-controls.png", "presentation", ["rest", "watch", "finale"],
          ["candidate", "prior-dimensions", "wide-crown-only"], lambda row, col: f"{col}-{row}-neck-crown")

    for sequence, delay in [("acquisition", 33), ("ritual", 300)]:
        playable = sorted((OUT / "presentation" / (sequence+"-playable")).glob("*.png"))
        frames = []
        for path in playable:
            frame = Image.new("RGB", (960, 294))
            frame.paste(Image.open(path), (0, 24))
            frame.paste(Image.open(OUT / "presentation" / (sequence+"-oblique") / path.name), (480, 24))
            ImageDraw.Draw(frame).text((8, 6), sequence+": playable / diagnostic; "+path.stem, fill="white")
            frames.append(frame)
        frames[0].save(OUT / (sequence+".gif"), save_all=True, append_images=frames[1:], duration=delay, loop=0)

    temporal = {}
    for mode in ["isolated-live", "time-frozen", "near-10", "subpixel-motion", "subpixel-near-10"]:
        paths = sorted((OUT / ("fourth-"+mode)).glob("*.png"))
        frames = [np.asarray(Image.open(p).convert("RGB"), dtype=np.int16) for p in paths]
        deltas = np.abs(np.diff(np.stack(frames), axis=0))
        temporal[mode] = {"frames": len(paths), "max_rgb8_step": int(deltas.max()),
                          "mean_absolute_step": float(deltas.mean()),
                          "max_changed_pixels": int(np.any(deltas > 0, axis=3).sum(axis=(1, 2)).max())}
    # Same camera trajectories; compare depth precision and hidden socket controls.
    for joint in range(2):
        normal = sorted((OUT / "ring-final" / f"original-joint{joint}").glob("*.png"))
        for control in ["near10", "sockets-hidden"]:
            changed, interior = [], []
            for path in normal:
                a = np.asarray(Image.open(path).convert("RGB"))
                b = np.asarray(Image.open(OUT / "ring-final" / f"{control}-joint{joint}" / path.name).convert("RGB"))
                # Erode the non-background silhouette by five pixels. Retain
                # both full-frame and interior counts; do not hide edge changes.
                background = a[0, 0]
                mask = np.any(a != background, axis=2) & np.any(b != background, axis=2)
                mask = np.asarray(Image.fromarray((mask*255).astype("uint8")).filter(ImageFilter.MinFilter(11))) > 0
                diff = np.any(a != b, axis=2)
                changed.append(int(diff.sum()))
                interior.append(int((diff & mask).sum()))
            temporal[f"joint{joint}-{control}"] = {"max_changed_pixels": max(changed), "max_interior_changed_pixels": max(interior)}
    (OUT / "temporal-metrics.json").write_text(json.dumps(temporal, indent=2)+"\n")
    acquisition = json.loads((OUT / "presentation/manifest.json").read_text())["frames"]
    ritual = json.loads((OUT / "presentation/ritual-manifest.json").read_text())["frames"]

    def numbers(value):
        return [float(x) for x in re.findall(r"-?\d+\.\d+", value)]

    def angle(first, second):
        a, b = numbers(first)[3:6], numbers(second)[3:6]
        dot = sum(x*y for x, y in zip(a, b)) / math.sqrt(sum(x*x for x in a)*sum(x*x for x in b))
        return math.degrees(math.acos(max(-1, min(1, dot))))

    motion = {"acquisition_max_tilt_deg_per_frame": max(abs(b["head_tilt"]-a["head_tilt"]) for a, b in zip(acquisition, acquisition[1:])),
              "ritual_max_head_tangent_deg_per_0_3s": max(angle(a["head"], b["head"]) for a, b in zip(ritual, ritual[1:])),
              "ritual_start_pressure": ritual[0]["pressure"], "ritual_end_pressure": ritual[-1]["pressure"],
              "fixed_camera_comparison": "all eight camera/FOV pairs identical across ten candidates"}
    for label, frame in [("start", ritual[0]), ("end", ritual[-1])]:
        motion[f"ritual_{label}_optical_distance_render_metres"] = math.dist(numbers(frame["eye"])[-3:], numbers(frame["optical"]))
    (OUT / "motion-metrics.json").write_text(json.dumps(motion, indent=2)+"\n")
    print(json.dumps(temporal, indent=2))


def seal():
    sources = git("ls-files", "src", "shaders", "tests", "tools/qa", "docs", "project.godot").splitlines()
    files = [ROOT / f for f in sources] + [p for p in OUT.rglob("*") if p.is_file() and p.name != "evidence-manifest.json"]
    manifest = {"created_utc": datetime.now(timezone.utc).isoformat(), "baseline": BASE,
                "source_commit": git("rev-parse", "HEAD"), "tracked_status": git("status", "--short", "--untracked-files=no"),
                "candidate": "E14-D105; see lighthouse_system.gd and comparison/selected/manifest.json",
                "human_approved": False,
                "files": {str(p.relative_to(ROOT)).replace("\\", "/"): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(files)}}
    (OUT / "evidence-manifest.json").write_text(json.dumps(manifest, indent=2)+"\n")
    print(f"Sealed {len(files)} files at {manifest['source_commit']}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["prepare", "assemble", "seal"])
    globals()[parser.parse_args().action]()
