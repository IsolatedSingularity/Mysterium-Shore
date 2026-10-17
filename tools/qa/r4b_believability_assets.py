"""Bounded asset admission from inspected downloads; never synthesize source identity."""
from pathlib import Path
import hashlib, json, shutil, subprocess, wave
import numpy as np

TASK = Path(__file__).resolve().parents[2]
REF = TASK / 'artifacts/believability/references'
SOURCE = TASK / 'art_source/weather_believability'
DEST = TASK / 'assets/audio/weather/materials'
TEX = TASK / 'assets/textures/environment/beach_review'
for p in [SOURCE, DEST, TEX]: p.mkdir(parents=True, exist_ok=True)
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
ffmpeg = shutil.which('ffmpeg')
sources = {
    'metal': ('wlabarron', '509113', 'CC0-1.0', 1.0, 8.0),
    'wood': ('SamsterBirdies', '584267', 'CC0-1.0', 5.0, 18.0),
    'asphalt': ('Arctura', '34069', 'CC-BY-3.0', 0.0, 7.5),
    'water': ('TRP', '572429', 'CC0-1.0', 8.0, 24.0),
    'forest': ('keweldog', '181801', 'CC0-1.0', 8.0, 24.0),
}
records = []
for label, (author, sid, license_name, start, seconds) in sources.items():
    original = REF / (label + '-source.mp3')
    shutil.copy2(original, SOURCE / original.name)
    raw = subprocess.check_output([ffmpeg, '-v', 'error', '-ss', str(start), '-i', str(original),
        '-t', str(seconds), '-ac', '1', '-ar', '48000', '-af', 'highpass=f=70,lowpass=f=12000',
        '-f', 'f32le', '-'])
    samples = np.frombuffer(raw, dtype='<f4').copy()
    # Overlap the end into the beginning; the resulting wrap has adjacent samples.
    overlap = 24000
    ramp = np.linspace(0, 1, overlap)
    cross = samples[-overlap:]*(1-ramp) + samples[:overlap]*ramp
    samples = np.concatenate([cross, samples[overlap:-overlap]])
    rms = float(np.sqrt(np.mean(samples*samples)))
    gain = min(10**(-23/20)/max(rms, 1e-9), .60/max(float(np.max(np.abs(samples))), 1e-9))
    samples *= gain
    wav = REF / (label + '-loop.wav')
    with wave.open(str(wav), 'wb') as f:
        f.setnchannels(1); f.setsampwidth(2); f.setframerate(48000)
        f.writeframes((np.clip(samples, -1, 1)*32767).astype('<i2').tobytes())
    output = DEST / (label + '.ogg')
    subprocess.run([ffmpeg, '-v', 'error', '-i', str(wav), '-c:a', 'libvorbis', '-q:a', '5', str(output)], check=True)
    records.append(dict(material=label,author=author,source_url=f'https://freesound.org/people/{author}/sounds/{sid}/',
        license=license_name,source_file=str(original.relative_to(TASK)),source_sha256=sha(original),
        output=str(output.relative_to(TASK)),output_sha256=sha(output),excerpt_start=start,excerpt_seconds=seconds,
        overlap_seconds=.5,mono=True,sample_rate=48000,gain_db=float(20*np.log10(gain)),
        rms_db=float(20*np.log10(np.sqrt(np.mean(samples*samples)))),peak_db=float(20*np.log10(np.max(np.abs(samples)))),
        status='Signal-inspected public HQ preview; not original WAV; NOT HUMAN AUDITIONED'))
for asset, author, metres in [('sand_02','Charlotte Baglioni',2.14),('coast_sand_03','Rob Tuytel',3.0)]:
    for suffix in ['diff','nor_gl','rough']:
        name=f'{asset}_{suffix}_1k.jpg'; shutil.copy2(REF/name,TEX/name)
        records.append(dict(asset=asset,author=author,metres=metres,license='CC0-1.0',
            source_url=f'https://polyhaven.com/a/{asset}',file=str((TEX/name).relative_to(TASK)),sha256=sha(TEX/name)))
(SOURCE/'provenance.json').write_text(json.dumps(records,indent=2)+'\n')
(TEX/'provenance.json').write_text(json.dumps([r for r in records if 'asset' in r],indent=2)+'\n')
print('Admitted six texture maps and five conditioned recorded loops; listening pending.')
