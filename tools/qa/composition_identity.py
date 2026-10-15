"""Study-only provenance; never writes to either preserved worktree."""
import pathlib, importlib.util, json, subprocess, hashlib, sys
ROOT=pathlib.Path(__file__).resolve().parents[2]
MAIN=ROOT.parents[1]
PACK=ROOT/'docs/reviews/nihei-composition-20261015'
PACK.mkdir(parents=True,exist_ok=True)
spec=importlib.util.spec_from_file_location('audit', MAIN/'artifacts/nihei-reveal-research/docs/reviews/nihei-reveal-research-20261015/audit.py')
audit=importlib.util.module_from_spec(spec);spec.loader.exec_module(audit)
data={name:audit.snapshot(root) for name,root in [('root',MAIN),('collector',audit.COLLECTOR)]}
if sys.argv[-1]=='start':
 (PACK/'preservation-start.json').write_text(json.dumps(data,indent=2))
 for name in ['AGENTS.md','MASTER_CONTEXT.md','docs/ROADMAP.md','docs/ROADMAP_DECISION_2026_10_15.md','docs/roadmap_status.json','docs/R3_NIHEI_ARCHITECTURE_RESET_2026_10_15.md']:
  dst=PACK/'authority'/name;dst.parent.mkdir(parents=True,exist_ok=True)
  dst.write_bytes(subprocess.check_output(['git','show','c7f6fc3f481818babdfdf9180b826ec005dd9e0e:'+name],cwd=ROOT))
else:
 old=json.loads((PACK/'preservation-start.json').read_text())
 result={n:{'head_same':v['head']==old[n]['head'],'status_same':v['status']==old[n]['status'],'changed':[p for p,x in old[n]['files'].items() if v['files'].get(p)!=x],'added':sorted(set(v['files'])-set(old[n]['files']))} for n,v in data.items()}
 (PACK/'preservation-final.json').write_text(json.dumps(result,indent=2));print(result)
print({n:{'head':v['head'],'files':len(v['files']),'status':len(v['status'])} for n,v in data.items()})
