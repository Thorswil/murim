# Planche d'un domaine : python3 dom.py Id "x,y,z>x,y,z,fov" ... (repère du domaine)
import sys,numpy as np
from fast import *
import re as _r
D={m[0]:(float(m[1]),float(m[2]),float(m[3])) for m in _r.findall(r'Id = "(\w+)".*?X = (-?\d+), Z = (-?\d+), Y = (-?\d+)',open('/home/user/murim/src/Terre.lua').read())}
def frame(i):
    c=np.array([4000+D[i][0],D[i][2]+.2,D[i][1]]);z=c-np.array([4000,c[1],0]);z/=np.linalg.norm(z);x=np.cross([0,1,0],z);return lambda p:c+x*p[0]+np.array([0,p[1],0])+z*p[2]
def sheet(i,views,out=None,W=900,H=560):
    T=load(near=(4000+D[i][0],D[i][1]),reach=950);f=frame(i);n=len(views);g=Image.new('RGB',(W*min(2,n),H*((n+1)//2)))
    for k,(e,a,v) in enumerate(views):g.paste(view(T,f(e),f(a),W,H,v),((k%2)*W,(k//2)*H))
    g.save(out or '/tmp/d_%s.png'%i)
if __name__=='__main__':
    q=[]
    for s in sys.argv[2:]:
        e,a=s.split('>');a=list(map(float,a.split(',')));q.append((list(map(float,e.split(','))),a[:3],a[3]))
    sheet(sys.argv[1],q)
