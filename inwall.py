# Habitants des plaines : personne dans un mur, personne en l'air
import re,subprocess,numpy as np
s=open('/tmp/fo.lua').read(); i=s.index('local bad,counts')
s=s[:i]+'''for i,w in Folk.List do for _,t in {330,700,960,980,1000,1100} do local c,_,k,a=Folk.Where(w,t+5000*1200) if c then local p=c.Position print("F",i,(w.Job:gsub(" ","_")),t,p.X,p.Y,p.Z,k and "marche" or a or "?") end end end end'''
open('/tmp/fw.lua','w').write(s); out=subprocess.run(['/home/user/luau/luau','/tmp/fw.lua'],capture_output=True,text=True,timeout=55); print(out.stderr[:300])

import sys
P=[]
for l in open('/tmp/g.txt'):
    if l.startswith('P '):
        a=l.split()
        if a[-1]=='1':P.append([float(x) for x in a[1:16]])
P=np.array(P);S,C,R=P[:,:3]/2,P[:,3:6],P[:,6:15].reshape(-1,3,3)
rad=np.linalg.norm(S,axis=1)
HR=[(float(l.split()[1]),[float(q.split(':')[0]) for q in l.split()[2:]]) for l in open('/tmp/g.txt') if l.startswith('H ')]
X0=HR[0][0];HH=np.array([h[1] for h in HR])
def soil(x,z):
    u=(x-4000-X0)/16;v=(z+3150)/16
    if not(0<=u<HH.shape[0]-1 and 0<=v<HH.shape[1]-1):return -99
    a,b=int(u),int(v);u-=a;v-=b
    return (HH[a,b]*(1-u)+HH[a+1,b]*u)*(1-v)+(HH[a,b+1]*(1-u)+HH[a+1,b+1]*u)*v
from collections import Counter,defaultdict
grid=defaultdict(list)
ext=np.einsum('nij,ni->nj',np.abs(R),S)
for k in range(len(P)):
    if ext[k].max()>900:continue
    for a in range(int((C[k,0]-ext[k,0])//40),int((C[k,0]+ext[k,0])//40)+1):
        for b in range(int((C[k,2]-ext[k,2])//40),int((C[k,2]+ext[k,2])//40)+1):grid[a,b].append(k)
grid={k:np.array(v) for k,v in grid.items()}
bad=Counter();ex={};n=0
for l in out.stdout.splitlines():
    a=l.split()
    if a[0]!='F':continue
    n+=1;p=np.array(list(map(float,a[4:7])))
    I=grid.get((int(p[0]//40),int(p[2]//40)),np.array([],int))
    I=I[np.abs(C[I]-p).max(1)<ext[I].max(1)+12] if len(I) else I
    def inside(q):
        if not len(I):return np.array([False])
        return (np.abs(np.einsum('nij,nj->ni',R[I],q-C[I]))<S[I]-.06).all(1)
    up=inside(p+[0,2.6,0])
    k=None
    if up.any():k='mur';w=(S[I[np.where(up)[0][0]]]*2).round(1).tolist()
    else:
        g=min([h for h in np.arange(0,9,.1) if inside(p-[0,h,0]).any()][:1]+[max(0,p[1]-soil(p[0],p[2]))]);w=round(float(g),2)
        if g>1.1:k='air'
    if k:
        key=(k,a[2]);bad[key]+=1;ex.setdefault(key,(a[1],a[3],a[7],p.round(1).tolist(),w))
print(n,'positions,',sum(bad.values()),'suspectes')
for k,v in bad.most_common(30):print(v,k,ex[k])
