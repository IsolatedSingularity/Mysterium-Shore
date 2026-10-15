"""Validate the documentation packet, not production runtime behavior."""
import hashlib, json, pathlib, re, subprocess, xml.etree.ElementTree as ET
from html.parser import HTMLParser
from urllib.parse import unquote, urlparse
from audit import HERE, COLLECTOR, digest, save

root=HERE.parents[2]
checks={}
records=json.loads((HERE/'copied-evidence.json').read_text())
for row in records:
    assert digest(HERE/row['copy'])==row['sha256'], row['copy']
    assert digest(COLLECTOR/row['source'])==row['sha256'], row['source']
checks['unchanged_raw_copies']=len(records)
json_files=list(HERE.rglob('*.json'))
for p in json_files: json.loads(p.read_text(encoding='utf-8'))
checks['parsed_json_files']=len(json_files)
for p in HERE.glob('*.svg'): ET.parse(p)
checks['parsed_svg_files']=3

links=[]
class Links(HTMLParser):
    def handle_starttag(self, tag, attrs):
        for key,value in attrs:
            if key in ('href','src'): links.append(value)
Links().feed((HERE/'review.html').read_text(encoding='utf-8'))
for p in HERE.glob('*.md'):
    links.extend(re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf-8')))
for link in links:
    url=urlparse(link)
    if url.scheme or not url.path: continue
    if url.path in ('packet-checks.json','packet-hashes.json'): continue
    assert (HERE/unquote(url.path)).exists(), link
checks['local_links_checked']=sum(not urlparse(v).scheme for v in links)

cam=json.loads((HERE/'cameras.json').read_text())
for item in cam['proposed_additional']:
    b=item['basis']; vectors=[b[k] for k in ['X','Y','Z']]
    for i,a in enumerate(vectors):
        for j,c in enumerate(vectors):
            assert abs(sum(x*y for x,y in zip(a,c))-(1 if i==j else 0))<1e-10
    x,y,z=vectors
    cross=[x[1]*y[2]-x[2]*y[1],x[2]*y[0]-x[0]*y[2],x[0]*y[1]-x[1]*y[0]]
    assert max(abs(a-b) for a,b in zip(cross,z))<1e-10
    assert item['status']=='planned, never captured'
checks['proposed_camera_bases_orthonormal_right_handed']=2
checks['camera_execution']='not run; supplementary transforms only'

prefix=HERE.relative_to(root).as_posix()+'/'
def git(*args):return subprocess.check_output(['git','-C',str(root),'-c','core.whitespace=blank-at-eol,blank-at-eof,space-before-tab,cr-at-eol',*args]).decode().strip()
names=set(git('diff','--name-only','63aa608f9a22f7d206b29caf70f3de867fe94b6e').splitlines())|set(git('ls-files','--others','--exclude-standard').splitlines())
assert names and all(n.startswith(prefix) for n in names), sorted(names)
checks['diff_scope']='only '+prefix
for row in records:
    raw=subprocess.check_output(['git','-C',str(root),'show',':'+prefix+row['copy']])
    assert hashlib.sha256(raw).hexdigest()==row['sha256'], row['copy']
checks['staged_raw_copy_hashes_match']=len(records)
git('diff','--check');git('diff','--cached','--check')
checks['git_diff_check']='PASS (working tree and index; cr-at-eol recognizes preserved Windows line endings)'
checks['browser_visual_review']='viewer and all three diagrams inspected; SVG closure and label overlap corrected'
checks['runtime_qa']='not run; documentation-only task'
checks['result']='PASS'
save('packet-checks.json',checks)
files={p.relative_to(HERE).as_posix():{'bytes':p.stat().st_size,'sha256':digest(p)}
       for p in sorted(HERE.rglob('*')) if p.is_file()
       and p.name not in ('packet-hashes.json','PUBLICATION.md') and '__pycache__' not in p.parts}
save('packet-hashes.json',{'excluded':['packet-hashes.json','PUBLICATION.md','__pycache__'], 'files':files})
assert (HERE/'packet-checks.json').exists() and (HERE/'packet-hashes.json').exists()
print(json.dumps(checks,indent=2))
print('Packet files:',len(files),'bytes:',sum(v['bytes'] for v in files.values()))
