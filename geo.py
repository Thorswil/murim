import re
inst=open('/home/user/murim/murim_v41b.lua').read()
build=open('/home/user/murim/src/Build.lua').read()
from cfg import cfg as _c
cfg=_c()
cut=inst.index('-- Scripts du jeu')
a=inst.index('local folder = Instance.new'); b=inst.index('local rng = Random.new(7)')
inst=inst[:a]+'local Config=(function() '+cfg+' end)() local Build=(function() '+build+' end)()\n'+inst[b:]; inst=inst.replace('if not Relief.Skip then','if false then').replace('	Relief.chunk = chunk','	RELIEF = Relief CONFIG = Config Relief.chunk = chunk'); inst=inst.replace('game:GetService("HttpService"):GenerateGUID(false)','"jeton"').replace('ReplicatedStorage:GetAttribute("MurimInstallation")','turn'); cut=inst.index('-- Scripts du jeu')
pre=r'''
local V={} V.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2) elseif k=="Unit" then local m=s.Magnitude return V.new(s.X/m,s.Y/m,s.Z/m) end return V[k] end
function V.new(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
V.__add=function(a,b) return V.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end V.__sub=function(a,b) return V.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) return type(b)=="number" and V.new(a.X*b,a.Y*b,a.Z*b) or V.new(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end V.__div=function(a,b) return a*(1/b) end
local function cross(a,b) return V.new(a.Y*b.Z-a.Z*b.Y,a.Z*b.X-a.X*b.Z,a.X*b.Y-a.Y*b.X) end
local Vector3={new=V.new,zero=V.new()} local Vector2={new=function() return {} end}
local C={} C.__index=C local function mk(p,x,y,z) return setmetatable({Position=p,x=x,y=y,z=z},C) end
local I0={V.new(1,0,0),V.new(0,1,0),V.new(0,0,1)}
local function rot(c,v) return c.x*v.X+c.y*v.Y+c.z*v.Z end
C.__mul=function(a,b) return mk(a.Position+rot(a,b.Position),rot(a,b.x),rot(a,b.y),rot(a,b.z)) end
C.__add=function(a,v) return mk(a.Position+v,a.x,a.y,a.z) end C.__sub=function(a,v) return mk(a.Position-v,a.x,a.y,a.z) end
local CFrame={} function CFrame.new(a,b,c) return mk(type(a)=="table" and a or V.new(a,b,c),I0[1],I0[2],I0[3]) end
function CFrame.Angles(a,b,c) local s,k=math.sin,math.cos
 local X=mk(V.new(),V.new(1,0,0),V.new(0,k(a),s(a)),V.new(0,-s(a),k(a))) local Y=mk(V.new(),V.new(k(b),0,-s(b)),V.new(0,1,0),V.new(s(b),0,k(b))) local Z=mk(V.new(),V.new(k(c),s(c),0),V.new(-s(c),k(c),0),V.new(0,0,1)) return X*Y*Z end
function CFrame.lookAt(p,t) local z=(p-t).Unit local x=cross(V.new(0,1,0),z).Unit return mk(p,x,cross(z,x),z) end
local CM={} CM.__index=CM function CM:Lerp(b,k) return setmetatable({self[1]+(b[1]-self[1])*k,self[2]+(b[2]-self[2])*k,self[3]+(b[3]-self[3])*k},CM) end local Color3={fromRGB=function(r,g,b) return setmetatable({r,g,b},CM) end} local UDim2={new=function() return {} end} local UDim=UDim2
local function en(path) return setmetatable({n=path},{__index=function(s,k) return en(path.."."..k) end}) end local Enum=en("Enum")
local parts={}
local function seq() return {new=function(...) return {...} end} end local NumberRange,NumberSequence,NumberSequenceKeypoint,ColorSequence,ColorSequenceKeypoint=seq(),seq(),seq(),seq(),seq()
local O={} O.__index=function(s,k) if k=="Position" then local c=rawget(s,"CFrame") return c and c.Position end return O[k] end
for _,n in {"SetAttribute","Clear","SetWaypoint"} do O[n]=function() end end O.FindFirstChild=function() end O.GetDescendants=function() return {} end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end V.Lerp=function(a,b,k) return a+(b-a)*k end local terr={} O.FillCylinder=function(_,c,h,r,mat) table.insert(terr,{c.Position,h,r,mat}) end O.FillBall=function(_,c,r,mat) table.insert(terr,{c,r*2,r,mat,true}) end O.SetMaterialColor=function() end O.Raycast=function() end
local function obj(c) return setmetatable({ClassName=c},O) end
O.GetChildren=function(s) local t={} for _,p in parts do if rawget(p,"Parent")==s then table.insert(t,p) end end return t end O.GetDescendants=O.GetChildren O.AddTag=function() end O.IsA=function() return true end O.Destroy=function(s) s.dead=true end
local Region3={new=function() return {} end} local task={wait=function() end} local Instance={new=function(c) local o=obj(c) if c=="Part" or c=="WedgePart" or c=="CornerWedgePart" or c=="SpawnLocation" then table.insert(parts,o) end return o end}
local ws=obj("W") ws.Terrain=obj("T") local sp=obj("S") sp.StarterPlayerScripts=obj("x")
local game={GetService=function(_,n) if n=="Workspace" then return ws elseif n=="StarterPlayer" then return sp elseif n=="RunService" then return {IsRunning=function() return false end} end return obj(n) end}
local Random={new=function(seed) local x=seed+1 for _=1,3 do x=x*48271%2147483647 end local g={} local function u() x=x*48271%2147483647 return x/2147483647 end function g:NextNumber(a,b) a=a or 0 b=b or 1 return a+(b-a)*u() end function g:NextInteger(a,b) return math.min(b,a+math.floor(u()*(b-a+1))) end return g end}
do
'''
post=r'''
Config.DrawEmblem=function() end
local function gy(x,z) local y=0.2 for _,t in terr do if (V.new(t[1].X,0,t[1].Z)-V.new(x,0,z)).Magnitude<t[3] then y=math.max(y,t[1].Y+t[2]/2) end end return y end
local n=0 for _,l in {{-60,-430,0},{300,-330,220},{-250,250,120},{ledges[2].X,ledges[2].Z,0},{ledges[8].X,ledges[8].Z,180}} do n+=1 local land={X=l[1],Z=l[2],Turn=l[3]} local y,d=Config.CheckLand(land,gy,{}) print("LAND",y,d) if y then land.Y=y local size=n==1 and 3 or n==2 and 2 or 1 local half=Config.LandHalf[size] local col={Roof=Config.Roofs[n].Color,Wall=Config.Walls[n].Color} local sect={Color=n,Name="x"} local L=Config.LandCFrame(land)
 Build.land(obj("F"),"QG",L,sect,Config,d,gy,half,col) local ps={} local function add(k,x,z,t,lv,job,f) local p={Uid=#ps+1,Kind=k,X=x,Z=z,Turn=t or 0,Level=lv or 1,Job=job and {Target=job}} local ok,why=Config.CheckPiece(p,ps,size) if not ok then print("REFUS",n,k,why) end table.insert(ps,p) Build.piece(obj("F"),L*Config.PieceCFrame(p),p,sect,Config,col,f) end
 if n==1 then add("Dojo",0,50,0,3) add("Biblio",-48,20,90,2) add("Meditation",50,10,-90,3) add("Bassin",0,5,0) add("Pont",0,5,0) for i=0,3 do add("Lanterne",-14,-50+i*14) add("Lanterne",14,-50+i*14) end for i=0,5 do add("Allee",0,-60+i*9) end add("Prunier",-34,-30) add("Prunier",34,-36) add("Pin",40,40) add("Statue",-22,-55) add("Statue",22,-55) add("Encens",0,24) add("Banniere",-30,-8) add("Banniere",28,-8) add("Rocher",-40,-52,30) add("Banc",-24,10,90) add("Muret",50,-40,90) add("Muret",50,-26,90)
 elseif n==2 then add("Dojo",0,32,0,1,2,0.5) add("Biblio",-38,-5,0,0,1,0.8) add("Meditation",38,-5,0,0,1,nil) else add("Dojo",0,24,0,1) add("Biblio",-26,-6,0,1) end end end
for _,q in ledges do local y,d=Config.CheckLand({X=q.X,Z=q.Z,Turn=0},gy,{}) print("LEDGE",math.floor(q.X),math.floor(q.Z),y,d) end
print("PENTE",Config.CheckLand({X=547-60,Z=14,Turn=0},gy,{})) print("ledgepos",ledges[2].X,ledges[2].Z,gy(ledges[2].X,ledges[2].Z))
end
do local B=CONFIG.Bounds for x=B.X0,B.X1,16 do local t={} for z=B.Z0,B.Z1,16 do local h,s=RELIEF.at(x,z) if x*x+z*z<105600 then h=0 end local a=RELIEF.at(x+8,z) local b=RELIEF.at(x,z+8) if type(s)~="string" then s=(s or RELIEF.stuff(x,z,h,math.max(math.abs(a-h),math.abs(b-h))/8)).n end t[#t+1]=string.format("%.1f:%s",h,s:gsub("Enum.Material.","")) end print("H "..x.." "..table.concat(t," ")) end end
for _,p in parts do if p.dead or (p.Parent and rawget(p.Parent,"ClassName")=="Model" and p.Parent.ghost) then continue end local c=p.CFrame local k=p.Color or {150,30,30} local f=string.format("P %f %f %f",p.Size.X,p.Size.Y,p.Size.Z)
 for _,v in {c.Position,c.x,c.y,c.z} do f..=string.format(" %f %f %f",v.X,v.Y,v.Z) end print(f.." "..table.concat(k," ").." "..(p.Name=="Oeuf" and "Oeuf" or p.Shape and p.Shape.n or p.ClassName:find("Wedge") and p.ClassName or "B").." "..(p.CanCollide==false and "0" or p.Material and p.Material.n:find("Glass") and p.Size.X*p.Size.Z*p.Size.Y>30 and "2" or "1")) end
for _,p in parts do if not p.dead and (p.Name=="Natte" or p.Name=="Siege") then local c=p.CFrame print(string.format("%s %f %f %f %f %f",p.Name=="Natte" and "LIT" or "SIEGE",c.Position.X,c.Position.Y+p.Size.Y/2,c.Position.Z,c.z.X,c.z.Z)) end end
for _,p in parts do if not p.dead and p.Name=="Dedans" then local c=p.CFrame print(string.format("DED %.2f %.2f %.2f %.2f %.2f %.4f %.4f",c.Position.X,c.Position.Y,c.Position.Z,p.Size.X,p.Size.Z,c.z.X,c.z.Z)) end end
for _,t in terr do print(string.format("%s %f %f %f %f %f %s",t[5] and "S" or "T",t[1].X,t[1].Y,t[1].Z,t[2],t[3],t[4] and t[4].n or "")) end
do local n={} for _,p in parts do if not p.dead then local m=rawget(p,'Parent') local k=m and rawget(m,'Name') or '?' n[k]=(n[k] or 0)+1 end end for k,v in n do if tostring(k):find('Domaine') then print('CNT '..k..' '..v) end end end
'''
open('/tmp/g.lua','w').write(pre+inst[:cut]+post)
