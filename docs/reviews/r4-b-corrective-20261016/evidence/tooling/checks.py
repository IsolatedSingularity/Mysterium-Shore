from pathlib import Path
import subprocess,sys,os,json
O=Path(__file__).parent
cases=[('parser',['--headless','--editor','--import'],{}),
       ('startup-default',['--script','tests/integration/r4b_startup_state.gd'],{}),
       ('startup-advanced-valid',['--script','tests/integration/r4b_startup_state.gd'],{'R4B_RNG_ADVANCE':'17'}),
       ('startup-headless',['--headless','--script','tests/integration/r4b_startup_state.gd'],{}),
       ('startup-cancel',['--script','tests/integration/r4b_startup_state.gd'],{'R4B_STARTUP_CANCEL':'1'}),
       ('startup-cancel-light',['--script','tests/integration/r4b_startup_state.gd'],{'R4B_STARTUP_CANCEL':'1','R4B_STARTUP_CANCEL_LIGHT':'1'}),
       ('startup-watchdog',['--script','tests/integration/r4b_startup_state.gd'],{'R4B_STARTUP_CANCEL':'1','R4B_STARTUP_ERROR':'1'}),
       ('production-smoke',['--resolution','1280x720','--windowed','--','--smoke-test'],{}),
       ('weather-intended',['--headless','--script','tests/integration/r4b_safety.gd'],{}),
       ('weather-conservative',['--headless','--script','tests/integration/r4b_safety.gd','--','--atmosphere=conservative'],{}),
       ('water-response',['--headless','--script','tests/integration/water_response_test.gd'],{}),
       ('integrated-water',['--headless','--script','tests/integration/old_b_integrated_water.gd'],{}),
       ('hydra',['--headless','--script','tests/integration/hydra_duet_test.gd'],{})]
results=[]
for name,args,extra in cases:
    env=os.environ.copy();env.update(extra)
    subprocess.run([sys.executable,str(O/'run.py'),name,*args],env=env,check=True)
    r=json.loads((O/name/'command.json').read_text());results.append({'name':name,'exit':r['exit']})
    (O/'checks.json').write_text(json.dumps(results,indent=2))
