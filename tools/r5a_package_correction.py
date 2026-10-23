"""Package exact renderer evidence; no generated or retouched game images."""
from pathlib import Path
import json,subprocess,shutil,hashlib
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'artifacts/r5a-correction'
OUT=ROOT/'docs/reviews/r5a-artistic-correction-20261023/evidence'
OUT.mkdir(parents=True,exist_ok=True)
for folder in ['final-neutral','neutral-complete','final-comparisons','stairs','baseline-neutral']:
 for file in (ART/folder).glob('*'):
  if file.suffix in ['.png','.json']:shutil.copy2(file,OUT/(folder+'-'+file.name))
def board(name,cells,columns):
 width,height=480,298
 canvas=Image.new('RGB',(width*columns,height*((len(cells)+columns-1)//columns)),(24,27,29));draw=ImageDraw.Draw(canvas)
 for i,(label,path) in enumerate(cells):
  x=(i%columns)*width;y=(i//columns)*height
  im=Image.open(path);assert im.size==(480,270)
  draw.text((x+10,y+7),label,fill=(235,235,225));canvas.paste(im,(x,y+28))
 canvas.save(OUT/name)
board('eye-comparison.png',[(label,ART/'final-comparisons'/f'eye-pickup-{mode}-270p.png') for label,mode in [('Uncensored repaired anatomy','uncensored'),('Selected: sparse quantization','quantized'),('Rejected original shader on repaired anatomy','rejected-shader'),('Alternative: tissue patches','tissue')]],2)
board('stair-comparison.png',[(label,ART/'stairs'/f'side-{mode}-270p.png') for label,mode in [('Original scaffold framing','original'),('Revised terrain-anchored framing','revised')]],2)
board('brain-comparison.png',[(label,ART/'final-comparisons'/f'brain-{mode}-uncensored-pickup-270p.png') for label,mode in [('Prior CC0 source, revised material','old'),('NIH HRA v1.3, revised material','hra')]],2)
board('eye-anatomy.png',[(s.title()+' / uncensored diagnostic light',ART/'final-neutral'/f'eye-{s}-270p.png') for s in ['front','oblique','side','rear']],2)
board('brain-neutral-comparison.png',[(label,ART/'neutral-complete'/f'{asset}-oblique-270p.png') for label,asset in [('Prior CC0 anatomy / revised material','brain-baseline'),('NIH HRA v1.3 / revised material','brain')]],2)
shutil.copy2(ART/'prior-amber-near-01.png',OUT/'historical-rejected-eye.png')
for folder in ['motion','walk']:
 rows=json.loads((ART/folder/'frames.json').read_text())
 for clip in sorted({r['clip'] for r in rows}):
  if (OUT/(clip+'.mp4')).exists():continue
  selected=[r for r in rows if r['clip']==clip];lines=[]
  for i,r in enumerate(selected):
   duration=(selected[i+1]['elapsed_ms']-r['elapsed_ms'])/1000 if i+1<len(selected) else .033
   lines += ["file '"+r['file']+"'",f'duration {duration:.6f}']
  lines.append("file '"+selected[-1]['file']+"'")
  listing=ART/folder/(clip+'-concat.txt');listing.write_text('\n'.join(lines))
  subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-f','concat','-safe','0','-i',str(listing),'-fps_mode','vfr','-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(OUT/(clip+'.mp4'))],check=True)
 for f in ['frames.json','events.json']:
  if (ART/folder/f).exists():shutil.copy2(ART/folder/f,OUT/(folder+'-'+f))
for f in ['performance.json','brain-repair.json','export-audit.json']:
 if (ART/f).exists():shutil.copy2(ART/f,OUT/f)
shutil.copy2(ROOT/'artifacts/r5a-review/final-survey.json',OUT/'construction-survey.json')
hashes=[{'file':p.name,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for p in OUT.iterdir() if p.is_file() and p.name!='hashes.json']
(OUT/'hashes.json').write_text(json.dumps(hashes,indent=2))
print('PACKAGED',len(hashes),'evidence files; videos retain measured wall-clock timing; silent visual evidence')
