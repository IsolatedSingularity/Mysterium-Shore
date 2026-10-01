"""Assemble the selected R1 fifth-pass review set or seal its local provenance."""
from pathlib import Path
import argparse
import hashlib
import json
import math
import re
import subprocess
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "artifacts/qa/r1-fifth"
BASE = "789109fdbabe2d4c699353c8ca7df48388a2d73e"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def assemble():
    from PIL import Image, ImageDraw, ImageFilter
    import numpy as np

    states = json.loads((OUT / "c-final/manifest.json").read_text())["frames"]
    sheet = Image.new("RGB", (960, 1176))
    for i, state in enumerate(states):
        x, y = (i % 2)*480, (i // 2)*294
        sheet.paste(Image.open(OUT / "c-final" / state["file"]), (x, y+24))
        ImageDraw.Draw(sheet).text((x+5, y+5), state["file"], fill="white")
    sheet.save(OUT / "human-states.png")
    for sequence, delay in [("acquisition", 67), ("ritual", 400)]:
        frames = []
        for path in sorted((OUT / "motion" / (sequence+"-playable")).glob("*.png")):
            frame = Image.new("RGB", (960, 294))
            frame.paste(Image.open(path), (0, 24))
            frame.paste(Image.open(OUT / "motion" / (sequence+"-oblique") / path.name), (480, 24))
            ImageDraw.Draw(frame).text((5, 5), sequence+": playable / diagnostic", fill="white")
            frames.append(frame)
        frames[0].save(OUT / (sequence+".gif"), save_all=True, append_images=frames[1:], duration=delay, loop=0)
    temporal = {}
    for mode in ["isolated-live", "time-frozen", "near-10", "subpixel-motion", "subpixel-near-10"]:
        frames = [np.asarray(Image.open(p).convert("RGB"), dtype=np.int16)
                  for p in sorted((OUT / ("fifth-"+mode)).glob("*.png"))]
        deltas = np.abs(np.diff(np.stack(frames), axis=0))
        temporal[mode] = {"frames": len(frames), "max_rgb8_step": int(deltas.max()),
                          "max_changed_pixels": int(np.any(deltas > 0, axis=3).sum(axis=(1, 2)).max())}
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
    (OUT / "temporal-metrics.json").write_text(json.dumps(temporal, indent=2)+"\n")
    ritual = json.loads((OUT / "motion/ritual-manifest.json").read_text())["frames"]
    def numbers(value):
        return [float(x) for x in re.findall(r"-?\d+(?:\.\d+)?", value)]
    distances = [math.dist(numbers(r["eye"])[-3:], numbers(r["optical"])) for r in ritual]
    motion = {"start_render_distance_m": distances[0], "end_render_distance_m": distances[-1],
              "largest_distance_step_m_per_0_4s": max(abs(b-a) for a, b in zip(distances, distances[1:])),
              "max_gross_residual_degrees": max(r["gaze"]["gross_residual_degrees"] for r in ritual),
              "max_gimbal_correction_degrees": max(r["gaze"]["gimbal_correction_degrees"] for r in ritual),
              "min_full_watch_beam_dot": min(r["gaze"]["beam_dot"] for r in ritual)}
    (OUT / "motion-metrics.json").write_text(json.dumps(motion, indent=2)+"\n")
    print(json.dumps({"temporal": temporal, "motion": motion}, indent=2))


def seal():
    files = [ROOT / p for p in git("ls-files", "src", "shaders", "tests", "tools/qa", "docs", "MASTER_CONTEXT.md", "project.godot").splitlines()]
    files += [p for p in OUT.rglob("*") if p.is_file() and p.name != "evidence-manifest.json"]
    manifest = {"created_utc": datetime.now(timezone.utc).isoformat(), "baseline": BASE,
                "source_commit": git("rev-parse", "HEAD"), "tracked_status": git("status", "--short", "--untracked-files=no"),
                "candidate": "950 km / apparent 4.8; c-final is the selected eight-state set",
                "human_approved": False,
                "files": {str(p.relative_to(ROOT)).replace("\\", "/"): hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(files)}}
    (OUT / "evidence-manifest.json").write_text(json.dumps(manifest, indent=2)+"\n")
    print(f"Sealed {len(files)} files at {manifest['source_commit']}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["assemble", "seal"])
    globals()[parser.parse_args().action]()
