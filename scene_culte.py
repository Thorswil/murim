# Aperçu : le brasier du Culte et ses fidèles à genoux (les particules n'existent que dans Roblox)
import re,subprocess,numpy as np
from dom import D,frame
from fast import *
s=open('poses.py').read(); s=s[:s.index("open('/tmp/p_")]
import sys; sys.argv=['x','tenues']; exec(s)
i=lua.index("local jobs={"); j=lua.index("for _,p in parts do if p.dead")
f=frame('Culte'); c=f((0,44.24,116)); add=''
for n in range(8):
    a=(n-3.5)*.62; p=f((np.sin(a)*21,44.24,116+np.cos(a)*21))
    add+=f'do local b=People.new(nil,People.Look({n*37+4},"Disciple Culte"),nil,{n*37+4}) local P,F={{}},{{}} b.Frame(CFrame.lookAt(V.new({p[0]},{p[1]},{p[2]}),V.new({c[0]},{p[1]},{c[2]})),{{Kind="Prie",T={n*1.13}}},P,F) for k,p in P do p.CFrame=F[k] end end '
lua=lua[:i]+add+'\n'+lua[j:]
open('/tmp/sc.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/sc.lua'],capture_output=True,text=True); print(r.stderr[-400:])
g=[l for l in open('/tmp/g.txt') if l[:2] in ('P ','T ','H ') and (l[0]!='P' or abs(float(l.split()[4])-c[0])+abs(float(l.split()[6])-c[2])<950)]
open('/tmp/sc.txt','w').write(''.join(g)+''.join(l+' 1\n' for l in r.stdout.splitlines() if l[0]=='P'))
T=load('/tmp/sc.txt',near=(c[0],c[2]),reach=950)
def shot(e,a,v,W=1100,H=640): return view(T,f(e),f(a),W,H,v)
V=[((0,38,-262),(0,50,-186),48),((6,56,74),(0,53,116),66),((101,54,132),(130,51,132),85),((118,52,132),(122,49,106),85)]
G=Image.new('RGB',(2200,1280))
for n,(e,a,v) in enumerate(V): G.paste(shot(e,a,v),((n%2)*1100,n//2*640))
G.save('/tmp/apercu_v31.png')
