# Carte des hauteurs, vue de dessus
import subprocess,time,numpy as np
from cfg import *
from PIL import Image,ImageDraw
S=16
lua=pre()+' local Config=(function() '+cfg()+''' end)()
print("G",Config.Bounds.X0,Config.Bounds.X1,Config.Bounds.Z0,Config.Bounds.Z1)
for z=Config.Bounds.Z0,Config.Bounds.Z1,%d do local t={} for x=Config.Bounds.X0,Config.Bounds.X1,%d do local h,m=Config.Height(x,z) t[#t+1]=string.format("%%.1f%%s",h,m=="Route" and "r" or m=="Glace" and "g" or "") end print("R",table.concat(t," ")) end
for _,d in Config.Domains do print("D",d.Id,d.X,d.Z,d.R) end for _,d in Config.Spots do print("S",d.Kind,d.X,d.Z,d.R) end for _,d in Config.Mounts do print("M",d.Name:gsub(" ","_"),d.X,d.Z,d.R) end
for _,d in Config.Camps do print("C","x",d.X-4000,d.Z,48) end
print("BR",#Config.Bridges) for _,p in Config.Paths do local worst=0 for i=3,#p do local a,b=p[i-1],p[i] worst=math.max(worst,math.abs(a[3]-b[3])/math.sqrt((a[1]-b[1])^2+(a[2]-b[2])^2)) end print("P",math.floor(p[2][1]),math.floor(p[2][2]),"->",math.floor(p[#p][1]),math.floor(p[#p][2]),string.format("%%.2f",worst)) end
end'''%(S,S)
open('/tmp/h.lua','w').write(lua);t=time.time();o=subprocess.run(['/home/user/luau/luau','-O2','/tmp/h.lua'],capture_output=True,text=True,timeout=100);print(o.stderr[:500],round(time.time()-t,1),'s')
rows=[];mat=[];ex=[]
for l in o.stdout.splitlines():
    if l[0]=='R': c=l.split()[1:];rows.append([float(v.rstrip('rg')) for v in c]);mat.append([v[-1] if v[-1] in 'rg' else ' ' for v in c])
    elif l[0]=='G':G=list(map(float,l.split()[1:]))
    else: ex.append(l)
H=np.array(rows);Mt=np.array(mat);np.save('/tmp/H.npy',H);np.save('/tmp/Mt.npy',Mt)
print(H.shape,H.min(),H.max());gx=np.gradient(H,S,axis=1);gz=np.gradient(H,S,axis=0)
sh=np.clip(0.75-0.6*(gx+gz)*0.7,0.35,1.25);col=np.zeros(H.shape+(3,))
col[:]=(120,150,86);col[H>70]=(140,146,96);col[np.hypot(gx,gz)>.9]=(140,130,120);col[H>210]=(236,240,246);col[H<-2]=(74,130,170);col[Mt=='g']=(200,226,240);col[Mt=='r']=(214,180,120)
im=Image.fromarray(np.clip(col*sh[...,None],0,255).astype('uint8')).resize((H.shape[1]*4,H.shape[0]*4));d=ImageDraw.Draw(im);k=4/S
for l in ex:
    a=l.split()
    if a[0] in 'DSMC': x,z,r=[float(v) for v in a[2:5]];x=(x-G[0])*k;z=(z-G[2])*k;r*=k;d.ellipse((x-r,z-r,x+r,z+r),outline={'D':'red','S':'purple','M':'black','C':'orange'}[a[0]],width=2);d.text((x-20,z-5),a[1],fill='black')
    else: print(l)
im.save('/tmp/hm.png');print(im.size)
