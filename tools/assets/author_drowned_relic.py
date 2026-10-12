"""Export the repository-authored forged relic, using only Python's stdlib.

Editable profile in metres; a single closed bevelled extrusion, not assembled
runtime primitives. Counterclockwise glTF faces, Y up. No external source mesh.
"""
import json
import math
from pathlib import Path
import struct

ROOT = Path(__file__).resolve().parents[2]
DEST = ROOT / 'assets/models/drowned_relic'
# Right edge from buried tang to the central tip, then mirror back down.
RIGHT = [(0.42,0),(.64,4),(.67,9),(.87,14),(1.1,17.4),
         (2.0,18.8),(3.7,19.8),(5.2,21.5),(6.3,23.7),(7.05,26.0),
         (6.8,27.5),(5.25,29.6),(5.72,26.1),(5.1,24.0),(4.2,22.5),
         (2.8,21.3),(1.35,20.8),(.66,22.2),(.54,26.2),(.85,28.8),(0,32)]

def cross(a,b,c):
    return (b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0])

def triangulate(poly):
    remaining=list(range(len(poly))); tris=[]
    while len(remaining)>3:
        for k,b in enumerate(remaining):
            a,c=remaining[k-1],remaining[(k+1)%len(remaining)]
            if cross(poly[a],poly[b],poly[c])<=1e-10: continue
            if any(all(cross(poly[u],poly[v],poly[p])>=-1e-9 for u,v in [(a,b),(b,c),(c,a)]) for p in remaining if p not in (a,b,c)): continue
            tris.append((a,b,c)); remaining.pop(k); break
        else: raise ValueError('Non-simple profile')
    return tris+[tuple(remaining)]

def main():
    DEST.mkdir(parents=True,exist_ok=True)
    poly=RIGHT+[(-x,y) for x,y in reversed(RIGHT[:-1])]
    inset=[]
    for i,p in enumerate(poly):
        before,after=poly[i-1],poly[(i+1)%len(poly)]
        e1=(p[0]-before[0],p[1]-before[1]); e2=(after[0]-p[0],after[1]-p[1])
        l1,l2=math.hypot(*e1),math.hypot(*e2)
        n1=(-e1[1]/l1,e1[0]/l1); n2=(-e2[1]/l2,e2[0]/l2)
        denom=max(.2,1+n1[0]*n2[0]+n1[1]*n2[1])
        bevel=min(.12,l1*.12,l2*.12)
        inset.append((p[0]+(n1[0]+n2[0])*bevel/denom,p[1]+(n1[1]+n2[1])*bevel/denom))
    # Four closed rings form flattened diamond-like forged edges.
    verts=[]
    for contour,sign,factor in [(inset,-1,1),(poly,-1,.50),(poly,1,.50),(inset,1,1)]:
        for x,y in contour:
            thickness=.50+.22*math.exp(-((y-19)/5)**2)
            thickness*=min(1,max(.09,(32-y)/2.7))
            verts.append((x,y,sign*thickness*factor))
    n=len(poly); faces=[]
    for ring in range(3):
        for i in range(n):
            j=(i+1)%n; a=ring*n+i; b=ring*n+j; c=(ring+1)*n+i; d=(ring+1)*n+j
            faces.extend([(a,b,c),(b,d,c)])
    for a,b,c in triangulate(inset):
        faces.extend([(c,b,a),(a+3*n,b+3*n,c+3*n)])
    # Require a closed, connected topological surface before splitting normals.
    edges={}
    for tri in faces:
        for a,b in zip(tri,tri[1:]+tri[:1]): edges[tuple(sorted((a,b)))]=edges.get(tuple(sorted((a,b))),0)+1
    assert set(edges.values())=={2}
    positions=[]; normals=[]; uv=[]
    for tri in faces:
        a,b,c=[verts[i] for i in tri]
        u=[b[k]-a[k] for k in range(3)]; v=[c[k]-a[k] for k in range(3)]
        normal=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]]
        length=math.sqrt(sum(t*t for t in normal)); assert length>1e-8
        for p in (a,b,c): positions.extend(p); normals.extend(t/length for t in normal); uv.extend(((p[0]+7.05)/14.1,p[1]/32))
    binary=b''; views=[]; accessors=[]
    for data,width in [(positions,3),(normals,3),(uv,2)]:
        raw=struct.pack('<'+'f'*len(data),*data)
        views.append(dict(buffer=0,byteOffset=len(binary),byteLength=len(raw),target=34962))
        a=dict(bufferView=len(views)-1,componentType=5126,count=len(data)//width,type='VEC'+str(width))
        if not accessors:
            a.update(min=[min(data[k::width]) for k in range(width)],max=[max(data[k::width]) for k in range(width)])
        accessors.append(a); binary+=raw
    gltf=dict(asset=dict(version='2.0',generator='Mysterium Shore author_drowned_relic.py'),
        scene=0,scenes=[dict(nodes=[0])],nodes=[dict(name='DrownedRitualFork',mesh=0)],
        meshes=[dict(name='ConnectedForging',primitives=[dict(attributes=dict(POSITION=0,NORMAL=1,TEXCOORD_0=2),material=0)])],
        materials=[dict(name='BlackenedIron',pbrMetallicRoughness=dict(baseColorFactor=[.10,.115,.112,1],metallicFactor=.72,roughnessFactor=.72))],
        buffers=[dict(byteLength=len(binary))],bufferViews=views,accessors=accessors)
    js=json.dumps(gltf,separators=(',',':')).encode(); js+=b' '*((-len(js))%4)
    glb=struct.pack('<III',0x46546c67,2,12+8+len(js)+8+len(binary))+struct.pack('<II',len(js),0x4e4f534a)+js+struct.pack('<II',len(binary),0x004e4942)+binary
    (DEST/'drowned_relic.glb').write_bytes(glb)
    (DEST/'authored-profile.json').write_text(json.dumps(dict(units='metres',profile=poly,height=32,width=14.1,burial=4,topological_vertices=len(verts),triangles=len(faces),closed_edges=len(edges),source='tools/assets/author_drowned_relic.py',textures='None. Project-owned drowned_iron.gdshader; no third-party mesh.'),indent=2)+'\n')
    print(f'Closed authored GLB: {len(faces)} triangles; {len(glb)} bytes')

if __name__=='__main__': main()
