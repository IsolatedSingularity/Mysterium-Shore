"""Generate a deterministic geological drone, with a seamless loop and headroom."""
import array
import math
from pathlib import Path
import random
import wave

RATE = 22050
SECONDS = 24
ROOT = Path(__file__).resolve().parents[2]


def generate():
    rng = random.Random(73419)
    samples = []
    low = slow = 0.0
    for i in range(RATE * SECONDS):
        t = i / RATE
        cycle = math.tau * t / SECONDS
        low += 0.038 * (rng.uniform(-1, 1) - low)
        slow += 0.002 * (low - slow)
        body = math.sin(math.tau * 36 * t + 0.5 * math.sin(cycle)) * 0.32
        body += math.sin(math.tau * 40.125 * t + 0.7 * math.sin(cycle * 2)) * 0.18
        body += math.sin(math.tau * 73.25 * t + math.sin(cycle)) * 0.12
        body += math.sin(math.tau * 109.5 * t) * (0.045 + 0.035 * math.sin(cycle * 3))
        body += math.sin(math.tau * 183.125 * t + math.sin(cycle * 2)) * 0.018
        fade = max(0.0, min(1.0, t / 0.12, (SECONDS - t) / 0.12))
        body += (low - slow) * (0.30 + 0.20 * math.sin(cycle - 0.4)) * fade
        samples.append(body)
    gain = 0.62 / max(abs(x) for x in samples)
    pcm = array.array("h", (round(x * gain * 32767) for x in samples))
    output = ROOT / "assets/audio/abyss/geological_drone.wav"
    with wave.open(str(output), "wb") as stream:
        stream.setnchannels(1)
        stream.setsampwidth(2)
        stream.setframerate(RATE)
        stream.writeframes(pcm.tobytes())
    rms = math.sqrt(sum((x * gain) ** 2 for x in samples) / len(samples))
    print(f"DRONE_GENERATED peak_db={20*math.log10(0.62):.2f} rms_db={20*math.log10(rms):.2f} seconds={SECONDS}")


if __name__ == "__main__":
    generate()
