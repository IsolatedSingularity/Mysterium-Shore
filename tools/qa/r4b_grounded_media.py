"""Retain short native game clips and sample-exact source PCM; no synthetic media."""
from pathlib import Path
import array, hashlib, json, math, shutil, subprocess, wave
from PIL import Image, ImageDraw

TASK=Path(__file__).resolve().parents[2]
RAW=TASK/'artifacts/grounded-20261017/natural-motion'
OUT=TASK/'docs/reviews/r4-b-grounded-weather-20261017'
MEDIA=OUT/'media'
MEDIA.mkdir(parents=True,exist_ok=True)
manifest=json.loads((RAW/'manifest.json').read_text())
chapters=manifest['chapters']
movie=RAW/'native.avi'
def run(args):
    return subprocess.run(args,check=True,capture_output=True).stdout
def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
probe=json.loads(run(['ffprobe','-v','error','-show_streams','-show_format','-of','json',str(movie)]))
audio=next(s for s in probe['streams'] if s['codec_type']=='audio')
rate=int(audio['sample_rate']);channels=int(audio['channels'])
assert rate==48000 and channels==2
pcm=run(['ffmpeg','-v','error','-i',str(movie),'-vn','-f','s16le','-acodec','pcm_s16le','-'])
def clock(name):return next(c['frame'] for c in chapters if c['name']==name)/30
specs=[
 ('opening',clock('opening-natural'),clock('coast-natural-building')),
 ('ground-and-walk',clock('ground-contact-squall'),clock('coast-natural-squall')),
 ('puddle-drainage',clock('drainage-natural'),clock('wet-metal-natural')),
 ('wet-metal',clock('wet-metal-natural'),clock('coast-natural-easing')),
 ('storm-to-lull-1x',clock('storm-to-lull-continuous-1x')-8,clock('coast-natural-lull')),
 ('shelter-crossing',clock('continuous-shelter-crossing'),clock('forest-wind-natural')),
 ('timber-rock',clock('timber-rock-natural'),clock('timber-rock-natural')+6)]
selected=[];ranges=[]
for name,start,end in specs:
    dest=MEDIA/(name+'.mp4')
    run(['ffmpeg','-v','error','-y','-i',str(movie),'-ss',str(start),'-t',str(end-start),'-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k',str(dest)])
    begin=round(start*rate)*channels*2;finish=round(end*rate)*channels*2
    selected.append(pcm[begin:finish])
    ranges.append({'clip':name,'start_frame':round(start*30),'end_frame_exclusive':round(end*30),'start_s':start,'duration_s':end-start,'video_sha256':sha(dest)})
concat=RAW/'concat.txt'
concat.write_text('\n'.join("file '"+str(MEDIA/(n+'.mp4')).replace('\\','/')+"'" for n,_,_ in specs))
run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',str(concat),'-c','copy',str(MEDIA/'review.mp4')])
mix=b''.join(selected)
with wave.open(str(RAW/'review-mix.wav'),'wb') as w:
    w.setnchannels(channels);w.setsampwidth(2);w.setframerate(rate);w.writeframes(mix)
run(['ffmpeg','-v','error','-y','-i',str(RAW/'review-mix.wav'),'-c:a','flac',str(MEDIA/'review-mix.flac')])
decoded=run(['ffmpeg','-v','error','-i',str(MEDIA/'review-mix.flac'),'-f','s16le','-acodec','pcm_s16le','-'])
assert decoded==mix
values=array.array('h',mix)
peak=max(abs(x) for x in values);rms=math.sqrt(sum(x*x for x in values)/len(values))
samples=[]
for name,t in [('road-1',clock('ground-contact-squall')+1),('road-2',clock('ground-contact-squall')+1.1),('road-3',clock('ground-contact-squall')+1.2),('road-4',clock('road-squall-input-walk')+1),('puddle-1',clock('drainage-natural')+2),('puddle-2',clock('drainage-natural')+2.2),('puddle-walk',clock('drainage-input-walk')+0.5),('metal',clock('wet-metal-natural')+3),('easing',clock('storm-to-lull-continuous-1x')+2),('lull',clock('coast-natural-lull')+3),('shelter',clock('sheltered-natural')+3),('timber',clock('timber-rock-natural')+3)]:
    dest=MEDIA/'motion-frames'/(name+'.png');dest.parent.mkdir(exist_ok=True)
    run(['ffmpeg','-v','error','-y','-i',str(movie),'-ss',str(t),'-frames:v','1',str(dest)])
    samples.append((name,dest,t))
sheet=Image.new('RGB',(960,6*292),(18,23,28));draw=ImageDraw.Draw(sheet)
for i,(name,path,t) in enumerate(samples):
    x=(i%2)*480;y=(i//2)*292
    draw.text((x+4,y+4),f'{name} | actual source {t:.3f}s | native 480x270',fill='white')
    im=Image.open(path);assert im.size==(480,270);sheet.paste(im,(x,y+22))
sheet.save(MEDIA/'motion-samples.png')
evidence={'raw_local_path':str(movie),'raw_sha256':sha(movie),'probe':probe,'source_commit':json.loads((TASK/'build_identity.json').read_text())['source_commit'],'ranges':ranges,'sample_frames':[{ 'name':n,'source_s':t} for n,_,t in samples],'pcm':{'sha256':hashlib.sha256(mix).hexdigest(),'flac_decodes_identically':True,'sample_rate':rate,'channels':channels,'peak_dbfs':20*math.log10(peak/32768),'rms_dbfs':20*math.log10(rms/32768),'full_scale_samples':sum(x in [-32768,32767] for x in values)},'limits':'MovieWriter fixed 30 fps with actual game-mix PCM via Dummy capture driver. Weather/film/storage at 1x without staged clock/intensity/light changes. Location cuts and exact source ranges disclosed. One-frame capture-counter alignment uncertainty. AAC review audio is lossy; FLAC retains selected source samples exactly. No subjective listening, headphone localization, intersample true-peak or real-time frame-pacing claim.'}
(OUT/'evidence/media-source.json').write_text(json.dumps(evidence,indent=2))
shutil.copy2(RAW/'manifest.json',OUT/'evidence/natural-motion.json')
print('Published',len(specs),'native clips; PCM exact, peak dBFS',round(evidence['pcm']['peak_dbfs'],3),'route failures',manifest['route_failures'])
