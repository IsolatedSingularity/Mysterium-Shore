from pathlib import Path
import hashlib,json,subprocess
O=Path(__file__).parent;W=O.parents[2];R=W.parent.parent
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1048576),b''):h.update(b)
    return h.hexdigest()
def git(*a,cwd=W):return subprocess.check_output(['git',*a],cwd=cwd,text=True).strip()
b=json.loads((O/'before.json').read_text());protected=json.loads((R/'artifacts/storage-cleanup-20261016/protected-before.json').read_text());archives=json.loads((R/'artifacts/storage-cleanup-20261016/logs.json').read_text())
installed={n:sha(R/n) for n in b['installed']}
rollback=R/'artifacts/main-consolidation-20261016/recovery/installed'
backup_hashes={str(p.relative_to(R)):sha(p) for p in rollback.rglob('*') if p.is_file()}
bat_backup=R/'artifacts/main-consolidation-20261016/recovery/root-files/Launch_Mysterium_Shore.bat'
backup_hashes[str(bat_backup.relative_to(R))]=sha(bat_backup)
old_packets=git('diff','48ff51d','--','docs/reviews/r4-b-atmosphere-20261016','docs/reviews/r4-b-startup-repair-20261016')
record={'protected_count':len(protected),'protected_mismatches':[p for p,h in protected.items() if not (R/p).is_file() or sha(R/p)!=h],'archive_count':len(archives),'archive_mismatches':[x['archive'] for x in archives if sha(Path(x['archive']))!=x['archive_sha256']],'preexisting_task_count':len(b['saved']),'preexisting_task_changed':[p for p,h in b['saved'].items() if not (W/p).is_file() or sha(W/p)!=h],'recovery_mismatches':[p for p,h in b['saved'].items() if sha(O/'recovery'/p)!=h],'root_head':git('rev-parse','HEAD',cwd=R),'root_status_unchanged':git('status','--porcelain=v1',cwd=R)==b['root_status'],'installed':installed,'installed_unchanged':installed==b['installed'],'rollback_hashes':backup_hashes,'rollback_matches_installed_exe':any(h==installed['artifacts/releases/windows/MysteriumShore.exe'] for h in backup_hashes.values()),'worktrees':git('worktree','list','--porcelain'),'old_packets_diff':old_packets,'active_override':(W/'override.cfg').exists(),'baseline_override':(W/'artifacts/qa/r4b-repair/baseline-source/override.cfg').exists(),'source_commit':git('rev-parse','HEAD'),'runtime_diff':git('diff','48ff51d','--name-only','--','src','shaders','assets','scenes','project.godot')}
record['worktree_paths_unchanged']=[s for s in record['worktrees'].splitlines() if s.startswith('worktree ')]==[s for s in b['worktrees'].splitlines() if s.startswith('worktree ')]
record['worktree_count']=sum(s.startswith('worktree ') for s in record['worktrees'].splitlines())
record['rollback_matches_installed_bat']=sha(bat_backup)==installed['Launch_Mysterium_Shore.bat']
(O/'protection.json').write_text(json.dumps(record,indent=2))
print(json.dumps({k:v for k,v in record.items() if k not in ['worktrees','runtime_diff','rollback_hashes']},indent=2))
