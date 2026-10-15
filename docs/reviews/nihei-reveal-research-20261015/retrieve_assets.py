"""Retrieve public candidate metadata and glTF descriptors, never install/import."""
import json,urllib.request,pathlib,hashlib,datetime
HERE=pathlib.Path(__file__).resolve().parent/'asset-evidence';HERE.mkdir(exist_ok=True)
def get(url,path):
    req=urllib.request.Request(url,headers={'User-Agent':'MysteriumShore-DesignResearch/1.0'})
    with urllib.request.urlopen(req,timeout=30) as r:
        b=r.read();meta={'url':url,'resolved_url':r.url,'status':r.status,'bytes':len(b),'sha256':hashlib.sha256(b).hexdigest()}
    path.write_bytes(b);return b,meta
record=[]
for name in ['modular_factory_facade','overhead_crane','concrete_wall_007','rusty_metal_sheet']:
    for kind in ['info','files']:
        b,m=get(f'https://api.polyhaven.com/{kind}/{name}',HERE/f'{name}-{kind}.json');record.append(m)
        data=json.loads(b)
        if kind=='info': print(name,{k:data.get(k) for k in ['authors','dimensions','poly_count','scale','license','revision']})
        elif 'gltf' in data:
            choice=data['gltf']['1k']['gltf']
            b,m=get(choice['url'],HERE/f'{name}-1k.gltf.json');record.append(m)
            gltf=json.loads(b);print(name,'gltf',len(gltf.get('meshes',[])),'meshes',len(gltf.get('materials',[])),'materials','external buffers',len(gltf.get('buffers',[])))
    print(name,'public retrieval completed')
(HERE/'retrieval.json').write_text(json.dumps({'retrieved_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'authentication':'none; public HTTP requests','records':record},indent=2))
