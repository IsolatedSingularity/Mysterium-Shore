"""Fetch only selected public anatomical source files, never execute source code."""
from pathlib import Path
import urllib.request, json, hashlib
OUT=Path(__file__).resolve().parents[2]/'artifacts/r5a/source-research'
OUT.mkdir(parents=True,exist_ok=True)
def get(url):
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'Mysterium-Shore-asset-research'}),timeout=45) as r:
        return r.read()
for repo,branch in [('hubmapconsortium/ccf-3d-reference-object-library','main'),('makehumancommunity/makehuman','master')]:
    key=repo.split('/')[-1]
    try:
        commit=json.loads(get(f'https://api.github.com/repos/{repo}/commits/{branch}'))['sha']
        tree=json.loads(get(f'https://api.github.com/repos/{repo}/git/trees/{commit}?recursive=1'))
        (OUT/(key+'-tree.json')).write_text(json.dumps(tree,indent=2))
        if key=='ccf-3d-reference-object-library':
            selected=[x for x in tree['tree'] if x['path'] in ['VH_Female/v1.0/Allen_F_Brain_v1.0.glb','VH_Female/v1.4/3d-vh-f-eye-l.glb','VH_Female/v1.4/3d-vh-f-eye-r.glb','LICENSE','LICENSE.txt','README.md'] or ('brain' in x['path'].lower() and x['path'].endswith(('.json','.yaml')))]
        else:
            selected=[x for x in tree['tree'] if x['path'] in ['LICENSE','LICENSE.md','LICENSE.ASSETS.md','makehuman/data/3dobjs/base.obj'] or ('makehuman/data/eyes/' in x['path'] and x['path'].endswith(('.obj','.mhclo','.png','.mhmat','.txt')))]
        ledger=[]
        for x in selected:
            if x['type']!='blob' or x.get('size',0)>15_000_000: continue
            p=x['path'];url=f'https://raw.githubusercontent.com/{repo}/{commit}/{p}'
            data=get(url); dest=OUT/key/p;dest.parent.mkdir(parents=True,exist_ok=True);dest.write_bytes(data)
            ledger.append({'path':p,'url':url,'bytes':len(data),'sha256':hashlib.sha256(data).hexdigest()})
        (OUT/(key+'-ledger.json')).write_text(json.dumps({'repo':repo,'commit':commit,'files':ledger},indent=2))
        print(key,commit,[(x['path'],x['bytes']) for x in ledger])
    except Exception as e:
        print(key,'FAILED',repr(e))
