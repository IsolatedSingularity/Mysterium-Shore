from pathlib import Path
import json,math
O=Path(__file__).parent
def stats(rows,columns):
    ix=columns.index('wall_ms');times=sorted(r[ix] for r in rows)
    return {'n':len(rows),'p50':times[math.ceil(len(times)*.5)-1],'p95':times[math.ceil(len(times)*.95)-1],'p99':times[math.ceil(len(times)*.99)-1],'max':times[-1],'over16_67':sum(t>16.67 for t in times),'over33_3':sum(t>33.3 for t in times),'over100':sum(t>100 for t in times),'outliers':[dict(zip(columns,r)) for r in rows if r[ix]>33.3]}
summary={}
for p in O.glob('*/profile.json'):
    d=json.loads(p.read_text());c=d['columns'];groups={}
    for row in d['frames']:groups.setdefault(str(row[0])+'/'+str(row[1]),[]).append(row)
    s={'all':stats(d['frames'],c),'windows':{k:stats(v,c) for k,v in groups.items()},'failures':d.get('failures'),'info':d['info']}
    summary[p.parent.name]=s
for p in O.glob('*/route/result.json'):
    d=json.loads(p.read_text());c=['section','wall_ms','position'];groups={}
    for row in d['frames']:groups.setdefault(row[0],[]).append(row)
    interactive=[r for r in d['frames'] if r[0]!='startup']
    summary[p.parent.parent.name]={'all':stats(d['frames'],c),'interactive':stats(interactive,c),'windows':{k:stats(v,c) for k,v in groups.items()},'passed':d['passed'],'ticks':d['ticks'],'stages':d['stages'],'wall_seconds':sum(r[1] for r in d['frames'])/1000,'method':d['policy']}
(O/'timing-summary.json').write_text(json.dumps(summary,indent=2))
for name,s in summary.items():
    print(name,json.dumps(s['all']))
    for label,w in s['windows'].items():print(label,json.dumps({k:v for k,v in w.items() if k!='outliers'}))
