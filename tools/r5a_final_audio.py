"""Reproducible recorded-only provisional organ stems; FFmpeg, no synthesis."""
import subprocess,json,hashlib,wave,struct,math
from pathlib import Path
R=Path(__file__).resolve().parents[1];SOURCE=R/'art_source/r5a-final/audio'
OUT=R/'assets/audio/organs';OUT.mkdir(parents=True,exist_ok=True)
# Different recorded takes, not randomized repitches of one click.
# Preserve subtle granular wet body; soften comedic splat transients with attack.
specs={
 'eye-search-1':('mud/mud_06.ogg',1.0,170,5300,.018,-8),
 'eye-search-2':('mud/mud_09.ogg',.88,210,4800,.025,-9),
 'eye-search-3':('mud/mud_13.ogg',1.08,180,5600,.020,-8),
 'eye-tension':('impsplat/impactsplat03.mp3.flac',.82,140,3900,.09,-10),
 'eye-pickup':('impsplat/impactsplat06.mp3.flac',.86,100,6200,.025,-3),
 'brain-pressure-1':('mud/mud_18.ogg',.58,65,2800,.08,-6),
 'brain-pressure-2':('mud/mud_21.ogg',.65,70,3100,.09,-6),
 'brain-pressure-3':('mud/mud_24.ogg',.60,60,2500,.07,-6),
 'brain-release':('impsplat/impactsplat02.mp3.flac',.62,75,2700,.12,-9),
 'brain-pickup':('impsplat/impactsplat08.mp3.flac',.58,65,4300,.04,-2),
}
rows=[]
for name,(file,rate,hp,lp,attack,gain) in specs.items():
 src=SOURCE/file;out=OUT/(name+'.wav')
 filters=f'aresample=44100,asetrate={44100*rate},aresample=44100,highpass=f={hp},lowpass=f={lp},afade=t=in:d={attack},volume={gain}dB,apad=pad_dur=0.04'
 cmd=['ffmpeg','-y','-hide_banner','-loglevel','error','-i',str(src),'-af',filters,'-ac','1','-ar','44100','-c:a','pcm_s16le',str(out)]
 subprocess.run(cmd,check=True)
 with wave.open(str(out)) as w:
  x=struct.unpack('<'+'h'*w.getnframes(),w.readframes(w.getnframes()));duration=len(x)/w.getframerate()
 peak=max(abs(v) for v in x)/32768;rms=math.sqrt(sum((v/32768)**2 for v in x)/len(x))
 rows.append({'stem':out.relative_to(R).as_posix(),'source':src.relative_to(R).as_posix(),'source_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'ffmpeg_filters':filters,'duration':duration,'peak_dbfs':20*math.log10(max(1e-9,peak)),'rms_dbfs':20*math.log10(max(1e-9,rms)),'dc':sum(x)/len(x)/32768})
(OUT/'processing.json').write_text(json.dumps(rows,indent=2))
print(json.dumps(rows,indent=2))
