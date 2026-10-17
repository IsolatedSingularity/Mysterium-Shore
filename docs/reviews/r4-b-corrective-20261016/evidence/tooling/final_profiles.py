from pathlib import Path
import os,subprocess,sys
O=Path(__file__).parent;W=O.parents[2]
harness=str(W/'tests/integration/r4b_targeted_route.gd')
cases=[('baseline-target-valid',True,False,2),('final-target-normal',False,False,2),('baseline-disabled-valid',True,True,1),('final-disabled-repeat',False,True,1)]
for name,baseline,disabled,visits in cases:
    env=os.environ.copy()
    for key in ['R4B_TARGET_DIAG','R4B_DIAGNOSTIC_CACHE']:env.pop(key,None)
    env['R4B_TARGET_VISITS']=str(visits)
    if disabled:env['R4B_DIAGNOSTIC_CACHE']='1'
    args=['--script',harness,'--resolution','1280x720','--windowed']
    if baseline:args=['--path',str(W/'artifacts/qa/r4b-repair/baseline-source'),*args]
    subprocess.run([sys.executable,str(O/'run.py'),name,*args],env=env,check=True)
