"""Download only rights-cleared source maps into review evidence, never runtime."""
import pathlib,json,urllib.request,hashlib,zipfile
H=pathlib.Path(__file__).resolve().parent/'asset-evidence'
records=[]
for name,key in [('modular_factory_facade','trim_01_diff'),('overhead_crane','trim_diff'),('concrete_wall_007','Diffuse'),('rusty_metal_sheet','Diffuse')]:
    data=json.loads((H/f'{name}-files.json').read_text());part=data[key]['1k']['jpg'];url=part['url']
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'MysteriumShore-DesignResearch/1.0'}),timeout=30) as r:b=r.read()
    path=H/f'{name}-{key}-1k.jpg';path.write_bytes(b)
    records.append({'asset':name,'channel':key,'url':url,'local':path.name,'sha256':hashlib.sha256(b).hexdigest(),'bytes':len(b),'license':'CC0-1.0 asset source map; not site example render'})
url='https://ambientcg.com/get?file=Leaking015A_1K-PNG.zip'
try:
    with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'MysteriumShore-DesignResearch/1.0'}),timeout=30) as r:b=r.read();resolved=r.url
    path=H/'Leaking015A_1K-PNG.zip';path.write_bytes(b)
    with zipfile.ZipFile(path) as z:names=z.namelist()
    records.append({'asset':'Leaking015A','url':url,'resolved':resolved,'local':path.name,'sha256':hashlib.sha256(b).hexdigest(),'bytes':len(b),'archive_files':names,'license':'CC0-1.0 per ambientCG license page'})
except Exception as ex:records.append({'asset':'Leaking015A','url':url,'error':str(ex)})
(H/'swatch-retrieval.json').write_text(json.dumps(records,indent=2))
print(json.dumps(records,indent=2))
