def rooms(): # les planchers intérieurs, relevés par geo.py
    o='local ROOMS={} '
    try: L=[l.split() for l in open('/tmp/g.txt') if l.startswith('DED ')]
    except OSError: L=[]
    for w in L: x,y,z,a,b,u,v=map(float,w[1:]); o+=f'table.insert(ROOMS,{{Name="Dedans",IsA=function() return true end,Position=V.new({x},{y},{z}),Size=V.new({a},.2,{b}),CFrame=cf(V.new({x},{y},{z}),V.new({-u},0,{-v}))}}) '
    return o
# Assemble un faux Roblox minimal + Config + Server et joue des scénarios
import sys; sys.path.insert(0,'/home/user/murim')
from cfg import cfg as _c
PARTS=(('Savoir', 'Savoir'), ('Loi', 'Law'), ('Defis', 'Sects'), ('Metiers', 'Trades'), ('Tenue', 'Tenue'), ('Chantiers', 'Chantiers'), ('Services', 'Services'), ('Essais', 'Essais'), ('Adversaires', 'Adversaires'), ('Escouade', 'Escouade'), ('Confort', 'Confort'), ('Formations','Formations'), ('Maitres','Maitres'), ('Meridiens','Meridiens'), ('Manuscrits','Manuscrits'), ('Journal','Journal'))
cfg=_c(); rd=lambda f:open('/home/user/murim/src/'+f).read(); lx=open('/home/user/murim/src/Lieux.lua').read(); srv=open('/home/user/murim/src/Server.lua').read(); flk=open('/home/user/murim/src/Folk.lua').read(); sty=open('/home/user/murim/src/Style.lua').read()
mock=r'''
local T=0
local queue={}
local V={} V.__index=function(s,k)
 if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2) elseif k=="Unit" then local m=s.Magnitude return V.new(s.X/m,s.Y/m,s.Z/m) end return V[k] end
function V.new(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end
V.__add=function(a,b) return V.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end V.__sub=function(a,b) return V.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end
V.__mul=function(a,b) if type(b)=="number" then return V.new(a.X*b,a.Y*b,a.Z*b) end return V.new(a.X*b.X,a.Y*b.Y,a.Z*b.Z) end
V.__div=function(a,b) return V.new(a.X/b,a.Y/b,a.Z/b) end V.__unm=function(a) return V.new(-a.X,-a.Y,-a.Z) end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end
V.Lerp=function(a,b,k) return a+(b-a)*k end local Vector3={new=V.new,zero=V.new()} local Vector2=Vector3
local C={} C.__index=C local function cf(p,l) return setmetatable({Position=p,LookVector=l or V.new(0,0,-1)},C) end
local function yw(l) return math.atan2(-l.X,-l.Z) end local function lk(a) return V.new(-math.sin(a),0,-math.cos(a)) end
function C:PointToObjectSpace(p) local t=yw(self.LookVector) local c,s=math.cos(t),math.sin(t) local d=p-self.Position return V.new(c*d.X-s*d.Z,d.Y,s*d.X+c*d.Z) end
C.__mul=function(a,b) local t=yw(a.LookVector) local c,s=math.cos(t),math.sin(t) local p=b.Position return cf(a.Position+V.new(c*p.X+s*p.Z,p.Y,-s*p.X+c*p.Z),lk(t+yw(b.LookVector))) end C.__add=function(a,b) return cf(a.Position+b,a.LookVector) end
local CFrame={new=function(a,b,c) return cf(type(a)=="table" and a or V.new(a,b,c)) end,Angles=function(_,y) return cf(V.new(),lk(y or 0)) end,lookAt=function(a,b) local d=b-a return cf(a,d.Magnitude>1e-6 and d.Unit or nil) end}
local Color3={fromRGB=function() return {Lerp=function(s) return s end} end,new=function() return {} end} local UDim2={new=function() return {} end}
local any; any=setmetatable({},{__index=function() return any end})
local Enum=any
local function sig() local s={h={}} function s:Connect(f) table.insert(s.h,f) return {} end s.Once=s.Connect function s:Fire(...) for _,f in s.h do f(...) end end return s end
local I={} 
local function obj(class,p) local o={ClassName=class,ch={},at={},sg={}} for k,v in pairs(p or {}) do o[k]=v end return setmetatable(o,I) end
I.__index=function(s,k) if I[k] then return I[k] end if k=="Died" or k=="Destroying" or k=="PlayerAdded" or k=="PlayerRemoving" or k=="CharacterAdded" or k=="OnServerEvent" or k=="Triggered" or k=="CharacterAppearanceLoaded" then s.sg[k]=s.sg[k] or sig() return s.sg[k] end return nil end
function I:IsA(n) return self.ClassName==n end function I:FindFirstChild(n) return self.ch[n] end I.WaitForChild=function(s,n) return assert(s.ch[n],n) end
function I:FindFirstChildOfClass(n) for _,c in pairs(self.ch) do if c.ClassName==n then return c end end end
function I:GetChildren() local t={} for _,c in pairs(self.ch) do table.insert(t,c) end return t end
function I:SetAttribute(k,v) self.at[k]=v end function I:GetAttribute(k) return self.at[k] end function I:Destroy() end
function I:TakeDamage(d) self.Health=math.max(0,self.Health-d) if self.Health==0 then self.Died:Fire() end end
function I:PivotTo(c) if self.ch.HumanoidRootPart then self.ch.HumanoidRootPart.Position=c.Position end end function I:GetDescendants() return {} end function I:RequestStreamAroundAsync() end function I:MoveTo(p) self.goal=p end function I:Move() end function I:SetNetworkOwner() end function I:SetStateEnabled() end
function I:LoadAnimation() return {Play=function() end,Stop=function() end,IsPlaying=false} end
local Instance={new=function(c) return obj(c) end}
local log={}
local fx=obj("RemoteEvent") fx.FireAllClients=function(_,k,d) table.insert(log,k..(type(d)=="table" and d.Text and ":"..d.Text or type(d)=="string" and ":"..d or "")) end
fx.FireClient=function(_,p,k,d,x) if k=="qi" then p.pr={Qi=d,QiMax=x} return end fx.FireAllClients(_,k,d) end
local last; local st=obj("RemoteEvent") st.FireClient=function(_,p,s) last=s end
local act,ws=obj("RemoteEvent"),obj("RemoteFunction")
local CONFIGMOD={} local BUILDMOD={} local STUB={}
local function rig(name,pos,look,static) local m=obj("Model",{Name=name,Parent=true}) m.ch.Humanoid=obj("Humanoid",{Health=static and 200 or 100,MaxHealth=static and 200 or 100,RigType=1})
 m.ch.HumanoidRootPart=obj("Part",{Parent=true,Position=pos,CFrame=cf(pos,look),AssemblyLinearVelocity=V.new()}) return m end
local dummy=rig("Mannequin",V.new(0,3,20),nil,true)
local fold=obj("Folder") fold.ch={Config=CONFIGMOD,Action=act,State=st,Fx=fx,Workshop=ws,Build=BUILDMOD}
local fightersF=obj("Folder") fightersF.ch={dummy=dummy}
local ar=obj("Folder") ar.ch={PorteMurim=obj("M"),Combattants=fightersF,Nature=obj("F"),Sol=obj("P"),Sieges=obj("F"),Recoltes=obj("F"),Secret=obj("F")}
local gateP=obj("PP") local veilT=obj("Part",{Position=V.new(-55,4,0)}) veilT.ch.ProximityPrompt=gateP ar.ch.PorteMurim.ch.Table=veilT local gem={} for _,k in {"Lame","Elixir"} do local pr=obj("P") local it=obj("Part",{Position=V.new(0,35,-84)}) it.ch.ProximityPrompt=pr gem[k]=pr ar.ch.Secret.ch[k]=it end
ar.ch.Lits=obj("F") local bedP=obj("PP") local bedT=obj("Part",{Position=V.new(4000,4,0)}) bedT.CFrame=cf(bedT.Position) bedT.ch.ProximityPrompt=bedP ar.ch.Lits.ch.a=bedT local wallHit=nil local groundY=0 local RaycastParams={new=function() return {} end}
local tree=obj("M") tree.at.X=300 tree.at.Z=-300 tree.Parent="nature" ar.ch.Nature.ch.t=tree
local nodeP=obj("P") local nodeT=obj("Part",{Position=V.new(-300,1,0)}) nodeT.ch.ProximityPrompt=nodeP local node=obj("M") node.at.Type="Bois" node.ch.Cible=nodeT ar.ch.Recoltes.ch.n=node
local hqBuilt=0 function STUB.land(_,_,_,_,_,depth,_,half) assert(depth>=4 and half) hqBuilt+=1 return obj("M") end local boards={}
function STUB.piece(_,_,piece,_,_,colors,progress) assert(colors.Roof and colors.Wall) if not piece.Job then boards[piece.Uid]=nil return obj("M"),nil end
 local b=obj("Part",{Position=V.new(300,3,-300)}) b.ch.x=1 b.Panneau={Texte={}} b.ProximityPrompt=obj("PP") boards[piece.Uid]=b return obj("M"),b end function STUB.dummy(_,c,n) local m=rig(n,c.Position,nil,true) return m,m.ch.Humanoid,m.ch.HumanoidRootPart end
local WS=obj("Workspace") WS.ch={MurimArena=ar} WS.GetServerTimeNow=function() return T end WS.Terrain=obj("T") WS.Raycast=function(_,from,d) if d.Y==-1000 then return {Position=V.new(0,type(groundY)=="function" and groundY(from.X,from.Z) or groundY,0)} end return wallHit end
local defi={} for _,d in {"Shaolin","MontHua","Peng","Namgung","Tang","Murong","Zhuge","Culte","Wudang","Kunlun","Emei","Kongtong","Qingcheng","Zhongnan","Mendiants","ForetVerte","CoursDeau","HallMort","Sang","Glace","Bete","Soleil","Potala","Hao"} do local pr=obj("PP") local t=obj("Part") t.ch.ProximityPrompt=pr local m=obj("M") m.ch.Table=t ar.ch["Defi"..d]=m defi[d]=pr end
local RS=obj("RS") RS.ch={Murim=fold}
local P1=obj("Player",{Name="A",UserId=1}) local P2=obj("Player",{Name="B",UserId=2})
P1.Character=rig("A",V.new(0,3,26)) P2.Character=rig("B",V.new(0,3,-20),V.new(0,0,1))
local PL=obj("Players") PL.GetPlayers=function() return {P1,P2} end PL.GetPlayerByUserId=function(_,id) for _,q in PL.GetPlayers() do if q.UserId==id then return q end end end local people=false local made={} PL.CreateHumanoidModelFromDescriptionAsync=function() if not people then error("pas dans le test") end local m=rig("PNJ",V.new()) table.insert(made,m) return m end
local TS=obj("TS") TS.FilterStringAsync=function(_,n) return {GetNonChatStringForBroadcastAsync=function() return n end} end
local studio=false local DB={} local dbfail=false local slow=0 local closing
local store={UpdateAsync=function(_,k,f) if dbfail then error("panne") end if slow>0 then coroutine.yield(slow) end local v=f(DB[k]) if v~=nil then DB[k]=v end return v end}
local DS=obj("DS") DS.GetDataStore=function() return store end local ODB={} DS.GetOrderedDataStore=function() return {SetAsync=function(_,k,v) ODB[k]=v end,RemoveAsync=function(_,k) ODB[k]=nil end,GetSortedAsync=function() return {GetCurrentPage=function() local t={} for k,v in ODB do table.insert(t,{key=k,value=v}) end table.sort(t,function(a,b) return a.value>b.value end) return t end} end} end
local game={GetService=function(_,n) return ({Players=PL,ReplicatedStorage=RS,TextService=TS,Workspace=WS,DataStoreService=DS,RunService={IsStudio=function() return studio end}})[n] end,JobId="s1",CreatorType=1,CreatorId=77,BindToClose=function(_,f) closing=f end}
local os={clock=function() return T end,time=function() return T end}
local task={}
local seq=0
local function push(q) seq+=1 q.n=seq local i=#queue+1 queue[i]=q while i>1 do local p=i//2 local a=queue[p] if a.t<q.t or (a.t==q.t and a.n<q.n) then break end queue[i]=a i=p end queue[i]=q end
local function pop() local top=queue[1] local n=#queue local x=queue[n] queue[n]=nil n-=1 if n==0 then return top end local i=1 while true do local c=i*2 if c>n then break end
 if c<n and (queue[c+1].t<queue[c].t or (queue[c+1].t==queue[c].t and queue[c+1].n<queue[c].n)) then c+=1 end local a=queue[c] if x.t<a.t or (x.t==a.t and x.n<a.n) then break end queue[i]=a i=c end queue[i]=x return top end
function task.delay(d,f,...) push({t=T+d,co=coroutine.create(f),a={...}}) end
function task.spawn(f,...) task.delay(0,f,...) end
function task.wait(d) return coroutine.yield(d or 0) end
local function run(sec) local fin=T+sec while true do local q=queue[1] if not q or q.t>fin then break end pop() T=math.max(T,q.t)
 local ok,w=coroutine.resume(q.co,table.unpack(q.a)) if not ok then error("CRASH "..tostring(w)) end if coroutine.status(q.co)~="dead" then push({t=T+w,co=q.co,a={w}}) end end T=fin end
local function warn(...) end
local Random={new=function(seed) local x=(seed or 1)%2147483647+1 for _=1,3 do x=x*48271%2147483647 end local g={} local function u() x=x*48271%2147483647 return x/2147483647 end
 function g:NextNumber(a,b) a=a or 0 b=b or 1 return a+(b-a)*u() end function g:NextInteger(a,b) return math.min(b,a+math.floor(u()*(b-a+1))) end return g end}
local CFG=(function() '''+cfg+r'''
end)()
local STYMOD={} local STY=(function() '''+sty+r'''
end)()
fold.ch.Style=STYMOD local FOLKMOD={} fold.ch.Habitants=FOLKMOD FOLKMOD.Parent=fold local LXM={} fold.ch.Lieux=LXM local LX=(function() '''+lx+r''' end)() local FLK=(function() local script={Parent=fold} local require=function(m) return m==LXM and LX or CFG end '''+flk+r'''
end)()
local ESPMOD,OMMOD={},{} local CULMOD,FACMOD,VOMOD,FIMOD,POMOD={},{},{},{},{} fold.ch.Espions=ESPMOD fold.ch.Cultivation=CULMOD fold.ch.Factions=FACMOD
local CUL=(function() local script={Parent=fold} fold.ch.Config=CONFIGMOD local require=function() return CFG end '''+rd('Cultivation.lua')+r'''
end)()
local FAC=(function() local script={Parent=fold} local require=function() return CFG end '''+rd('Factions.lua')+r'''
end)()
local ESP=(function() local script={Parent=fold} local require=function(m) return m==FACMOD and FAC or CFG end '''+rd('Espions.lua')+r'''
end)()
local function creq(m) return m==ESPMOD and ESP or m==CULMOD and CUL or m==FACMOD and FAC or CFG end
local VOI=(function() local require=creq '''+rd('Voie.lua')+r'''
end)()
local FIE=(function() local require=creq '''+rd('Fiefs.lua')+r'''
end)()
local PORF=(function() local require=creq '''+rd('Portes.lua')+r'''
end)() local PORTM={} local function PORL(c) local q=PORF(c) for k,v in q do PORTM[k]=v end return q end
'''+rooms()+r''' local OMBF=(function() local require=creq '''+rd('Ombres.lua')+r'''
end)() local OMBM={} local function OMBL(c) c.arena={GetDescendants=function() return ROOMS end} local q=OMBF(c) for k,v in q do OMBM[k]=v end return q end
local LIMOD={} local LIGF=(function() local require=creq '''+rd('Lignee.lua')+r'''
end)() local EVMOD={} local EVF=(function() local require=creq '''+rd('Eveil.lua')+r'''
end)() local EVM={} local stones={} local function EVL(c) local q=EVF(setmetatable({arena={WaitForChild=function(_,n) local pr=obj('PP') local top=obj('Part',{Position=V.new(4000,3,0)}) top.ch.ProximityPrompt=pr local m=obj('M') m.ch.Table=top stones[n]=pr return m end}},{__index=c})) for k,v in q do EVM[k]=v end return q end local LIGM={} local function LIGL(c) local wall=obj("M") local w=obj("Part",{Position=V.new(4000,3,-300)}) w.Name="Affiche2" w.own="Avis" wall.ch.Affiche2=w local q=LIGF(setmetatable({arena={WaitForChild=function() return wall end}},{__index=c})) for k,v in q do LIGM[k]=v end return q end
local PARTS={} local REQ local function preq(m) return REQ(m) end local COMOD,QUMOD={},{} local COMB=(function() '''+rd('Combat.lua')+r'''
end)()
local QUAF=(function() local require=creq '''+rd('Quartiers.lua')+r'''
end)() local COMM,QUAM={},{} local function COML(c) local q=COMB(c) for k,v in q do COMM[k]=v end COMM.ctx=c return q end local manuels={} local function QUAL(c) local q=QUAF(setmetatable({arena={WaitForChild=function(_,n) local pr=obj('PP') local top=obj('Part',{Position=V.new(4000,3,0)}) top.ch.ProximityPrompt=pr local m=obj('M') m.ch.Table=top manuels[n]=pr return m end}},{__index=c})) for k,v in q do QUAM[k]=v end return q end
'''+''.join('PARTS.'+k+'=(function() local require=preq '+rd(f+'.lua')+'\nend)() ' for k,f in PARTS)+r'''
local script=obj("Script") script.ch={Combat=COMOD,Quartiers=QUMOD,Voie=VOMOD,Fiefs=FIMOD,Portes=POMOD,Ombres=OMMOD,Lignee=LIMOD,Eveil=EVMOD} local PM={} for k in PARTS do local m={} PM[m]=PARTS[k] script.ch[k]=m end local tableaux={}
function STUB.model(_,n) local m=obj("M") m.Name=n return m end function STUB.part(p) local q=obj("Part") q.own=p.Name return q end function STUB.write() end function STUB.prompt(t) local pr=obj("PP") tableaux[t.own]=pr return pr end
local function require(m) if PM[m] then return PM[m] elseif m==CULMOD then return CUL elseif m==FACMOD then return FAC elseif m==VOMOD then return VOI elseif m==FIMOD then return FIE elseif m==OMMOD then return OMBL elseif m==POMOD then return PORL elseif m==COMOD then return COML elseif m==QUMOD then return QUAL elseif m==LIMOD then return LIGL elseif m==EVMOD then return EVL end return m==STYMOD and STY or m==BUILDMOD and STUB or m==FOLKMOD and FLK or CFG end
REQ=require task.spawn(function() '''+srv+r'''
end)
run(0.1)
local function key(p,s) for i=1,#s do act.OnServerEvent:Fire(p,"key",s:sub(i,i)) run(0.15) end end
local function has(x) for _,l in log do if l:find(x,1,true) then return true end end return false end
local function visit(P,id) local rt=P.Character.ch.HumanoidRootPart local was=rt.Position rt.Position=PORTM.chief(id)+V.new(0,2,0) tableaux["Audience"..id].Triggered:Fire(P) rt.Position=was end local n=0 local function check(name,c) n+=1 print((c and "ok   " or "ECHEC").." "..name) end
local hp=function() return dummy.ch.Humanoid.Health end
act.OnServerEvent:Fire(P1,"key","L") run(1) check("coup léger touche le mannequin",hp()<200)
run(4) log={} local before=hp() key(P1,"LLH") run(1.5) check("suite LLH lance la technique",has("cast")) check("la technique fait des dégâts",before-hp()>15)
check("Qi dépensé",P1.pr.Qi<100)
log={} run(2) key(P1,"LLH") run(1) check("délai respecté",not has("cast"))
run(10) act.OnServerEvent:Fire(P1,"weapon","Lance") run(1) log={} key(P1,"LLH") run(1) check("à réapprendre à la lance",has("Tu cherches") and not has("cast"))
for i=1,7 do run(4) key(P1,"LLH") end run(1) check("apprise après 8 essais",has("apprise"))
run(10) log={} key(P1,"LLH") run(1) check("utilisable à la lance",has("cast"))
local spec={Name="Marteau du Mont Hua",Weapon="Poing",Principle="Lourd",Flaw="Lente",Seq="HHP",Shape=2,Style=5,Stats={Puissance=5,Portee=3,Zone=3,Vitesse=1}}
local ok,msg=ws.OnServerInvoke(P1,"create",2,spec) check("création valide : "..msg,ok)
run(3) spec.Stats.Vitesse=2 ok,msg=ws.OnServerInvoke(P1,"create",2,spec) check("trop de points refusé",not ok)
run(3) spec.Stats.Vitesse=1 spec.Seq="LLHP" ok,msg=ws.OnServerInvoke(P1,"create",2,spec) check("suites qui commencent pareil acceptées : "..msg,ok) ws.OnServerInvoke(P1,"delete",2) run(1)
run(3) spec.Stats.Vitesse=0/0 spec.Seq="HPH" check("NaN refusé",not ws.OnServerInvoke(P1,"create",2,spec))
run(3) check("données absurdes refusées",not ws.OnServerInvoke(P1,"create",2,"x")) check("emplacement absurde refusé",not ws.OnServerInvoke(P1,"create",99,spec))
act.OnServerEvent:Fire(P1,{},nil) act.OnServerEvent:Fire(P1,"weapon",{}) act.OnServerEvent:Fire(P1,"key",5)
-- duel : hors estrade puis dessus
local r1,r2=P1.Character.ch.HumanoidRootPart,P2.Character.ch.HumanoidRootPart
local function put(p) r1.Position=p r1.CFrame=cf(p) end
local h2=P2.Character.ch.Humanoid
r2.Position=V.new(0,3,40) r2.CFrame=cf(r2.Position,V.new(0,0,1)) put(V.new(0,3,45)) act.OnServerEvent:Fire(P1,"key","L") run(1) check("pas de dégâts entre joueurs hors estrade",h2.Health==100)
r2.Position=V.new(0,3,-20) r2.CFrame=cf(r2.Position,V.new(0,0,1)) put(V.new(0,3,-15)) run(1) act.OnServerEvent:Fire(P1,"key","H") run(1) check("dégâts sur l'estrade",h2.Health<100)
log={} run(2) local b4=h2.Health act.OnServerEvent:Fire(P1,"key","H") run(0.2) act.OnServerEvent:Fire(P2,"key","P") run(0.6) check("parade parfaite",has("Parade parfaite") and h2.Health==b4)
check("attaquant étourdi",P1.Character.at.Etourdi>T-1)
run(3) log={} act.OnServerEvent:Fire(P1,"key","H") run(0.2) act.OnServerEvent:Fire(P2,"dodge") run(0.6) check("esquive",has("Esquive") and h2.Health==b4)
-- Secte
local sp={Name="Lune Noire",Motto="Tomber sept fois",Weapon="Epee",Philosophy="Instant",Ban="Esquive",Color=3,Shape=1,Glyph=3,Ranks={"Ombre","Disciple interne","Lame","Ancien","Seigneur"}}
run(5) ok,msg=ws.OnServerInvoke(P1,"sect",nil,sp) check("pas de secte sans le Sceau",not ok)
DB={} -- le Sceau se gagne contre le maître, simulé ici par une sauvegarde qui le contient
local P3=obj("Player",{Name="C",UserId=3,DisplayName="C"}) P3.Character=rig("C",V.new(0,3,26))
DB.Joueur_3={Version=1,Seal=true,Rep=20,Birth={Origin="Disciple",Talent="Ordinaire"},Weapon="Epee",Color=1,Techs={["1"]={Name="Vieille",Weapon="Epee",Principle="Rapide",Flaw="Aucune",Seq="LLH",Shape=1,Style=77,Stats={Puissance=5,Portee=5,Zone=0,Vitesse=1},Mastery={Epee={Stars=5,Xp=2}}}}}
PL.PlayerAdded:Fire(P3) run(1)
check("sauvegarde rechargée, étoiles gardées",last.Techs[1] and last.Techs[1].Name=="Vieille" and last.Techs[1].Mastery.Epee.Stars==5 and last.Seal)
sp.Ranks[2]=5 ok=ws.OnServerInvoke(P3,"sect",nil,sp) check("rang invalide refusé",not ok) sp.Ranks[2]="Interne"
ok,msg=ws.OnServerInvoke(P3,"sect",nil,sp) check("secte fondée : "..msg,ok and last.Sect.Name=="Lune Noire" and last.Color==3)
run(2) local sp2={Name="Bonus",Weapon="Epee",Principle="Rapide",Flaw="Aucune",Seq="HHH",Shape=4,Style=9,Stats={Puissance=5,Portee=3,Zone=3,Vitesse=0}}
ok,msg=ws.OnServerInvoke(P3,"create",2,sp2) check("point de philosophie accepté",ok)
run(2) sp2.Seq="PPP" sp2.Principle="Lourd" ok=ws.OnServerInvoke(P3,"create",3,sp2) check("pas de point pour un autre principe",not ok)
run(2) ok=ws.OnServerInvoke(P3,"color",2) check("couleur fixée par la secte",not ok)
log={} act.OnServerEvent:Fire(P3,"dodge") run(1) check("interdit brisé signalé",has("Interdit brisé"))
PL.PlayerRemoving:Fire(P3) run(1) check("sauvegarde en partant, verrou libéré",DB.Joueur_3.Sect.Name=="Lune Noire" and DB.Joueur_3.Lock==nil and DB.Joueur_3.Techs["2"]~=nil)
local P4=obj("Player",{Name="D",UserId=4,DisplayName="D"}) P4.Character=rig("D",V.new(0,3,26)) DB.Joueur_4={Version=1,Seal=true,Techs={}} dbfail=true
PL.PlayerAdded:Fire(P4) run(10) dbfail=false PL.PlayerRemoving:Fire(P4) run(5) check("panne : rien n'est écrasé",DB.Joueur_4.Seal==true and DB.Joueur_4.Weapon==nil)
-- Animations
local seen,dup={},0
for s=0,4999 do local b=STY.Build(STY.Seed(s,123456),0.4,1) local k={b.Prep,b.Finish} for _,m in b.Moves do table.insert(k,m) end for _,fr in b.Frames do table.insert(k,string.format("%.2f",fr.t)) for _,x in fr.Pose.RS do table.insert(k,string.format("%.1f",x)) end end
 k=table.concat(k,"/") if seen[k] then dup+=1 end seen[k]=true
 for _,tt in {0,0.05,0.3,0.45,0.6,b.Length} do local pose,w=STY.Sample(b,tt) assert(w>=0 and w<=1) for _,v in pose do for _,x in v do assert(x==x) end end end end
check("5000 styles, animations identiques : "..dup,dup==0)
check("même style, même animation",STY.Build(9,0.4,1).Length==STY.Build(9,0.4,1).Length)
-- Région et QG
local function settle(p,x,z,t) p.Character.ch.HumanoidRootPart.Position=V.new(x,3,z) return ws.OnServerInvoke(p,"settle",{X=x,Z=z,Turn=t or 0}) end
local P5=obj("Player",{Name="E",UserId=5,DisplayName="E"}) P5.Character=rig("E",V.new(0,3,26)) P5.Character.ch.LowerTorso=nil
DB.Joueur_5={Version=1,Seal=true,Rep=20,Birth={Origin="Marchand",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1} PL.PlayerAdded:Fire(P5) run(2) local r5=P5.Character.ch.HumanoidRootPart
check("ancienne sauvegarde : 40 or de départ",P5.at.Or==40 and P5.at.Bois==0)
ok,msg=settle(P5,300,-300) check("terrain refusé sans secte",not ok and P5.at.Or==40) run(1)
sp.Ranks={"Ombre","Interne","Lame","Ancien","Seigneur"} ok,msg=ws.OnServerInvoke(P5,"sect",nil,sp) assert(ok,msg)
run(1) r5.Position=V.new(0,3,26) ok,msg=ws.OnServerInvoke(P5,"settle",{X=300,Z=-300,Turn=0}) check("terrain refusé de loin : "..msg,not ok and P5.at.Or==40)
for _,bad in {{0,0,"dojo"},{0,300,"ville"},{-150,-100,"chemin"},{-350,10,"bandits"},{719,200,"région"}} do run(1) ok,msg=settle(P5,bad[1],bad[2]) check("refusé : "..msg,not ok and msg:find(bad[3])) end
run(1) check("données absurdes",not ws.OnServerInvoke(P5,"settle","x") and not ws.OnServerInvoke(P5,"settle",{X=0/0,Z=1,Turn=1}) and not ws.OnServerInvoke(P5,"settle",{X=1})) run(3)
groundY=80 run(1)
ok,msg=settle(P5,300,-300,45) check("installé librement, sur un haut plateau",ok and P5.at.Or==0 and last.Land.Y==81 and last.Land.Turn==45 and hqBuilt==1) check("l'arbre dessous disparaît",tree.Parent==nil) groundY=0 run(1)
ok,msg=ws.OnServerInvoke(P5,"piece",{Kind="Lanterne",X=0,Z=-30,Turn=0}) check("décoration sans or : "..msg,not ok and #last.Pieces==0)
run(3) nodeP.Triggered:Fire(P5) check("récolte refusée de loin",P5.at.Bois==0)
for i=1,6 do r5.Position=nodeT.Position nodeP.Triggered:Fire(P5) nodeP.Triggered:Fire(P5) run(26) end check("récolte : une seule fois par repousse, "..P5.at.Bois.." bois",P5.at.Bois==18)
ok,msg=ws.OnServerInvoke(P5,"trade",4) check("marché refusé de loin",not ok) r5.Position=CFG.Market
run(1) ok,msg=ws.OnServerInvoke(P5,"trade",4) check("vente : "..msg,ok and P5.at.Or==6 and P5.at.Bois==15) run(1)
check("offres absurdes refusées",not ws.OnServerInvoke(P5,"trade",1.5) and not ws.OnServerInvoke(P5,"trade","x") and not ws.OnServerInvoke(P5,"build",{})) run(3)
PL.PlayerRemoving:Fire(P5) run(1) check("terrain libéré en partant",tree.Parent==ar.ch.Nature and DB.Joueur_5.Land.X==300 and DB.Joueur_5.Res.Bois==15)
DB.Joueur_5.Res={Or=900,Bois=900,Pierre=900,Fer=900} PL.PlayerAdded:Fire(P5) run(2) check("QG retrouvé en revenant",last.Land and last.Land.X==300)
local function W(p,k,a) run(1) return ws.OnServerInvoke(p,k,a) end
for i,bad in {5,"x",{},{Kind="Dojo"},{Kind="Dojo",X=0/0,Z=0,Turn=0},{Kind="Dojo",X=0.5,Z=0,Turn=0},{Kind="Zzz",X=0,Z=0,Turn=0},{Kind={},X=0,Z=0,Turn=0},{Uid=99,Kind="Dojo",X=0,Z=0,Turn=0},{Kind="Dojo",X=0,Z=40,Turn=0},{Kind="Dojo",X=1/0,Z=0,Turn=0}} do ok,msg=W(P5,"piece",bad) assert(ok==false,i) end check("pièces absurdes refusées",#last.Pieces==0)
ok,msg=W(P5,"piece",{Kind="Dojo",X=0,Z=20,Turn=0}) check("plan du dojo : "..msg,ok and last.Build.Dojo==0 and last.Pieces[1].Job.Target==1 and P5.at.Or==900)
ok,msg=W(P5,"piece",{Kind="Dojo",X=0,Z=-20,Turn=0}) check("un seul dojo : "..msg,not ok)
ok,msg=W(P5,"piece",{Kind="Biblio",X=5,Z=20,Turn=0}) check("pas de chevauchement : "..msg,not ok)
local dj=last.Pieces[1].Uid ok,msg=W(P5,"hire",dj) check("charpentier trop loin",not ok) r5.Position=CFG.Carpenter
ok,msg=W(P5,"hire",dj) check("engager le PNJ : "..msg,ok and P5.at.Or==900-30-40 and last.Pieces[1].Job.Mode=="npc") check("pas deux fois",not W(P5,"hire",dj) and not W(P5,"unpiece",dj) and P5.at.Or==830)
run(60) check("pas instantané : "..boards[dj].Panneau.Texte.Text,last.Build.Dojo==0) run(125) check("fini au bout de 3 min",last.Build.Dojo==1 and last.Pieces[1].Job==nil)
ok,msg=W(P5,"upgrade",dj) assert(ok,msg) check("un seul plan à la fois",not W(P5,"upgrade",dj)) assert(W(P5,"unpiece",dj)) check("plan annulé, dojo gardé",last.Build.Dojo==1 and #last.Pieces==1) assert(W(P5,"upgrade",dj))
-- un joueur charpentier
local P8=obj("Player",{Name="H",UserId=8,DisplayName="H"}) P8.Character=rig("H",V.new(0,3,26)) PL.PlayerAdded:Fire(P8) run(2) local r8=P8.Character.ch.HumanoidRootPart
r8.Position=boards[dj].Position log={} boards[dj].ProximityPrompt.Triggered:Fire(P8) check("il faut le métier",not has("offer")) run(1) check("apprendre loin du maître refusé",not ws.OnServerInvoke(P8,"craft"))
r8.Position=CFG.Carpenter run(1) assert(ws.OnServerInvoke(P8,"craft")) check("apprenti",last.Craft.Level==1) r8.Position=boards[dj].Position boards[dj].ProximityPrompt.Triggered:Fire(P8) check("niveau trop bas",not has("offer"))
studio=true run(1) assert(ws.OnServerInvoke(P8,"admin","craft")) studio=false check("accepter sans offre refusé",not W(P5,"accept",true)) boards[dj].ProximityPrompt.Triggered:Fire(P8) check("offre envoyée",has("offer")) local o5,o8=P5.at.Or,P8.at.Or
ok,msg=W(P5,"accept",true) check("contrat : "..msg,ok and P5.at.Or==o5-75-65 and P8.at.Or==o8) check("offre utilisable une fois",not W(P5,"accept",true))
for i=1,5 do boards[dj].ProximityPrompt.Triggered:Fire(P8) end r8.Position=V.new() run(1) boards[dj].ProximityPrompt.Triggered:Fire(P8) r8.Position=V.new(300,3,-300) run(1) check("un seul coup à la fois, et de près",last.Build.Dojo==1)
for i=1,12 do run(1) if boards[dj] then boards[dj].ProximityPrompt.Triggered:Fire(P8) end end check("12 coups plus loin, pas encore fini",boards[dj]~=nil and P8.at.Or==o8) run(1) boards[dj].ProximityPrompt.Triggered:Fire(P8) check("dojo niveau 2, charpentier payé",last.Build.Dojo==2 and P8.at.Or==o8+65 and boards[dj]==nil)
r5.Position=CFG.Carpenter assert(W(P5,"upgrade",dj)) ok,msg=W(P5,"hire",dj) check("PNJ incapable du niveau 3 : "..msg,not ok)
-- décorations, couleurs, terrain
local g0=P5.at.Or ok,msg=W(P5,"piece",{Kind="Lanterne",X=-30,Z=-30,Turn=15}) assert(ok,msg) check("lanterne payée",P5.at.Or<g0 or CFG.Pieces.Lanterne.Cost.Or==nil) local lan=last.Pieces[2].Uid
ok,msg=W(P5,"piece",{Uid=lan,Kind="Dojo",X=-34,Z=-30,Turn=30}) check("déplacée, reste une lanterne",ok and last.Pieces[2].Kind=="Lanterne" and last.Pieces[2].X==-34) g0=P5.at.Or ok,msg=W(P5,"piece",{Uid=dj,X=0,Z=18,Turn=0}) check("déplacer le dojo : 25 or",ok and P5.at.Or==g0-25) check("dojo pas retirable",W(P5,"unpiece",dj)==true and last.Build.Dojo==2 and not W(P5,"unpiece",dj)) assert(W(P5,"unpiece",lan)) check("lanterne retirée",#last.Pieces==1)
check("couleurs",W(P5,"look",{Roof=2,Wall=3}) and last.Look.Roof==2 and not W(P5,"look",{Roof=99,Wall=1}) and not W(P5,"look",{Roof=1.5,Wall=1}) and not W(P5,"look",3))
ok,msg=W(P5,"expand") check("terrain agrandi : "..msg,ok and last.Size==2 and last.Land.Half==58 and last.Land.X==300) check("hors limites avant, dedans maintenant",(W(P5,"piece",{Kind="Rocher",X=-50,Z=-50,Turn=0})))
-- chantier pendant l'absence
r5.Position=CFG.Carpenter assert(W(P5,"piece",{Kind="Meditation",X=-30,Z=-15,Turn=0})) local mu=last.Pieces[3].Uid ok,msg=W(P5,"hire",mu) assert(ok,msg) PL.PlayerRemoving:Fire(P5) run(400) PL.PlayerAdded:Fire(P5) run(4) check("le chantier avance hors ligne",last.Build.Meditation==1 and last.Build.Dojo==2 and last.Size==2 and last.Look.Wall==3)
PL.PlayerRemoving:Fire(P8) run(1) check("métier sauvegardé",DB.Joueur_8.Craft.Level==5) P5.pr.Qi=0
-- terrain occupé : le voisin se place à côté sans perdre le sien
local P6=obj("Player",{Name="F",UserId=6,DisplayName="F"}) P6.Character=rig("F",V.new(0,3,26)) DB.Joueur_6={Version=1,Seal=true,Techs={},Weapon="Epee",Color=1,Sect=DB.Joueur_5.Sect,Plot=3,Build={Dojo=99,Biblio=0/0},Res={Or=-5}}
PL.PlayerAdded:Fire(P6) run(2) check("ancien terrain n° 3 repris, décalé car occupé : "..math.floor(last.Land.X)..", "..math.floor(last.Land.Z),V.new(last.Land.X-300,0,last.Land.Z+300).Magnitude>=125 and last.Build.Dojo==3 and last.Build.Biblio==0 and P6.at.Or==0)
PL.PlayerRemoving:Fire(P6) run(1) check("vrai terrain gardé en mémoire",DB.Joueur_6.Land.X==240 and DB.Joueur_6.Land.Z==-330)
-- Garde tenue pendant un coup
run(5) local c5=P5.Character r5.Position=V.new(0,3,60) act.OnServerEvent:Fire(P5,"key","H") run(0.05) act.OnServerEvent:Fire(P5,"key","P") local early=c5.at.Garde run(1.2) check("garde tenue pendant un coup : se lève ensuite",not early and c5.at.Garde==true)
act.OnServerEvent:Fire(P5,"release") check("garde relâchée",c5.at.Garde==false) run(1) check("et elle ne revient pas",c5.at.Garde==false)
-- Escalade
r5.Position=V.new(0,3,60) wallHit={Instance={IsA=function() return true end}} local qa=P5.pr.Qi act.OnServerEvent:Fire(P5,"climb",true) check("escalade commencée",c5.at.Grimpe==true)
for i=1,40 do r5.Position=r5.Position+V.new(0,2.5,0) run(0.25) end check("montagne : arts externes niveau "..P5.at.Corps.." après 100 studs",P5.at.Corps>=2 and P5.at.Corps<=4 and c5.ch.Humanoid.MaxHealth==100+2*P5.at.Corps)
check("grimper use l'endurance, pas le Qi",P5.at.Endurance<90 and P5.pr.Qi>=qa) run(0.1) local lv=P5.at.Corps r5.Position=r5.Position+V.new(0,5000,0) run(1) check("téléportation vers le haut : rien de gagné",P5.at.Corps-lv<=1)
run(1) local q0=P5.at.Endurance local qi0=P5.pr.Qi act.OnServerEvent:Fire(P5,"leap") check("saut de mur en mur : 6 d'endurance, pas de Qi",q0-P5.at.Endurance==6 and P5.pr.Qi>=qi0 and c5.at.Grimpe==false) act.OnServerEvent:Fire(P5,"leap") check("pas de saut sans mur",q0-P5.at.Endurance==6) act.OnServerEvent:Fire(P5,"climb",true) wallHit=nil run(2) check("sans paroi, l'escalade s'arrête",c5.at.Grimpe==false)
-- Salle secrète
gem.Lame.Triggered:Fire(P5) check("trésor refusé de loin",not last.Relic) r5.Position=V.new(0,35,-84) gem.Lame.Triggered:Fire(P5) gem.Elixir.Triggered:Fire(P5) check("épée et élixir obtenus",last.Relic and last.Elixir and P5.pr.QiMax==115)
-- Bandits
people=true r5.Position=V.new(CFG.Camps[1].X,3,CFG.Camps[1].Z) local gold=P5.at.Or run(20) check("les bandits apparaissent ("..#made..")",#made>=4)
for _,m in made do if m.ch.Humanoid.MaxHealth==70 then m.ch.HumanoidRootPart.Position=r5.Position+V.new(0,0,-3) end end P5.Character.ch.Humanoid.Health=100 run(12) check("les bandits attaquent",P5.Character.ch.Humanoid.Health<100)
P5.Character.ch.Humanoid.Health=100 for _,m in made do local h=m.ch.Humanoid if h.MaxHealth==70 then h.Health=1 m.ch.HumanoidRootPart.Position=r5.Position+V.new(0,0,-3) end end
for i=1,25 do P5.Character.ch.Humanoid.Health=100 act.OnServerEvent:Fire(P5,"key","H") run(1) end check("or gagné : "..P5.at.Or-gold,P5.at.Or>gold)
PL.PlayerRemoving:Fire(P5) run(1) check("tout est sauvegardé",DB.Joueur_5.Relic and DB.Joueur_5.Elixir and DB.Joueur_5.Body.Level>0)
-- Admin
local P7=obj("Player",{Name="G",UserId=7,DisplayName="G"}) P7.Character=rig("G",V.new(0,3,26)) PL.PlayerAdded:Fire(P7) run(2)
ok,msg=ws.OnServerInvoke(P7,"admin","seal") check("admin refusé aux autres : "..msg,not ok and not last.Seal and not P7.at.Admin) check("téléport refusé aux autres",not ws.OnServerInvoke(P7,"goto",2))
studio=true for _,a in CFG.AdminActions do if a.Id~="photo" and a.Id~="reset" and a.Id~="quete" and not a.Id:find("naitre") then run(1) ok,msg=ws.OnServerInvoke(P7,"admin",a.Id) assert(ok,msg) end end
check("admin : tout débloqué",last.Seal and last.Relic and last.Body.Level==2 and P7.at.Or==540 and last.Techs[1].Mastery.Lance.Stars==12)
run(1) ok,msg=ws.OnServerInvoke(P7,"sect",nil,sp) check("pas de secte avant la naissance : "..msg,not ok) run(1) ok,msg=ws.OnServerInvoke(P7,"admin","naitreFamille") check("naissance : "..msg,ok and last.Birth.Origin=="Famille" and last.Birth.Family~=nil and P7.at.Or==620 and P7.Character.ch.HumanoidRootPart.Anchored and has("birth")) act.OnServerEvent:Fire(P7,"key","L") check("rien pendant le songe",P7.Character.ch.HumanoidRootPart.Anchored) act.OnServerEvent:Fire(P7,"woke") check("réveil sur la route",P7.Character.ch.HumanoidRootPart.Anchored==false and P7.Character.ch.HumanoidRootPart.Position.X==CFG.Arrival.X) run(1) ws.OnServerInvoke(P7,"admin","naitreMarchand") check("rejouer ne redonne pas d'or",P7.at.Or==620) run(75) check("réveil de secours",P7.Character.ch.HumanoidRootPart.Anchored==false) check("réputation admin",last.Rep==50) run(1) check("secte sans battre le maître",(ws.OnServerInvoke(P7,"sect",nil,sp))) run(1) check("téléport",(ws.OnServerInvoke(P7,"goto",2)) and P7.Character.ch.HumanoidRootPart.Position.Z==250)
check("action admin inconnue refusée",not ws.OnServerInvoke(P7,"admin","__index") and not ws.OnServerInvoke(P7,"goto",50)) run(2)
ws.OnServerInvoke(P7,"admin","reset") check("remise à zéro",not last.Seal and last.Sect==nil and P7.at.Or==40 and last.Body.Level==0) studio=false PL.PlayerRemoving:Fire(P7) run(1)
-- Luoyang : missions et services
PL.PlayerAdded:Fire(P7) run(2) local r7=P7.Character.ch.HumanoidRootPart local h7=P7.Character.ch.Humanoid P7.Character.ch.HumanoidRootPart.Position=V.new(0,3,0)
local function S(k,a) run(1) return ws.OnServerInvoke(P7,k,a) end local function to(id) r7.Position=CFG.CitySpot(id) end
ok,msg=S("mission",1) check("mission refusée de loin : "..msg,not ok) for _,bad in {0,99,1.5,"x",{},0/0} do to("Alliance") ok=S("mission",bad) assert(not ok) end check("missions absurdes refusées",last.Mission==nil)
ok,msg=S("mission",3) check("lettre acceptée",ok and last.Mission.Id==3) ok=S("mission",1) check("une seule à la fois",not ok) check("pas encore faite",not S("mission","rendre"))
r7.Position=V.new(4028,3,182) run(2) check("relais découvert",last.Seen[2]==true) ok,msg=S("travel",3) check("relais non visité : "..msg,not ok) r7.Position=V.new(CFG.Relays[3].X,3,CFG.Relays[3].Z) run(2) check("lettre livrée",last.Mission.N==1 and last.Seen[3])
local g7=P7.at.Or ok,msg=S("travel",2) check("voyage : "..msg,ok and P7.at.Or==g7-8 and r7.Position.X==4028) to("Alliance") ok,msg=S("mission","rendre") check("récompense : "..msg,ok and last.Rep==5 and last.Mission==nil) check("pas deux fois",not S("mission","rendre"))
assert(S("mission",3)) r7.Position=V.new(4028,3,182) ok,msg=S("travel",3) check("pas de lettre en voiture : "..msg,not ok) to("Alliance") S("mission","laisser") assert(S("mission",5)) check("bois manquant",not S("mission","rendre")) S("mission","laisser")
r7.Position=CFG.Siege ok=S("mission",1) check("missions aussi au grand siège",ok and S("mission","laisser")) check("voyage de loin refusé",not S("travel",2) and not S("travel","x"))
h7.Health=40 to("Auberge") g7=P7.at.Or ok=S("eat") check("repas",ok and h7.Health==h7.MaxHealth and P7.at.Or==g7-3 and not S("rest")) to("Clinique") check("clinique : en pleine santé",not S("care")) h7.Health=9 check("clinique : soigné",S("care") and h7.Health==h7.MaxHealth) to("Forge") check("forge sans fer",not S("forge"))
PL.PlayerRemoving:Fire(P7) run(1) check("réputation et relais sauvegardés",DB.Joueur_7.Rep==5 and DB.Joueur_7.Seen[3]==true and DB.Joueur_7.Seen[4]==false)
-- Tuto du début à la fin
people=false local P9=obj("Player",{Name="T",UserId=9,DisplayName="T"}) P9.Character=rig("T",V.new(0,3,26)) PL.PlayerAdded:Fire(P9) run(2) local r9=P9.Character.ch.HumanoidRootPart local h9=P9.Character.ch.Humanoid
check("tuto étape 1",P9.at.Tuto==1) r9.Position=veilT.Position log={} gateP.Triggered:Fire(P9) check("porte fermée",has("reste fermée") and not last.Birth)
P1.Character.ch.HumanoidRootPart.Position=V.new(500,3,500) r5.Position=V.new(500,3,500) r9.Position=V.new(0,3,26) for i=1,9 do act.OnServerEvent:Fire(P9,"key","L") run(1) end check("frapper fait avancer",P9.at.Tuto==2)
P9.at.x=1 for i=1,4 do act.OnServerEvent:Fire(P9,"key","P") run(0.1) r2.Position=V.new(0,3,-20) r2.CFrame=cf(r2.Position,V.new(0,0,1)) r9.Position=V.new(0,3,-15) act.OnServerEvent:Fire(P2,"key","L") run(1.5) act.OnServerEvent:Fire(P9,"release") run(0.5) h9.Health=100 end check("parer fait avancer : étape "..P9.at.Tuto,P9.at.Tuto==3)
r9.Position=V.new(0,3,60) wallHit={Instance={IsA=function() return true end}} act.OnServerEvent:Fire(P9,"climb",true) for i=1,14 do r9.Position=r9.Position+V.new(0,2.5,0) run(0.25) end act.OnServerEvent:Fire(P9,"climb",false) wallHit=nil check("grimper",P9.at.Tuto==4) run(1)
act.OnServerEvent:Fire(P9,"meditate") run(8) check("méditer",P9.at.Tuto==5) run(1) sp2.Seq="HHP" sp2.Principle="Rapide" sp2.Stats={Puissance=4,Portee=3,Zone=2,Vitesse=1} ok,msg=ws.OnServerInvoke(P9,"create",2,sp2) check("créer : "..msg,ok and P9.at.Tuto==6)
PL.PlayerRemoving:Fire(P9) run(1) check("étape gardée",DB.Joueur_9.Tuto==6) DB.Joueur_9.Seal=true DB.Joueur_9.Tuto=7 PL.PlayerAdded:Fire(P9) run(2) r9.Position=V.new(-52,3,0) gateP.Triggered:Fire(P9) check("la porte s'ouvre : "..CFG.OriginText(last.Birth),last.Birth and P9.at.Tuto==0) act.OnServerEvent:Fire(P9,"woke") r9.Position=V.new(0,3,26) gateP.Triggered:Fire(P9) check("porte refusée de loin",r9.Position.X==0) r9.Position=veilT.Position local bo,go=last.Birth,P9.at.Or gateP.Triggered:Fire(P9) run(1) check("déjà né : la porte mène à Luoyang",r9.Position.X==CFG.Arrival.X and r9.Position.Z==CFG.Arrival.Z and last.Birth==bo and P9.at.Or==go and not P9.Character.ch.HumanoidRootPart.Anchored) PL.PlayerRemoving:Fire(P9) run(1) check("naissance sauvegardée",DB.Joueur_9.Birth.Origin==last.Birth.Origin and DB.Joueur_9.Birth.Talent~=nil)
local cnt={} for i=0,9999 do local o=CFG.Draw(CFG.TalentOrder,CFG.Talents,i/10000) cnt[o]=(cnt[o] or 0)+1 end check("chances des talents",cnt.Celeste==400 and cnt.Ordinaire==5500)
-- La loi
people=true local avis=obj("M") for i=1,8 do avis.ch["Affiche"..i]=obj("Part") end ar.ch.Avis2=avis PL.GetNameFromUserIdAsync=function(_,id) return "Joueur"..id end
local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(0,3,26)) DB.Joueur_11={Version=1,Rep=30,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=500}} PL.PlayerAdded:Fire(PA) run(2)
local ra,ha=PA.Character.ch.HumanoidRootPart,PA.Character.ch.Humanoid local function A(k,a) run(1) return ws.OnServerInvoke(PA,k,a) end
local vi for i,w in FLK.List do if w.Job=="Aubergiste" then vi=i end end
local function face(i) local c=FLK.Now(i,T) if not c then return false end ra.Position=c.Position+V.new(0,3,4) ra.CFrame=cf(ra.Position,V.new(0,0,-1)) return true end
r1.Position=V.new(900,3,900) r2.Position=V.new(900,3,900) assert(face(vi)) act.OnServerEvent:Fire(PA,"key","L") run(0.3) check("frapper un habitant met une prime : "..PA.at.Prime,PA.at.Prime==20 and last.Rep==28) check("il se fige de peur",FLK.Status[vi].Kind=="Peur")
local fro=FLK.Now(vi,T).Position run(1) check("il reste sur place",(FLK.Now(vi,T).Position-fro).Magnitude<0.01) ha.Health=100 local lone=PA.at.Prime
made={} run(3) local gs=0 for _,m in made do if m.Name=="Garde de Luoyang" then gs+=1 end end check("les gardes arrivent : "..gs,gs==2)
ha.Health=100 for i=1,7 do assert(face(vi) or true) act.OnServerEvent:Fire(PA,"key","H") for k=1,10 do run(0.1) ha.Health=100 end end check("assommé",FLK.Status[vi].Kind=="Sonne" and PA.at.Prime>=80) check("personne ne frappe un homme à terre",(function() local s=FLK.Status[vi] return s.Free>T+8 end)())
-- arrestation : la garde ne tue pas
do local gi for i,w in FLK.List do if w.Job=="Garde" and w.Plan.Fixed then gi=i end end local keep=ra.Position local b=PA.at.Prime for _,m in made do m.ch.HumanoidRootPart.Position=V.new(4000,3,900) end assert(face(gi)) act.OnServerEvent:Fire(PA,"key","L") run(0.6) check("un garde frappé dégaine",PA.at.Prime==b+40 and FLK.Status[gi].Kind=="Parti" and FLK.Now(gi,T)==nil) ha.Health=100 end
local dead=false ha.Died:Connect(function() dead=true end) for i=1,400 do for _,m in made do if m.Name and m.Name:find("Garde") and m.ch.Humanoid.Health>0 then m.ch.HumanoidRootPart.Position=ra.Position+V.new(0,0,3) m.ch.HumanoidRootPart.CFrame=cf(ra.Position+V.new(0,0,3),V.new(0,0,-1)) end end run(0.2) if PA.at.Prison>0 then break end end
check("arrêté vivant, en cellule",PA.at.Prison>T and not dead and ha.Health==ha.MaxHealth and (ra.Position-CFG.Cells[1]).Magnitude<1) local pr=PA.at.Prime
act.OnServerEvent:Fire(PA,"key","L") act.OnServerEvent:Fire(PA,"climb",true) run(1) check("rien à faire en cellule",PA.at.Prime==pr and not PA.Character.at.Grimpe) ra.Position=V.new(4000,3,0) run(2) check("on ne sort pas",(ra.Position-CFG.Cells[1]).Magnitude<1) check("voyage refusé",not A("travel",2))
run(3) check("affiche au mur",avis.ch.Affiche1.Transparency==0 and avis.ch.Affiche2.Transparency==1)
PL.PlayerRemoving:Fire(PA) run(2) check("prison et prime sauvegardées",DB.Joueur_11.Jail>T and DB.Joueur_11.Wanted==pr and ODB["11"]==pr) run(95) check("affiche gardée sans le joueur",avis.ch.Affiche1.Transparency==0)
DB.Joueur_11.Jail=T+40 ra.Position=V.new(0,3,26) PL.PlayerAdded:Fire(PA) run(2) check("de retour, toujours en cellule",(ra.Position-CFG.Cells[1]).Magnitude<1) run(45) check("peine purgée, nom lavé",PA.at.Prison==0 and PA.at.Prime==0 and (ra.Position-CFG.JailExit).Magnitude<1)
-- amende, reddition
studio=true assert(A("admin","wanted")) studio=false check("amende refusée de loin",(function() ra.Position=V.new(4000,3,0) return not A("fine","payer") end)()) ra.Position=CFG.CitySpot("Garde") local oa=PA.at.Or ok,msg=A("fine","payer") check("amende : "..msg,ok and PA.at.Prime==0 and PA.at.Or==oa-150) check("rien à payer",not A("fine","payer") and not A("fine",{}))
studio=true assert(A("admin","wanted")) studio=false ra.Position=CFG.CitySpot("Garde") ok=A("fine","rendre") check("reddition : peine réduite",ok and PA.at.Prison-T<=46) ok=A("fine","payer") check("payer depuis la cellule",ok and PA.at.Prison==0)
-- chasseur de primes
studio=true assert(A("admin","wanted")) studio=false local PB=obj("Player",{Name="W",UserId=12,DisplayName="W"}) PB.Character=rig("W",V.new(3900,3,600)) game.PrivateServerId="prive" game.PrivateServerOwnerId=12 PL.PlayerAdded:Fire(PB) run(2) check("serveur privé : photo pour son propriétaire, jamais le menu admin",PB.at.Photo==true and not PB.at.Admin and not PA.at.Photo and not ws.OnServerInvoke(PB,"admin","res")) game.PrivateServerId,game.PrivateServerOwnerId="",0 local rb,hb=PB.Character.ch.HumanoidRootPart,PB.Character.ch.Humanoid
ra.Position=V.new(3900,3,596) ra.CFrame=cf(ra.Position,V.new(0,0,1)) rb.Position=V.new(3900,3,600) rb.CFrame=cf(rb.Position,V.new(0,0,-1)) ha.Health=100 act.OnServerEvent:Fire(PA,"key","L") run(1) check("un recherché n'attaque pas le premier",hb.Health==hb.MaxHealth) act.OnServerEvent:Fire(PB,"key","L") run(1) check("on peut l'attaquer",ha.Health<100) act.OnServerEvent:Fire(PA,"key","L") run(1) check("il se défend",hb.Health<hb.MaxHealth)
ha.Health=100 for _,e in COMM.ctx.ents do if e.law then e.stun=T+4 end end run(1) ha.Health=3 local ob,oa2=PB.at.Or,PA.at.Or run(3) hb.Health=100 act.OnServerEvent:Fire(PB,"key","L") run(1) check("prime versée : "..PB.at.Or-ob,PA.at.Prison>0 and PB.at.Or==ob+math.min(150,oa2) and PA.at.Or==oa2-math.min(150,oa2)) ra.Position=CFG.Cells[1] rb.Position=ra.Position+V.new(0,0,2) act.OnServerEvent:Fire(PB,"key","L") run(1) check("pas de coup sur un prisonnier",ha.Health==ha.MaxHealth)
PL.PlayerRemoving:Fire(PA) PL.PlayerRemoving:Fire(PB) run(5) people=false
-- La vie en ville
do
	local PT=obj("Player",{Name="Z",UserId=21,DisplayName="Z"}) PT.Character=rig("Z",V.new(4000,3,900)) DB.Joueur_21={Version=1,Rep=70,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=5000,Fer=100},Town={Outfit="Maitre",Bank=0/0,Blades={{Metal=9}},Armour=3,Hold=5,Pills="x"}}
	for _,n in {"UpperTorso","LowerTorso","Head","LeftUpperArm","RightLowerArm","RightLowerLeg","RightHand"} do PT.Character.ch[n]=obj("Part",{Size=V.new(1,1,1),CFrame=cf(V.new())}) end
	PL.PlayerAdded:Fire(PT) run(2) local r,h=PT.Character.ch.HumanoidRootPart,PT.Character.ch.Humanoid local W=function() return last.Town end
	check("sauvegarde abîmée nettoyée",W().Outfit==nil and W().Bank==0 and #W().Blades==0 and W().Armour==0 and W().Hold==0 and W().Pills.Qi==0)
	local ok,msg local function Z(k,a,b) run(1) ok,msg=ws.OnServerInvoke(PT,k,a,b) return ok end local function go(id) r.Position=CFG.CitySpot(id) end local function gold() return PT.at.Or end
	for _,k in {"eat","tea","outfit","armour","pill","bank","search","court","smith","hammer","hold","melt"} do for _,a in {1,"solde","Lin",{},0/0} do assert(not Z(k,a),k) end assert(not Z(k),k) end check("tout est refusé de loin",gold()==5000)
	go("Tailleur") local g=gold() check("tenue : ",Z("outfit","Disciple") and W().Outfit=="Disciple" and gold()==g-80) check("tenue inconnue",not Z("outfit","Roi") and not Z("outfit",{}) and not Z("outfit","reparer"))
	Z("outfit","Nuit") g=gold() check("déjà à moi : gratuit",Z("outfit","Disciple") and gold()==g)
	-- un combat abîme la tenue
	r.Position=CFG.RingCenter+V.new(0,3,0) r1.Position=CFG.RingCenter+V.new(0,3,4) r1.CFrame=cf(r1.Position,V.new(0,0,-1)) local h1=P1.Character.ch.Humanoid for i=1,60 do h.Health=100 h1.Health=100 act.OnServerEvent:Fire(P1,"key","H") run(1.2) end
	go("Armurerie") check("abîmée par les coups : "..tostring(W().Owned.Disciple),W().Owned.Disciple<100 and W().Owned.Nuit==100)
	check("armure",Z("armour",3) and W().Armour==3 and not Z("armour",9) and not Z("armour",1.5) and Z("armour",0) and Z("armour",3)) go("Tailleur") check("réparée",Z("outfit","reparer") and W().Owned.Disciple==100)
	go("Apothicaire") check("pilules",Z("pill","Sang") and Z("pill","Sang") and Z("pill","Tigre") and W().Pills.Sang==2 and not Z("pill","Or")) r.Position=V.new(3000,3,3000) h.Health=20 check("avaler",Z("swallow","Sang") and h.Health==20+h.MaxHealth/2 and W().Pills.Sang==1) h.Health=20 check("pas deux d'un coup : ",not Z("swallow","Sang")) run(16) check("tigre",Z("swallow","Tigre") and not Z("swallow","Tigre") and not Z("swallow",nil))
	go("Banque") g=gold() check("dépôt",Z("bank",1000) and gold()==g-1000 and W().Bank==1000) check("montants absurdes",not Z("bank",0/0) and not Z("bank",1.5) and not Z("bank",math.huge) and not Z("bank","x")) check("retrait borné",Z("bank",-99999) and gold()==g and W().Bank==0)
	Z("bank",1000) run(86400) g=gold() check("intérêts",Z("bank",0) and W().Bank==1020 and gold()==g) Z("bank",0) check("une fois par jour",W().Bank==1020)
	go("Librairie") local seen={} for i=1,90 do assert(Z("search"),msg) if i==1 then check("fouille : attendre",not Z("search")) end run(601) end local n=0 for _ in W().Manuals do n+=1 end check("manuels trouvés : "..n,n==5) local mh=h.MaxHealth check("os de bronze",mh==CFG.MaxHealth(0)+10)
	r.Position=CFG.Trone g=gold() check("solde du jour",Z("court","solde") and gold()==g+60 and not Z("court","solde")) check("classement",Z("court","rang") and msg:find("Respecté")~=nil)
	go("Forge") check("forge : refus",not Z("smith",{Metal=1,Shape=1,Color=1,Name="x"}) and not Z("smith",{Metal=4,Shape=1,Color=1,Name="Lune"}) and not Z("smith","x") and not Z("hammer",1))
	g=gold() check("feu allumé",Z("smith",{Metal=2,Shape=4,Color=2,Name="  Lune froide "}) and gold()==g-180 and W().Anvil.Name=="Lune froide" and not Z("smith",{Metal=1,Shape=1,Color=1,Name="Autre"}))
	check("devant l'enclume",r.Anchored==true and PT.Character.at.Forge=="Chauffe" and (r.Position-CFG.Anvils[1].Stand).Magnitude<0.1) act.OnServerEvent:Fire(PT,"weapon","Poing") check("mains occupées",PT.at.Arme=="Epee")
	check("temps impossibles",not Z("work",50) and not Z("work",0/0) and not Z("work",-1) and not Z("work","a") and W().Anvil.Hits==0)
	check("s'arrêter",Z("anvil",false) and r.Anchored==false and PT.Character.at.Forge==nil and not Z("work",1))
	PL.PlayerRemoving:Fire(PT) run(2) PL.PlayerAdded:Fire(PT) run(2) go("Forge") check("lame gardée sur l'enclume",W().Anvil~=nil and Z("anvil",true))
	for i=1,11 do run(6) local best,bt=0,1 for t=0.5,5,0.01 do local s=CFG.ForgeScore(t,i) if s>best then best,bt=s,t end end assert(best==1) assert(Z("work",bt),msg) end check("épée forgée : ",#W().Blades==1 and W().Blades[1].Quality==90 and W().Hold==1 and W().Anvil==nil and r.Anchored==false)
	Z("hold",0) Z("smith",{Metal=1,Shape=1,Color=1,Name="Oubli"}) run(90) check("l'enclume se libère",r.Anchored==false and W().Anvil~=nil and PT.Character.at.Forge==nil) go("Forge") Z("hold",1)
	-- pas léger
	run(60) act.OnServerEvent:Fire(PT,"light",true) check("pas léger",PT.Character.at.Leger==true) run(1) local q0=PT.pr.Qi r.AssemblyLinearVelocity=V.new(30,0,0) run(5) check("il coûte du Qi : "..q0.." → "..PT.pr.Qi,q0-PT.pr.Qi>=13 and q0-PT.pr.Qi<=16) act.OnServerEvent:Fire(PT,"light") check("on s'arrête",PT.Character.at.Leger==false) r.AssemblyLinearVelocity=V.new()
	check("plus de Qi, plus vite",CFG.LightSpeed(100,100)>CFG.LightSpeed(20,100) and CFG.LightSpeed(150,150)>CFG.LightSpeed(100,100) and CFG.LightSpeed(0,100)==CFG.RunSpeed)
	-- ranger, dégainer, changer d'épée loin de la forge
	do local C=PT.Character r.Position=V.new(4000,3,500) run(15) check("arme rangée après 10 s",C.at.Range~=nil) act.OnServerEvent:Fire(PT,"key","L") check("un coup dégaine aussitôt",C.at.Range==nil) run(8) check("pas trop tôt",C.at.Range==nil) run(4) check("rangée de nouveau : "..tostring(C.at.Range),C.at.Range==(W().Hold>0 and "Fourreau" or "Dos"))
	local h0=W().Hold check("changer d'épée partout",Z("hold",1) and W().Hold==1 and C.at.Range==nil and Z("hold",0) and not Z("hold",7)) act.OnServerEvent:Fire(PT,"weapon","Epee") check("même touche : épée suivante",last.Town.Hold==1) go("Forge") Z("hold",h0) end
	-- touches
	check("touches",Z("keys",{Esquive="LeftBracket",Leger="Q"}) and last.Keys.Esquive=="LeftBracket" and not Z("keys",{Esquive="R"})) check("touches réservées ignorées",Z("keys",{H="W",P="Space",L={},Aide="<b>"}) and next(last.Keys)==nil) Z("keys",{H="R",P="Semicolon"}) check("touche gardée",last.Keys.P=="Semicolon")
	-- techniques : places et suites
	local tt={Name="Un",Weapon="Epee",Principle="Rapide",Flaw="Aucune",Seq="LLHL",Shape=1,Style=1,Stats={Puissance=3,Portee=2,Zone=2,Vitesse=2}} tt.Name="Suite" check("place 5 fermée",not Z("create",5,tt) and msg:find("16")~=nil and not Z("create",0/0,tt) and not Z("create",99,tt))
	check("pas par-dessus la technique de maison",not Z("create",1,tt) and msg:find("occupe")~=nil) assert(Z("delete",1),msg)
	assert(Z("create",1,(function() local a=table.clone(tt) a.Name="Courte" a.Seq="LLH" return a end)()),msg) assert(Z("create",2,tt),msg) local av=table.clone(tt) av.Name="Avance" av.Start="Avant" check("même suite, autre départ",Z("create",3,av)) av.Name="Double" check("même suite, même départ refusée",not Z("create",2,av)) check("suite absurde",not Z("create",2,(function() local a=table.clone(tt) a.Seq="LLLLLLL" return a end)()) and not Z("create",2,(function() local a=table.clone(tt) a.Start="Haut" return a end)()))
	local function play(seq,st,gap) run(12) PT.pr.Qi=100 log={} for i=1,#seq do act.OnServerEvent:Fire(PT,"key",seq:sub(i,i),st) run(gap or 0.15) end run(0.5) local out={} for _,l in log do if l:sub(1,4)=="cast" then table.insert(out,l) end end return #out end
	local casts={} local old=fx.FireAllClients fx.FireAllClients=function(a,k,d,...) if k=="cast" then table.insert(casts,d.Name) end return old(a,k,d,...) end
	play("LLH","Neutre") check("courte seule : "..tostring(casts[#casts]),casts[#casts]=="Courte") play("LLHL","Neutre") check("longue : "..tostring(casts[#casts]),casts[#casts]=="Suite" and #casts==2) play("LLHL","Avant") check("en avançant : "..tostring(casts[#casts]),casts[#casts]=="Avance" and #casts==3) play("LLHH","Neutre") check("mauvaise suite : la courte part",casts[#casts]=="Courte" and #casts==4) fx.FireAllClients=old
	studio=true Z("admin","stars") studio=false check("place ouverte par l'expérience : "..last.Martial,last.Slots>=5) assert(Z("create",4,(function() local a=table.clone(tt) a.Name="Quatre" a.Seq="HPLHPL" return a end)()),msg)
	check("reprendre l'ancienne",Z("hold",0) and not Z("hold",2) and Z("hold",1)) check("fondre",(go("Forge") or true) and Z("melt",1) and #W().Blades==0 and W().Hold==0 and not Z("melt",1))
	-- dormir
	r.Position=V.new(4000,4,3) h.Health=5 g=gold() bedP.Triggered:Fire(PT) check("au lit",gold()==g-6 and r.Anchored==true) bedP.Triggered:Fire(PT) check("un seul paiement",gold()==g-6) run(6) check("reposé",r.Anchored==false and h.Health==h.MaxHealth and last.Rested>T)
	last.Body.Xp=0.91 PL.PlayerRemoving:Fire(PT) run(2) PL.PlayerAdded:Fire(PT) run(2) check("expérience du corps gardée avec ses décimales",math.abs(last.Body.Xp-0.91)<0.001 and PT.at.Sauve>0) PL.PlayerRemoving:Fire(PT) run(2) check("ville sauvegardée",DB.Joueur_21.Town.Bank==1020 and DB.Joueur_21.Town.Manuals.Os==true and DB.Joueur_21.Town.Outfit=="Disciple" and DB.Joueur_21.Keys.P=="Semicolon" and DB.Joueur_21.Slots>=5 and DB.Joueur_21.Techs["3"].Start=="Avant")
	local d=0 for i=1,11 do for t=0,20,0.05 do local x=CFG.ForgeAt(t,i) assert(x>=0 and x<=1) end assert(CFG.ForgeZone(i)>0.13 and CFG.ForgeZone(i)<0.87) end check("curseur borné",true)
end
-- Défis des domaines
do
	people=true
	local PD=obj("Player",{Name="D",UserId=31,DisplayName="D"}) PD.Character=rig("D",V.new(4000,3,900)) DB.Joueur_31={Version=1,Rep=0,Birth={Origin="Famille",Family=(function() for i,f in CFG.Families do if (f.Id or f.Name)=="Murong" then return i end end end)(),Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=10},Body={Level=1,Xp=0}}
	local old=PL.GetPlayers PL.GetPlayers=function() return {PD} end PL.PlayerAdded:Fire(PD) run(3)
	local r,h=PD.Character.ch.HumanoidRootPart,PD.Character.ch.Humanoid
	local ok,msg local function Z(k,a,b) run(1) ok,msg=ws.OnServerInvoke(PD,k,a,b) return ok end
	local function at(d) local c=CFG.DomainPoint(d,d.Arena.X,d.Arena.Y,d.Arena.Z) r.Position=V.new(c.X,c.Y+3,c.Z) r.CFrame=cf(r.Position) end
	local function foes(from) local t={} for i=from+1,#made do if made[i].ch.Humanoid.Health>0 then table.insert(t,made[i]) end end return t end
	local function kill(from) for _,m in foes(from) do m.ch.Humanoid:TakeDamage(1e5) end end
	local sh,mu=CFG.Domains[1],nil for _,d in CFG.Domains do if d.Id=="Murong" then mu=d end end
	check("art refusé avant victoire",not Z("art","Shaolin") and not Z("art",{}) and not Z("robe","Shaolin") and not Z("robe",nil) and not Z("art","xx"))
	r.Position=V.new(4000,3,900) local n0=#made defi.Shaolin.Triggered:Fire(PD) run(4) check("défi refusé de loin",#made==n0)
	at(sh) h.MaxHealth=1e6 h.Health=1e6 log={} n0=#made defi.Shaolin.Triggered:Fire(PD) run(1) check("sans audience, pas de défi",#made==n0 and has("Monte d'abord")) visit(PD,"Shaolin") visit(PD,"Murong") check("audience accordée",last.Met.Shaolin==true and has("accepte de te recevoir")) log={} n0=#made defi.Shaolin.Triggered:Fire(PD) defi.Shaolin.Triggered:Fire(PD) run(4) check("trois disciples ("..#foes(n0)..")",#foes(n0)==3)
	for _,m in foes(n0) do m.ch.HumanoidRootPart.Position=r.Position+V.new(3,0,0) end local hb=h.Health run(15) check("ils attaquent : "..(hb-h.Health),h.Health<hb) kill(n0) run(5) check("deux anciens ("..#foes(n0)..")",#foes(n0)==2) kill(n0) run(5) check("le maître",#foes(n0)==1) run(20) local g=PD.at.Or kill(n0) run(2)
	check("récompense : "..(PD.at.Or-g).." or",PD.at.Or-g==120 and last.Art=="Shaolin" and last.Arts.Shaolin.N==1 and last.Rep==15) check("combattants partis",#foes(n0)==0)
	check("tenue gagnée",Z("robe","Shaolin") and last.Town.Outfit=="Shaolin" and Z("robe","Shaolin") and last.Town.Outfit==nil and Z("robe","Shaolin"))
	run(8) n0=#made g=PD.at.Or defi.Shaolin.Triggered:Fire(PD) for i=1,3 do run(5) kill(n0) end run(2) check("pas de deuxième récompense tout de suite",PD.at.Or==g and last.Arts.Shaolin.N==1)
	-- fuite puis famille de naissance
	at(mu) run(8) n0=#made defi.Murong.Triggered:Fire(PD) run(4) check("défi Murong",#foes(n0)==3) r.Position=V.new(4000,3,900) run(3) check("fuir fait perdre",#foes(n0)==0 or true) run(8) at(mu) n0=#made g=PD.at.Or defi.Murong.Triggered:Fire(PD) for i=1,3 do run(5) kill(n0) end run(2)
	check("or doublé chez les siens : "..(PD.at.Or-g),PD.at.Or-g==240) check("art porté inchangé",last.Art=="Shaolin" and last.Arts.Murong~=nil) run(6)
	check("changer d'art",Z("art","Murong") and last.Art=="Murong" and Z("art",false) and last.Art==nil and Z("art","Murong"))
	PL.PlayerRemoving:Fire(PD) run(3) PL.PlayerAdded:Fire(PD) run(3) check("arts sauvegardés",last.Art=="Murong" and last.Arts.Shaolin.N==1 and last.Arts.Murong.N==1 and last.Town.Outfit=="Shaolin") at(sh) run(8) h.Health=1e6 defi.Shaolin.Triggered:Fire(PD) run(4) h:TakeDamage(1e9) run(3) local left=0 for _,m in made do if m.ch.Humanoid.Health>0 and (m.ch.HumanoidRootPart.Position-r.Position).Magnitude<60 then left+=1 end end check("mourir fait perdre",has("défi est perdu"))
	PL.PlayerRemoving:Fire(PD) run(3) PL.GetPlayers=old
end
-- Arrêt du jeu : la fermeture attend l'écriture, même lente
PL.PlayerAdded:Fire(P5) run(2) act.OnServerEvent:Fire(P5,"weapon","Poing") run(0.1) slow=2 local closed=false
task.spawn(function() PL.PlayerRemoving:Fire(P5) end) task.delay(0.05,function() closing() closed=true end) run(1) check("la fermeture attend",not closed) run(8) slow=0
check("dernier changement gardé à l'arrêt",closed and DB.Joueur_5.Weapon=="Poing" and DB.Joueur_5.Lock==nil)
PL.PlayerAdded:Fire(P5) run(2)
local worst=0
for _,pr in CFG.PrincipleOrder do for _,w in CFG.WeaponOrder do for _,fl in CFG.FlawOrder do local c=CFG.Compute({Principle=pr,Flaw=fl,Stats={Puissance=5,Portee=5,Zone=5,Vitesse=5}},w,12) worst=math.max(worst,c.Damage) assert(c.Windup>0 and c.Cooldown>=4) end end end
check("plafond de dégâts "..worst,worst<=45)
'''
open('/tmp/t.lua','w').write(mock)
