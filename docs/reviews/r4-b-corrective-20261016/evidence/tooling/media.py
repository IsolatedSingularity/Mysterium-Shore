from pathlib import Path
import subprocess,os,json,hashlib,shutil
O=Path(__file__).parent;W=O.parents[2];R=W.parent.parent;D=O/'production-media';D.mkdir(exist_ok=False)
override=W/'override.cfg';assert not override.exists()
override.write_text('[autoload]\nR4BStartupObserver="*res://tests/integration/r4b_startup_observer.gd"\n')
env=os.environ.copy();env['R4B_STARTUP_MEDIA_OUT']=str(D)
cmd=[str(R/'.tools/godot/Godot_v4.7.1-stable_win64_console.exe'),'--path',str(W),'--resolution','480x270','--windowed','--fixed-fps','30','--write-movie',str(D/'native.avi'),'--log-file',str(D/'engine.log')]
record={'command':cmd,'runtime_hashes':{p:hashlib.sha256((W/p).read_bytes()).hexdigest() for p in ['src/core/main.gd','src/systems/atmosphere_warmup.gd']}}
try:
    with (D/'stdout.txt').open('w') as f:r=subprocess.run(cmd,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=90)
    record['exit']=r.returncode
finally:override.rename(D/'observer-override.cfg')
(D/'command.json').write_text(json.dumps(record,indent=2))
ffmpeg=shutil.which('ffmpeg')
if not ffmpeg:
    found=list((R/'.tools').glob('ffmpeg*/**/ffmpeg.exe'));ffmpeg=str(found[0]) if found else None
if ffmpeg and r.returncode==0:
    subprocess.run([ffmpeg,'-v','error','-i',str(D/'native.avi'),'-c:v','libx264','-crf','15','-pix_fmt','yuv420p','-c:a','aac','-b:a','192k',str(D/'startup.mp4')],check=True)
    subprocess.run([ffmpeg,'-v','error','-i',str(D/'native.avi'),'-vn','-c:a','flac',str(D/'startup.flac')],check=True)
print('production-media',record['exit'],'ffmpeg',ffmpeg)
