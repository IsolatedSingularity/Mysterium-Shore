"""Package one retained R2 response preview. Python 3.12/Pillow and local ffmpeg.

Never overwrites a review packet. Runtime logs include failed harness development.
The route captures production simulation; fixed-view controls are diagnostics.
"""
from pathlib import Path
import hashlib
import json
import math
import shutil
import subprocess
import zipfile
from PIL import Image, ImageDraw, ImageChops

ROOT=Path(__file__).resolve().parents[2]
BASE=ROOT/'artifacts/qa/visual/r2-response-20261012'
DEST=ROOT/'docs/reviews/r2-water-response'
START='2f4a25af612a0df2ed44df11e7d9c490ad87e5f4'

def read(path): return json.loads(path.read_text())
def write(name,data): (DEST/name).write_text(json.dumps(data,indent=2)+'\n')
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def frame(d,name): return next(f['state'] for f in d['frames'] if f['file']==name+'.png')

def board(name,rows):
    im=Image.new('RGB',(960,len(rows)*300),'#111619'); draw=ImageDraw.Draw(im)
    for row,(left,right,label) in enumerate(rows):
        draw.text((10,row*300+8),label,fill='white')
        for col,p in enumerate([left,right]):
            src=Image.open(p); assert src.size==(480,270)
            im.paste(src,(col*480,row*300+30))
    im.save(DEST/name)

def metrics(d):
    s=d['samples']; a=[x for x in s if x['ritual_age']>=0]; y=a[0]['position'][1]
    def first(fn): return next((x['ritual_age'] for x in a if fn(x)),None)
    return dict(first_upward_05_mps_s=first(lambda x:x['real_vy']>.5),player_1m_s=first(lambda x:x['position'][1]>y+1),
        player_10m_s=first(lambda x:x['position'][1]>y+10),surface_1m_s=first(lambda x:x['rise']>=1),
        surface_12m_s=first(lambda x:x['rise']>=12),surface_23999m_s=first(lambda x:x['rise']>=23.999),
        player_lift_at_18s_m=a[-1]['position'][1]-y,max_real_vy_mps=max(x['real_vy'] for x in a),
        max_vertical_accel_mps2=max(abs(a[i]['vy']-a[i-1]['vy'])*60 for i in range(1,len(a))),
        ceiling_frames=sum(x['ceiling'] for x in a),late_eye_clearance_m=[min(-x['signed_depth'] for x in a if x['ritual_age']>8),max(-x['signed_depth'] for x in a if x['ritual_age']>8)],
        fov_range=[min(x['fov'] for x in s),max(x['fov'] for x in s)],
        actual_surface_crossings=sum((s[i]['raw_depth']>0)!=(s[i-1]['raw_depth']>0) for i in range(1,len(s))))

