"""Read-only audit of existing worktrees; writes only into this review packet."""
import hashlib, json, pathlib, subprocess, sys
HERE = pathlib.Path(__file__).resolve().parent
ROOT = pathlib.Path(r'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore')
COLLECTOR = pathlib.Path(r'C:\Users\hunkb\.codex\worktrees\nihei-collector-gallery\Shore')
def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args]).decode('utf-8').strip()
def digest(path):
    return hashlib.file_digest(path.open('rb'), 'sha256').hexdigest()
def snapshot(root):
    paths = git(root, 'ls-files', '-z', '--cached', '--others', '--exclude-standard').split('\0')
    files = {}
    for p in sorted(set(paths)):
        if not p: continue
        f = root / p
        if f.is_file(): files[p] = {'bytes':f.stat().st_size, 'sha256':digest(f)}
    return {'root':str(root), 'head':git(root,'rev-parse','HEAD'),
            'branch':git(root,'branch','--show-current'),
            'status':git(root,'status','--porcelain=v1').splitlines(), 'files':files}
def save(name, data):
    (HERE / name).write_text(json.dumps(data, indent=2)+'\n', encoding='utf-8')
if __name__ == '__main__' and sys.argv[1] == 'start':
    data = {name:snapshot(root) for name,root in [('root',ROOT),('collector',COLLECTOR)]}
    save('preservation-start.json',data)
    evidence = {}
    for folder in ['collector-gallery-20261014','collector-reveal-20261014','collector-siting-20261014']:
        for f in sorted((COLLECTOR/'docs/reviews'/folder).rglob('*')):
            if f.is_file(): evidence[f.relative_to(COLLECTOR).as_posix()] = {'bytes':f.stat().st_size,'sha256':digest(f)}
    save('existing-evidence-inventory.json',evidence)
    print({k:{'head':v['head'],'files':len(v['files']),'status_entries':len(v['status'])} for k,v in data.items()})
    print('Evidence files:',len(evidence))
elif __name__ == '__main__' and sys.argv[1] == 'verify':
    old=json.loads((HERE/'preservation-start.json').read_text())
    report={}
    for name,root in [('root',ROOT),('collector',COLLECTOR)]:
        new=snapshot(root); previous=old[name]
        changed=[p for p,v in previous['files'].items() if new['files'].get(p)!=v]
        added=sorted(set(new['files'])-set(previous['files']))
        report[name]={'head_unchanged':new['head']==previous['head'], 'branch_unchanged':new['branch']==previous['branch'], 'status_unchanged':new['status']==previous['status'], 'checked_files':len(previous['files']), 'changed_or_missing':changed,'added':added}
    save('preservation-final.json',report);print(json.dumps(report,indent=2))
    assert all(v['head_unchanged'] and v['branch_unchanged'] and v['status_unchanged'] and not v['changed_or_missing'] and not v['added'] for v in report.values())
