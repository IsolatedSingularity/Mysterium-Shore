"""Package the bounded R2 drowned-chamber evidence; never overwrite a packet.

Run with the existing Python 3.12 (Pillow) and ffmpeg. Runtime capture commands
and test outcomes are documented in the dated report. No production dependency.
"""
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import zipfile
from PIL import Image, ImageDraw

ROOT=Path(__file__).resolve().parents[2]
BASE=ROOT/'artifacts/qa/visual/r2-drowned-20261012'
DEST=ROOT/'docs/reviews/r2-drowned-chamber'
BASELINE='5db828ddd541a75d58ca419f7bfcef0cc90d92a1'

def digest(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def write(name,data): (DEST/name).write_text(json.dumps(data,indent=2)+'\n')

def main():
    if DEST.exists(): raise SystemExit('Refusing to overwrite retained packet')
    DEST.mkdir(parents=True)
    final=json.loads((BASE/'final/manifest.json').read_text())
    first=json.loads((BASE/'candidate/manifest.json').read_text())
    diag=json.loads((BASE/'render-diagnostic/manifest.json').read_text())
    assert final['passed'] and first['passed']
    uniforms=diag['render_uniforms']
    assert len(uniforms)>100
    assert all(s['depth']==s['post_depth'] and s['post_red']==float(s['red']) for s in uniforms)
    hints={}
    for text in ['Hold SPACE to rise','The tide is lifting you']:
        s=[x for x in final['samples'] if x['hint']==text]
        assert s and min(x['hint_alpha'] for x in s)<.02
        duration=(s[-1]['physics_tick']-s[0]['physics_tick'])/60
        assert duration<=3.05
        hints[text]=dict(seconds=duration,minimum_alpha=min(x['hint_alpha'] for x in s))
    assert not any('Release to dive' in x['hint'] for x in final['samples'])
    assert final['samples'][-1]['post_depth']==0 and final['samples'][-1]['post_red']==0
    write('checks.json',dict(route_pass=final['passed'],max_camera_depth=final['max_ordinary_depth'],
        render_uniform_samples=len(uniforms),render_uniform_error=0,hints=hints,
        reset_uniforms=[final['samples'][-1]['post_depth'],final['samples'][-1]['post_red']],
        trace_timing='Route per-tick traces include pre-process samples and can lag one physics tick. Uniform assertions use RenderingServer.frame_pre_draw, not those asynchronous sampling points.',
        no_audio_listening=True,no_full_journey=True,no_performance_campaign=True))
    views=[('01-last-dry-landing','Last dry landing'),('02-submerged-stair-flight','Stairs entering the water'),
           ('03-ordinary-submerged-approach','Ordinary deep approach'),('04-buried-relic','Close iron form'),
           ('05-stair-return','Submerged stair return'),('06-flood-startup','Actual flood startup')]
    board=Image.new('RGB',(960,900),'#121619'); draw=ImageDraw.Draw(board)
    for i,(name,label) in enumerate(views):
        path=BASE/'final'/f'{name}.png'; im=Image.open(path)
        assert im.size==(480,270)
        assert im.getextrema()[0][1]>20
        x=(i%2)*480; y=(i//2)*300
        board.paste(im,(x,y+30)); draw.text((x+10,y+9),label,fill='white')
        shutil.copy2(path,DEST/path.name)
        shutil.copy2(BASE/'candidate'/f'{name}.png',DEST/f'first-{name}.png')
    board.save(DEST/'six-views.png')
    for name in ['diagnostic-surface-relic','diagnostic-sediment-contact']:
        shutil.copy2(BASE/'render-diagnostic'/f'{name}.png',DEST/f'{name}.png')
    shutil.copy2(BASE/'final/supplemental-binding-contact.png',DEST/'binding-contact.png')
    small={k:v for k,v in final.items() if k not in ('samples','frames')}
    small['frames']=[f for f in final['frames'] if not f['file'].startswith('route')]
    small['rendered_source_note']='Captured from the working tree based on starting HEAD. Runtime source hashes are retained; the subsequently added live-entry flag is inactive in these harnesses.'
    small['comparability']='First/final are not pixel-matched: 0.6 m stair seam repair changes later path/camera states, and final stair view correctly waits for existing look target to apply. No geometry/camera/force changes were used to hide underwater failure. First optical values/source retained. Only actual rendered candidates, not accepted baselines.'
    write('review.json',small)
    write('relic-measurements.json',{k:v for k,v in diag.items() if k not in ('frames','render_uniforms')})
    with zipfile.ZipFile(DEST/'runtime-traces.zip','w',zipfile.ZIP_DEFLATED) as z:
        for folder in ['candidate','final','render-diagnostic','inactive-controls']:
            z.write(BASE/folder/'manifest.json',folder+'/manifest.json')
        for p in (BASE/'first-source').iterdir(): z.write(p,'first-source/'+p.name)
        for p in BASE.glob('*stdout.txt'): z.write(p,'logs/'+p.name)
        for p in BASE.glob('*.log'): z.write(p,'logs/'+p.name)
    for p in BASE.glob('*stdout.txt'): shutil.copy2(p,DEST/p.name)
    for name in ['live-entry-smoke.txt','static.txt','decoded-keyframes.png']:
        if (BASE/name).exists(): shutil.copy2(BASE/name,DEST/name)
    for p in (ROOT/'artifacts/qa/visual/r2-boundary-20261011').glob('*.json'):
        if p.name in ['boundary-3298944.json','gpu-2964004.json']: shutil.copy2(p,DEST/p.name)
    # Original 12 untracked user files, excluding maps downloaded before receipt.
    before=json.loads((BASE/'user-files-before.json').read_text(encoding='utf-8-sig'))
    user_files={name:dict(before=h.lower(),after=digest(ROOT/name)) for name,h in before.items() if not name.startswith('assets/')}
    assert len(user_files)==12 and all(v['before']==v['after'] for v in user_files.values())
    frozen=['project.godot','src/player/player_controller.gd','src/world/red_sea_state.gd',
            'src/world/chasm_water_boundary.gd','shaders/environment/chasm_water_boundary.gdshaderinc',
            'shaders/environment/red_tide.gdshader','src/world/sea_state.gd','src/world/descent_route.gd',
            'src/world/abyss_system.gd','src/world/lighthouse_system.gd','src/systems/shore_ritual.gd',
            'src/core/experience.gd','src/audio/ambience_director.gd','src/world/ocean_system.gd']
    preserved={}
    for name in frozen:
        original=subprocess.check_output(['git','show',BASELINE+':'+name],cwd=ROOT).replace(b'\r\n',b'\n')
        current=(ROOT/name).read_bytes().replace(b'\r\n',b'\n')
        assert original==current,name
        preserved[name]=hashlib.sha256(current).hexdigest()
    post='shaders/post/postprocess.gdshader'
    old=subprocess.check_output(['git','show',BASELINE+':'+post],cwd=ROOT).decode()
    new=(ROOT/post).read_text()
    assert old[old.index('// Stable tonal steps.'):].replace('\r\n','\n')==new[new.index('// Stable tonal steps.'):]
    write('preservation.json',dict(starting_head=BASELINE,source_commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=ROOT,text=True).strip(),
        user_files=user_files,frozen_runtime=preserved,dither_tail_identical=True,
        source_sha256={str(p.relative_to(ROOT)).replace('\\','/'):digest(p) for folder in ['src','shaders'] for p in (ROOT/folder).rglob('*') if p.is_file()}))
    command=['ffmpeg','-hide_banner','-loglevel','error','-framerate','15','-i',str(BASE/'final/route-%05d.png'),'-vf','scale=960:540:flags=neighbor','-c:v','libx264','-crf','18','-pix_fmt','yuv420p','-movflags','+faststart',str(DEST/'ordinary-input-route.mp4')]
    subprocess.run(command,check=True,cwd=ROOT)
    write('motion.json',dict(command=command,source_resolution=[480,270],display_scale='2x nearest neighbour',fps=15,audio='None; Dummy capture',scope='Last dry landing -> stairs -> dive to binding -> E -> initial lift -> physical R recovery. Initial placement only, no later relocation.'))
    write('packet-sha256.json',{p.name:digest(p) for p in DEST.iterdir() if p.is_file()})
    print('PACKET_PASS',DEST)

if __name__=='__main__': main()
