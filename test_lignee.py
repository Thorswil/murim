# Saut mural (écran), renaissance, disciples directs, arts secrets, affiliation, primes de joueurs, paroles des maisons
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true
local function join(name,id,sect) local P=obj("Player",{Name=name,UserId=id,DisplayName=name}) P.Character=rig(name,V.new(4000,3,900)) DB["Joueur_"..id]={Version=1,Rep=100,Seal=true,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=5000},Sect=sect,Cultivation={Realm=4,Stage=1,Xp=0}} return P end
local PA,PB,PC=join("Alma",11),join("Bo",12),join("Cy",13) PL.GetPlayers=function() return {PA,PB,PC} end
local ST={} local s0=st and st.FireClient
for _,p in {PA,PB,PC} do PL.PlayerAdded:Fire(p) end run(3)
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local cx=COMM.ctx local pr=cx.profiles local function A(P,k,a) run(1) return ws.OnServerInvoke(P,k,a) end
local function root(P) return P.Character.ch.HumanoidRootPart end local function go(P,p) groundY=p.Y-3 root(P).Position=p root(P).CFrame=cf(p,V.new(0,0,-1)) P.Character.ch.Humanoid.MaxHealth=1e6 P.Character.ch.Humanoid.Health=1e6 end
local function chief(id) return PORTM.chief(id)+V.new(0,2,0) end local function me(P) return pr[P].ent end
local function all(p) for _,P in {PA,PB,PC} do go(P,p) end end
local ok,msg
-- maître habitant
all(chief("Culte")) pr[PA].faction={Id="Culte",Merit=500,Rank=2,Day=0} ok,msg=A(PA,"disciple") check("rang trop bas : "..msg,not ok)
pr[PA].faction.Rank=4 ok,msg=A(PA,"disciple") check(msg,ok and pr[PA].line.Master.Rank=="Elite") check("élite : art réservé, pas le suprême",FAC.Secret(pr[PA].faction,pr[PA].line).Name=="Cent mille âmes en colère")
ok,msg=A(PA,"neigong","Demon") check("élite : méthode du Démon refusée : "..msg,not ok) ok,msg=A(PA,"disciple") check("héritier sans l'avoir battu : "..msg,not ok)
pr[PA].arts.Culte={N=1,At=0} ok,msg=A(PA,"disciple") check(msg,ok and pr[PA].line.Master.Rank=="Heritier" and FAC.Secret(pr[PA].faction,pr[PA].line).Name=="Lune de sang")
run(6) ok,msg=A(PA,"neigong","Demon") check("héritier : "..msg,ok and pr[PA].cultivation.Neigong=="Demon")
pr[PB].faction={Id="Culte",Merit=500,Rank=4,Day=0} pr[PB].arts.Culte={N=1,At=0} A(PB,"disciple") ok,msg=A(PB,"disciple") check("un seul héritier : "..msg,not ok and pr[PB].line.Master.Rank=="Elite")
ok,msg=A(PB,"neigong","Culte") check("avoir battu le chef donne la Flamme, pas le Démon : "..msg,ok and not A(PB,"neigong","Demon"))
-- l'art part, coûte, se repose
local cast,tech=0,0 local a0=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) if k=="cast" and d.Name=="Lune de sang" then cast+=1 end if k=="tech" then tech+=1 end return a0(s,k,d,...) end
local e=me(PA) e.qi=100 e.busy=0 e.cast=0 e.stun=0 act.OnServerEvent:Fire(PA,"transmis") run(3) check("Lune de sang : "..cast.." geste, "..tech.." coups, Qi "..math.floor(e.qi),cast==1 and tech==3 and e.qi<80)
e.qi=100 act.OnServerEvent:Fire(PA,"transmis") run(3) check("elle se repose",cast==1) act.OnServerEvent:Fire(PC,"transmis") run(2) check("sans maître : rien",cast==1 and has("Personne ne t'a transmis"))
-- sauvegarde
PL.PlayerRemoving:Fire(PA) run(2) check("lien sauvé",DB.Joueur_11.Line.Master.Rank=="Heritier") PL.PlayerAdded:Fire(PA) run(3) check("lien et méthode relus",pr[PA].line.Master.Rank=="Heritier" and pr[PA].cultivation.Neigong=="Demon")
-- quitter : libre, et tout part
go(PA,chief("Culte")) run(6) ok,msg=A(PA,"quit") run(4) check("quitter : "..msg,ok and pr[PA].faction==nil and pr[PA].line.Master==nil and pr[PA].cultivation.Neigong~="Demon")
pr[PA].grudge={} pr[PA].feud=nil
-- joueur chef de maison
pr[PA].faction={Id="Culte",Merit=600,Rank=5,Day=0} pr[PB].line.Master=nil all(chief("Culte")) check("seul un chef nomme",not A(PC,"nommer",{Id=11,Rank="Elite"}))
for _,bad in {5,{},{Id="x",Rank="Elite"},{Id=0/0,Rank="Elite"},{Id=12,Rank="Roi"},{Id=11,Rank="Elite"},{Id=99,Rank="Elite"}} do if A(PA,"nommer",bad) then check("nommer fou",false) end end
ok,msg=A(PA,"nommer",{Id=13,Rank="Elite"}) check("pas de la maison : "..msg,not ok) ok,msg=A(PA,"nommer",{Id=12,Rank="Heritier"}) check(msg,ok and #pr[PA].line.Heirs==0) ok,msg=A(PB,"repondre",true) check(msg,ok and pr[PA].line.Heirs[1].Id==12 and pr[PB].line.Master.By==11 and FAC.Demonic(pr[PB].faction,pr[PB].line))
check("une offre ne sert qu'une fois",not A(PB,"repondre",true)) for i=1,3 do ok,msg=A(PA,"nommer",{Id=0,Rank="Elite"}) check(msg,ok) end check("pas de quatrième",not A(PA,"nommer",{Id=0,Rank="Elite"}) and not A(PA,"nommer",{Id=0,Rank="Heritier"}) and #pr[PA].line.Heirs==4)
made={} ok,msg=A(PA,"call") local hs=0 for _,x in cx.ents do if x.ally==PA then hs+=1 end end check("ils viennent : "..hs,ok and hs==3) run(5)
-- renaissance
pr[PB].cultivation.Neigong="Demon" pr[PA].town.Owned.Culte=100 pr[PA].town.Outfit="Culte" pr[PA].line.Prize=100 studio=true
ok,msg=A(PA,"admin","naitreOrphelin") check("renaître chef : "..msg,pr[PA].faction==nil and #pr[PA].line.Heirs==0 and pr[PA].town.Outfit==nil and pr[PA].line.Prize==100) check("l'héritier l'apprend",pr[PB].line.Master==nil and pr[PB].cultivation.Neigong~="Demon") run(80)
PL.PlayerRemoving:Fire(PA) run(2) check("et la sauvegarde le sait",DB.Joueur_11.Faction==nil and DB.Joueur_11.Line.Prize==100) PL.PlayerAdded:Fire(PA) run(3) check("prime relue",PA.at.Contrat==100) pr[PA].line.Prize=0 LIGM.show(PA,pr[PA])
-- infiltré
pr[PC].faction={Id="Culte",Merit=0,Rank=5,Day=0} pr[PC].spy.Mole={For="Alliance",In="Culte",Heat=0,N=0,Keep={Id="Wudang",Merit=9,Rank=5,Day=0}} check("un espion n'est pas chef",LIGM.realm(pr[PC])==nil) A(PC,"admin","naitreOrphelin") check("renaître efface aussi la vraie maison d'un espion",pr[PC].faction==nil and pr[PC].spy.Mole==nil) run(80)
-- sa propre secte
local S={Name="Lotus",Motto="",Color=2,Shape=1,Glyph=1,Ranks=table.clone(CFG.DefaultRanks)} for k,l in {Weapon=CFG.Weapons,Philosophy=CFG.Philosophies,Ban=CFG.Bans} do for id in l do S[k]=id break end end local clean=CFG.ValidateSect(S)
pr[PA].sect=clean check("secte d'essai",clean~=nil) run(4) all(chief("Wudang")) check("être chef de sa secte",LIGM.realm(pr[PA])=="")
ok,msg=A(PA,"affilier","Zzz") check(msg,not ok) pr[PA].wanted=0 pr[PA].grudge={} pr[PA].rep=100 ok,msg=A(PA,"affilier","Wudang") check(msg,ok and PORTM.right(pr[PA],"Wudang")=="Affilie") check("un seul lien",not A(PA,"affilier","Wudang")) pr[PA].line.Vassal.Day=-1 local g=PA.at.Or ok,msg=A(PA,"subside") check(msg,ok and PA.at.Or==g+30 and not A(PA,"subside"))
ok,msg=A(PA,"independance") check(msg,ok and PORTM.right(pr[PA],"Wudang")==nil) ok=A(PA,"affilier","Wudang") check("on peut revenir",ok)
local tid for i,t in pr[PA].techs do tid=i break end if not tid then pr[PA].techs[1]=pr[P1].techs[1] tid=1 end
pr[PC].line.Master=nil run(31) ok,msg=A(PA,"nommer",{Id=13,Rank="Elite"}) check(msg,ok) A(PC,"repondre",true) ok,msg=A(PA,"transmettre",tid) check(msg,ok and pr[PC].line.Master.Tech and pr[PC].line.Master.Tech.Name==pr[PA].techs[tid].Name) check("sa technique, sans sa maîtrise",pr[PC].line.Master.Tech.Mastery==nil)
local n0=0 local a1=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) if k=="cast" and d.Name==pr[PA].techs[tid].Name then n0+=1 end return a1(s,k,d,...) end me(PC).qi=100 me(PC).busy=0 me(PC).cast=0 me(PC).stun=0 act.OnServerEvent:Fire(PC,"transmis") run(2) check("il la lance",n0==1)
PL.PlayerRemoving:Fire(PC) run(2) check("sauvegarde légère",DB.Joueur_13.Line.Master.Tech.Seq~=nil) PL.PlayerAdded:Fire(PC) run(4) check("technique relue",pr[PC].line.Master and pr[PC].line.Master.Tech~=nil)
run(6) ok,msg=A(PA,"dissoudre") run(4) check(msg,ok and pr[PA].sect==nil and pr[PA].line.Vassal==nil and #pr[PA].line.Heirs==0 and pr[PC].line.Master==nil)
-- primes
all(V.new(4000,3,-300)) for _,P in {PA,PB,PC} do me(P).qi=100 P.Character.ch.Humanoid.Health=1e6 end pr[PA].jail=nil
for _,bad in {5,{},{Id=12,Sum=7},{Id=12,Sum=-100},{Id=12,Sum=0/0},{Id="x",Sum=100},{Id=11,Sum=100},{Id=99,Sum=100}} do if A(PA,"prime",bad) then check("prime folle",false) end end
g=PA.at.Or ok,msg=A(PA,"prime",{Id=12,Sum=100}) check(msg.."  ("..(g-PA.at.Or).." or)",ok and g-PA.at.Or==110 and PB.at.Contrat==100) do local z=me(PA) z.qi=5 local b=PA.at.Or check("sans Qi : refusé, rien de payé",not A(PA,"prime",{Id=13,Sum=100}) and PA.at.Or==b) z.qi=100 end check("la garde s'en moque",pr[PB].wanted==0 and (PB.at.Prime or 0)==0) ok,msg=A(PA,"prime",{Id=12,Sum=100}) check("pas deux fois de suite : "..msg,not ok)
local L=cx.law.list() local seen for _,r in L do if r.Id==12 then seen=r.Prize end end check("affichée au mur",seen==100)
go(PA,V.new(4000,3,900)) check("de loin : non",not A(PA,"prime",{Id=13,Sum=100})) check("on peut l'attaquer dans les Plaines",(function() all(V.new(3900,26.75,900)) return cx.hostile(me(PC),me(PB)) and not cx.hostile(me(PC),me(PA)) end)())
g=PC.at.Or local gb=PB.at.Or local ph=PB.Character.ch.Humanoid ph.MaxHealth=100 ph.Health=5 me(PB).invuln=0 pr[PB].god=false cx.strike(me(PC),me(PB),30,{}) run(0.5) check("chasseur payé : "..(PC.at.Or-g)..", cible non volée, pas en prison",PC.at.Or-g==100 and PB.at.Or==gb and PB.at.Contrat==0 and not pr[PB].jail)
all(V.new(4000,3,-300)) run(400) me(PA).qi=100 ok,msg=A(PA,"prime",{Id=12,Sum=100}) check("répit après une prime : "..msg,not ok) me(PC).qi=100 ok=A(PC,"prime",{Id=11,Sum=250}) g=PA.at.Or ok,msg=A(PA,"rachat") check(msg,ok and PA.at.Contrat==0 and g-PA.at.Or==250)
-- sauvegarde folle
for _,bad in {5,{Heirs=5,Master=5,Prize=0/0,Vassal=3,Teach="x"},{Heirs={{Id=1},{Rank="Elite",House="Zzz"},5},Master={Rank="Heritier",House="Zzz"},Prize=1e9},{Heirs={{Id=1,Rank="Heritier",Name=5},{Id=2,Rank="Heritier"}},Master={Rank="Elite",By="x"}}} do PL.PlayerRemoving:Fire(PC) run(2) DB.Joueur_13.Line=bad PL.PlayerAdded:Fire(PC) run(3) if not (pr[PC].loaded and pr[PC].line.Prize<=2000 and pr[PC].line.Master==nil and #pr[PC].line.Heirs<=1) then check("sauvegarde folle",false) end end check("sauvegardes folles : tenues",true)
-- saut mural : le serveur
local e5=me(PA) run(1) e5.stamina=50 e5.climbing=false wallHit=nil act.OnServerEvent:Fire(PA,"leap") check("sans mur : refusé",e5.stamina==50) local rc=WS.Raycast WS.Raycast=function(s,f,d,...) if d.Y<-3 and d.Y>-4 then return nil end if d.Y==0 and d.X>8 then return {Instance=obj("Part")} end return rc(s,f,d,...) end act.OnServerEvent:Fire(PA,"leap") check("rebond direct accepté : "..e5.stamina,e5.stamina<49) act.OnServerEvent:Fire(PA,"leap") check("cadence tenue",e5.stamina>38) WS.Raycast=rc
-- paroles
local miss=0 for _,d in CFG.Domains do local v=FLK.Voice[d.Id] if not (v and #v.Dit>=3 and v.Salut and v.Nous and v.Chef and #v.Cri>=2) then miss+=1 end end check("24 voix",miss==0) check("chacun sa voix",FLK.Address("Shaolin",nil):find("Amitabha") and FLK.Address("Culte",{Id="Culte",Rank=5}):find("Démon Céleste") and FLK.Address("Hao",{Id="Hao",Rank=1})==FLK.Voice.Hao.Nous and FLK.Address("Peng",{Id="Hao",Rank=5})==FLK.Voice.Peng.Salut)
'''
open('/tmp/tl.lua','w').write(m)
# --- le bloc d'escalade de l'écran, seul, dans une petite physique
c=open('/home/user/murim/src/EcranEscalade.lua').read(); a=c.index('do\n	local params = RaycastParams.new()\n	params.RespectCanCollide'); b=c.index('\nend\n',a)+5
j=r'''
local T=100 local os={clock=function() return T end}
local V={} V.__index=function(s,k) if k=="Magnitude" then return math.sqrt(s.X^2+s.Y^2+s.Z^2) elseif k=="Unit" then local m=s.Magnitude return V.new(s.X/m,s.Y/m,s.Z/m) end return V[k] end
function V.new(x,y,z) return setmetatable({X=x or 0,Y=y or 0,Z=z or 0},V) end V.zero=V.new()
V.__add=function(a,b) return V.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end V.__sub=function(a,b) return V.new(a.X-b.X,a.Y-b.Y,a.Z-b.Z) end V.__unm=function(a) return V.new(-a.X,-a.Y,-a.Z) end
V.__mul=function(a,b) if type(a)=="number" then a,b=b,a end return V.new(a.X*b,a.Y*b,a.Z*b) end V.__div=function(a,b) return a*(1/b) end
function V:Dot(b) return self.X*b.X+self.Y*b.Y+self.Z*b.Z end function V:Cross(b) return V.new(self.Y*b.Z-self.Z*b.Y,self.Z*b.X-self.X*b.Z,self.X*b.Y-self.Y*b.X) end function V:Lerp(b,t) return self+(b-self)*t end
local Vector3=V local CFrame={lookAt=function(p,q) local l=(q-p).Unit return {Position=p,LookVector=l,RightVector=V.new(-l.Z,0,l.X)} end}
local Enum=setmetatable({},{__index=function(s,k) local t=setmetatable({},{__index=function(_,n) return k.."."..n end}) rawset(s,k,t) return t end})
local function sig() local h={} return {Connect=function(_,f) table.insert(h,f) end,Fire=function(_,...) for _,f in h do f(...) end end} end
local UserInputService={InputBegan=sig(),JumpRequest=sig(),GetFocusedTextBox=function() return nil end,GetLastInputType=function() return "UserInputType.Keyboard" end}
local RunService={PreSimulation=sig()} local at={Endurance=100,Corps=0} local player={GetAttribute=function(_,k) return at[k] end,CharacterAdded=sig()} local Players={GetPlayers=function() return {} end} local fighters={}
local task={spawn=function() end} local RaycastParams={new=function() return {} end} local walls={} -- { x, normale } : murs perpendiculaires à X
local Workspace={Raycast=function(_,from,dir) local best for _,w in walls do local d=(w.X-from.X)/(dir.X~=0 and dir.X or 1e-9) if dir.X~=0 and d>0 and d<=1 then local hit={Normal=V.new(w.N,0,0),Position=from+dir*d,Distance=(dir*d).Magnitude} if not best or hit.Distance<best.Distance then best=hit end end end return best end}
local root={Position=V.new(),AssemblyLinearVelocity=V.new()} root.CFrame=CFrame.lookAt(V.new(),V.new(0,0,-1)) local hum={FloorMaterial="Material.Grass",MoveDirection=V.new(),ChangeState=function() end}
local function myRoot() return root,hum end local flag={panel=false,placing=false} local function stunned() return false end local sent={} local actionEvent={FireServer=function(_,k,v) table.insert(sent,k..tostring(v)) end}
local state={Color=1} local camera={CFrame={LookVector=V.new(0,0,-1)}} local fx={ring=function() end} local said={} local function tell(t) table.insert(said,t) end local pushes={} local function slide(v) local p={VectorVelocity=v} p.Destroy=function() p.gone=true end table.insert(pushes,p) return p end
local Config={QiColor=function() return 1 end,Leaps=function(l) return 3+math.floor(l/2) end,LeapCost=6,LeapSpeed=function() return 42 end,Colors={{Color=1}}}
'''+(lambda k:k[k.index('function Config.WallLeap'):k.index('Config.LightQiMax = ')])(open('/home/user/murim/src/Config.lua').read())+c[a:b]+r'''
local n=0 local function check(name,ok) print((ok and "ok   " or "ECHEC").." "..name) end
local held=false local function step(s) for i=1,math.floor(s/0.016+0.5) do T+=0.016 RunService.PreSimulation:Fire(0.016) if held then UserInputService.JumpRequest:Fire() end end end
local function down() held=true UserInputService.InputBegan:Fire({KeyCode="KeyCode.Space"}) UserInputService.JumpRequest:Fire() end local function up() held=false end local function tap() down() step(0.05) up() end
local function count(k) local c=0 for _,s in sent do if s==k then c+=1 end end return c end
walls={{X=2,N=-1}} step(0.2) tap() check("au sol contre un mur : saut ordinaire",count("leapnil")==0)
hum.FloorMaterial="Material.Air" step(0.05) hum.MoveDirection=V.new(0,0,-1) local t0=T down() check("mur sur le côté, un appui : rebond dans l'instant",count("leapnil")==1 and T==t0) up() local v=root.AssemblyLinearVelocity check(string.format("vers là où il va, et à l'écart du mur : %.0f %.0f %.0f",v.X,v.Y,v.Z),v.X<-10 and v.Y>40 and v.Z<-25) check("jamais accroché",count("climbtrue")==0)
-- de mur en mur : le deuxième appui vient 0,1 s avant l'impact
walls={{X=30,N=-1}} hum.MoveDirection=V.new(1,0,0) root.Position=V.new(0,5,0) step(0.2) tap() check("trop tôt : rien encore",count("leapnil")==1) root.Position=V.new(28,5,0) step(0.05) check("mais il compte à l'impact",count("leapnil")==2) check("rebond droit",root.AssemblyLinearVelocity.X<-30)
hum.MoveDirection=V.new() camera.CFrame.LookVector=V.new(-0.7,0.5,-0.7) step(0.3) root.Position=V.new(28.5,5,0) tap() v=root.AssemblyLinearVelocity check("sans bouger : vers le regard",count("leapnil")==3 and v.X<-20 and v.Z<-20 and v.Y>50)
step(0.3) root.Position=V.new(28.5,5,0) tap() check("trois de suite au début, puis il faut le sol",count("leapnil")==3 and said[#said]:find("Plus de saut")) hum.FloorMaterial="Material.Grass" step(0.1) hum.FloorMaterial="Material.Air" step(0.05) step(0.7) tap() check("le sol rend les sauts",count("leapnil")==4)
-- on garde la main en l'air
walls={} hum.MoveDirection=V.new(0,0,1) step(0.2) local p=pushes[#pushes] check("il tourne en vol",p.VectorVelocity.Z>-20) step(0.4) check("la poussée s'arrête",p.gone)
-- grimper : garder Espace
hum.FloorMaterial="Material.Grass" step(0.6) sent={} walls={{X=2,N=-1}} root.Position=V.new() root.CFrame=CFrame.lookAt(V.new(),V.new(1,0,0)) down() step(0.05) hum.FloorMaterial="Material.Air" step(0.6) check("Espace gardé : il grimpe, sans rebond",count("climbtrue")==1 and count("leapnil")==0) up() step(0.2) tap() check("depuis la paroi, un appui : rebond",count("leapnil")==1 and count("climbfalse")==1)
at.Endurance=2 step(0.4) root.Position=V.new() local k=count("leapnil") tap() check("sans endurance : non",count("leapnil")==k)
at.Endurance=100 at.Prison=5 step(0.7) tap() check("en prison : non",count("leapnil")==k)
'''
open('/tmp/tj.lua','w').write(j)
