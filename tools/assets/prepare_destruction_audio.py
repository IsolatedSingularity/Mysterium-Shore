"""Deterministic edits of CC0 field-recording previews; no synthetic crash layer.
Requires ffmpeg on PATH. Source URLs, licenses and edits are retained alongside output.
"""
from pathlib import Path
import hashlib
import json
import re
import shutil
import subprocess

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / 'artifacts/qa/r2-destruction/references'
OUT = ROOT / 'assets/audio/destruction'
SOURCES = {
    '347149': ('Mediaman57', 'Stone,Block,Drag,Wood,Grind.wav'),
    '389303': ('AlanCat', 'rockfall2a.wav'),
    '565110': ('cabled_mess', '20180315_Rock grinding.wav'),
}
# Clip, source, start, duration, pitch ratio, EQ. Preserve each take's internal dynamics.
EDITS = [
    ('strain', '565110', 2.0, 3.5, 0.86, 'highpass=f=55,lowpass=f=3600'),
    ('fracture', '347149', 0.07, 0.68, 0.9, 'highpass=f=100'),
    ('impact_a', '389303', 0.55, 1.15, 0.88, 'highpass=f=45'),
    ('impact_b', '389303', 1.85, 1.6, 0.96, 'highpass=f=45'),
    ('impact_c', '389303', 6.85, 1.6, 1.0, 'highpass=f=45'),
    ('mass', '389303', 0.1, 4.0, 0.82, 'highpass=f=38,lowpass=f=260'),
    ('secondary', '389303', 4.85, 1.55, 1.02, 'highpass=f=180'),
    ('settle', '389303', 10.8, 5.6, 1.0, 'highpass=f=240'),
]

def main():
    (OUT / 'sources').mkdir(parents=True, exist_ok=True)
    SOURCE.mkdir(parents=True, exist_ok=True)
    import zipfile
    with zipfile.ZipFile(OUT / 'sources/source-pages.zip') as archive:
        for ident in SOURCES:
            (SOURCE / (ident+'.html')).write_bytes(archive.read(ident+'.html'))
            if not (SOURCE / (ident+'.mp3')).exists():
                shutil.copyfile(OUT / 'sources' / (ident+'.mp3'), SOURCE / (ident+'.mp3'))
    provenance = {'retrieved': '2026-10-12', 'license': 'CC0 1.0',
                  'license_url': 'https://creativecommons.org/publicdomain/zero/1.0/',
                  'format_note': 'Public HQ MP3 previews, not original lossless recordings.',
                  'subjective_audition': 'Unavailable to agent. User listening required.',
                  'sources': [], 'edits': []}
    for ident, (author, title) in SOURCES.items():
        page = (SOURCE / (ident + '.html')).read_text(encoding='utf8')
        assert 'creativecommons.org/publicdomain/zero/1.0/' in page
        preview = re.findall(r'https://cdn.freesound.org/[^\s"<>]+hq.mp3', page)[0]
        src = SOURCE / (ident + '.mp3')
        shutil.copyfile(src, OUT / 'sources' / src.name)
        provenance['sources'].append({'id': ident, 'author': author, 'title': title,
            'page': f'https://freesound.org/people/{author}/sounds/{ident}/',
            'preview': preview, 'sha256': hashlib.sha256(src.read_bytes()).hexdigest()})
    for name, ident, start, duration, pitch, eq in EDITS:
        # Peak normalization is bounded per edited asset, never applied to the Master.
        filters = f'asetrate={44100*pitch},aresample=44100,{eq},afade=t=in:d=0.012,afade=t=out:st={duration/pitch-0.12}:d=0.12'
        temp = SOURCE / (name + '-edit.wav')
        subprocess.run(['ffmpeg','-v','error','-y','-ss',str(start),'-t',str(duration),'-i',
            str(SOURCE / (ident+'.mp3')),'-ac','1','-ar','44100','-af',filters,str(temp)],check=True)
        import wave, array, math
        with wave.open(str(temp)) as w:
            samples = array.array('h', w.readframes(w.getnframes()))
        peak = max(abs(x) for x in samples) / 32768
        gain = -5 - 20*math.log10(max(peak, 1e-9))
        subprocess.run(['ffmpeg','-v','error','-y','-i',str(temp),'-af',f'volume={gain}dB',
            str(OUT/(name+'.wav'))],check=True)
        provenance['edits'].append({'file':name+'.wav','source':ident,'start':start,
            'duration':duration,'pitch':pitch,'filters':filters,'gain_db':gain})
    (OUT/'provenance.json').write_text(json.dumps(provenance,indent=2)+'\n')

if __name__ == '__main__':
    main()
