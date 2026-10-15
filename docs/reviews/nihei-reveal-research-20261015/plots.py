"""Dependency-free SVG data plots. No renderer pixels are modified."""
import json,math,pathlib,html
H=pathlib.Path(__file__).resolve().parent
g=json.loads((H/'evidence/siting/oriented/geometry.json').read_text())
c=json.loads((H/'evidence/siting/oriented/comparison.json').read_text())['sites'][0]
pre=json.loads((H/'evidence/siting/preflight/comparison.json').read_text())
def start(w,h,title):
    return [f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><rect width="100%" height="100%" fill="#f7f6f1"/><g font-family="Arial" fill="#14282e"><text x="28" y="32" font-size="20">{html.escape(title)}</text>']
def line(s,a,b,col='#62737a',width=1):s.append(f'<path d="M {a[0]:.2f} {a[1]:.2f} L {b[0]:.2f} {b[1]:.2f}" fill="none" stroke="{col}" stroke-width="{width}"/>')
def label(s,p,t,size=12,col='#14282e'):s.append(f'<text x="{p[0]:.2f}" y="{p[1]:.2f}" font-size="{size}" fill="{col}">{html.escape(t)}</text>')
def circle(s,p,col,r=3):s.append(f'<circle cx="{p[0]:.2f}" cy="{p[1]:.2f}" r="{r}" fill="{col}"/>')
def finish(s,name): (H/name).write_text(''.join(s)+ '</g></svg>',encoding='utf-8')
s=start(900,800,'Measured plan: historical sites and protected route')
def pt(p):return (430+p[0]*2.7,60+(p[2]-90)*2.7)
for a,b in zip(g['route'],g['route'][1:]):line(s,pt(a),pt(b))
for b in g['bearings']:
    for k in ['upper','lower']:circle(s,pt(b[k]),'#c58a4d',1.5)
for site,col in zip(pre['sites'],['#bd3d3a','#b18b28','#24837b']):
    p=pt(site['origin']);circle(s,p,col,6);label(s,(p[0]+8,p[1]-8),site['id'])
yaw=c['yaw'];o=c['origin']
def world(x,z):return [o[0]+math.cos(yaw)*x+math.sin(yaw)*z,o[1],o[2]-math.sin(yaw)*x+math.cos(yaw)*z]
corners=[world(x,z) for x,z in [(-16,-30),(16,-30),(16,8.2),(-16,8.2)]]
for a,b in zip(corners,corners[1:]+corners[:1]):line(s,pt(a),pt(b),'#24837b',2)
for v in c['views']:
    p=pt(v['eye']);circle(s,p,'#3058a0',4);label(s,(p[0]-25,p[1]-12),str(v['t']))
    for r in v['rays']:
        if r['target'] in ['left_abutment','right_abutment']:line(s,p,pt(r['world']),'#7a9fc4')
label(s,(28,680),'Grey: route. Orange: upper/lower bearings. Green: C assembly envelope.')
label(s,(28,703),'World X right, world Z down. Bar = 20 m. Plan collapses every elevation.')
label(s,(28,726),'Apparent plan overlap is NOT a collision result. No new site is proposed.')
line(s,(28,755),(82,755),'#14282e',3);label(s,(92,760),'20 m')
finish(s,'plan.svg')
s=start(1100,550,'Measured sightline sections at the later-east approach')
for n,t in enumerate([.78,.81]):
    v=next(v for v in c['views'] if abs(v['t']-t)<.001);e=v['eye'];ox=55+n*540
    def pr(p):return (ox+math.hypot(p[0]-e[0],p[2]-e[2])*5,95+(-p[1]-45)*6)
    for d in [46,94]:s.append(f'<rect x="{ox}" y="{95+(d-45)*6}" width="480" height="33" fill="#d1d2d1"/>')
    label(s,(ox,70),f'Route t={t}; depth down; distance right')
    for r,col in zip([r for r in v['rays'] if r['target'] in ['portal_center','portal_crown','housing','right_abutment']],['#347a96','#7b609a','#3e876e','#b67d37']):
        line(s,pr(e),pr(r['world']),col,2)
        dy={'right_abutment':-10,'portal_center':10}.get(r['target'],0)
        label(s,(pr(r['world'])[0]+3,pr(r['world'])[1]+dy),r['target'],10)
        if r['hits'] and r['hits'][0]['owner'].startswith('Industrial'):
            hp=pr(r['hits'][0]['at']);circle(s,hp,'#bf3737',5)
    circle(s,pr(e),'#222',5)
    for d in [50,60,70,80,90,100]:label(s,(ox-30,99+(d-45)*6),str(d),10)
    for d in [0,20,40,60,80]:label(s,(ox+d*5,455),str(d)+' m',10)
label(s,(28,495),'Red: first installation hit. Grey: protected collar elevation bands. Each ray uses its own vertical plane.')
label(s,(28,520),'Data from retained mesh traces. No proposed excavation or clearance certification is shown.')
finish(s,'sections.svg')
s=start(1100,520,'Composition hypotheses only: not a render or a dimensioned construction plan')
for ox,title in [(30,'A: asymmetric side cavities (recommended)'),(570,'B: cleared vertical corridor (not selected)')]:
    label(s,(ox,80),title,16)
    s.append(f'<rect x="{ox}" y="100" width="480" height="300" fill="#c3c4c0"/><rect x="{ox+350}" y="95" width="45" height="320" fill="#344c53"/>')
    line(s,(ox,330),(ox+480,330),'#91673c',7)
    label(s,(ox,446),'Retain backbone and every supporting bracket.',13)
s.append('<path d="M 70 305 L 320 305 L 320 155 L 190 125 L 70 155 Z" fill="#182329"/><rect x="434" y="145" width="55" height="115" fill="#182329"/><rect x="146" y="250" width="106" height="45" fill="#54756f"/><path d="M 275 215 L 455 215" stroke="#899a98" stroke-width="10"/>')
label(s,(90,190),'Deep pressure nave',14,'#e5edeb');label(s,(70,480),'Unequal connected voids; detail concentrated at interfaces.',13)
s.append('<rect x="710" y="112" width="130" height="205" fill="#182329"/><path d="M 670 230 L 880 230" stroke="#bb4545" stroke-width="8"/>')
label(s,(590,480),'Clearing support/penstock is outside the safe art-only unlock.',13)
finish(s,'options.svg')
