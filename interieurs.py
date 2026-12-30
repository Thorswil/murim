# Vues de la salle du haut et de la façade : python3 interieurs.py n sortie.png
import sys
from fast import *
S=[list(map(float,l.split()[1:])) for l in open('/tmp/g.txt') if l.startswith('SIEGE')]
def shot(s,out):
    T=load(near=(s[0],s[2]),reach=420)
    z=np.array([s[3],0,s[4]]);p=np.array(s[:3]);x=np.array([z[2],0,-z[0]]);f=-z
    g=Image.new('RGB',(1800,1120))
    g.paste(view(T,p+f*30+[0,4,0]+x*6,p+[0,1,0],900,560,70),(0,0))
    g.paste(view(T,p+f*4+[0,5,0],p+f*40+[0,0,0],900,560,70),(900,0))
    c=p+f*20
    for q,sg in enumerate((1,-1)):g.paste(view(T,c+x*sg*170+[0,20,0]+f*70,c+[0,-25,0],900,560,55),(900*q,560))
    g.save(out)
if __name__=='__main__':shot(S[int(sys.argv[1])],sys.argv[2])
