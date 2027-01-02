# Joue VfxEcran : les 24 sectes et le chef du Culte, en qualité complète et légère, masque, essais, nettoyage
import re
from cfg import cfg
rd=lambda f:open('/home/user/murim/src/'+f).read()
pre=re.search(r"pre=r'''(.*?)'''",open('/home/user/murim/geo.py').read(),re.S).group(1)
pre=pre[:pre.rindex('do')]
lua=pre+r'''
C.__index=function(s,k) if k=="LookVector" then return s.z*-1 elseif k=="RightVector" then return s.x elseif k=="UpVector" then return s.y elseif k=="X" or k=="Y" or k=="Z" then return s.Position[k] end return C[k] end
function C:ToOrientation() return 0,math.atan2(self.z.X,self.z.Z),0 end function C:PointToObjectSpace(p) local d=p-self.Position return V.new(d:Dot(self.x),d:Dot(self.y),d:Dot(self.z)) end
local r0=Random.new Random.new=function(s) return r0(s or 7) end Vector2.new=function(x,y) return {X=x,Y=y} end Color3.new=function(r,g,b) return Color3.fromRGB(r*255,g*255,b*255) end
local T=100 local os={clock=function() return T end} local live,peak=0,0
local NumberRange={new=function(a,b) assert(type(a)=="number" and (b==nil or b>=a)) return {a,b} end} local NumberSequenceKeypoint={new=function(t,v) assert(t>=0 and t<=1 and type(v)=="number") return {t,v} end} local NumberSequence={new=function(l) if type(l)=="table" then assert(l[1][1]==0 and l[#l][1]==1,"courbe") for i=2,#l do assert(l[i][1]>=l[i-1][1]) end end return l end} local ColorSequence={new=function(a,b) assert(getmetatable(a)==CM and (b==nil or getmetatable(b)==CM)) return a end}
local RaycastParams={new=function() return {} end} local TweenInfo={new=function(t) assert(t>0) return {t} end}
local N={} N.__index=N local function node(c,p,par) local o=setmetatable({ClassName=c,ch={},at={}},{__index=function(s,k) if k=="Position" and rawget(s,"CFrame") then return rawget(s,"CFrame").Position end return N[k] end}) for k,v in p or {} do rawset(o,k,v) end if o.Size and o.Size.X then assert(o.Size.X>0 and o.Size.Y>0 and o.Size.Z>0 and o.Size.X==o.Size.X) end o.Parent=par if par then table.insert(par.ch,o) end if c=="Part" then live+=1 peak=math.max(peak,live) end return o end
function N:GetChildren() return table.clone(self.ch) end function N:FindFirstChild(n) for _,c in self.ch do if c.Name==n then return c end end end N.WaitForChild=N.FindFirstChild function N:IsA(c) return c=="BasePart" and self.ClassName=="Part" end function N:GetAttribute(k) return self.at[k] end function N:Emit(n) assert(n>0 and n<60) end
function N:Destroy() if self.dead then return end self.dead=true if self.ClassName=="Part" then live-=1 end local p=rawget(self,"Parent") if p then local i=table.find(p.ch,self) if i then table.remove(p.ch,i) end end self.Parent=nil for _,c in table.clone(self.ch) do c:Destroy() end end
local dying={} local Debris={AddItem=function(_,o,t) table.insert(dying,{o,T+t}) end} local function age(dt) T+=dt for i=#dying,1,-1 do if dying[i][2]<=T then dying[i][1]:Destroy() table.remove(dying,i) end end end
local tags={Encens={},Vent={},Braise={}} local beat local later={} local task={delay=function(s,f,...) local a={...} table.insert(later,{f,T+s,a}) end,spawn=function(f) coroutine.wrap(f)() end,wait=function(s) local c=coroutine.running() table.insert(later,{function() coroutine.resume(c) end,T+(s or 0),{}}) coroutine.yield() end}
local WS=node("W") WS.CurrentCamera={CFrame=CFrame.new(0,0,0)} local roof=nil WS.Raycast=function() return roof end local moved=0 WS.BulkMoveTo=function(_,p,f) assert(#p==#f) moved+=1 for i,q in p do q.CFrame=f[i] end end local AR=node("F",{Name="MurimArena"},WS) local FI=node("F",{Name="Combattants"},AR)
local pl=node("Player") local PLS={GetPlayers=function() return {pl} end} local touch=TOUCH
local game={GetService=function(_,n) return ({TweenService={Create=function(_,o,i,g) assert(o and g) return {Play=function() end} end},RunService={Heartbeat={Connect=function(_,f) local b=beat beat=function(d) if b then b(d) end f(d) end end}},Workspace=WS,Players=PLS,CollectionService={GetTagged=function(_,t) return tags[t] end},Debris=Debris,UserInputService={TouchEnabled=touch,KeyboardEnabled=not touch}})[n] end}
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
local ink={fx=fx,make=make,near=near,fxPart=fxPart,fade=fade,arc=function(cf,r,a,c,t,s,tilt) arcs+=1 assert(r>0 and c and s) for i=1,8 do fade(fxPart({Size=V.new(1,1,1),CFrame=cf}),s) end end,fxFolder=folder,player=pl} Q.Effects(ink)

local V2=VFX local fail=0 local function check(n,ok) print((ok and "ok   " or "ECHEC ")..n) end
local function run(s) for i=1,math.ceil(s/.05) do age(.05) for k=#later,1,-1 do local l=later[k] if l and l[2]<=T then table.remove(later,k) l[1](table.unpack(l[3])) end end beat(.05) end end
local VE=(function() local script={Parent={WaitForChild=function(_,n) return n end}} local require=function(n) return n=="Qualite" and {Low=TOUCH} or n=="VfxSectes" and VFX or Config end '''+rd('VfxEcran.lua')+r'''
end)()
VE.Start(ink)
local base=live local function rig(pos,at,weapon) local m=node("Model",{Name="X"},FI) m.at=at make("Part",{Name="HumanoidRootPart",Size=V.new(2,2,1),CFrame=CFrame.new(pos)},m) make("Part",{Name="RightHand",Size=V.new(1,1,1),CFrame=CFrame.new(pos)},m) make("Part",{Name="LeftHand",Size=V.new(1,1,1),CFrame=CFrame.new(pos)},m) if weapon then local w=make("Model",{Name="ArmeMurim"},m) make("Part",{Size=V.new(.1,.3,1),CFrame=CFrame.new(pos+V.new(0,0,-4))},w) end return m end
-- les réglages : une fiche par domaine, et la couleur du Qi qui suit
local TYPES={petales=1,flammes=1,foudre=1,givre=1,brume=1,ondes=1,plumes=1,feuilles=1,sang=1,etoiles=1,rune=1} local LIGHT={Wudang=1,HallMort=1,Sang=1,ForetVerte=1,Hao=1}
local n,good=0,true for _,d in Config.Domains do local p=V2.Get(d.Id) n+=1 if not p or not TYPES[p.typeParticule] or not p.formeTrainee or not p.effetSol or not p.effetImpact then good=false print("manque",d.Id) else local q,a=Config.QiAttr[d.Id].Main,p.couleurPrincipale if not LIGHT[d.Id] and math.abs(q[1]-a[1])+math.abs(q[2]-a[2])+math.abs(q[3]-a[3])>.5 then good=false print("couleur",d.Id) end end end check(n.." sectes ont leur fiche, et la couleur du Qi la suit",good and n==24)
check("chef du Culte : noir bordé de rouge, les autres orange",V2.Get("Culte",true).signature=="Lune" and V2.Get("Culte").signature=="FlammeSacree" and Config.QiColor({Soul="Culte",High=true})[1]>200 and V2.Get("Shaolin",true)==V2.Get("Shaolin") and V2.Get(nil)==nil and V2.Get("Alliance")==nil)
local list={} for _,d in Config.Domains do table.insert(list,{d.Id}) end table.insert(list,{"Culte",true})
local most,sum=0,0 for i,l in list do for _,full in {false,true} do local id=l[1] local m=rig(V.new(0,0,-10),{Souffle=id,Haut=l[2],Lame=1},id~="Peng") local cf=CFrame.lookAt(V.new(0,0,-10),V.new(3,0,-20)) local col=Config.QiLook(id,l[2]).Main peak=live
 fx.cast({Model=m,Qi=id,Time=.5,Hits=2,Full=full,Color=col}) run(.3) local hand=m:FindFirstChild("RightHand") local tr=0 for _,c in hand.ch do if c.ClassName=="Trail" then tr+=1 end end assert(tr>=(id=="Bete" and 3 or l[2] and 2 or 1),id.." traînée "..tr) run(.2)
 for k=1,2 do fx.tech({Model=m,CF=cf,Qi=id,Range=13,Angle=k==1 and 110 or 360,Full=full,Index=k,Color=col}) for z=1,3 do fx.impact({Pos=V.new(z,0,-18),By=m,On=pl,Color=col}) end run(.15) end fx.slash({CF=cf,Model=m,Range=8}) fx.impact({Pos=V.new(0,0,-12),By=m}) most=math.max(most,peak-base) run(5) m:Destroy() local s=ink.stats() if #s.Folder.ch~=s.Made or s.Flying~=0 or next(s.Wakes) or s.Plates~=0 or s.Clouds~=0 then print("reste",id,#s.Folder.ch,s.Made,s.Flying,s.Plates,s.Clouds) fail+=1 end end end
local st=ink.stats() check("tout se nettoie : il ne reste que la réserve ("..st.Made.." éclats)",fail==0 and live-base==st.Made and st.Made<=(TOUCH and 60 or 240)) check("pic d'une technique avec six impacts : "..most.." pièces",most<(TOUCH and 260 or 560))
-- foule : vingt combattants à la fois
local crowd={} for i=1,20 do crowd[i]=rig(V.new(i-10,0,-14),{Souffle=list[i][1]},true) fx.cast({Model=crowd[i],Qi=list[i][1],Time=.3,Color=Config.QiAttr[list[i][1]].Main}) end run(.3) for i=1,20 do fx.tech({Model=crowd[i],CF=crowd[i]:FindFirstChild("HumanoidRootPart").CFrame,Qi=list[i][1],Range=13,Angle=110,Index=1,Color=Config.QiAttr[list[i][1]].Main}) end local s=ink.stats() check("vingt techniques à la fois : "..s.Flying.." éclats, "..s.Plates.." motifs, "..s.Clouds.." nuages",s.Flying<=(TOUCH and 60 or 240) and s.Plates<=(TOUCH and 4 or 12) and s.Clouds<=(TOUCH and 4 or 14)) run(5)
for _,m in crowd do m:Destroy() end run(.2)
-- un combattant qui disparaît en plein geste
local m=rig(V.new(0,0,-10),{Souffle="Namgung"},true) fx.cast({Model=m,Qi="Namgung",Time=2,Color=Config.QiAttr.Namgung.Main}) run(.2) m:Destroy() m.Parent=nil run(.2) check("parti en plein geste : plus de sillage",next(ink.stats().Wakes)==nil) run(4)
-- discrétion
local m=rig(V.new(0,0,-10),{Souffle="Sang",Sobre=true},true) local red=Config.QiAttr.Sang.Main local d={Model=m,Qi="Sang",Time=.3,Full=true,Color=red} fx.cast(d) local t={Model=m,CF=CFrame.new(0,0,-10),Qi="Sang",Range=13,Angle=110,Index=1,Color=red,Full=true} local before=live fx.tech(t) local i={Pos=V.new(0,0,-16),By=m,Color=red} fx.impact(i) local leak=false for _,f in {folder,ink.stats().Folder} do for _,p in f.ch do if p.Transparency~=1 and p.Color and (p.Color[1]==red[1] or p.Color==V2.Get("Sang").couleurPrincipale) then leak=true end end end check("masque : ni couleur, ni motif de la secte",d.Color~=red and i.Color~=red and not leak and ink.stats().Plates==0 and live-before<25) run(4) m:Destroy()
local m=rig(V.new(0,0,-10),{Souffle="Hao"},true) fx.cast({Model=m,Qi="Hao",Time=.3,Color=red}) fx.tech({Model=m,CF=CFrame.new(0,0,-10),Qi="Hao",Range=13,Angle=110,Index=1,Color=red}) check("Hao reste discret",ink.stats().Plates==0) run(4) m:Destroy()
-- un style choisi, les formes connues, et l'aura masquée
do local function burst(at,qi,part) local m=rig(V.new(0,0,-10),at,true) local b=ink.stats().Flying local cf=CFrame.new(0,0,-10) fx.cast({Model=m,Qi=qi,Part=part,Time=.1,Color=Config.QiAttr[qi].Main}) fx.tech({Model=m,CF=cf,Qi=qi,Part=part,Range=13,Angle=110,Index=1,Color=Config.QiAttr[qi].Main}) local s=ink.stats() local n,pl=s.Flying-b,s.Plates run(6) m:Destroy() return n,pl end
local n0=burst({Souffle="Shaolin"},"Tang",0) local n1,pl1=burst({Souffle="Shaolin"},"Tang",1) check("formes : "..n0.." éclats puis "..n1,TOUCH and n1==n0 or not TOUCH and n1>n0 and n1<=n0+9) check("style choisi : il se voit",pl1>0) local n2,pl2=burst({Souffle="Shaolin",Sobre=true},"Tang",1) check("aura masquée : le style choisi reste caché",pl2==0 and n2<=n1) end
-- l'essai admin
local m=rig(V.new(0,0,-10),{},true) local all={} for _,l in list do table.insert(all,{Qi=l[1],High=l[2]==true,Model=m,Name=l[1],Color=Config.QiLook(l[1],l[2]).Main,Shape=1}) end local casts=0 local oc=fx.cast fx.cast=function(x) casts+=1 return oc(x) end fx.vfxTest(all) run(70) check("l'essai joue les "..casts.." effets",casts==25) local s=ink.stats() check("et ne laisse rien",s.Flying==0 and live-base-s.Made==4) m:Destroy()
fx.tech({CF=CFrame.new(0,0,-5),Range=8,Angle=90,Color=red}) check("sans maison : l'ancien effet",ink.stats().Plates==0)
'''
open('/tmp/tv1.lua','w').write(lua.replace('TOUCH','false')); open('/tmp/tv2.lua','w').write(lua.replace('TOUCH','true'))
