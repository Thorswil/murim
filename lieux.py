# Pose les habitants des domaines sur de vrais sols et calcule leurs tournées : python3 lieux.py [Id…] -> src/Lieux.lua
import os,sys,re,math,heapq,random,numpy as np
from multiprocessing import Pool
from dom import D
C=float(os.environ.get('CASE',2)) # CASE=1 : contrôle fin du trajet à pied, sans rien écrire
front={m[0]:(float(m[1]),float(m[2])) for m in re.findall(r'Id = "(\w+)".*?R = (\d+), Front = (\d+)',open('src/Terre.lua').read())}
arena={m[0]:tuple(map(float,m[1:])) for m in re.findall(r'Id = "(\w+)".*?Arena = v\((-?[\d.]+), (-?[\d.]+), (-?[\d.]+)\)',open('src/Terre.lua').read())}
MASTER=dict(Shaolin=(0,95,270),MontHua=(0,112,290),Peng=(0,25.2,133),Namgung=(0,86,286),Tang=(0,85,276),Murong=(0,7.2,103),Zhuge=(0,6.2,41),Culte=(0,87,295),Hao=(0,60,204),Wudang=(0,118,286),Kunlun=(0,21.8,152),Emei=(0,19.4,142),Kongtong=(0,15.2,140),Qingcheng=(0,3.8,80),Zhongnan=(0,18.2,140),Mendiants=(0,2.8,98),ForetVerte=(0,9.6,92),CoursDeau=(0,5.3,70),HallMort=(0,8.8,82),Sang=(0,17,128),Glace=(0,24.2,118),Bete=(0,11.2,134),Soleil=(0,45.8,118),Potala=(0,44.2,106))
DRILL=dict(Wudang=(80,54,-50),Shaolin=(-88,36,-70),MontHua=(72,54,-62),Peng=(74,.6,-166),Namgung=(80,21.6,-26),Tang=(-88,25.2,-64),Murong=(-40,3.1,40),Zhuge=(-30,3.1,0),Culte=(-104,22.6,-60),Hao=(-100,10.8,-56))
# Bibliothèque (trois étages), alchimie, forge, grotte : lus dans Config.Quarters ; puis les ponts et les salles
VISIT={}
for m in re.findall(r'(\w+) = \{ Y = ([\d.]+), Library = \{ (\S+), (\S+) \}, Alchimie = \{ (\S+), (\S+) \}, Forge = \{ (\S+), (\S+) \}, Cave = \{ (\S+), (\S+) \}',open('src/Sectes.lua').read()):
    y,lx,lz,ax,az,fx,fz,cx,cz=map(float,m[1:]);VISIT[m[0]]=dict(livre1=(lx+4,y+2.2,lz),alchimie=(ax-6,y+2.2,az),forge=(fx-6,y+2.2,fz),grotte=(cx+14,y+.3,cz+10))
