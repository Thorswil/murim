# Joue QiEcran (matière du Qi, lueur des armes, pétales, encens, drapeaux) avec de vrais vecteurs
import re
from cfg import cfg
rd=lambda f:open('/home/user/murim/src/'+f).read()
pre=re.search(r"pre=r'''(.*?)'''",open('/home/user/murim/geo.py').read(),re.S).group(1)
pre=pre[:pre.rindex('do')]
lua=pre+r'''
C.__index=function(s,k) if k=="LookVector" then return s.z*-1 elseif k=="RightVector" then return s.x elseif k=="X" or k=="Y" or k=="Z" then return s.Position[k] end return C[k] end
function C:ToOrientation() return 0,math.atan2(self.z.X,self.z.Z),0 end function C:PointToObjectSpace(p) local d=p-self.Position return V.new(d:Dot(self.x),d:Dot(self.y),d:Dot(self.z)) end
local r0=Random.new Random.new=function(s) return r0(s or 7) end Vector2.new=function(x,y) return {X=x,Y=y} end Color3.new=function(r,g,b) return Color3.fromRGB(r*255,g*255,b*255) end
local T=100 local os={clock=function() return T end} local live,peak=0,0
local NumberRange={new=function(a,b) assert(type(a)=="number" and (b==nil or b>=a)) return {a,b} end} local NumberSequenceKeypoint={new=function(t,v) assert(t>=0 and t<=1 and type(v)=="number") return {t,v} end} local NumberSequence={new=function(l) if type(l)=="table" then assert(l[1][1]==0 and l[#l][1]==1,"courbe") for i=2,#l do assert(l[i][1]>=l[i-1][1]) end end return l end} local ColorSequence={new=function(a,b) assert(getmetatable(a)==CM and (b==nil or getmetatable(b)==CM)) return a end}
local RaycastParams={new=function() return {} end} local TweenInfo={new=function(t) assert(t>0) return {t} end}
local N={} N.__index=N local function node(c,p,par) local o=setmetatable({ClassName=c,ch={},at={}},{__index=function(s,k) if k=="Position" and rawget(s,"CFrame") then return rawget(s,"CFrame").Position end return N[k] end}) for k,v in p or {} do rawset(o,k,v) end if o.Size and o.Size.X then assert(o.Size.X>0 and o.Size.Y>0 and o.Size.Z>0 and o.Size.X==o.Size.X) end o.Parent=par if par then table.insert(par.ch,o) end if c=="Part" then live+=1 peak=math.max(peak,live) end return o end
function N:GetChildren() return table.clone(self.ch) end function N:FindFirstChild(n) for _,c in self.ch do if c.Name==n then return c end end end N.WaitForChild=N.FindFirstChild function N:IsA(c) return c=="BasePart" and self.ClassName=="Part" end function N:GetAttribute(k) return self.at[k] end function N:Emit(n) assert(n>0 and n<60) end
function N:Destroy() if self.dead then return end self.dead=true if self.ClassName=="Part" then live-=1 end local p=rawget(self,"Parent") if p then local i=table.find(p.ch,self) if i then table.remove(p.ch,i) end end self.Parent=nil for _,c in table.clone(self.ch) do c:Destroy() end end
local dying={} local Debris={AddItem=function(_,o,t) table.insert(dying,{o,T+t}) end} local function age(dt) T+=dt for i=#dying,1,-1 do if dying[i][2]<=T then dying[i][1]:Destroy() table.remove(dying,i) end end end
local tags={Encens={},Vent={},Braise={}} local beat local task={delay=function(_,f,...) f(...) end}
local WS=node("W") WS.CurrentCamera={CFrame=CFrame.new(0,0,0)} local roof=nil WS.Raycast=function() return roof end local moved=0 WS.BulkMoveTo=function(_,p,f) assert(#p==#f) moved+=1 for i,q in p do q.CFrame=f[i] end end local AR=node("F",{Name="MurimArena"},WS) local FI=node("F",{Name="Combattants"},AR)
local pl=node("Player") local PLS={GetPlayers=function() return {pl} end} local touch=TOUCH
local game={GetService=function(_,n) return ({TweenService={Create=function(_,o,i,g) assert(o and g) return {Play=function() end} end},RunService={Heartbeat={Connect=function(_,f) beat=f end}},Workspace=WS,Players=PLS,CollectionService={GetTagged=function(_,t) return tags[t] end},Debris=Debris,UserInputService={TouchEnabled=touch,KeyboardEnabled=not touch}})[n] end}
local Config=(function() '''+cfg()+r'''
end)()
Color3.fromHex=function(h) return Color3.fromRGB(tonumber(h:sub(2,3),16),tonumber(h:sub(4,5),16),tonumber(h:sub(6,7),16)) end local VFX=(function() '''+rd('VfxSectes.lua')+r'''
end)()
local Q=(function() local script={Parent={WaitForChild=function(_,n) return n end}} local require=function(n) return n=="Qualite" and {Low=TOUCH} or n=="VfxSectes" and VFX or Config end '''+rd('QiEcran.lua')+r'''
end)()
local function make(c,p,par) return node(c,p,par) end local folder=make("Folder",{Name="MurimEffets"},WS)
local function fxPart(p) return make("Part",p,folder) end local function fade(p,s) assert(s>0) Debris:AddItem(p,s) end local arcs=0
local function near(p) return (p-WS.CurrentCamera.CFrame.Position).Magnitude<160 end local shaken=0
local fx={ring=function(p,c,a,b,s) assert(p.X and getmetatable(c)==CM and s) end,shake=function() shaken+=1 end,slash=function() end,impact=function() end,cast=function() end,tech=function() end}
Q.Effects({fx=fx,make=make,near=near,fxPart=fxPart,fade=fade,arc=function(cf,r,a,c,t,s,tilt) arcs+=1 assert(r>0 and c and s) for i=1,8 do fade(fxPart({Size=V.new(1,1,1),CFrame=cf}),s) end end,fxFolder=folder,player=pl})
local base=live local function rig(pos,soul,lame,weapon) local m=node("Model",{Name="X"},FI) m.at={Souffle=soul,Lame=lame} make("Part",{Name="HumanoidRootPart",Size=V.new(2,2,1),CFrame=CFrame.new(pos)},m) make("Part",{Name="RightHand",Size=V.new(1,1,1),CFrame=CFrame.new(pos)},m) if weapon then local w=make("Model",{Name="ArmeMurim"},m) make("Part",{Size=V.new(.1,.3,1),CFrame=CFrame.new(pos+V.new(0,0,-4))},w) end return m end
local home=Config.DomainPoint(Config.Domains[1],0,0,0) local function look(p) WS.CurrentCamera.CFrame=CFrame.new(p) end
local n=0 for id,q in Config.QiAttr do for _,full in {false,true} do local m=rig(V.new(0,0,-10),id,2,id~="Tang") local cf=CFrame.lookAt(V.new(0,0,-10),V.new(3,0,-20)) look(V.new())
 fx.cast({Model=m,Qi=id,Time=.8}) fx.tech({CF=cf,Qi=id,Range=13,Angle=110,Full=full}) fx.slash({CF=cf,Model=m,Range=8}) fx.impact({Pos=V.new(0,0,-12),By=m,Color=q.Main}) fx.zone({Pos=V.new(0,0,-10),R=14,Time=1.2,Qi=id}) fx.intention({Pos=V.new(0,0,-10),R=18,Qi=id}) fx.lame({CF=cf,Reach=40,Speed=70,Half=3,Qi=id}) fx.breath(m,m:FindFirstChild("HumanoidRootPart")) n+=8
 beat(0.6) local hand=m:FindFirstChild("RightHand") assert(#hand.ch==4,"lueur "..#hand.ch) m.at.Lame=1 beat(.6) assert(#hand.ch==3) m.at.Tortue=true beat(.6) assert(#hand.ch==0) m:Destroy() beat(.6) age(4) end end
print("ok   "..n.." effets, pic de "..peak.." pièces, reste "..live-base) assert(live-base==0)
fx.cast({}) fx.tech({CF=CFrame.new(0,0,0),Range=5}) fx.tech({CF=CFrame.new(9000,0,0),Range=5,Qi="Tang"}) assert(live==base) print("ok   rien au loin, rien sans maison")
for i=1,40 do fx.tech({CF=CFrame.new(0,0,-5),Qi="Alliance",Range=13,Full=true}) end print("ok   quarante techniques à la fois : "..live-base.." pièces") assert(live-base<(touch and 220 or 400)) age(5) assert(live==base)
-- l'air
for _,d in Config.Domains do look(Config.DomainPoint(d,0,20,0)) local m0=moved for i=1,40 do age(.1) beat(.1) end local air=Config.QiAttr[d.Id].Air assert((moved-m0>20)==(air~=nil),d.Id) end
look(V.new(9000,0,9000)) beat(.6) local m0=moved beat(.1) assert(moved==m0) for _,p in folder.ch do if p.Name=="Petale" then assert(p.CFrame.Position.Y<-400) end end print("ok   pétales seulement dans les domaines")
local mh for _,d in Config.Domains do if d.Id=="MontHua" then mh=Config.DomainPoint(d,0,60,0) end end look(mh) beat(.6) beat(.1) local inn=0 for _,p in folder.ch do if p.Name=="Petale" then local q=p.CFrame.Position-mh if math.abs(q.X)<=43 and q.Y<25 then inn+=1 end end end print("ok   "..inn.." pétales autour du joueur") assert(inn==(touch and 16 or 40)) roof={} beat(.6) beat(.1) for _,p in folder.ch do if p.Name=="Petale" then assert(p.CFrame.Position.Y<-400) end end roof=nil print("ok   aucun sous un toit")
-- encens et drapeaux
for i=1,30 do table.insert(tags.Encens,make("Part",{Size=V.new(1,1,1),CFrame=CFrame.new(mh+V.new(i*4,0,0))},AR)) table.insert(tags.Vent,make("Part",{Size=V.new(3,9,.2),CFrame=CFrame.new(mh+V.new(i*4,0,0))},AR)) end
local rest=tags.Vent[1].CFrame.Position beat(.6) T+=1.3 beat(.02) local s,mv=0,0 for _,p in tags.Encens do s+=#p.ch end for i,p in tags.Vent do if (p.CFrame.Position-(mh+V.new(i*4,0,0))).Magnitude>1e-6 then mv+=1 end end print("ok   "..s.." fumées, "..mv.." drapeaux qui bougent") assert(s==10 and mv==(touch and 8 or 18)) for i=1,500 do T+=.1 beat(.1) end assert((tags.Vent[1].CFrame.Position-rest).Magnitude<1.5)
look(V.new(9000,0,9000)) beat(.6) s=0 for i,p in tags.Encens do s+=#p.ch assert((tags.Vent[i].CFrame.Position-(mh+V.new(i*4,0,0))).Magnitude<1e-6) end assert(s==0) print("ok   tout s'éteint et se remet en place en partant")
-- les grands feux : leur lumière palpite autour de sa force
local bed=make("Part",{Size=V.new(1,1,1),CFrame=CFrame.new(mh)},AR) local lum=make("PointLight",{Brightness=2},bed) lum.at.Force=2 table.insert(tags.Braise,lum) look(mh) beat(.6) local lo,hi=9,0 for i=1,200 do T+=.05 beat(.05) lo=math.min(lo,lum.Brightness) hi=math.max(hi,lum.Brightness) end print(string.format("%s   lueur de %.2f à %.2f",lo>1.2 and hi<2.9 and hi-lo>.3 and "ok" or "ECHEC",lo,hi))
-- le chaudron
local got,ask={},0 Q.Panels({panel=function() return {note=function(_,g) assert(g()) end} end,big=function(_,t,c,run) table.insert(got,t()) run() end,ask=function(_,k,id) assert(k=="brew" and Config.Pills[id]) ask+=1 end,state=function() return {} end}) assert(#got==4 and ask==4) print("ok   chaudron : "..got[1]:gsub("\n"," / "))
'''
open('/tmp/tk.lua','w').write(lua.replace('TOUCH','false')); open('/tmp/tk2.lua','w').write(lua.replace('TOUCH','true'))
