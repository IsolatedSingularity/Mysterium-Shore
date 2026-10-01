"""Assemble six playable recovery pairs and seal their local provenance."""
import argparse
import hashlib
import json
import math
import re
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "artifacts/qa/r1-sixth"
REFERENCE = "4728c775e1ac1d0bee3130d9a2ec70663bcde229"


def prepare():
    target = OUT / "history"
    target.mkdir(parents=True, exist_ok=True)
    for source, name in [
        ("src/world/lighthouse_system.gd", "historical_lighthouse.gd"),
        ("shaders/environment/lighthouse_monolith.gdshader", "historical_monolith.gdshader"),
    ]:
        code = subprocess.check_output(["git", "show", f"{REFERENCE}:{source}"], cwd=ROOT, text=True)
        if name.endswith(".gd"):
            code = code.replace("class_name ShoreLighthouse\n", "")
            code = code.replace("res://shaders/environment/lighthouse_monolith.gdshader",
                                "res://artifacts/qa/r1-sixth/history/historical_monolith.gdshader")
            code = code.replace("ShoreResourceCatalog.get_resource(MONOLITH_SHADER_PATH)", "load(MONOLITH_SHADER_PATH)")
        (target / name).write_text(code, encoding="utf-8")


def assemble(stage):
    from PIL import Image, ImageDraw
    data = json.loads((OUT / stage / "manifest.json").read_text())
    sheet = Image.new("RGB", (960, len(data["frames"]) // 2 * 294))
    draw = ImageDraw.Draw(sheet)
    for i, row in enumerate(data["frames"]):
        x, y = (i % 2) * 480, (i // 2) * 294
        sheet.paste(Image.open(OUT / row["file"]), (x, y + 24))
        draw.text((x + 8, y + 6), row["variant"] + " / " + row["view"], fill="white")
    sheet.save(OUT / stage / "review.png")
    key = Image.new("RGB", (960, 3 * 294))
    for i, view in enumerate(["02-approach", "04-deep", "05-finale"]):
        rows = [r for r in data["frames"] if r["view"] == view]
        for x, row in enumerate(rows):
            key.paste(Image.open(OUT / row["file"]), (480*x, 294*i+24))
            ImageDraw.Draw(key).text((480*x+8, 294*i+6), row["variant"] + " / " + view, fill="white")
    key.save(OUT / stage / "key-review.png")


def motion():
    from PIL import Image, ImageDraw, ImageFilter
    import numpy as np
    for sequence, delay in [("acquisition", 67), ("ritual", 400)]:
        frames = []
        for path in sorted((OUT / "motion" / (sequence + "-playable")).glob("*.png")):
            frame = Image.new("RGB", (480, 294))
            frame.paste(Image.open(path), (0, 24))
            ImageDraw.Draw(frame).text((6, 5), sequence + " / playable / " + path.stem, fill="white")
            frames.append(frame)
        frames[0].save(OUT / (sequence + ".gif"), save_all=True, append_images=frames[1:], duration=delay, loop=0)
    rows = json.loads((OUT / "motion/ritual-manifest.json").read_text())["frames"]
    def numbers(value):
        return [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", value)]
    distances = [math.dist(numbers(row["eye"])[-3:], numbers(row["optical"])) for row in rows]
    metrics = {"start_render_distance_m": distances[0], "end_render_distance_m": distances[-1],
               "largest_distance_step_m_per_0_4s": max(abs(b-a) for a, b in zip(distances, distances[1:])),
               "max_gimbal_degrees": max(r["gaze"]["gimbal_correction_degrees"] for r in rows),
               "min_beam_dot": min(r["gaze"]["beam_dot"] for r in rows)}
    (OUT / "motion-metrics.json").write_text(json.dumps(metrics, indent=2))
    temporal = {}
    for joint in range(2):
        for control in ["near10", "sockets-hidden"]:
            changed, interior = [], []
            for path in sorted((OUT / "ring-final" / f"original-joint{joint}").glob("*.png")):
                a = np.asarray(Image.open(path).convert("RGB"))
                b = np.asarray(Image.open(OUT / "ring-final" / f"{control}-joint{joint}" / path.name).convert("RGB"))
                mask = np.any(a != a[0, 0], axis=2) & np.any(b != b[0, 0], axis=2)
                mask = np.asarray(Image.fromarray((mask*255).astype("uint8")).filter(ImageFilter.MinFilter(11))) > 0
                diff = np.any(a != b, axis=2)
                changed.append(int(diff.sum())); interior.append(int((diff & mask).sum()))
            temporal[f"joint{joint}-{control}"] = {"max_changed_pixels": max(changed), "max_interior_changed_pixels": max(interior)}
    (OUT / "joint-metrics.json").write_text(json.dumps(temporal, indent=2))
    print(json.dumps({"motion": metrics, "joint": temporal}, indent=2))


def seal():
    def git(*args):
        return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()
    paths = list(OUT.rglob("*"))
    sources = [ROOT / p for p in git("ls-files", "src", "shaders", "tests", "tools/qa", "docs", "MASTER_CONTEXT.md", "project.godot").splitlines()]
    manifest = {
        "created_utc": datetime.now(timezone.utc).isoformat(),
        "head": git("rev-parse", "HEAD"),
        "starting_head": "8ff2b10497bc56b90a4d3307a9ee37ac0ec36e95",
        "reference": REFERENCE,
        "human_approved": False,
        "status": git("status", "--porcelain"),
        "files": {str(p.relative_to(ROOT)): hashlib.sha256(p.read_bytes()).hexdigest()
                  for p in paths + sources if p.is_file() and p.name != "evidence-manifest.json"},
    }
    (OUT / "evidence-manifest.json").write_text(json.dumps(manifest, indent=2))


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("action", choices=["prepare", "assemble", "motion", "seal"])
    parser.add_argument("--stage", default="final-review")
    args = parser.parse_args()
    if args.action == "assemble":
        assemble(args.stage)
    else:
        globals()[args.action]()