def main():
    if DEST.exists(): raise SystemExit('Refusing to overwrite retained packet')
    DEST.mkdir(parents=True)
    before=read(BASE/'baseline-route/manifest.json'); after=read(BASE/'candidate-route/manifest.json')
    controls=read(BASE/'depth-controls/manifest.json')
    assert before['passed'] and after['passed'] and controls['passed']
    s=after['samples']; assert all(x['fov']==69 for x in s)
    assert all(x['rise']==x['gpu_rise'] and x['ocean_clock']==x['gpu_clock'] for x in s)
    red=[x for x in s if x['body_red']]
    assert all(x['raw_depth']==x['post_depth'] and (x['raw_depth']>0)==(x['fog_immersion']==1) for x in red)
    assert metrics(after)['actual_surface_crossings']==2
    # Same physical pre-interaction route. FOV is the explicitly unlocked lens.
    n=frame(before,'ritual-0')['frame']
    assert n==frame(after,'ritual-0')['frame']
    assert all(a['position']==b['position'] and a['camera'][9:]==b['camera'][9:] and a['ocean_clock']==b['ocean_clock'] for a,b in zip(before['samples'][:n],s[:n]))
    orientation_differences=[i for i,(a,b) in enumerate(zip(before['samples'][:n],s[:n])) if a['camera'][:9]!=b['camera'][:9]]
    for label in ['last-above','first-under','depth-3','depth-7','ritual-0']:
        assert frame(before,label)['camera']==frame(after,label)['camera'],label
    m=dict(before=metrics(before),after=metrics(after),first_submerged_before=frame(before,'first-under'),first_submerged_after=frame(after,'first-under'),
           matched_pre_interaction_position_clock_frames=n,unmatched_transit_orientation_frames=orientation_differences,render_samples=len(s),zero_red_optical_state_error=True,zero_water_uniform_error=True,
           old_mean_rise_interval_s=30*37/42,new_mean_rise_interval_s=12.75,total_ritual_s=37,total_rise_m=24,
           old_surface_completion_s=34*37/42,new_surface_completion_s=14,
           unchanged_pose_projected_linear_ratio_55_to_69=math.tan(math.radians(55/2))/math.tan(math.radians(69/2)),
           notes='All named immersion pairs and fixed views have exactly matched eyes. 178 intermediate transit frames have small orientation differences (up to 0.231 degrees), consistent with preserved playback-dependent warning tremor; those frames are not pixel-matched. Positions and clocks match until interaction. Thereafter transport differs, so motion compares equal ritual times. No audio listening or full campaign.')
    write('measurements.json',m)
    board('immersion-comparison.png',[(BASE/'baseline-route'/f'{v}.png',BASE/'candidate-route'/f'{v}.png',label+' | LEFT baseline / RIGHT candidate') for v,label in [('last-above','Last above-surface frame'),('first-under','First submerged frame: actual eye depth 0.003343 m'),('depth-3','Actual 3.023 m immersion'),('depth-7','Actual 7.003 m immersion')]])
    board('depth-dither-comparison.png',[(BASE/'depth-controls'/f'{v}-dither080-control.png',BASE/'depth-controls'/f'{v}.png',label+' | LEFT fixed 0.80 / RIGHT depth contribution, same 69-degree eye') for v,label in [('mid-gallery','Mid gallery'),('deep-chasm','Deep gallery')]])
    board('lighthouse-comparison.png',[(BASE/'baseline-stills'/f'{v}.png',BASE/'candidate-stills'/f'{v}.png',label+' | LEFT 55 degrees / RIGHT 69 degrees, same eye/pose') for v,label in [('lighthouse-deep','Deep-before'),('lighthouse-finale','Finale diagnostic')]])
    # The first mid-gallery readback of an unset parameter is null; effective
    # default is declared 1.08 in the captured shader, not an injected setting.
    dither=[]
    for v in ['mid-gallery','deep-chasm']:
        state=frame(controls,v); control=frame(controls,v+'-dither080-control')
        assert state['camera']==control['camera'] and state['fov']==control['fov']==69
        a=Image.open(BASE/'depth-controls'/f'{v}.png'); b=Image.open(BASE/'depth-controls'/f'{v}-dither080-control.png')
        changed=sum(x!=(0,0,0) for x in ImageChops.difference(a.convert('RGB'),b.convert('RGB')).getdata())
        assert changed>0
        dither.append(dict(view=v,depth=state['dither_depth'],effective_amplitude=.8+.28*state['dither_depth'],changed_pixels=changed))
    write('dither-controls.json',dither)
    for v in ['lighthouse-deep','lighthouse-finale']:
        a=frame(read(BASE/'baseline-stills/manifest.json'),v); b=frame(read(BASE/'candidate-stills/manifest.json'),v)
        assert a['camera']==b['camera'] and a['ritual_age']==b['ritual_age']
    clips=[('jump-crossing',next(x['frame'] for x in s if x['stage']=='jump')-30,frame(after,'depth-3')['frame']+60),('binding-lift',n-30,len(s)-1)]
    motions=[]
    for name,start,end in clips:
        cmd=['ffmpeg','-hide_banner','-loglevel','error']
        for variant in ['baseline','candidate']:
            cmd+=['-framerate','30','-start_number',str(start//2),'-i',str(BASE/f'{variant}-route/route-%05d.png')]
        count=(end-start)//2
        cmd+=['-filter_complex','[0:v][1:v]hstack=inputs=2,scale=1920:540:flags=neighbor','-frames:v',str(count),'-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(DEST/f'{name}.mp4')]
        subprocess.run(cmd,check=True)
        motions.append(dict(file=name+'.mp4',frames=count,fps=30,seconds=count/30,layout='LEFT baseline / RIGHT candidate',source='480x270 each, 2x nearest neighbour',audio='None; Dummy',command=cmd))
    write('motion.json',motions)
    with zipfile.ZipFile(DEST/'runtime-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        for variant in ['before-route','baseline-route','baseline-stills','candidate-route','candidate-stills','depth-controls','ocean-controls']:
            z.write(BASE/variant/'manifest.json',variant+'/manifest.json')
        for p in BASE.glob('*.log'): z.write(p,'logs/'+p.name)
    for p in BASE.glob('*.log'): shutil.copy2(p,DEST/p.name)
    for name in ['boundary.json','gpu.json']: shutil.copy2(BASE/name,DEST/name)
    preserved=['src/world/basin_floor.gd','src/world/drowned_stairs.gd','src/world/maritime_relics.gd',
        'assets/models/drowned_relic/drowned_relic.glb','src/world/lighthouse_system.gd','src/world/descent_route.gd',
        'shaders/environment/drowned_iron.gdshader','shaders/effects/coastal_fog.gdshader','shaders/environment/red_tide.gdshader',
        'src/world/chasm_water_boundary.gd','shaders/environment/chasm_water_boundary.gdshaderinc','src/world/sea_state.gd',
        'src/audio/ambience_director.gd','Launch_Drowned_Chamber_Review.bat','project.godot']
    frozen={}
    for path in preserved:
        old=subprocess.check_output(['git','show',START+':'+path]).replace(b'\r\n',b'\n')
        new=(ROOT/path).read_bytes().replace(b'\r\n',b'\n'); assert old==new,path
        frozen[path]=hashlib.sha256(new).hexdigest()
    old=read(ROOT/'docs/reviews/r2-drowned-chamber/preservation.json')['user_files']
    for path,value in old.items(): assert sha(ROOT/path)==value['after']
    write('preservation.json',dict(starting_head=START,implementation_commit=subprocess.check_output(['git','rev-parse','HEAD'],text=True).strip(),frozen=frozen,user_files_unchanged=12,
        runtime_source_sha256={str(p.relative_to(ROOT)).replace('\\','/'):sha(p) for folder in ['src','shaders'] for p in (ROOT/folder).rglob('*') if p.is_file()}))
    write('packet-sha256.json',{p.name:sha(p) for p in DEST.iterdir() if p.is_file()})
    print('RESPONSE_PACKET_PASS',DEST)

if __name__=='__main__': main()
