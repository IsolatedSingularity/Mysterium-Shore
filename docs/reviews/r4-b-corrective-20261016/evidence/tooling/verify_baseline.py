from pathlib import Path
import hashlib, json, tarfile, subprocess, shutil
O=Path(__file__).parent;W=O.parents[2];R=W.parent.parent;B=W/'artifacts/qa/r4b-repair/baseline-source'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
original=json.loads((O/'before.json').read_text())
# The initial status helper stripped one leading space before the first status
# row. Recover that first untouched import sidecar explicitly; no source edits.
name='assets/audio/abyss/abyss_wind.wav.import'
if name not in original['saved']:
    dest=O/'recovery'/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(W/name,dest)
    original['saved'][name]=sha(dest)
    original['audit_note']='First status leading space repaired; first import sidecar separately retained before any import.'
    (O/'before.json').write_text(json.dumps(original,indent=2))
records=[];bad=[]
with tarfile.open(W/'artifacts/qa/r4b-repair/baseline-source.tar') as t:
    commit=t.pax_headers.get('comment')
    for m in t.getmembers():
        if not m.isfile():continue
        raw=t.extractfile(m).read();p=B/m.name
        actual=p.read_bytes() if p.exists() else b''
        same=actual==raw
        newline=actual.replace(b'\r\n',b'\n')==raw.replace(b'\r\n',b'\n')
        records.append({'path':m.name,'archive_sha256':hashlib.sha256(raw).hexdigest(),'disk_sha256':hashlib.sha256(actual).hexdigest(),'equal':same,'newline_equal':newline})
        if not newline:bad.append(m.name)
result={'archive_commit':commit,'expected_main':'941703f7bee4075e1a87e4822162bc35ccc9bccb','files':len(records),'mismatches':bad,'records':records}
(O/'baseline-identity.json').write_text(json.dumps(result,indent=2));print({k:v for k,v in result.items() if k!='records'})
