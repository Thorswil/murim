import numpy as np
from PIL import Image
tris=[];cols=[]
F=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
def poly(v,c):
    for i in range(1,len(v)-1): tris.append((v[0],v[i],v[i+1])); cols.append(c)
for l in open('/tmp/g.txt'):
    w=l.split()
    if w[0] not in 'PT': continue
    if w[0]=='P':
        n=np.array(list(map(float,w[1:19]))); s,p,R=n[:3]/2,n[3:6],n[6:15].reshape(3,3); c=n[15:18]
        if 'Ball' in w[19] or 'Cyl' in w[19]:
            k=10; a=np.arange(k)/k*2*np.pi
            if 'Cyl' in w[19]: rings=[(-1,1),(1,1)]
            else: rings=[(-1,.05),(-.6,.8),(0,1),(.6,.8),(1,.05)]
            V=[[p+R[0]*x*s[0]+R[1]*np.cos(t)*r*s[1]+R[2]*np.sin(t)*r*s[2] for t in a] for x,r in rings]
            for i in range(len(V)-1):
                for j in range(k): poly([V[i][j],V[i][(j+1)%k],V[i+1][(j+1)%k],V[i+1][j]],c)
            poly(V[0],c);poly(V[-1],c)
        elif 'Wedge' in w[19]:
            v=[p+R[0]*x*s[0]+R[1]*y*s[1]+R[2]*z*s[2] for x in(-1,1) for y,z in((-1,-1),(-1,1),(1,1))]
            for f in ((0,1,2),(3,4,5),(0,1,4,3),(1,2,5,4),(0,2,5,3)): poly([v[i] for i in f],c)
        else:
            v=[p+R[0]*x*s[0]+R[1]*y*s[1]+R[2]*z*s[2] for x in(-1,1) for y in(-1,1) for z in(-1,1)]
            for f in F: poly([v[i] for i in f],c)
    else:
        x,y,z,h,r=map(float,w[1:]);k=20;c=np.array([120,115,110.])
        a=np.arange(k)/k*2*np.pi;b=[np.array([x+np.cos(t)*r,y-h/2,z+np.sin(t)*r]) for t in a];t=[q+[0,h,0] for q in b]
        for j in range(k): poly([b[j],b[(j+1)%k],t[(j+1)%k],t[j]],c)
        poly(t,c)
T=np.array(tris);C=np.array(cols);N=np.cross(T[:,1]-T[:,0],T[:,2]-T[:,0]);N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
L=np.array([.4,.8,.45]);L/=np.linalg.norm(L);S=.55+.45*np.abs(N@L);C=C*S[:,None]
def view(eye,at,name,W=800,H=500,fov=60):
    eye=np.array(eye,float);f=np.array(at)-eye;f=f/np.linalg.norm(f);r=np.cross(f,[0,1,0]);r/=np.linalg.norm(r);u=np.cross(r,f)
    P=T-eye;x=P@r;y=P@u;z=P@f;k=H/2/np.tan(np.radians(fov/2));img=np.zeros((H,W,3))+[200,215,230];zb=np.zeros((H,W))
    for i in range(len(T)):
        # découpe au plan proche
        q=[(x[i,j],y[i,j],z[i,j]) for j in range(3)];o=[]
        for a,b in zip(q,q[1:]+q[:1]):
            if a[2]>1:o.append(a)
            if (a[2]>1)!=(b[2]>1):
                t=(1-a[2])/(b[2]-a[2]);o.append(tuple(a[m]+t*(b[m]-a[m]) for m in range(3)))
        for m in range(1,len(o)-1):
            t=np.array([o[0],o[m],o[m+1]]);X=W/2+k*t[:,0]/t[:,2];Y=H/2-k*t[:,1]/t[:,2];iz=1/t[:,2]
            x0,x1=int(max(0,X.min())),int(min(W-1,X.max()+1));y0,y1=int(max(0,Y.min())),int(min(H-1,Y.max()+1))
            if x0>x1 or y0>y1:continue
            d=(Y[1]-Y[2])*(X[0]-X[2])+(X[2]-X[1])*(Y[0]-Y[2])
            if abs(d)<1e-9:continue
            gy,gx=np.mgrid[y0:y1+1,x0:x1+1]
            a=((Y[1]-Y[2])*(gx-X[2])+(X[2]-X[1])*(gy-Y[2]))/d;b=((Y[2]-Y[0])*(gx-X[2])+(X[0]-X[2])*(gy-Y[2]))/d;c=1-a-b
            w=a*iz[0]+b*iz[1]+c*iz[2];M=(a>=0)&(b>=0)&(c>=0)&(w>zb[y0:y1+1,x0:x1+1])
            zb[y0:y1+1,x0:x1+1][M]=w[M];img[y0:y1+1,x0:x1+1][M]=C[i]
    return Image.fromarray(img.clip(0,255).astype('uint8'))
V=[((0,1500,40),(0,0,39),50),((-150,75,-560),(-60,8,-425),60),((-10,25,285),(34,4,320),60),((330,60,-440),(300,15,-330),65)]
G=Image.new('RGB',(1600,1000))
for i,(e,a,f) in enumerate(V): G.paste(view(e,a,'',fov=f),((i%2)*800,(i//2)*500))
G.save('/tmp/map.png')
