"""Read CPU times for named threads of our one Godot QA process. No injection/DSP."""
import ctypes as c
from ctypes import wintypes as w
import json
import os
from pathlib import Path
import subprocess
import time

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'artifacts/r6a-outdoor-audio'
ENGINE=ROOT.parents[1]/'.tools/godot/Godot_v4.7.1-stable_win64.exe'
K=c.WinDLL('kernel32',use_last_error=True)

class ThreadEntry(c.Structure):
    _fields_=[('dwSize',w.DWORD),('cntUsage',w.DWORD),('th32ThreadID',w.DWORD),
              ('th32OwnerProcessID',w.DWORD),('tpBasePri',w.LONG),('tpDeltaPri',w.LONG),('dwFlags',w.DWORD)]

K.CreateToolhelp32Snapshot.argtypes=[w.DWORD,w.DWORD];K.CreateToolhelp32Snapshot.restype=w.HANDLE
K.Thread32First.argtypes=[w.HANDLE,c.POINTER(ThreadEntry)]
K.Thread32Next.argtypes=[w.HANDLE,c.POINTER(ThreadEntry)]
K.OpenThread.argtypes=[w.DWORD,w.BOOL,w.DWORD];K.OpenThread.restype=w.HANDLE
K.CloseHandle.argtypes=[w.HANDLE]
K.GetThreadTimes.argtypes=[w.HANDLE,*([c.POINTER(w.FILETIME)]*4)]
K.GetThreadDescription.argtypes=[w.HANDLE,c.POINTER(c.c_wchar_p)];K.GetThreadDescription.restype=w.LONG
K.LocalFree.argtypes=[c.c_void_p];K.LocalFree.restype=c.c_void_p

def snapshot(pid):
    result={};snap=K.CreateToolhelp32Snapshot(4,0)
    if snap==c.c_void_p(-1).value:raise c.WinError(c.get_last_error())
    entry=ThreadEntry();entry.dwSize=c.sizeof(entry)
    try:
        ok=K.Thread32First(snap,c.byref(entry))
        while ok:
            if entry.th32OwnerProcessID==pid:
                handle=K.OpenThread(0x800,False,entry.th32ThreadID)
                if handle:
                    try:
                        name=c.c_wchar_p();text=''
                        if K.GetThreadDescription(handle,c.byref(name))==0:
                            text=name.value or '';K.LocalFree(c.cast(name,c.c_void_p))
                        times=[w.FILETIME() for _ in range(4)]
                        if K.GetThreadTimes(handle,*[c.byref(t) for t in times]):
                            seconds=sum((t.dwHighDateTime<<32)+t.dwLowDateTime for t in times[2:])/1e7
                            result[str(entry.th32ThreadID)]={'name':text,'cpu_seconds':seconds}
                    finally:K.CloseHandle(handle)
            ok=K.Thread32Next(snap,c.byref(entry))
    finally:K.CloseHandle(snap)
    return result

def main():
    env=os.environ.copy();env['APPDATA']=str(OUT/'profile');env['LOCALAPPDATA']=env['APPDATA']
    command=[str(ENGINE),'--path',str(ROOT),'--script','tests/integration/r6a_runtime_checks.gd',
             '--resolution','960x540','--audio-driver','WASAPI','--','--perf-only']
    proc=subprocess.Popen(command,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,env=env,cwd=ROOT,creationflags=subprocess.CREATE_NO_WINDOW)
    before=after={};start=end=None;errors=[]
    with (OUT/'isolated-performance.log').open('w') as log:
        for line in proc.stdout:
            log.write(line);log.flush()
            if 'R6A_TIMING_BEGIN' in line:
                start=time.perf_counter()
                try:before=snapshot(proc.pid)
                except OSError as e:errors.append(str(e))
            if 'R6A_TIMING_END' in line:
                end=time.perf_counter()
                try:after=snapshot(proc.pid)
                except OSError as e:errors.append(str(e))
    code=proc.wait();rows=[]
    if start and end:
        for tid,b in before.items():
            if tid not in after:continue
            delta=after[tid]['cpu_seconds']-b['cpu_seconds']
            rows.append(dict(thread_id=tid,name=b['name'],cpu_seconds=delta,percent_one_logical_core=delta/(end-start)*100))
    result=dict(exit_code=code,wall_seconds=end-start if start and end else None,threads=rows,
                audio_named_threads=[x for x in rows if 'audio' in x['name'].lower()],errors=errors,
                limits='OS cumulative kernel+user thread time over this short window; includes driver/mixer work, not per-effect attribution. Empty names do not identify audio threads. Timer quantization limits small deltas.')
    (OUT/'thread-cpu.json').write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps({k:v for k,v in result.items() if k!='threads'},indent=2))
    raise SystemExit(code)

if __name__=='__main__':main()
