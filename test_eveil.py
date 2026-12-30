# Lot D : dernière position, lieux et heures, méditation surprise, emblème, vol, techniques secrètes, exercices du corps
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true
local function join(name,id,extra) local P=obj("Player",{Name=name,UserId=id,DisplayName=name}) P.Character=rig(name,V.new(0,3,0)) P.RequestStreamAroundAsync=function() end local d={Version=1,Rep=100,Seal=true,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=5000},Cultivation={Realm=4,Stage=1,Xp=0}} for k,v in extra or {} do d[k]=v end DB["Joueur_"..id]=d return P end
local function root(P) return P.Character.ch.HumanoidRootPart end
-- un sol plat à la hauteur soil, partout
local soil=30 local blocked=false local rc=WS.Raycast WS.Raycast=function(s,f,d,...) if d.X==0 and d.Z==0 and d.Y<0 then if d.Y==-1000 then return {Position=V.new(f.X,soil,f.Z)} end if f.Y>=soil and f.Y+d.Y<=soil then return {Position=V.new(f.X,soil,f.Z),Instance=obj("Part"),Normal=V.new(0,1,0)} end return nil end return rc(s,f,d,...) end
WS.GetPartBoundsInBox=function(_,c) if type(blocked)=="function" and blocked(c.Position) then return {1} end return {} end OverlapParams={new=function() return {} end}
local G=CFG.Ground CFG.Ground=function() return soil end
local where=V.new(3900,33.1,900)
local PA=join("Alma",11,{At={X=3900,Y=33.1,Z=900,A=1},Arcanes={Tonnerre=true,Faux=true},Arcane="Tonnerre",Body={Level=4,Xp=3}}) local PB=join("Bo",12) local PC=join("Cy",13,{At={X=0/0,Y=3,Z="x"},Cultivation={Realm=6,Stage=1,Xp=0,Neigong="Commun"}}) PL.GetPlayers=function() return {PA,PB,PC} end
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
for _,p in {PA,PB,PC} do PL.PlayerAdded:Fire(p) end run(3)
local cx=COMM.ctx local pr=cx.profiles local function me(P) return pr[P].ent end local function dist(P,v) return (root(P).Position-v).Magnitude end
local function A(P,k,a) run(1) return ws.OnServerInvoke(P,k,a) end local function send(P,...) act.OnServerEvent:Fire(P,...) end
local function go(P,p) root(P).Position=p root(P).CFrame=cf(p,V.new(0,0,-1)) end local function hp(P) return P.Character.ch.Humanoid end
-- 1. position
check("revenu là où il était",dist(PA,where)<0.5) check("sans position : Luoyang",math.abs(root(PB).Position.Z-560)<2) check("position folle : Luoyang",math.abs(root(PC).Position.Z-560)<2)
go(PB,V.new(4300,33.1,-700)) run(2.5) PL.PlayerRemoving:Fire(PB) run(1) local at=DB.Joueur_12.At check("gardée en partant",at and at.X==4300 and at.Z==-700) PL.PlayerAdded:Fire(PB) run(3) check("et rendue",dist(PB,V.new(4300,33.1,-700))<0.5)
go(PB,V.new(4300,90,-700)) run(2.5) check("en plein vol : la dernière terre ferme",pr[PB].last.Y==33.1)
go(PB,V.new(4300,33.1,-700)) run(2) PL.PlayerRemoving:Fire(PB) run(1) blocked=function(p) return (p-V.new(4300,34,-700)).Magnitude<12 end PL.PlayerAdded:Fire(PB) run(3) local d=dist(PB,V.new(4300,33.1,-700)) check("un mur à la place : juste à côté, "..math.floor(d),d>11 and d<30) blocked=false
PL.PlayerRemoving:Fire(PB) run(1) soil=80 PL.PlayerAdded:Fire(PB) run(3) check("le relief a monté : sur le sol, "..root(PB).Position.Y,root(PB).Position.Y>82 and root(PB).Position.Y<86) soil=30
local jd=DB.Joueur_12 PL.PlayerRemoving:Fire(PB) run(1) jd=DB.Joueur_12 jd.Jail=os.time()+500 jd.At={X=4300,Y=33.1,Z=-700,A=0} PL.PlayerAdded:Fire(PB) run(3) check("en prison : la prison d'abord",dist(PB,V.new(4300,33.1,-700))>50) studio=true A(PB,"admin","clean") studio=false run(2)
local late=join("Dan",14,{At={X=3900,Y=33.1,Z=700,A=0}}) local body=late.Character late.Character=nil PL.PlayerAdded:Fire(late) run(3) late.Character=body task.spawn(function() late.CharacterAdded:Fire(body) end) run(2) check("corps arrivé après la sauvegarde",dist(late,V.new(3900,33.1,700))<0.5) go(late,V.new(3900,33.1,-2000))
-- 2. lieux et heures
check("six lieux, une cour, cinq bains",#CFG.Havens==6 and #CFG.Yard.Lifts==3 and #CFG.Yard.Baths==5) local seen={} for _,h in CFG.Havens do local n,q,pole=CUL.Zone(h.At) check(n.." ×"..q.." "..pole,n==h.Name and q>=2.6 and pole==h.Pole) seen[h.Arcane]=true end for _,id in CFG.ArcaneOrder do assert(seen[id],id) end
local c={Neigong="Emei"} check("Yin la nuit, à la cascade",CUL.Tide(c,"Yin",true)==2.25 and CUL.Tide(c,"Yin",false)==1) c.Neigong="Shaolin" check("Yang le jour, à la falaise",CUL.Tide(c,"Yang",false)==1.32 and CUL.Tide(c,"Yang",true)==1) check("sans penchant",CUL.Tide({},nil,true)==1.1 and CUL.Tide({},nil,false)==1.1)
local s=CUL.Fresh() check("mieux caché la nuit",CUL.Stealth(s,true)==CUL.Stealth(s)+0.75) local night=0 for i=0,1199 do if CFG.Night(i) then night+=1 end end check("quatre minutes de nuit : "..night,math.abs(night-240)<3)
local h=CFG.Havens[1] go(PC,h.At) run(6) me(PC).fought=-1e9 send(PC,"meditate") run(1.5) local x0=pr[PC].cultivation.Xp run(10) local gain=pr[PC].cultivation.Xp-x0 check("en méditant sous la cascade : +"..math.floor(gain*10)/100 .." par seconde",gain>25) check("marée comptée",me(PC).tide and me(PC).tide>=1.1)
-- 3. surprise, emblème
local em={} local a0=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) if k=="embleme" then table.insert(em,d.Id) end return a0(s,k,d,...) end
local own={} local f0=fx.FireClient fx.FireClient=function(s,P,k,d,...) if k=="embleme" then table.insert(own,d.Id) return end return f0(s,P,k,d,...) end
pr[PC].faction={Id="Wudang",Merit=0,Rank=2,Day=0} run(1) check("emblème derrière lui",PC.Character.at.Embleme=="Wudang") pr[PC].cultivation.MaskedRealm=3 run(0.6) check("masque d'aura : plus rien",PC.Character.at.Embleme==nil) EVM.rise(PC,pr[PC],me(PC)) check("palier sous le masque : lui seul "..table.concat(em,",").."|"..table.concat(own,","),#em==0 and own[1]=="Wudang")
pr[PC].cultivation.MaskedRealm=nil EVM.rise(PC,pr[PC],me(PC)) check("palier de maître : tous",em[1]=="Wudang") pr[PC].cultivation.Realm=4 EVM.rise(PC,pr[PC],me(PC)) check("avant Maître : rien",#em==1) pr[PC].cultivation.Realm=6 pr[PC].faction.Id="Hao" run(0.6) check("les Hao restent discrets",PC.Character.at.Embleme==nil) pr[PC].faction=nil
local function blow() local z=me(PC) z.invuln=0 z.blocking=false z.stun=0 hp(PC).MaxHealth=1e5 hp(PC).Health=1e5 cx.strike(me(PA),z,100,{}) return 1e5-hp(PC).Health end
check("il médite encore",me(PC).meditating) local crit=blow() local plain=blow() check(string.format("critique ×%.2f",crit/plain),math.abs(crit/plain-1.8)<0.05 and not me(PC).meditating)
-- 4. l'air
go(PC,V.new(3900,33.1,900)) run(8) local e=me(PC) e.qi=200 e.stun=0 send(PC,"voler","Vide") check("Pas du vide",e.air=="Vide" and PC.Character.at.Vol=="Vide") local q=e.qi run(4) check("il coûte : "..math.floor(q-e.qi),q-e.qi>20 and q-e.qi<30) e.qi=5 run(2) check("plus de Qi : fini",e.air==nil and PC.Character.at.Vol==nil)
e.qi=200 send(PA,"voler","Vide") check("royaume trop bas",me(PA).air==nil and has("L'air ne te porte pas")) send(PA,"voler","Epee") check("épée qui n'obéit pas",me(PA).air==nil) for _,bad in {5,"x",{},0/0} do send(PC,"voler",bad) end check("demandes folles",e.air==nil)
run(1) send(PC,"voler","Epee") check("vol sur l'épée : maîtrise "..pr[PC].cultivation.SwordMastery,e.air=="Epee") local tk=e.token send(PC,"key","L") run(1) check("on ne se bat pas dessus",e.token==tk) blow() check("touché : il tombe",e.air==nil) run(6) e.stun=0 e.qi=200 send(PC,"voler","Epee") send(PC,"voler",false) check("se poser",e.air==nil) go(PC,V.new(500,33,0)) send(PC,"voler","Vide") check("pas au pays du dojo",e.air==nil) go(PC,V.new(3900,33.1,900)) e.fought=now0 or e.fought
pr[PC].jail=os.time()+50 send(PC,"voler","Vide") check("pas en prison",e.air==nil) pr[PC].jail=nil
-- 5. techniques secrètes
check("relues, sans la fausse",pr[PA].arcanes.Tonnerre and not pr[PA].arcanes.Faux and pr[PA].arcane=="Tonnerre")
local cast=0 local a1=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) if k=="cast" then cast+=1 end return a1(s,k,d,...) end
local z=me(PA) run(6) z.qi=100 z.stun=0 z.busy=0 z.cast=0 hp(PA).MaxHealth=1000 hp(PA).Health=1000 send(PA,"interdit") run(3) check("Tonnerre : du Qi, pas de sang",cast==1 and hp(PA).Health==1000 and pr[PA].cultivation.Injury==0) z.qi=100 send(PA,"interdit") run(2) check("elle se repose",cast==1 and has("encore"))
local i6 for i,hv in CFG.Havens do if hv.Arcane=="Dernier" then i6=i end end go(PC,CFG.Havens[i6].Stele.Position+V.new(0,3,-4)) stones["Stele"..i6].Triggered:Fire(PC) check("apprise à la stèle",pr[PC].arcanes.Dernier and pr[PC].arcane=="Dernier") go(PA,CFG.Havens[i6].Stele.Position+V.new(0,3,-4)) stones["Stele"..i6].Triggered:Fire(PA) check("trop faible pour la lire",not pr[PA].arcanes.Dernier)
go(PA,V.new(3900,33.1,-900)) run(6) e=me(PC) e.qiMax=400 e.qi=400 e.stun=0 e.busy=0 e.cast=0 hp(PC).MaxHealth=1000 hp(PC).Health=1000 cast=0 send(PC,"interdit") run(1) check("taboue : elle se demande deux fois",cast==0 and hp(PC).Health==1000) send(PC,"interdit") run(1.5) check("au bord de la mort : "..hp(PC).Health.." / 1000",cast==1 and hp(PC).Health>=1 and hp(PC).Health<=60) check("déviation "..math.floor(pr[PC].cultivation.Injury)..", Qi scellé",pr[PC].cultivation.Injury>60 and cx.sealed(pr[PC])) run(3) check("elle ne tue pas",hp(PC).Health>=1)
ok=A(PC,"arcane","Sang") check("pas apprise : refusée",not ok) for _,bad in {5,{},"Zzz"} do if A(PC,"arcane",bad) then check("folle",false) end end studio=true A(PC,"admin","arcanes") studio=false ok=A(PC,"arcane","Sang") check("choisie",ok) pr[PC].qiSeal=nil pr[PC].cultivation.Injury=0 e.qi=400 hp(PC).Health=300 e.stun=0 send(PC,"interdit") check("trop blessé : refusée",has("elle te tuerait")) hp(PC).Health=1000 run(1) send(PC,"interdit") send(PC,"interdit") run(1) check("sang brûlé : "..hp(PC).Health,hp(PC).Health<=660 and hp(PC).Health>600 and e.furyPower==1.35)
PL.PlayerRemoving:Fire(PC) run(1) check("repos gardé à la déconnexion",DB.Joueur_13.ArcaneAt.Sang>os.time() and DB.Joueur_13.Arcanes.Dernier) PL.PlayerAdded:Fire(PC) run(3) check("relu",pr[PC].arcaneAt.Sang>os.time() and pr[PC].arcane=="Sang")
-- 6. le corps
soil=12 z=me(PA) go(PA,CFG.Yard.Lifts[1].CF.Position+V.new(0,3,0)) run(6) z.stamina=100 z.fought=-1e9 pr[PA].body.Xp=0 stones.Haltere1.Triggered:Fire(PA) check("il soulève",pr[PA].lift~=nil and PA.Character.at.Haltere~=nil and z.stamina<=66) local l=pr[PA].lift for _,b in CFG.Lift.Beats do while cx.now()<l.At+b-0.02 do run(0.02) end send(PA,"souffle",cx.now()) end run(2) check("cinq levées parfaites : +"..pr[PA].body.Xp,pr[PA].lift==nil and pr[PA].body.Xp>=36 and PA.Character.at.Haltere==nil)
go(PA,CFG.Yard.Lifts[3].CF.Position+V.new(0,3,0)) stones.Haltere3.Triggered:Fire(PA) check("mille livres : non",pr[PA].lift==nil) go(PA,CFG.Yard.Lifts[1].CF.Position+V.new(0,3,0)) z.stamina=100 stones.Haltere1.Triggered:Fire(PA) check("il recommence",pr[PA].lift~=nil) go(PA,V.new(3900,33.1,900)) local b0=pr[PA].body.Xp run(1) check("il part : rien gagné",pr[PA].lift==nil and pr[PA].body.Xp==b0)
go(PA,CFG.Yard.Baths[1].Position+V.new(0,3,0)) local g=PA.at.Or b0=pr[PA].body.Xp local lv=pr[PA].body.Level stones.Bain1.Triggered:Fire(PA) check("dans la cuve",PA.Character.at.Bain and g-PA.at.Or==40) run(13) check("le bain forme et détend",PA.Character.at.Bain==nil and not z.asleep and (pr[PA].body.Xp>b0 or pr[PA].body.Level>lv) and pr[PA].body.Soak>os.time()) go(PA,CFG.Yard.Baths[1].Position+V.new(0,3,0)) stones.Bain1.Triggered:Fire(PA) check("pas deux de suite",not z.asleep and has("Ta peau"))
b0=pr[PA].body.Xp EVM.dummy(z,true) check("mannequin, corps détendu : +"..pr[PA].body.Xp-b0,pr[PA].body.Xp-b0>=3) pr[PA].body.Level=8 b0=pr[PA].body.Xp EVM.dummy(z,true) check("la paille n'apprend plus rien",pr[PA].body.Xp==b0)
studio=true A(PA,"admin","reset") studio=false check("remise à zéro",next(pr[PA].arcanes)==nil and pr[PA].last==nil and pr[PA].body.Soak==nil)
for _,bad in {{At=5,Arcanes=3,Arcane={},ArcaneAt="x",Body=5},{At={X=1e9,Y=0,Z=0},ArcaneAt={Sang=0/0,Ciel=1e18}},{At={X=4000,Y=-500,Z=0}}} do EVM.unpack(pr[PA],bad,function(v,lo,hi) return type(v)=="number" and v==v and math.clamp(math.floor(v),lo,hi) or nil end) assert(pr[PA].last==nil and next(pr[PA].arcanes)==nil) end check("sauvegardes folles : tenues",(pr[PA].arcaneAt.Ciel or 0)<os.time()+100)
'''
open('/tmp/tw.lua','w').write(m)
# --- la course de l'épée : pure
e=open('/home/user/murim/src/EveilEcran.lua').read()
j=r'''
local V={} V.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2) elseif k=="Unit" then local m=s.Magnitude return V.new(s.X/m,s.Y/m,s.Z/m) end return V[k] end function V.new(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end V.__add=function(a,b) return V.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end local Vector3=V
local Config={Bounds={X0=-3150,X1=2560,Z0=-3150,Z1=3860},Plains=V.new(4000,0,0),Ground=function() return 20 end,Air={Roof=240}} local E={}
'''+e[e.index('function E.Course'):e.index('function E.Effects')]+r'''
local function check(n,ok) print((ok and "ok   " or "ECHEC").." "..n) end local N=V.new(0,0,-1)
local v=E.Course(N,V.new(0,-0.3,-0.95),false,58) check("regard un peu bas : à plat",v.Y==0 and v.Z==-58) v=E.Course(N,V.new(0,0.6,-0.8),false,58) check("il monte où il regarde",v.Y>30) v=E.Course(N,V.new(0,-0.9,-0.4),false,58) check("il pique",v.Y<-30) v=E.Course(V.new(),N,true,58) check("Espace : droit vers le haut",v.Y>30 and v.X==0) v=E.Course(V.new(0,0,1),V.new(0,0.6,-0.8),false,58) check("à reculons, il descend",v.Y<0) v=E.Course(V.new(),V.new(0,-1,0),false,58) check("regard à la verticale",v.Y==0 and v.X==v.X)
v=E.Bound(V.new(4000,300,0),V.new(1,5,1)) check("plafond",v.Y==0 and v.X==1) v=E.Bound(V.new(6540,50,0),V.new(5,1,0)) check("bord est",v.X==0) v=E.Bound(V.new(1020,50,0),V.new(-5,0,0)) check("pas vers le dojo",v.X==0)
'''
open('/tmp/tw2.lua','w').write(j)
# --- l'écran : vrais vecteurs (décor de test_qi.py), le corps suit la vitesse demandée
rd=lambda f:open('/home/user/murim/src/'+f).read()
q=open('/home/user/murim/test_qi.py').read().split("open('/tmp/tk.lua'")[0];qn={};exec(q,qn);l=qn['lua'].replace('TOUCH','false')
l=l[:l.index("local Q=(function()")].replace("TweenInfo={new=function(t) assert(t>0) return {t} end}","TweenInfo={new=function(t) assert(t>0) return {t} end} local pre_,step_ local down=false")
l=l.replace("RunService={Heartbeat","RunService={IsStudio=function() return true end,PreSimulation={Connect=function(_,f) pre_=f end},Stepped={Connect=function(_,f) step_=f end},Heartbeat").replace("KeyboardEnabled=not touch}","KeyboardEnabled=not touch,IsKeyDown=function() return down end,GetFocusedTextBox=function() end,InputBegan={Connect=function(_,f) INPUT=f end}}").replace("NumberSequence={new=function(l)","NumberSequence={new=function(l,b)")
l=l.replace("local WS=node(","WSX=1 local WS=node(")+r'''
local function check(n,ok) print((ok and "ok   " or "ECHEC").." "..n) end
function WS:GetServerTimeNow() return T end RaycastParams.new=function() return {} end
local E=(function() local script={Parent={WaitForChild=function(_,n) return n end}} local require=function(n) return n=="Config" and Config or {} end '''+rd('EveilEcran.lua')+r'''
end)()
local make=node local folder=make("Folder",{Name="MurimEffets"},WS) local function fxPart(p) return make("Part",p,folder) end local function near(p) return (p-WS.CurrentCamera.CFrame.Position).Magnitude<160 end
local rings=0 local fx={ring=function(p,c,a,b,s) assert(p.X and getmetatable(c)==CM and a and b and s) rings+=1 end}
local me=node("Model",{Name="moi"},FI) local V3=V.new local at=V3(4000,103,0) local vel=V3(0,0,0) local root=node("Part",{Name="HumanoidRootPart",Size=V3(2,2,1),CFrame=CFrame.new(at),AssemblyLinearVelocity=vel},me)
tags.Cascade={} local states={} local hum={RigType="R15",HipHeight=2,WalkSpeed=16,MoveDirection=V3(0,0,0),FloorMaterial="Grass",ChangeState=function(_,s) table.insert(states,s) end}
pl.Character=me local posing,relaxed,poses,sent={},0,0,{}
E.Effects({fx=fx,make=make,near=near,fxPart=fxPart,fxFolder=folder,player=pl,posing=posing,relax=function() relaxed+=1 end,applyPose=function(m,p) for k,v in p do for i=1,6 do assert(v[i]==nil or v[i]==v[i]) end end poses+=1 end,fighters=FI,myRoot=function() return root,hum end,state=function() return {} end,send=function(...) table.insert(sent,{...}) end,closed=function() return false end})
local soil=-1e9 WS.Raycast=function(_,f,d) if soil<=f.Y and soil>=f.Y+d.Y then return {Position=V3(f.X,soil,f.Z)} end end
local function plate() for _,c in WS.ch do if c.Name=="PasDuVide" then return c end end end
local function look(x,y,z) WS.CurrentCamera.CFrame=CFrame.lookAt(root.CFrame.Position,root.CFrame.Position+V3(x,y,z)) end
local function frames(n,f) for i=1,n do T+=1/60 pre_(1/60) step_(0,1/60) if f then f() end age(0) end end
-- à pied sur le vide : le corps se pose sur la marche invisible
local function walk() local p=root.CFrame.Position local top=plate() and plate().CFrame.Position.Y+plate().Size.Y/2+3 or -1e9 local y=p.Y-0.5 if y<top then y=top end root.CFrame=CFrame.new(p.X,y,p.Z-hum.MoveDirection.Magnitude*16/60) end
look(0,0,-1) me.at.Vol="Vide" frames(120,walk) local y=root.CFrame.Position.Y check("Pas du vide : il tient en l'air ("..string.format("%.2f",y)..")",math.abs(y-103)<0.3 and plate()~=nil)
hum.MoveDirection=V3(0,0,-1) frames(60,walk) check("il avance à niveau",math.abs(root.CFrame.Position.Y-y)<0.6 and root.CFrame.Position.Z<-10) look(0,-1,-0.3) frames(60,walk) local y2=root.CFrame.Position.Y check("yeux baissés : il descend",y2<y-5) look(0,0.8,-0.6) frames(60,walk) check("yeux levés : il monte",root.CFrame.Position.Y>y2+4)
soil=root.CFrame.Position.Y-6 look(0,-1,-0.3) sent={} frames(200,function() if not sent[1] then walk() end end) check("la terre ferme : il s'arrête de lui-même",sent[1] and sent[1][1]=="voler" and sent[1][2]==false) me.at.Vol=nil frames(2) check("la marche disparaît",plate()==nil) soil=-1e9
-- sur l'épée
me.at.Vol="Epee" look(0,0.1,-1) frames(1) check("debout, tenu par la lame",hum.PlatformStand==true and #root.ch==3) local lv for _,c in root.ch do if c.ClassName=="LinearVelocity" then lv=c end end
local function fly() root.CFrame=CFrame.new(root.CFrame.Position+lv.VectorVelocity*(1/60)) end local p0=root.CFrame.Position frames(120,fly) local d=(root.CFrame.Position-p0).Magnitude check("deux secondes : "..math.floor(d).." studs",d>70 and d<140) local n=0 for _,c in folder.ch do if c.Name=="EpeeVolante" then n+=1 end end check("une épée sous les pieds",n==5) check("pose tenue",poses>100)
hum.MoveDirection=V3(0,0,0) down=true frames(900,fly) down=false local top=root.CFrame.Position.Y-math.max(0,Config.Ground(4000,root.CFrame.Position.Z)) check("le ciel a un plafond : "..math.floor(top),top<Config.Air.Roof+12 and top>Config.Air.Roof-12) root.CFrame=CFrame.new(4000,103,0) hum.MoveDirection=V3(0,0,0) down=true frames(60,fly) check("Espace monte",root.CFrame.Position.Y>110) down=false
hum.MoveDirection=V3(0,0,-1) sent={} soil=60 look(0,-0.9,-0.3) frames(200,function() if not sent[1] then fly() end end) check("il se pose",sent[1] and sent[1][2]==false) me.at.Vol=nil frames(2) check("rendu à ses jambes",hum.PlatformStand==false and #root.ch==0 and relaxed>=1) n=0 for _,c in folder.ch do if c.Name=="EpeeVolante" then n+=1 end end check("épée rangée",n==0)
-- emblèmes
look(0,0,-1) me.at.Embleme="Wudang" frames(120) local s for _,c in folder.ch do if c.Name=="EmblemeMeditation" then s=c end end local face=s and s.ch[1].ch[1] check("emblème à demi transparent",face and face.ImageTransparency>0.4 and face.ImageTransparency<0.8) me.at.Embleme="Shaolin" frames(2) me.at.Embleme=nil frames(2) s=nil for _,c in folder.ch do if c.Name=="EmblemeMeditation" then s=c end end check("effacé",s==nil) rings=0 for _,d in Config.Domains do fx.embleme({Model=me,Id=d.Id}) end check("palier : "..rings.." ondes",rings>=60) fx.embleme({}) fx.embleme({Model=me,Id="Zzz"})
poses=0 me.at.Haltere=T frames(120) me.at.Haltere=nil me.at.Bain=true frames(10) me.at.Bain=nil frames(2) check("haltère et bain : "..poses.." poses",poses==130)
age(10) local b=live tags.Cascade={node("Part",{Size=V3(15,60,1),CFrame=CFrame.new(root.CFrame.Position)},AR)} for i=1,1800 do T+=1/60 step_(0,1/60) age(0) end check("écume : "..live-b.." pièces au plus",live-b>3 and live-b<14)
-- le panneau
local press=nil local menu,placing=false,false local told={} local got,ask={},{} local ACT={} local st={Arcanes={Sang=true},Arcane="Sang",ArcaneAt={Sang=0}} os.time=function() return 100 end E.Panels({panel=function() return {Frame={Visible=false},note=function(_,g) assert(g()) end} end,keyed=function(t) return t end,big=function(_,t,c,run) assert(getmetatable(c)==CM) table.insert(got,t()) run() end,ask=function(_,k,id) table.insert(ask,k..id) end,state=function() return st end,OFF=Color3.new(0,0,0),RED=Color3.new(1,0,0),ACTIONS=ACT,free=function() return not menu and not placing end,setPanel=function(id) if id==nil then menu=false end end,fx={tell=function(t) table.insert(told,t) end},send=function(...) table.insert(sent,{...}) end}) check("six lignes, une seule connue",#got==6 and #ask==1 and ask[1]=="arcaneSang") for _,t in got do assert(not t:find("nil"),t) end for _,k in {"Arcanes","Interdit","Vide","Vol"} do ACT[k]() end sent={} menu=true ACT.Vide() check('menu ouvert : fermé, et le pas part',not menu and #sent==1 and sent[1][2]=='Vide') placing=true ACT.Vol() check('pose en cours : dit pourquoi',#sent==1 and #told==1) INPUT({UserInputType='UserInputType.Keyboard',KeyCode={Name='L'}},true) INPUT({UserInputType='UserInputType.Keyboard',KeyCode={Name='P'}},false)
'''
l=l.replace("local E=(function()","local task={delay=function(t,f,...) f(...) end} local ENUM=setmetatable({},{__index=function(s,k) return setmetatable({},{__index=function(_,j) return k=='HumanoidRigType' and j or k..'.'..j end}) end}) local Enum=ENUM local E=(function()",1)
open('/tmp/tw3.lua','w').write(l)
