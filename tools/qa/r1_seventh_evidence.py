"""Prepare the locked sixth-pass cameras and assemble native seventh-pass evidence."""
import argparse
import hashlib
import json
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "artifacts/qa/r1-seventh"
BASELINE = "94af7e8e3b499b414bb8db82c617b4536ec7fa9c"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def prepare(history_root):
    history = OUT / "history"
    history.mkdir(parents=True, exist_ok=True)
    source = subprocess.check_output(
        ["git", "show", f"{BASELINE}:src/world/lighthouse_system.gd"], cwd=ROOT
    ).decode()
    (history / "baseline_lighthouse.gd").write_text(
        source.replace("class_name ShoreLighthouse\n", ""), encoding="utf-8"
    )
    old = Path(history_root) / "artifacts/qa/r1-sixth/final-review"
    old_manifest = json.loads((old / "manifest.json").read_text())
    views = []
    for row in old_manifest["frames"]:
        if row["variant"] != "candidate":
            continue
        numbers = [float(n) for n in re.findall(r"-?\d+(?:\.\d+)?", row["eye"])]
        player = [float(n) for n in re.findall(r"-?\d+(?:\.\d+)?", row["player"])]
        views.append({"name": row["view"], "camera": numbers, "player": player,
                      "fov": row["fov"], "near": row["near"],
                      "influence": row["influence"], "ritual_age": row["ritual_age"]})
        shutil.copy2(old / Path(row["file"]).name, history / Path(row["file"]).name)
    shutil.copy2(old / "manifest.json", history / "sixth-manifest.json")
    # Extend the documented coast recipe to the road before acquisition.
    early = dict(views[1])
    early.update(name="01b-early-before-acquisition", road_z=70.0,
                 influence=0.2019141912460327, ritual_age=-1.0)
    # Influence is calculated from the production progression function at capture.
    views.insert(2, early)
    (OUT / "views.json").write_text(json.dumps(views, indent=2))
    print("Prepared baseline owner and seven fixed views.")


def source_record():
    paths = ["src/world/lighthouse_system.gd",
             "tests/unit/test_lighthouse_rest_awareness.gd",
             "tests/integration/lighthouse_rest_evidence.gd",
             "tools/qa/r1_seventh_evidence.py", "project.godot"]
    record = {"baseline": BASELINE, "head": git("rev-parse", "HEAD"),
              "branch": git("branch", "--show-current"),
              "source_sha256": {p: sha(ROOT / p) for p in paths},
              "baseline_loaded_sha256": sha(OUT / "history/baseline_lighthouse.gd")}
    (OUT / "source.json").write_text(json.dumps(record, indent=2))


def assemble(run):
    from PIL import Image, ImageDraw
    folder = OUT / run
    data = json.loads((folder / "manifest.json").read_text())
    rows = data["frames"]
    views = list(dict.fromkeys(r["view"] for r in rows if r["kind"] == "still"))
    sheet = Image.new("RGB", (960, len(views) * 294), "#11151a")
    for y, view in enumerate(views):
        for x, variant in enumerate(["before", "after"]):
            row = next(r for r in rows if r["kind"] == "still" and r["view"] == view and r["variant"] == variant)
            frame = Image.open(folder / row["file"]).convert("RGB")
            assert frame.size == (480, 270)
            assert max(v[1] - v[0] for v in frame.getextrema()) > 20
            sheet.paste(frame, (x * 480, y * 294 + 24))
            ImageDraw.Draw(sheet).text((x * 480 + 7, y * 294 + 6),
                f"{variant.upper()} / {view}", fill="white")
    sheet.save(folder / "comparison.png")
    frames = []
    for index in range(121):
        frame = Image.new("RGB", (960, 294), "#11151a")
        for x, variant in enumerate(["before", "after"]):
            frame.paste(Image.open(folder / f"motion/{variant}-{index:03d}.png"), (x * 480, 24))
            row = next(r for r in rows if r["kind"] == "motion" and r["frame"] == index and r["variant"] == variant)
            ImageDraw.Draw(frame).text((x * 480 + 7, 6),
                f"{variant.upper()} / t={index/15:.2f}s / acquisition={row['acquisition']:.3f}", fill="white")
        frames.append(frame)
    frames[0].save(folder / "awakening.gif", save_all=True, append_images=frames[1:],
                   duration=[70 if i % 3 else 60 for i in range(121)], loop=0)
    filmstrip = Image.new("RGB", (960, 8 * 294), "#11151a")
    for y, i in enumerate([0, 24, 40, 56, 72, 88, 104, 120]):
        filmstrip.paste(frames[i], (0, y * 294))
    filmstrip.save(folder / "motion-contact-sheet.png")
    repeats = {}
    for variant in ["before", "after"]:
        a = Image.open(folder / f"{variant}-03-rim.png").convert("RGB")
        b = Image.open(folder / f"{variant}-repeat-rim.png").convert("RGB")
        repeats[variant] = sum(x != y for x, y in zip(a.getdata(), b.getdata()))
    manifest = {"repeat_rim_changed_pixels": repeats,
                "files": {str(p.relative_to(folder)): sha(p) for p in folder.rglob("*") if p.is_file() and p.name != "hashes.json"}}
    (folder / "hashes.json").write_text(json.dumps(manifest, indent=2))
    print(json.dumps({"views": len(views), "motion_frames": len(frames), "repeats": repeats}))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(__doc__)
    parser.add_argument("action", choices=["prepare", "record", "assemble"])
    parser.add_argument("--history-root")
    parser.add_argument("--run", default="candidate01")
    args = parser.parse_args()
    if args.action == "prepare":
        prepare(args.history_root)
    elif args.action == "record":
        source_record()
    else:
        assemble(args.run)
