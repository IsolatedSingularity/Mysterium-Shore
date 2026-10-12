"""Measure real-clock climax recordings. No normalization or inferred listening.

Usage: python tools/qa/analyze_climax.py RUN_DIRECTORY OUTPUT_JSON
The final harness records post-fader unity taps; early baseline runs recorded
pre-fader effects and must be labelled as such by their enclosing report.
"""
import array
import json
import math
from pathlib import Path
import sys
import wave
import struct

run, output = map(Path, sys.argv[1:3])
trace = json.loads((run / "timing.json").read_text())
samples = trace["samples"]
ritual = [s for s in samples if s["ritual_age"] >= 0]
onset = ritual[0]["elapsed"] - ritual[0]["ritual_age"]


def db(value):
    return 20 * math.log10(max(1e-9, value))


report = {"audio_driver": trace["audio_driver"], "onset_seconds": onset,
          "subjectively_listened": False, "buses": {}, "timeline": []}
for path in run.glob("*.wav"):
    if path.stem=="Ritual-float":
        continue
    with wave.open(str(path), "rb") as source:
        assert source.getsampwidth() == 2
        rate, channels = source.getframerate(), source.getnchannels()
        frames = source.getnframes()
        pcm = array.array("h", source.readframes(frames))
    rms = []
    for second in range(math.ceil(ritual[-1]["ritual_age"])):
        start = int((onset + second) * rate) * channels
        window = pcm[start:start + rate * channels]
        rms.append(db(math.sqrt(sum((v / 32768) ** 2 for v in window) / max(1, len(window)))))
    peak = max(abs(v) for v in pcm) / 32768
    report["buses"][path.stem] = {"peak_dbfs": db(peak), "seconds": frames / rate,
                                 "rms_per_ritual_second_dbfs": rms,
                                 "full_scale_samples": sum(abs(v) >= 32767 for v in pcm)}
floating = run / "Ritual-float.wav"
if floating.exists():
    raw = floating.read_bytes()
    assert raw[:4] == b"RIFF" and raw[36:40] == b"data"
    rate = struct.unpack_from("<I", raw, 24)[0]
    values = array.array("f", raw[44:])
    rms = []
    for second in range(math.ceil(ritual[-1]["ritual_age"])):
        start = int((onset + second) * rate) * 2
        window = values[start:start + rate * 2]
        rms.append(db(math.sqrt(sum(v*v for v in window)/max(1,len(window)))))
    report["ritual_float_headroom"] = {"peak_dbfs": db(max(abs(v) for v in values)),
        "seconds": len(values)/(rate*2), "rms_per_ritual_second_dbfs": rms,
        "note": "IEEE float bus output before the unchanged Master limiter; 16-bit Ritual diagnostic may truncate peaks, Master does not."}
for second in [0, 1.25, 2, 4, 6, 8, 10, 12, 13, 14, 16, 17, 18, 18.5]:
    s = min(ritual, key=lambda item: abs(item["ritual_age"] - second))
    report["timeline"].append({k: s.get(k) for k in [
        "ritual_age", "elapsed", "position", "real_vy", "water_y", "signed_depth",
        "ceiling", "pressure", "crown_render", "phase", "breakoff", "audio"]})
report["fov_values"] = sorted(set(s["fov"] for s in samples))
report["maximum_depth"] = max(s["raw_depth"] for s in samples)
report["maximum_real_ascent_speed"] = max(s["real_vy"] for s in ritual)
report["minimum_eye_clearance_after_8s"] = min(-s["signed_depth"] for s in ritual if 8 < s["ritual_age"] < 18.5)
report["ceiling_contacts"] = sum(bool(s["ceiling"]) for s in ritual)
report["checks"] = {
    "real_audio_clock": trace["audio_driver"] == "WASAPI",
    "master_below_existing_ceiling": report["buses"]["Master"]["peak_dbfs"] <= -1.19,
    "master_no_full_scale_samples": report["buses"]["Master"]["full_scale_samples"] == 0,
    "no_silent_tail_before_recovery": min(report["buses"]["Master"]["rms_per_ritual_second_dbfs"][2:18]) > -40,
    "fixed_fov": report["fov_values"] == [69.0],
    "no_ceiling_contacts": report["ceiling_contacts"] == 0,
}
output.parent.mkdir(parents=True, exist_ok=True)
output.write_text(json.dumps(report, indent=2) + "\n")
print(json.dumps(report["checks"]))
sys.exit(0 if all(report["checks"].values()) else 1)
