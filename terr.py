import sys,numpy as np
D={'Shaolin':(960,-1080),'MontHua':(1470,80),'Tang':(-1080,1080),'Zhuge':(-1080,-1080)}
i=sys.argv[1];c=np.array([4000.+D[i][0],0,D[i][1]]);z=c-[4000,0,0];z/=np.linalg.norm(z);x=np.cross([0,1,0],z)
for l in open('/tmp/g.txt'):
    if l[:2]=='P ':
        a=list(map(float,l.split()[1:7]));s,p=a[:3],np.array(a[3:])-c
        if max(s)>float(sys.argv[2]) and max(s)<2000 and abs(p@x)<200 and abs(p@z)<360: print([round(v,1) for v in s],'x%.0f y%.1f z%.0f'%(p@x,p[1],p@z))
