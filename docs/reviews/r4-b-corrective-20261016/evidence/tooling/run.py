from pathlib import Path
import subprocess, os, json, sys, time, hashlib
O=Path(__file__).parent;W=O.parents[2];R=W.parent.parent
name=sys.argv[1]; args=sys.argv[2:];D=O/name;D.mkdir(exist_ok=False)
env=os.environ.copy()
env.update(R4B_STARTUP_TEST_OUT=str(D),R4_PROFILE_OUT=str(D),R4_PROFILE_CAP='0',R4_PROFILE_SHORT='0',SHORE_R3_OUT=str(D/'route'),R4B_TARGET_OUT=str(D),R4B_SAFETY_OUT=str(D/'safety.json'),SHORE_R2_RESULT=str(D/'result.json'))
cmd=[str(R/'.tools/godot/Godot_v4.7.1-stable_win64_console.exe'),'--path',str(W),'--log-file',str(D/'engine.log'),*args]
project=Path(args[args.index('--path')+1]).resolve() if '--path' in args else W
record={'command':cmd,'env':{k:v for k,v in env.items() if k.startswith(('R4','SHORE_'))},'start_unix':time.time(),'source_root':str(project),'runtime_hashes':{p:hashlib.sha256((project/p).read_bytes()).hexdigest() for p in ['src/core/main.gd','src/systems/atmosphere_warmup.gd'] if (project/p).exists()}}
if '--script' in args:
    script=Path(args[args.index('--script')+1]);script=script if script.is_absolute() else project/script
    record['harness_sha256']=hashlib.sha256(script.read_bytes()).hexdigest()
(D/'command.json').write_text(json.dumps(record,indent=2))
override=project/'override.cfg'
disabled=env.get('R4B_DIAGNOSTIC_CACHE')=='1'
if disabled:
    assert not override.exists(), 'Refusing to overwrite existing config'
    override.write_text('[rendering]\nshader_compiler/shader_cache/enabled=false\n')
try:
    with (D/'stdout.txt').open('w') as f:
        try: result=subprocess.run(cmd,env=env,stdout=f,stderr=subprocess.STDOUT,timeout=600);record['exit']=result.returncode
        except subprocess.TimeoutExpired: record['exit']='TIMEOUT'
finally:
    if disabled:override.rename(D/'diagnostic-override.cfg')
record['elapsed_s']=time.time()-record['start_unix'];(D/'command.json').write_text(json.dumps(record,indent=2))
print(name,record['exit'],record['elapsed_s']);print((D/'stdout.txt').read_text()[-1000:])