VISIT['MontHua'].update(dortoir=(-100,67,30),repas=(100,67,30),pavillon=(-236,71,-22),pagode=(222,84.6,-24))
VISIT['Shaolin'].update(dortoir=(-112,49,25),repas=(112,49,25),bronze=(108,59.8,113),silence=(-108,59.8,113),pagode=(218,74.6,68),ermitage=(-216,68.6,62))
VISIT['Wudang'].update(dortoir=(-100,67,42),repas=(100,67,42),mains=(-100,77.8,130),epees=(100,77.8,130),pagode=(222,84.6,-20),epee=(230,104.6,-108),ermitage=(-218,66.6,-8),etang=(30,36,-132))
VISIT['Tang'].update(dortoir=(-102,38.2,32),repas=(102,38.2,32),venins=(-98,49,121),mecanismes=(98,49,121),serre=(114,14.4,-160),tour=(220,64.6,46),autel=(-218,58.6,44))
VISIT['Namgung'].update(dortoir=(-102,34.6,42),banquets=(102,34.6,42),lames=(-100,45.4,131),ancetres=(100,45.4,131),ciel=(-116,13,-152),invites=(116,13,-152),tourG=(-217,60.6,52),tourD=(217,60.6,52))
VISIT['Culte'].update(dortoir=(-110,35.6,37),repas=(110,35.6,37),serment=(-106,46.4,132),lames=(106,46.4,132),autel=(0,44.2,94),tour=(219,62.6,53),ermitage=(-219,62.6,51))
VISIT['Hao'].update(the=(-104,2.3,-156),jeu=(100,2.3,-156),dortoir=(-100,23.8,46),masques=(98,23.8,42),tour=(208,46.6,-26),belvedere=(-210,40.6,-26),courtier=(20,.2,-112))
def work(i):
    rnd=random.Random('Hao2' if i=='Hao' else i);cx,cz,Y=D[i];rad,fr=front[i];ay=arena[i]
    o=np.array([4000+cx,Y+.2,cz]);z=np.array([cx,0,cz]);z/=np.linalg.norm(z);x=np.cross([0,1,0],z);F=np.stack([x,[0,1,0],z],1) # colonnes
    half=max(rad+20,fr+40)-.37;n=int(2*half/C)+1;gx=np.arange(n)*C-half
    cells=[];lo=[];hi=[];glass={}
    HR=[]
    for l in open('/tmp/g.txt'):
        if l[0]=='H' and l[1]==' ':w=l.split();HR.append((float(w[1]),[float(q.split(':')[0]) for q in w[2:]]));continue
        if l[:2]!='P ':continue
        w=l.split()
        if w[-1]=='0':continue
        px,pz=float(w[4])-o[0],float(w[6])-o[2]
        if abs(px)+abs(pz)>half*2.2:continue
        v=[float(q) for q in w[1:16]];S=np.array(v[:3])/2;c=F.T@(np.array(v[3:6])-o);R=np.array(v[6:15]).reshape(3,3)@F  # lignes = axes de la pièce, en local
        e=np.abs(R.T)@S;kind=w[19];wet=w[-1]=='2'
        a0,a1=np.searchsorted(gx,[c[0]-e[0],c[0]+e[0]]);b0,b1=np.searchsorted(gx,[c[2]-e[2],c[2]+e[2]])
        if a0>=a1 or b0>=b1:
            # pièce plus fine qu'une case : on garde la case voisine
            if c[1]-e[1]>60 or max(abs(c[0]),abs(c[2]))>half-2:continue
            a0=min(n-1,int(round((c[0]+half)/C)));b0=min(n-1,int(round((c[2]+half)/C)));a1=max(a1,a0+1) if e[0]>1 else a0+1;b1=max(b1,b0+1) if e[2]>1 else b0+1
            if min(S)<.22 and max(e[0],e[2])<3:continue
            A,B=np.meshgrid(np.arange(a0,a1),np.arange(b0,b1),indexing='ij');A=A.ravel();B=B.ravel()
            if wet:continue
            cells.append(A*n+B);lo.append(np.full(len(A),c[1]-e[1]));hi.append(np.full(len(A),c[1]+e[1]));continue
        A,B=np.meshgrid(np.arange(a0,a1),np.arange(b0,b1),indexing='ij');A=A.ravel();B=B.ravel()
        p=np.stack([gx[A]-c[0],np.zeros(len(A)),gx[B]-c[2]],1)@R.T;b=R[:,1]
        if 'Oeuf' in kind or 'Ball' in kind:
            q=(b/S)@(b/S);m=(p/S)@(b/S);k=((p/S)**2).sum(1)-1;disc=m*m-q*k;ok=disc>0;s=np.sqrt(np.maximum(disc,0));t0=(-m-s)/q;t1=(-m+s)/q
        else:
            t0=np.full(len(A),-1e9);t1=-t0
            for k in range(3):
                if abs(b[k])<2e-3: bad=np.abs(p[:,k])>S[k];t0[bad]=1;t1[bad]=0
                else:
                    u=(-S[k]-p[:,k])/b[k];v2=(S[k]-p[:,k])/b[k];t0=np.maximum(t0,np.minimum(u,v2));t1=np.minimum(t1,np.maximum(u,v2))
            if 'Cyl' in kind and abs(b[0])>.99:t1[(p[:,1]**2+p[:,2]**2)>S[1]**2]=-1e9
            if kind=='WedgePart':
                # sous la pente : y*Sz - z*Sy <= 0
                k0=p[:,1]*S[2]-p[:,2]*S[1];k1=b[1]*S[2]-b[2]*S[1]
                if k1>1e-6:t1=np.minimum(t1,-k0/k1)
                elif k1<-1e-6:t0=np.maximum(t0,-k0/k1)
            ok=t1>t0
        if ok.any() and wet:
            for k,v in zip((A*n+B)[ok].tolist(),(t1[ok]+c[1]).tolist()):glass[k]=max(glass.get(k,-99),v)
            continue
        if ok.any():cells.append((A*n+B)[ok]);lo.append(t0[ok]+c[1]);hi.append(t1[ok]+c[1])
    X0=np.array([h[0] for h in HR]);HH=np.array([h[1] for h in HR])
    gg=np.arange(n*n);wx=F[0,0]*gx[gg//n]+F[0,2]*gx[gg%n]+cx;wz=F[2,0]*gx[gg//n]+F[2,2]*gx[gg%n]+cz
    u=np.clip((wx-X0[0])/16,0,len(X0)-1.01);w=np.clip((wz+3150)/16,0,HH.shape[1]-1.01);ui=u.astype(int);wi=w.astype(int);u-=ui;w-=wi
    base=(HH[ui,wi]*(1-u)+HH[ui+1,wi]*u)*(1-w)+(HH[ui,wi+1]*(1-u)+HH[ui+1,wi+1]*u)*w-Y-.2
    cells.append(gg);lo.append(np.full(n*n,-200.));hi.append(base)
    cl=np.concatenate(cells);lo=np.concatenate(lo);hi=np.concatenate(hi);od=np.lexsort((lo,cl));cl=cl[od].tolist();lo=lo[od].tolist();hi=hi[od].tolist()
    lay=[[] for _ in range(n*n)] # (y, plafond)
    j=0;N=len(cl)
    while j<N:
        k=cl[j];top=hi[j];j+=1
        while j<N and cl[j]==k:
            if lo[j]>top+.05:
                if lo[j]-top>6.3:lay[k].append((top,lo[j]))
                top=hi[j]
            else:top=max(top,hi[j])
            j+=1
        lay[k].append((top,1e9))
        g=glass.get(k,-99)
        lay[k]=[q for q in lay[k] if q[0]+Y>-1.6 and not g-3<q[0]<=g+.1]
    def node(px,py,pz,tol=4,reach=6):
        best=None
        ia,ib=int(round((px+half)/C)),int(round((pz+half)/C))
        for a in range(ia-reach,ia+reach+1):
            for b in range(ib-reach,ib+reach+1):
                if 0<=a<n and 0<=b<n:
                    for q,(y,_) in enumerate(lay[a*n+b]):
                        if abs(y-py)<tol:
                            d=(gx[a]-px)**2+(gx[b]-pz)**2+3*(y-py)**2
                            if (a,b,q) in seen and (best is None or d<best[0]):best=(d,(a,b,q))
        return best and best[1]
    def nb(s,diag=False):
        a,b,q=s;y=lay[a*n+b][q][0]
        for da,db in ((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1))[:8 if diag else 4]:
            c,d=a+da,b+db
            if 0<=c<n and 0<=d<n:
                for r,(v,_) in enumerate(lay[c*n+d]):
                    if abs(v-y)<=2.12:yield (c,d,r)
    # Départ : devant la porte
    seen=set();a,b=int(round(half/C)),int(round((-fr-14+half)/C));st=[]
    for q in range(len(lay[a*n+b])):
        if abs(lay[a*n+b][q][0])<4.5:st.append((a,b,q))
    seen.update(st)
    while st:
        s=st.pop()
        for t in nb(s):
            if t not in seen:seen.add(t);st.append(t)
    H=lambda s:lay[s[0]*n+s[1]][s[2]][0]
    safe={s for s in seen if len({(t[0],t[1]) for t in nb(s,True) if t in seen})==8}
    inside=lambda s:lay[s[0]*n+s[1]][s[2]][1]<1e8
    pos=lambda s:(gx[s[0]],H(s),gx[s[1]])
    def flat(s,w,h=None):
        h=w if h is None else h;y=H(s)
        for a in range(s[0]-w,s[0]+w+1):
            for b in range(s[1]-h,s[1]+h+1):
                if not(0<=a<n and 0<=b<n) or not any(abs(v-y)<.35 and (a,b,r) in seen for r,(v,_) in enumerate(lay[a*n+b])):return False
        return True
    taken=[]
    def free(s,r):
        p=pos(s);return all((p[0]-t[0])**2+(p[2]-t[2])**2>(r+t[3])**2 or abs(p[1]-t[1])>7 for t in taken)
    def take(s,r):p=pos(s);taken.append((p[0],p[1],p[2],r));return p
    taken.append((ay[0],ay[1],ay[2],27)); taken.append((ay[0]+24,ay[1],ay[2]-26,5))
    wall_in=lambda p:abs(p[0])<rad-6 and -fr-4<p[2]
    pool=sorted(s for s in safe if wall_in(pos(s)));rnd.shuffle(pool)
    out={}
    seat=None;beds=[]
    for l in open('/tmp/g.txt'):
        if l[:3] in('LIT','SIE'):
            v=[float(q) for q in l.split()[1:]];q=F.T@(np.array(v[:3])-o)
            if max(abs(q[0]),abs(q[2]))>half-4:continue
            if l[0]=='S':
                w=F.T@np.array([-v[3],0,-v[4]]);seat=(q[0],q[1]-1.2,q[2],round(math.degrees(math.atan2(-w[0],-w[2]))))
            else:
                w=F.T@np.array([v[3],0,v[4]]);beds.append((q[0]+w[0]*2.4,q[1],q[2]+w[2]*2.4,round(math.degrees(math.atan2(-w[0],-w[2]))),w[0],w[2]))
    if seat:
        w=(-math.sin(math.radians(seat[3])),-math.cos(math.radians(seat[3])));m=node(seat[0]+w[0]*9,seat[1]-1.5,seat[2]+w[1]*9,tol=2,reach=3);out['M']=seat
        climb='salle du haut '+('OK' if m else 'INACCESSIBLE')
    else:m=node(*MASTER[i],tol=6,reach=12);out['M']=pos(m) if m else None;climb='sans siège'
    # Le vrai trajet d'un joueur, de la route au maître : un couloir de 4 pas de large (3 en contrôle fin), marches de 1,4 au plus en contrôle fin
    def walk(goal,step=2.12 if C>1 else 1.4,K=2 if C>1 else 4):
        blk=lambda a,b,y:[(c,d,r) for c in range(a,a+K) for d in range(b,b+K) for r,(v,_) in enumerate(lay[c*n+d]) if abs(v-y)<=step*max(1,(K-1)*.8)] if 0<=a<=n-K and 0<=b<=n-K else []
        whole=lambda s:len({(q[0],q[1]) for q in blk(s[0],s[1],H(s))})==K*K
        st=[s for s in seen if s[1]<=int((-fr-14+half)/C) and abs(gx[s[0]])<8 and whole(s)];done=set(st);far=None
        while st:
            nx=[]
            for s in st:
                if goal and abs(gx[s[0]]-gx[goal[0]])<=6 and abs(gx[s[1]]-gx[goal[1]])<=6 and abs(H(s)-H(goal))<1:return 'OK',None
                y=H(s)
                for da,db in((1,0),(-1,0),(0,1),(0,-1)):
                    a,b=s[0]+da,s[1]+db
                    if 0<=a<n and 0<=b<n:
                        for r,(v,_) in enumerate(lay[a*n+b]):
                            u=(a,b,r)
                            if abs(v-y)<=step and u not in done and whole(u):done.add(u);nx.append(u)
            st=nx
        far=max(done,key=lambda s:(H(s),gx[s[1]]),default=None)
        return 'COUPÉ',far and [round(float(v),1) for v in pos(far)]
    climb+=', à pied '+' '.join(str(q) for q in walk(m) if q)
    # Contrôle fin : chaque lieu utile des grandes sectes se rejoint à pied
    if C<2:
        for name,p in VISIT.get(i,{}).items():
            g=node(*p,tol=3,reach=8);r=walk(g) if g else ('ABSENT',None)
            if r[0]!='OK':climb+=f', {name} {r}'
        if i in VISIT:climb+=f', {len(VISIT[i])} lieux vus'
        return i,None,i+': '+climb
    if m:take(m,5)
    # Exercice : un carré plat, au plus près de l'endroit voulu
    h=DRILL.get(i,(ay[0]+60,ay[1],ay[2]+10));best=None
    for s in pool:
        p=pos(s)
        if inside(s) or p[1]<-.15 and i!='Shaolin':continue
        d=(p[0]-h[0])**2+(p[2]-h[2])**2+6*(p[1]-h[1])**2
        if (best is None or d<best[0]) and s[0]%2==0 and free(s,13) and flat(s,7,5):best=(d,s)
    if best:out['D']=take(best[1],14)
    out['S']=[]
    for s in pool:
        if len(out['S'])>=(5 if i in('Shaolin','MontHua','Wudang','Tang','Hao','Culte','Peng','Namgung') else 4):break
        if not inside(s) and H(s)>-.15 and free(s,9) and flat(s,4):out['S'].append(take(s,8))
    # Postes : dehors et dedans
    P=[]
    for want,ins in ((34,False),(20,True)):
        c=0
        for s in pool:
            if c>=want:break
            if inside(s)==ins and (H(s)>-.15 or not ins and rnd.random()<.15) and free(s,2.5 if ins else 4) and flat(s,2):take(s,2.5 if ins else 4);P.append((s,ins));c+=1
    def astar(s,g):
        import itertools
        G={s:0};par={s:None};q=[(0,0,s)];cnt=itertools.count(1);done=set()
        while q:
            _,_,u=heapq.heappop(q)
            if u==g:break
            if u in done:continue
            done.add(u)
            for t in nb(u,True):
                if t not in seen:continue
                dg=t[0]!=u[0] and t[1]!=u[1]
                if dg and (t not in safe or u not in safe):continue
                c=G[u]+(1.414 if dg else 1)+(0 if t in safe else 5)+abs(H(t)-H(u))*.3
                if c<G.get(t,1e9):G[t]=c;par[t]=u;heapq.heappush(q,(c+math.hypot(t[0]-g[0],t[1]-g[1]),next(cnt),t))
        if g not in par:return None
        r=[];u=g
        while u:r.append(u);u=par[u]
        r.reverse()
        # on tend la corde
        def clear(a,b):
            pa,pb=pos(a),pos(b);k=max(2,int(math.hypot(pa[0]-pb[0],pa[2]-pb[2])))
            for e in range(1,k):
                f=e/k;X,Yy,Z=[pa[j]+(pb[j]-pa[j])*f for j in range(3)];c=(int(round((X+half)/C)),int(round((Z+half)/C)))
                if not any(abs(v-Yy)<.5 and (c[0],c[1],r2) in safe for r2,(v,_) in enumerate(lay[c[0]*n+c[1]])):return False
            return True
        o=[r[0]];j=0
        while j<len(r)-1:
            k=min(len(r)-1,j+40)
            while k>j+1 and not clear(r[j],r[k]):k-=1
            o.append(r[k]);j=k
        return o
    # Dortoir : le plus proche où l'on peut vraiment monter, et le chemin commun depuis l'exercice
    out['B']=[];out['R']=None
    groups=[]
    for b in beds:
        for g in groups:
            if abs(g[0][1]-b[1])<1 and any(math.hypot(q[0]-b[0],q[2]-b[2])<24 for q in g):g.append(b);break
        else:groups.append([b])
    h=out.get('D') or ay
    for g in sorted(groups,key=lambda g:(len(g)<6,math.hypot(g[0][0]-h[0],g[0][2]-h[2])+abs(g[0][1]-h[1])*2)):
        # l'allée : entre les deux rangées, au milieu
        ax=[(b[0]+b[4]*2.4,b[2]+b[5]*2.4) for b in g];c=(sum(a[0] for a in ax)/len(ax),sum(a[1] for a in ax)/len(ax))
        e=node(c[0],g[0][1]-1.3,c[1],tol=1.5,reach=6);st=node(h[0],h[1],h[2]-6,tol=3)
        path=e and st and astar(st,e)
        if path:out['B']=g[:18];out['R']=[pos(u) for u in path];out['C']=c;break
    out['T']=[];rest=list(P);nt=10 if i in('Shaolin','MontHua','Wudang','Tang','Hao','Culte','Namgung') else 9
    for t in range(nt):
        if len(rest)<4:break
        s0=rest.pop(rnd.randrange(len(rest)));grp=[s0]
        while len(grp)<5 and rest:
            q=pos(grp[-1][0]);k=min(range(len(rest)),key=lambda j:sum((pos(rest[j][0])[e]-q[e])**2*(1,4,1)[e] for e in range(3))*(1+rnd.random()));grp.append(rest.pop(k))
        pts=[]
        for k in range(len(grp)):
            path=astar(grp[k][0],grp[(k+1)%len(grp)][0])
            if not path:break
            p=pos(path[0]);tn=rnd.randrange(0,360,45)
            pts.append((*p,'i' if grp[k][1] else 'o',tn));pts+= [pos(u) for u in path[1:-1]]
        else:out['T'].append(pts)
    # Anciens : trois postes
    out['E']=[(*pos(s),rnd.randrange(0,360,45)) for s,_ in sorted(rest,key=lambda r:H(r[0])<-.15)[:4]]
    info=f"{i}: {climb}, lits {len(beds)}, dortoir {len(out['B'])}, {len(seen)} cases, maître {out['M'] and [round(float(q),1) for q in out['M']]}, exercice {out.get('D')}, duels {len(out['S'])}, tournées {len(out['T'])} ({sum(map(len,out['T']))} pts), anciens {len(out['E'])}"
    return i,out,info
def num(v):return ('%.1f'%v).rstrip('0').rstrip('.') if abs(v)>.04 else '0'
if __name__=='__main__':
    ids=sys.argv[1:] or list(D)
    with Pool(8) as p:res=p.map(work,ids,1)
    if C<2:print('\n'.join(r[2] for r in res));sys.exit()
    L=["-- Calculé par lieux.py à partir des bâtiments : où l'on se tient et par où l'on passe dans chaque domaine.","-- M : maître ; D : exercice ; S : duels ; E : anciens ; T : tournées, suite de points x,y,z ; « i » ou « o » et un angle marquent un arrêt, dedans ou dehors","return {"]
    J=lambda p:','.join(num(q) for q in p)
    for i,o,info in res:
        print(info)
        L.append("\t%s = { M = { %s }, D = %s,"%(i,J(o['M'] or MASTER[i]),'{ %s }'%J(o['D']) if 'D' in o else 'nil'))
        L.append("\t\tS = { %s },"%', '.join('{ %s }'%J(p) for p in o['S'])+" E = { %s },"%', '.join('{ %s }'%J(p) for p in o['E']))
        if o['B']:L.append("\t\tB = { %s }, R = \"%s\","%(', '.join('{ %s }'%J(b[:4]) for b in o['B']),' '.join(J(p) for p in o['R'])))
        L.append("\t\tT = {")
        for t in o['T']:L.append('\t\t\t"'+' '.join(J(p[:3])+((p[3]+str(p[4])) if len(p)>3 else '') for p in t)+'",')
        L.append("\t\t} },")
    L.append("}")
    if len(ids)==len(D):open('src/Lieux.lua','w').write('\n'.join(L)+'\n');import os;print(os.path.getsize('src/Lieux.lua'))
