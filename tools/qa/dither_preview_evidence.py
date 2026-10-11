"""Validate frozen before/after frames and assemble native-scale and pixel crops."""
import json
import argparse
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser()
parser.add_argument("--run", default="candidate02")
args = parser.parse_args()
OUT = ROOT / "artifacts/qa/r1-dither" / args.run
data = json.loads((OUT / "manifest.json").read_text(encoding="utf-8"))
assert data["matched_state"] and data["viewport"] == [480, 270]
views = list(dict.fromkeys(row["view"] for row in data["frames"]))
assert len(views) == 4
sheet = Image.new("RGB", (960, 4 * 294), "#11151a")
close = Image.new("RGB", (960, 4 * 344), "#11151a")
checks = {}
for y, view in enumerate(views):
    rows = [row for row in data["frames"] if row["view"] == view]
    assert len(rows) == 4 and all(row["state"] == rows[0]["state"] for row in rows)
    images = {row["variant"]: Image.open(OUT / row["file"]).convert("RGB") for row in rows}
    assert all(img.size == (480, 270) for img in images.values())
    for variant in ["before", "after"]:
        assert ImageChops.difference(images[variant], images[variant + "-repeat"]).getbbox() is None, (view, variant)
    difference = ImageChops.difference(images["before"], images["after"])
    pixels = list(difference.getdata())
    changed = sum(pixel != (0, 0, 0) for pixel in pixels)
    assert 0 < changed < 480 * 270
    mean_delta = [sum(b[c] - a[c] for a, b in zip(images["before"].getdata(), images["after"].getdata())) / (480 * 270) for c in range(3)]
    crop = (180, 90, 300, 170)
    checks[view] = {"matched_state": True, "both_repeats_identical": True, "changed_pixels": changed,
                    "changed_percent": changed / (480 * 270) * 100, "mean_rgb_delta_8bit": mean_delta,
                    "maximum_channel_delta_8bit": max(max(pixel) for pixel in pixels), "crop": crop}
    for x, variant in enumerate(["before", "after"]):
        label = f'{view} / {variant} / {"0.42" if x == 0 else "0.46"}'
        sheet.paste(images[variant], (480 * x, 294 * y + 24))
        ImageDraw.Draw(sheet).text((480 * x + 8, 294 * y + 6), label, fill="white")
        detail = images[variant].crop(crop).resize((480, 320), Image.Resampling.NEAREST)
        close.paste(detail, (480 * x, 344 * y + 24))
        ImageDraw.Draw(close).text((480 * x + 8, 344 * y + 6), label + " / 4x crop", fill="white")
sheet.save(OUT / "comparison.png")
close.save(OUT / "detail.png")
(OUT / "comparison-checks.json").write_text(json.dumps(checks, indent=2) + "\n", encoding="utf-8")
print(json.dumps(checks, indent=2))
