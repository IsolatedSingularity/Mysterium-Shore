"""Package the recorded R2 candidate without retiming or audio normalization.
Run with bundled Python (Pillow), ffmpeg on PATH, from the project root.
"""
from pathlib import Path
import hashlib
import json
import shutil
import subprocess
import wave
import zipfile
from PIL import Image, ImageDraw, ImageChops

root = Path(__file__).resolve().parents[2]
qa = root / "artifacts/qa/r2-climax"
run = qa / "delivery-route"
stills = qa / "opaque-top-stills"
out = root / "docs/reviews/r2-climax-final"
out.mkdir(parents=True, exist_ok=True)
trace = json.loads((run / "timing.json").read_text())
measurements = json.loads((qa / "delivery-measurements.json").read_text())
onset = measurements["onset_seconds"]
frames = trace["frames"]
ffmpeg = shutil.which("ffmpeg")
assert ffmpeg


def encode(args):
    subprocess.run([ffmpeg, "-hide_banner", "-loglevel", "error", "-nostdin", "-n", *args], check=True)


def frame_at(t):
    return min(frames, key=lambda f: abs(f["elapsed"] - t))


def sheet(name, entries, columns=2):
    result = Image.new("RGB", (480 * columns, 290 * ((len(entries) + columns - 1) // columns)))
    draw = ImageDraw.Draw(result)
    for i, (label, path) in enumerate(entries):
        x, y = (i % columns) * 480, (i // columns) * 290
        result.paste(Image.open(path), (x, y + 20))
        draw.text((x + 6, y + 4), label, fill="white")
    result.save(out / name)


entries = []
for medium in ["ocean", "red"]:
    for depth in [0.5, 3.0, 7.0]:
        label = medium + "-" + str(depth)
        entries += [(label + " baseline shader", stills / (label + "-baseline-shader.png")),
                    (label + " candidate", stills / (label + ".png"))]
sheet("underwater-comparison.png", entries)
entries, control_checks = [], {}
for medium in ["ocean", "red"]:
    a, b = [stills / (medium + "-above-down-" + variant + ".png") for variant in ["baseline", "candidate"]]
    control_checks[medium + "_above_pixel_identical"] = ImageChops.difference(Image.open(a), Image.open(b)).getbbox() is None
    entries += [(medium + " above baseline", a), (medium + " above candidate", b)]
sheet("above-water-controls.png", entries)
entries = []
for seconds in [0, 4, 12.5, 14.5, 18.2, 20.5]:
    frame = frame_at(onset + seconds)
    name = "ritual-%04.1f.png" % seconds
    shutil.copyfile(run / frame["file"], out / name)
    entries.append(("%.1f s after binding" % seconds, out / name))
sheet("ritual-keyframes.png", entries)
pan = [f for f in frames if f["stage"] == "aftermath"]
pan_times = [pan[0]["elapsed"] + t for t in [6, 10, 15]]
approved = root / "docs/visual_baselines/r1-heavy-080-approved-20261011/images/after-04-lighthouse-acquisition.png"
entries = [("Accepted R1 reference (different camera/state)", approved)]
for i, t in enumerate(pan_times):
    frame = frame_at(t)
    name = "aftermath-%d.png" % i
    shutil.copyfile(run / frame["file"], out / name)
    entries.append(("Candidate aftermath pan %d / FOV 69" % i, out / name))
sheet("aftermath-reference.png", entries)

# Demuxer timestamps derive from captured wall time. Audio is the actual Master.
concat = qa / "review-timestamps.ffconcat"
lines = ["ffconcat version 1.0"]
for i, frame in enumerate(frames):
    duration = frames[i + 1]["elapsed"] - frame["elapsed"] if i + 1 < len(frames) else 1 / 15
    lines += ["file '%s'" % (run / frame["file"]).as_posix(), "option framerate 1000", "duration %.6f" % duration]
concat.write_text("\n".join(lines) + "\n", encoding="utf-8")
full = qa / "delivery-full.mp4"
encode(["-itsoffset", str(frames[0]["elapsed"]), "-safe", "0", "-f", "concat", "-i", str(concat),
        "-i", str(run / "Master.wav"), "-vf", "fps=30,scale=960:540:flags=neighbor", "-c:v", "libx264",
        "-crf", "20", "-preset", "fast", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k",
        "-movflags", "+faststart", "-shortest", str(full)])
clips = {"ascent-impact-recovery.mp4": (onset - 1, 23),
         "masonry-breakoff.mp4": (onset + 11.5, 7),
         "aftermath-reveal.mp4": (pan[0]["elapsed"] - 1, pan[-1]["elapsed"] - pan[0]["elapsed"] + 1)}
for name, (start, length) in clips.items():
    encode(["-ss", str(start), "-i", str(full), "-t", str(length), "-c:v", "libx264", "-crf", "20",
            "-preset", "fast", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", str(out / name)])
for path in run.glob("*.wav"):
    if path.stem in ["Ritual", "Ritual-float"]:
        continue
    with wave.open(str(path), "rb") as source:
        source.setpos(int(onset * source.getframerate()))
        pcm = source.readframes(int(22 * source.getframerate()))
        params = source.getparams()
    target = qa / (path.stem + "-excerpt.wav")
    with wave.open(str(target), "wb") as dest:
        dest.setparams(params)
        dest.writeframes(pcm)
    if path.stem == "Master":
        shutil.copyfile(target, out / "Master-review.wav")
    else:
        encode(["-i", str(target), "-c:a", "flac", str(out / (path.stem + "-postfader.flac"))])

# Floating Ritual taps may exceed 0 dB before the production Master limiter.
# Keep the raw float excerpt and provide a labelled -6 dB listening version.
encode(["-ss", str(onset), "-i", str(run / "Ritual-float.wav"), "-t", "22", "-c:a", "pcm_f32le", str(out / "Ritual-postfader-float.wav")])
encode(["-i", str(out / "Ritual-postfader-float.wav"), "-af", "volume=-6dB", "-c:a", "flac", str(out / "Ritual-listen-minus6dB.flac")])
for name in ["delivery-measurements.json", "boundary.json", "gpu-top-final.json", "gpu-underside-final.json"]:
    shutil.copyfile(qa / name, out / name)
(out / "controls.json").write_text(json.dumps(control_checks, indent=2) + "\n")
with zipfile.ZipFile(out / "runtime-traces.zip", "w", zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
    for directory in ["baseline-route", "candidate-route", "final-route", "final-postfader-route", "review-route", "delivery-route", "opaque-top-stills"]:
        for filename in ["manifest.json", "timing.json"]:
            path = qa / directory / filename
            if path.exists():
                archive.write(path, directory + "/" + filename)
    for path in qa.glob("*.log"):
        archive.write(path, "logs/" + path.name)
(out / "media.json").write_text(json.dumps({"video_clock": "wall-clock timestamps, 30 fps presentation; no speed-up",
    "audio": "actual post-limiter Master, AAC in clips; unnormalized 16-bit WAV also supplied",
    "postfader_bus_excerpts": "22 seconds from ritual onset through recovery, unity recording taps",
    "clips": clips, "source_onset_seconds": onset, "source_final_frame_seconds": frames[-1]["elapsed"],
    "master_recorded_seconds": measurements["buses"]["Master"]["seconds"],
    "subjective_listening": "NOT performed by agent; user review required"}, indent=2) + "\n")
print("PACKAGED", out)
