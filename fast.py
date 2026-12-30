# Aperçus rapides : python3 fast.py sortie.png "ex,ey,ez>ax,ay,az,fov" ... (coordonnées de /tmp/g.txt)
import numpy as np,ctypes,sys
from PIL import Image
lib=ctypes.CDLL('/tmp/rr/r.so'); P=lambda a:a.ctypes.data_as(ctypes.POINTER(ctypes.c_float))
def load(path='/tmp/g.txt',near=None,reach=1e9):
    box=[];oth=[];HR=[]
    Q=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
    S=np.array([[x,y,z] for x in(-1,1) for y in(-1,1) for z in(-1,1)],float)
    kinds={}
    for l in open(path):
        w=l.split()
        if w and w[0]=='H':HR.append((float(w[1]),w[2:]))
        if not w or w[0] not in('P','T'):continue
        if w[0]=='P':
            if near and abs(float(w[4])-near[0])+abs(float(w[6])-near[1])>reach:continue
            t=w[19]; t='E' if 'Oeuf' in t or 'Ball' in t else 'C' if 'Cyl' in t else 'K' if 'Corner' in t else 'W' if 'Wedge' in t else 'B'
            kinds.setdefault(t,[]).append([float(q) for q in w[1:19]])
        else:
            x,y,z,h,r=map(float,w[1:6]); c=(112,134,76) if 'Grass' in l else (70,62,68) if 'Basalt' in l else (236,240,246) if 'Snow' in l else (176,170,158) if 'Lime' in l else (128,122,116)
            if near and abs(x-near[0])+abs(z-near[1])>reach+r:continue
            kinds.setdefault('Tc',[]).append([h,2*r,2*r,x,y,z,0,1,0,-1,0,0,0,0,1,*c])
    def sphere():
        k,rn=10,[-1,-.75,-.3,.3,.75,1];V=[]
        pt=lambda i,j:(rn[i],np.cos(j/k*2*np.pi)*np.sqrt(max(0,1-rn[i]**2)),np.sin(j/k*2*np.pi)*np.sqrt(max(0,1-rn[i]**2)))
        for i in range(5):
            for j in range(k):V+=[(pt(i,j),pt(i,j+1),pt(i+1,j+1)),(pt(i,j),pt(i+1,j+1),pt(i+1,j))]
        return np.array(V)
    def cyl(k=14):
        p=lambda x,j:(x,np.cos(j/k*2*np.pi),np.sin(j/k*2*np.pi));V=[]
        for j in range(k):V+=[(p(-1,j),p(-1,j+1),p(1,j+1)),(p(-1,j),p(1,j+1),p(1,j)),((1,0,0),p(1,j),p(1,j+1)),((-1,0,0),p(-1,j),p(-1,j+1))]
        return np.array(V)
    fan=lambda v,F:np.array([(v[f[0]],v[f[i]],v[f[i+1]]) for f in F for i in range(1,len(f)-1)],float)
    we=[(x,y,z) for x in(-1,1) for y,z in((-1,-1),(-1,1),(1,1))]; ck=[(-1,-1,-1),(1,-1,-1),(1,-1,1),(-1,-1,1),(1,1,-1)]
    U={'B':fan(S,Q),'W':fan(we,((0,1,2),(3,4,5),(0,1,4,3),(1,2,5,4),(0,2,5,3))),'K':fan(ck,((0,1,2,3),(0,1,4),(1,2,4),(2,3,4),(3,0,4))),'E':sphere(),'C':cyl(),'Tc':cyl(22)}
    out=[]
    for t,rows in kinds.items():
        A=np.array(rows);u=U[t] # n,3,3
        s=A[:,:3]/2;p=A[:,3:6];R=A[:,6:15].reshape(-1,3,3)
        L=u[None]*s[:,None,None,:]; X=np.einsum('ntvi,nij->ntvj',L,R)+p[:,None,None,:]
        N=np.cross(X[:,:,1]-X[:,:,0],X[:,:,2]-X[:,:,0]);N/=np.linalg.norm(N,axis=2)[...,None]+1e-9
        flip=np.sign(np.einsum('nti,nti->nt',N,X.mean(2)-p[:,None])+1e-9);N*=flip[...,None]
        sun=np.array([-.45,.75,-.48]);sun/=np.linalg.norm(sun);sh=.5+.2*np.maximum(0,N[...,1])+.42*np.maximum(0,N@sun)
        c=A[:,None,15:18]*sh[...,None]
        out.append(np.concatenate([X.reshape(X.shape[0],X.shape[1],9),c],2).reshape(-1,12))
    if HR:
        rows=HR
        COL=dict(Grass=(112,134,76),LeafyGrass=(90,118,66),Ground=(156,132,100),Sand=(214,186,134),Sandstone=(168,104,74),Rock=(126,120,114),Basalt=(62,54,58),Mud=(96,78,66),Limestone=(172,166,152),Glacier=(214,232,244),Slate=(94,96,104),Snow=(238,242,248),Route=(178,148,110),Glace=(206,228,242))
        X=np.array([r[0] for r in rows])+4000;Z=-3150+16*np.arange(len(rows[0][1]));H=np.array([[float(q.split(':')[0]) for q in r[1]] for r in rows]);K=np.array([[COL.get(q.split(':')[1],(200,0,200)) for q in r[1]] for r in rows],float)
        ix=np.arange(len(X)-1) if not near else np.where(abs(X[:-1]-near[0])<reach*1.6)[0];iz=np.arange(len(Z)-1) if not near else np.where(abs(Z[:-1]-near[1])<reach*1.6)[0]
        I,J=np.meshgrid(ix,iz,indexing='ij');I=I.ravel();J=J.ravel()
        pt=lambda a,b:np.stack([X[a],H[a,b],Z[b]],1)
        for q in(((0,0),(1,0),(1,1)),((0,0),(1,1),(0,1))):
            t=np.stack([pt(I+a,J+b) for a,b in q],1);N=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]);N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;N*=np.sign(N[:,1])[:,None]
            sun=np.array([-.45,.75,-.48]);sun/=np.linalg.norm(sun);sh=.5+.2*np.maximum(0,N[:,1])+.42*np.maximum(0,N@sun)
            out.append(np.concatenate([t.reshape(-1,9),K[I,J]*sh[:,None]],1))
        x0,x1,z0,z1=X[ix[0]],X[ix[-1]+1],Z[iz[0]],Z[iz[-1]+1]
        out.append(np.array([[x0,-2,z0,x1,-2,z0,x1,-2,z1,60,122,140],[x0,-2,z0,x1,-2,z1,x0,-2,z1,60,122,140]],float))
    return np.concatenate(out).astype('float32')
def view(T,eye,at,W=1000,H=600,fov=60,ss=2):
    W*=ss;H*=ss;e=np.array(eye,'float32');f=np.array(at,'float32')-e;f/=np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    r,u,f=[np.ascontiguousarray(q,'float32') for q in(r,u,f)]
    img=np.zeros((H,W,3),'float32')+np.array([205,216,230],'float32');zb=np.zeros((H,W),'float32')
    lib.render(P(T),len(T),P(e),P(r),P(u),P(f),W,H,ctypes.c_float(H/2/np.tan(np.radians(fov/2))),P(img),P(zb))
    return Image.fromarray(img.clip(0,255).astype('uint8')).resize((W//ss,H//ss),Image.LANCZOS)
