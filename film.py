import re,subprocess
src=open('geo.py').read(); pre=re.search(r"pre=r'''(.*?)'''",src,re.S).group(1)
rd=lambda f:open('src/'+f).read()
lua=pre+'local rawnew=CFrame.new local script={Parent={WaitForChild=function(_,n) return n end}}\n'
# Rotation, ToObjectSpace, Lerp pour le film
lua+=r'''
local ci=getmetatable(CFrame.new()) local oi=ci.__index ci.__index=function(s,k) if k=="Rotation" then return mk(V.new(),s.x,s.y,s.z) end return C[k] end
V.Lerp=function(a,b,k) return a+(b-a)*k end
local Config=(function() '''+rd('Config.lua')+''' end)() local Build=(function() '''+rd('Build.lua')+''' end)()
Config.DrawEmblem=function() end
CM.__index=CM local realGame=game local game={GetService=function(_,n) if n=="Players" then return {LocalPlayer={}} end return obj(n) end}
local os=os local People=(function() local require=function() return Config end '''+rd('People.lua')+r''' end)() local require=function(n) return n=="Config" and Config or n=="Gens" and People or Build end
local Birth=(function() '''+rd('Birth.lua')+r''' end)()
local function dump(tag,cam) print(string.format("S %s %f %f %f %f %f %f",tag,cam[1].X,cam[1].Y,cam[1].Z,cam[3].X,cam[3].Y,cam[3].Z))
 for _,p in parts do if p.dead then continue end local c=p.CFrame local k=p.Color or {150,30,30} local f=string.format("P %f %f %f",p.Size.X,p.Size.Y,p.Size.Z) local q=c.Position-V.new(0,2600,0)
 for _,v in {q,c.x,c.y,c.z} do f..=string.format(" %f %f %f",v.X,v.Y,v.Z) end print(f.." "..table.concat(k," ").." "..(p.Shape and p.Shape.n or "B")) end end
for _,o in Config.OriginOrder do for i,shot in Birth.Shots[o]({Birth={Origin=o,Family=1},Glow={255,205,80}}) do
 table.clear(parts) Birth.Stage[shot.Stage or o](obj("Model"),Config.Families[1].Color)
 local h=shot.Scale and Birth.Hero(obj("Model"),{},shot.Scale) or nil
 local step=shot.Make(obj("Model"),h) for _,k in {0,0.3,0.6,1} do step(k*shot.Time,k) end step(shot.Time*0.75,0.75)
 local k=0.75 k=k*k*(3-2*k) dump(o..i,{shot.Cam[1]+(shot.Cam[2]-shot.Cam[1])*k,0,shot.Cam[3]}) end end
for n,f in Birth.Poses do for t=0,20 do local p=f(t/7) for id,v in p do for _,a in v do assert(a==a and math.abs(a)<=180,n) end end end end print("POSES OK") end
'''
open('/tmp/f.lua','w').write(lua)
r=subprocess.run(['/home/user/luau/luau','/tmp/f.lua'],capture_output=True,text=True)
print(r.stderr[-600:]); print([l for l in r.stdout.splitlines() if l[0] not in 'SP' or 'POSES' in l][:12])
scenes=[];
for l in r.stdout.splitlines():
    if l.startswith('S '): scenes.append((l.split(),[]))
    elif l.startswith('P ') and scenes: scenes[-1][1].append(l)
body=open('render.py').read(); body=body[:body.index('\nV=[')].replace("open('/tmp/g.txt')","LINES")
open('/tmp/fr.py','w').write('''import sys,pickle
from multiprocessing import Pool
def one(a):
    head,LINES=a; g={'LINES':LINES}; exec(BODY,g); v=list(map(float,head[2:])); return g['view'](v[:3],v[3:],'',W=480,H=270,fov=55)
BODY=open('/tmp/body.py').read()
if __name__=='__main__':
    from PIL import Image
    S=pickle.load(open('/tmp/s.pkl','rb'))
    with Pool(4) as p: I=p.map(one,S)
    G=Image.new('RGB',(480*4,270*4))
    for i,m in enumerate(I): G.paste(m,(i%4*480,i//4*270))
    G.save('/tmp/film.png'); print(len(I))
''')
open('/tmp/body.py','w').write(body); import pickle; pickle.dump(scenes,open('/tmp/s.pkl','wb'))
