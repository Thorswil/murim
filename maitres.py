# Planche des habitants
import re,subprocess,pickle
pre=re.search(r"pre=r'''(.*?)'''",open('geo.py').read(),re.S).group(1); rd=lambda f:open('src/'+f).read()
lua=pre+r'''
local ci=C local base=C.__index C.__index=function(s,k) if k=="Rotation" then return mk(V.new(),s.x,s.y,s.z) end return C[k] end
local CM={} CM.__index=CM function CM:Lerp(b,k) return Color3.fromRGB(self[1]+(b[1]-self[1])*k,self[2]+(b[2]-self[2])*k,self[3]+(b[3]-self[3])*k) end Color3.fromRGB=function(r,g,b) return setmetatable({r,g,b},CM) end
V.Lerp=function(a,b,k) return a+(b-a)*k end
UDim2.new=function(a,b,c,d) return {b,d} end UDim2=UDim2 local frames={} local inew=Instance.new Instance.new=function(c) local o=inew(c) if c=="Frame" then table.insert(frames,o) end return o end
local Config=(function() '''+__import__('cfg').cfg()+''' end)() local script={Parent={WaitForChild=function(_,n) return n end}} local require=function() return Config end C.__add=function(a,b) return mk(a.Position+b,a.x,a.y,a.z) end
local People=(function() '''+rd('People.lua')+r''' end)()
local jobs,kinds={},{} for _,d in Config.Domains do table.insert(jobs,"Maître "..d.Id) end for k,q in {"Peur","Sonne","Duel","Pompes","Equilibre","Prie","Mange","Balaye","Tir","Peint","Tambour","Jeu","Danse","Mendie","Adosse","Lit","Exercice","Affute","Cuisine"} do local j="Disciple "..Config.Domains[k%23+1].Id if q=="Duel" then j="Garde Peng" end table.insert(jobs,j) kinds[#jobs]=q end
for i,j in jobs do local b=People.new(obj("M"),People.Look(i*3+1,j),1,i) local fr=frames frames={} local P,F={},{} b.Frame(CFrame.new(((i-1)%12)*5.2,0,-0+0)*CFrame.new(0,math.floor((i-1)/12)*-10,0)*CFrame.Angles(0,0.25,0),{Kind=kinds[i] or "Repos",T=0.4},P,F) for k,p in P do p.CFrame=F[k] end local hd,sz=b.Head,b.Head.Size for n,f in frames0 or {} do end
 for n,f in fr do if f.Position and f.Size then local q=obj("Part") q.Size=V.new(f.Size[1]/120*sz.X,f.Size[2]/120*sz.Y,0.02) q.Color=f.BackgroundColor3 q.CFrame=hd.CFrame*CFrame.new((0.5-f.Position[1]/120)*sz.X,(0.5-f.Position[2]/120)*sz.Y,-sz.Z/2-0.01-n*0.002)*CFrame.Angles(0,0,math.rad(f.Rotation or 0)) table.insert(parts,q) end end if i<3 then print("N",#P) end end
end for _,p in parts do if p.Transparency==1 then continue end local c=p.CFrame local k=p.Color local f=string.format("P %f %f %f",p.Size.X,p.Size.Y,p.Size.Z) for _,v in {c.Position,c.x,c.y,c.z} do f..=string.format(" %f %f %f",v.X,v.Y,v.Z) end print(f.." "..table.concat(k," ").." "..(p.Shape and p.Shape.n or "B")) end'''
open('/tmp/pm.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/pm.lua'],capture_output=True,text=True); print(r.stderr[-500:],[l for l in r.stdout.splitlines() if l[0]!='P'])
open('/tmp/pm.txt','w').write('\n'.join(l for l in r.stdout.splitlines() if l[0]=='P'))
b=open('render.py').read(); b=b[:b.index('\nV=[')].replace('/tmp/g.txt','/tmp/pm.txt'); open('/tmp/prm.py','w').write(b+"\nview((28.6,-10,-62),(28.6,-12.5,0),'',W=1800,H=1150,fov=39).save('/tmp/maitres.png')\n")
