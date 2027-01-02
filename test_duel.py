# Posture, parade et esquive parfaites, gestes, apparence des combattants, naissance, saut mural
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true
local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(4000,3,900)) DB.Joueur_11={Version=1,Rep=0,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=100},Passes={Peng=1e18,Zzz=5,Tang="x"},Met={Peng=1}} PL.PlayerAdded:Fire(PA) run(2) PL.GetPlayers=function() return {PA} end
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local r,h=PA.Character.ch.HumanoidRootPart,PA.Character.ch.Humanoid h.MaxHealth=1e6 h.Health=1e6
local cx=COMM.ctx local D=FAC.ById local function A(k,a) run(1) return ws.OnServerInvoke(PA,k,a) end local function go(p) groundY=p.Y-3 r.Position=p r.CFrame=cf(p,V.new(0,0,-1)) end
local ev={} local a0=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) table.insert(ev,{k,d,T}) return a0(s,k,d,...) end local function n(k,f) local c=0 for _,x in ev do if x[1]==k and (not f or f(x[2])) then c+=1 end end return c end
local me for _,e in cx.ents do if e.player==PA then me=e end end

-- posture, défenses parfaites, contre
local POS=CFG.Posture
local LAWS=cx.law
local worn={} local G={Look=function(seed,job) return {Prop=job:find("Maître") and "Maitre" or "Epee",Job=job,Seed=seed} end,Wear=function(m,look,scale,seed) table.insert(worn,{look.Job,seed,scale,look.Prop}) end,Crest=function() end} for k,v in G do GENS[k]=v end fold.ch.Gens=GENS
local function foe(id,job,z) local s=LAWS.warrior(id,job,1) local _,m,hu,ro=pcall(cx.buildHuman,"X",nil,nil,s.Health,s.Speed,cf(V.new(3900,26.75,900+(z or 5)))) ro.Position=V.new(3900,26.75,900+(z or 5)) ro.CFrame=cf(ro.Position,V.new(0,0,-1)) hu.MaxHealth=1e6 hu.Health=1e6 local e=cx.newEnt(m,hu,ro,nil) e.tier=s.Tier e.boss=s.Boss return e,s end
go(V.new(3900,26.75,900)) h.MaxHealth=1e6 h.Health=1e6 r.CFrame=cf(r.Position,V.new(0,0,1))
local function hit(a,b,d,o) local x=b.hum.Health cx.strike(a,b,d,o or {}) return x-b.hum.Health end
local e=foe("MontHua","Disciple") local base=hit(me,e,10) check("un coup léger entame la posture : "..e.posture,e.posture>5 and e.posture<10 and e.model.at.Posture==math.floor(e.posture))
run(1) local before=e.posture run(8) check("elle se reprend seule : "..before.." puis "..e.posture,e.posture==0 and e.model.at.Posture==0)
local n1=0 repeat hit(me,e,10,{Heavy=true}) n1+=1 until e.broken or n1>40 check("garde brisée après "..n1.." lourds",e.broken~=nil and n1>=5 and n1<=10 and e.stun>T+1.4 and n("perfect",function(d) return d.Kind=="Brise" end)==1)
local open=hit(me,e,10) check("brisée, elle encaisse plus : "..open.." contre "..base,math.abs(open/base-POS.Power)<=0.06)
run(3) e.blocking=true e.guardAt=-99 e.blockAt=-99 e.posture=0 e.broken=nil hit(me,e,10,{Heavy=true}) check("en garde, la posture monte plus vite : "..e.posture,e.posture>12*100/70*2)
e.blocking=false local m4=foe("MontHua","Maître") m4.posture=0 hit(me,m4,10,{Heavy=true}) check("un maître tient mieux : "..m4.posture,m4.posture<6)
-- esquive parfaite puis contre
e.posture,e.stun=0,0 me.stun,me.blocking,me.invuln=0,false,0 me.qi=20 ev={} run(3) act.OnServerEvent:Fire(PA,"dodge") check("l'esquive part",me.dodgeAt==T) local lost=hit(e,me,30) check("esquive parfaite",lost==0 and n("perfect",function(d) return d.Kind=="Esquive" and d.By==me.model end)==1 and me.counter>T and e.stun>T and e.posture>0)
hit(e,me,30) check("une seule récompense par esquive",n("perfect")==1) local c1=hit(me,e,10) check("le contre part plus fort : "..c1,math.abs(c1/base-CFG.CounterPower)<0.01 and me.counter==nil)
run(4) ev={} act.OnServerEvent:Fire(PA,"dodge") run(0.27) hit(e,me,30) check("esquive trop tôt : pas de récompense",n("perfect")==0) run(3)
-- gestes
ev={} act.OnServerEvent:Fire(PA,"key","L") run(0.9) act.OnServerEvent:Fire(PA,"release") local sw for _,x in ev do if x[1]=="swing" then sw=x[2] end end check("un coup envoie son geste",sw and sw.Model==me.model and sw.Wind>0 and sw.Rest>0 and sw.N>=1) check("arme connue de l'écran : "..tostring(me.model.at.Geste),me.model.at.Geste=="Epee")
-- apparence
worn={} local e2=foe("Peng","Disciple",9) check("habillé comme l'habitant",cx.skin(e2,{Job="Disciple Peng",Seed=19,Scale=1.1},"Epee","Peng") and worn[1][1]=="Disciple Peng" and worn[1][2]==19 and worn[1][3]==1.1 and worn[1][4]=="Aucun" and e2.sabre) cx.giveWeapon(e2,"Epee") check("un Peng manie le sabre",e2.model.at.Geste=="Sabre")
cx.skin(m4,{Job="Maître MontHua",Seed=4},"Epee","MontHua") check("un maître garde son objet",m4.own and worn[2][4]=="Maitre")
local ok=true for i,who in cx.Folk.List do local l=LAWS.look(i) if l.Seed~=i*3+1 or l.Job~=(who.Extra.Style or who.Job) then ok=false end end check("même personne debout et au combat",ok)
-- naissance dans une famille
local fam for i,f in CFG.Families do if f.Id=="Tang" or f.Name=="Tang" then fam=i end end local house=CFG.BirthHouse({Family=fam}) check("maison de naissance : "..tostring(house),house~=nil and CFG.Outfits[house]~=nil and CFG.Outfits[house].Glyph~=nil and CFG.QiAttr[house]~=nil and CFG.QiOf({birth={Family=fam}})==house and CFG.BirthHouse({})==nil and CFG.BirthHouse(nil)==nil)
for i,f in CFG.Families do local id=CFG.BirthHouse({Family=i}) if not CFG.Outfits[id] then check("famille sans tenue "..tostring(id),false) end end
-- couleur du Qi : elle suit la maison à la renaissance, à l'entrée et à la sortie
do local p=cx.profiles[PA] local sent=nil local f0=st.FireClient st.FireClient=function(s,pl,d,...) if pl==PA then sent=d end return f0(s,pl,d,...) end
p.color=2 p.arts.MontHua={N=1,At=0} p.art="MontHua" check("avant : Qi rose du Mont Hua",CFG.QiOf(p)=="MontHua")
studio=true local ok,msg=A("admin","naitreOrphelin") studio=false check("orphelin : recueilli par Shaolin, membre et équipé",ok and p.art==nil and p.arts.MontHua~=nil and p.color==1 and PA.Character.at.Souffle=="Shaolin" and p.faction.Id=="Shaolin" and p.faction.Rank==1 and p.weapon=="Lance" and p.town.Outfit=="Shaolin" and p.cultivation.Neigong=="Shaolin" and sent.Soul=="Shaolin" and sent.Faction.Id=="Shaolin") act.OnServerEvent:Fire(PA,"woke") run(1) p.dream=nil run(8) local g0=p.grudge.Shaolin local o2,m2=A("quit") check("partir sans dette : "..tostring(m2),o2 and p.faction==nil and p.grudge.Shaolin==g0 and p.town.Outfit==nil) studio=true A("admin","naitreMarchand") studio=false p.dream=nil check("marchand : bleu azur, sans maison",PA.Character.at.Souffle==nil and p.faction==nil and p.color==1)
p.town.Owned.Shaolin=100 p.town.Outfit="Shaolin" cx.sendState(PA) cx.glow(me,p) local gold=CFG.QiAttr.Shaolin.Main check("moine de Shaolin : or",sent.Soul=="Shaolin" and PA.Character.at.Souffle=="Shaolin" and CFG.QiColor(sent)==gold and gold~=CFG.Colors[2].Color)
p.town.Outfit=nil p.faction={Id="Shaolin",Merit=0,Rank=1,Day=0} cx.glow(me,p) cx.sendState(PA) check("inscrit à Shaolin : or",sent.Soul=="Shaolin" and PA.Character.at.Souffle=="Shaolin") p.faction=nil cx.glow(me,p) check("sans maison : sa couleur choisie",CFG.QiColor({Color=2})==CFG.Colors[2].Color and PA.Character.at.Souffle==nil)
-- une technique d'un seul appui
run(12) act.OnServerEvent:Fire(PA,"woke") run(1) p.dream=nil h.Health=h.MaxHealth me.stun,me.cast,me.busy,me.climbing=0,0,0,nil me.root.Anchored=false me.qi=100 p.jail=nil p.techs[1]={Name="Essai",Weapon="Epee",Principle="Rapide",Flaw="Aucune",Seq="LLH",Start="Neutre",Shape=1,Style=1,Stats={Puissance=3,Portee=2,Zone=2,Vitesse=2},Mastery={Epee={Stars=0,Xp=0},Poing={Stars=0,Xp=0},Lance={Stars=0,Xp=0}},Ready=0} local seq=p.techs[1] if seq then seq.Ready=0 seq.Mastery[p.weapon].Stars=2 ev={} act.OnServerEvent:Fire(PA,"tech",1) check("lancée d'un appui, sans coup avant "..n("cast").." "..me.qi.." ["..me.buffer.."]",n("cast")==1 and me.qi<100 and me.buffer=="") ev={} act.OnServerEvent:Fire(PA,"tech",1) check("elle doit se reposer",n("cast")==0) end
ev={} for _,x in {0,-1,1.5,5,99,0/0,"1",{}} do act.OnServerEvent:Fire(PA,"tech",x) end act.OnServerEvent:Fire(PA,"tech") check("places inventées refusées",n("cast")==0) end
-- la maison équipe une fois, puis laisse libre
do local p=cx.profiles[PA] local w=p.town p.sect=nil me.root.Anchored=false local AT=PA.Character.at local house
p.techs[1].Mastery.Lance={Stars=0,Xp=0} p.discret={Tenue=true,Embleme=true} p.faction={Id="Shaolin",Merit=0,Rank=1,Day=0} cx.house(PA,p,"Shaolin")
check("Shaolin : bâton, tenue, emblème montrés",p.weapon=="Lance" and AT.Geste=="Lance" and PA.at.Arme=="Lance" and w.Outfit=="Shaolin" and w.Owned.Shaolin==100 and not p.discret.Tenue and not p.discret.Embleme) check("sa technique sert avec le bâton",p.techs[1].Mastery.Lance.Stars==1) check("son souffle circule, dès le premier rang",p.cultivation.Neigong=="Shaolin" and cx.voie.knows(p,"Shaolin")) check("Qi or, pas écrasé",AT.Souffle=="Shaolin" and CFG.QiOf(p)=="Shaolin")
local staff=0 for _,c in PA.Character.ch.ArmeMurim and PA.Character.ch.ArmeMurim.ch or {} do staff+=1 end
run(5) me.busy=0 act.OnServerEvent:Fire(PA,"weapon","Poing") check("il change d'arme",p.weapon=="Poing") ok=A("robe","Shaolin") check("il ôte la tenue, le Qi reste or",w.Outfit==nil and CFG.QiOf(p)=="Shaolin") run(5) check("rien ne revient tout seul",p.weapon=="Poing" and w.Outfit==nil) A("robe","Shaolin") check("il la remet",w.Outfit=="Shaolin")
p.faction=nil cx.unhouse(p,"Shaolin") check("partir : tenue rendue, Qi revenu",w.Outfit==nil and w.Owned.Shaolin==nil and AT.Souffle==nil)
p.arts.Shaolin={N=1,At=0} cx.house(PA,p,"Shaolin") cx.unhouse(p,"Shaolin") check("gagnée contre le maître : elle reste",w.Owned.Shaolin==100) p.arts.Shaolin=nil
for _,x in {{"Wudang","Epee","Epee"},{"MontHua","Epee","Epee"},{"Peng","Epee","Sabre"},{"Kongtong","Poing","Poing"},{"Mendiants","Lance","Lance"}} do p.faction={Id=x[1],Merit=0,Rank=1,Day=0} w.Blades={} w.Hold=0 cx.house(PA,p,x[1]) check(x[1].." : "..tostring(AT.Geste),p.weapon==x[2] and AT.Geste==x[3] and w.Outfit==x[1] and AT.Souffle==x[1]) end
w.Blades={{Shape=1,Metal=1,Color=1,Quality=50,Name="a"},{Shape=4,Metal=1,Color=1,Quality=50,Name="b"}} w.Hold=1 p.faction={Id="Peng",Merit=0,Rank=1,Day=0} cx.house(PA,p,"Peng") check("sa propre lame courbe d'abord",w.Hold==2 and AT.Geste=="Sabre") w.Hold=1 me.root.Anchored=false cx.giveWeapon(me,"Epee") check("l'épée droite reste une épée",AT.Geste=="Epee") w.Blades={} w.Hold=0
p.faction=nil p.birth.Family=nil studio=true ok=A("admin","naitreFamille") studio=false local h=CFG.BirthHouse(p.birth) check("né chez "..tostring(h),ok and w.Outfit==h and p.weapon==CFG.Arts[h].Weapon and p.art==nil and AT.Souffle==h) act.OnServerEvent:Fire(PA,"woke") run(1) p.dream=nil
end
-- une partie d'avant : membre jamais équipé. On l'équipe une fois au chargement, pas deux
do PL.PlayerRemoving:Fire(PA) run(2) local d=DB.Joueur_11 d.Faction={Id="Shaolin",Merit=3,Rank=1,Day=0} d.Town.Owned.Shaolin=nil d.Town.Outfit=nil d.Weapon="Epee" d.Sect=nil d.Cultivation.Neigong=nil d.Birth={Origin="Orphelin",Talent="Ordinaire"} d.Art=nil
PL.PlayerAdded:Fire(PA) run(3) local p=cx.profiles[PA] check("recueilli avant : équipé au chargement",p.faction.Id=="Shaolin" and p.town.Outfit=="Shaolin" and p.weapon=="Lance" and p.cultivation.Neigong=="Shaolin" and CFG.QiOf(p)=="Shaolin")
p.weapon="Poing" p.town.Outfit=nil PL.PlayerRemoving:Fire(PA) run(2) PL.PlayerAdded:Fire(PA) run(3) p=cx.profiles[PA] check("ensuite, son choix reste",p.weapon=="Poing" and p.town.Outfit==nil and p.cultivation.Neigong=="Shaolin") end
-- sauvegarde encore tenue par un autre serveur : on attend, jamais de personnage vide
do local PB=obj("Player",{Name="W",UserId=12,DisplayName="W"}) PB.Character=rig("W",V.new(4000,3,900)) local kicked PB.Kick=function(_,t) kicked=t end DB.Joueur_12={Version=1,Rep=7,Birth={Origin="Marchand",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Lock={Job="autre",Time=os.time()}} PL.PlayerAdded:Fire(PB) run(20) local p=cx.profiles[PB] check("verrou : il attend",p and not p.loaded and not kicked and DB.Joueur_12.Rep==7) DB.Joueur_12.Lock=nil run(9) check("rendue : sa vraie partie",p.loaded and p.rep==7 and not kicked) PL.PlayerRemoving:Fire(PB) run(2) end
-- effets de secte : discrétion, chef du Culte, essai admin
do local p=cx.profiles[PA] local at=PA.Character.at local of,od,oa,om=p.faction,p.discret,p.art,p.cultivation.MaskedRealm p.art=nil p.faction={Id="Culte",Merit=0,Rank=5,Day=0} p.discret={} p.cultivation.MaskedRealm=nil cx.glow(p.ent,p) check("chef du Culte : Qi du Démon Céleste",at.Haut==true and at.Sobre==nil) p.faction.Rank=2 p.discret={Tenue=true} cx.glow(p.ent,p) check("fidèle aux couleurs cachées : sobre, sans le Qi du chef",at.Haut==nil and at.Sobre==true) p.discret={} p.faction=of p.art=oa p.cultivation.MaskedRealm=om cx.glow(p.ent,p) check("et tout revient",at.Sobre==nil)
studio=true local o1,m1=A("admin","vfx") local o2,m2=A("admin","vfxTout") studio=false check("essai admin : "..tostring(m1),o1 and o2 and m1:find("25")~=nil) local o3=A("admin","vfx") check("réservé à l'admin",not o3) p.discret=od end
-- saut mural
do local n=0 for _,d in CFG.Domains do local e=CFG.Emblems[d.Id] n+=1 if not e or e.Name~=d.Name or type(e.EmblemId)~="string" or d.EmblemId~=e.EmblemId or CFG.Outfits[d.Id].House~=d.Id then check("emblème "..d.Id,false) end end local m=0 for _ in CFG.Emblems do m+=1 end check("table des emblèmes : "..n.." sectes",n==24 and m==24)
local o=CFG.Emblems.Tang.EmblemId local I=CFG.EmblemImage CFG.Emblems.Tang.EmblemId="" local a0=I("Tang") CFG.Emblems.Tang.EmblemId="rbxassetid://12345" local a1=I("Tang") CFG.Emblems.Tang.EmblemId=12345 local a2=I("Tang") CFG.Emblems.Tang.EmblemId=o check("vide = signe peint, numéro ou adresse acceptés",a0==nil and a1=="rbxthumb://type=Asset&id=12345&w=420&h=420" and a1==a2 and I("Rien")==nil and I(nil)==nil) end
do local n=0 for _,w in cx.Folk.List do if w.House=="Culte" and w.Plan.Kind=="Prie" and w.Plan.Still then n+=1 end end check("fidèles à genoux : "..n,n==8) end
local N=V.new(0,0,1) local function near2(a,b) return math.abs(a-b)<0.02 end local j=CFG.WallLeap(N,V.new(1,0,0),V.new(0,0,-1)) check(string.format("rebond de côté %.2f %.2f",j.X,j.Z),j.X>0.85 and j.Z>0.3) j=CFG.WallLeap(N,V.new(),V.new(0.7,0.5,0.7)) check("rebond vers le regard",near2(j.X,j.Z) and j.X>0.6 and j.Y==0) j=CFG.WallLeap(N,V.new(0,0,-1),V.new(0,0,-1)) check("jamais dans le mur",near2(j.Z,1) and near2(j.X,0)) j=CFG.WallLeap(N,V.new(0,0,-1),V.new(0,1,0)) check("vecteurs bornés",near2(j.Magnitude,1))
for i=2,7 do for _,k in {"Speed","Rush","Jump"} do assert(CUL.Pace[k][i]>CUL.Pace[k][i-1]) end end check("chaque royaume va plus vite et plus haut",true)
check("maître plus rapide qu'un disciple",LAWS.warrior("MontHua","Maître",1).Speed>LAWS.warrior("MontHua","Disciple",1).Speed*1.4)
'''
m=m.replace('local function require(m) ','local GENS={} local function require(m) if m==GENS then return GENS end ',1)
open('/tmp/td.lua','w').write(m)
rd=lambda f:open('/home/user/murim/src/'+f).read()
# L'écran du duel (Duel.lua) avec de vrais vecteurs : gestes, ralenti, barres, verrouillage
q=open('/home/user/murim/test_qi.py').read(); ns={}; exec(q[:q.index("open('/tmp/tk.lua'")],ns); pre=ns['lua']; pre=pre[:pre.index('local Q=(function()')]
pre=pre.replace('Heartbeat={Connect=function(_,f) beat=f end}','Stepped={Connect=function(_,f) step=f end},BindToRenderStep=function(_,n,p,f) cam=f end').replace('KeyboardEnabled=not touch}','KeyboardEnabled=not touch,InputBegan={Connect=function(_,f) mouse=f end}},Lighting=node("L")').replace('local tags={','local step,cam,mouse local tags={',1).replace('TOUCH','false')
d2=pre+r'''
local memo={} local function en2(p) if not memo[p] then memo[p]=setmetatable({n=p,Value=1},{__index=function(s,k) return en2(p.."."..k) end}) end return memo[p] end Enum=en2("E")
local rd={} local rn=Random.new
local Style=(function() '''+rd('Style.lua')+r''' end)()
local CFGM,STYM={},{} local D=(function() local script={Parent={WaitForChild=function(_,n) return n=="Style" and STYM or CFGM end}} local require=function(m) return m==STYM and Style or Config end '''+rd('Duel.lua')+r''' end)()
function N:FindFirstChildOfClass(n) for _,c in self.ch do if c.ClassName==n then return c end end end function N:Play() end
local function make(c,p,par) return node(c,p,par) end local folder=node("Folder",{},WS) local function fxPart(p) return make("Part",p,folder) end local function fade(p,s) assert(s>0) Debris:AddItem(p,s) end
local shown,poses,faces={},0,0 local fx={ring=function(p) assert(p.X) end,shake=function() end} local posing={} local F2=node("Folder",{},WS) local closed=false local said
local function man(x,z,par) local m=node("Model",{Name="M"},par) make("Part",{Name="HumanoidRootPart",Size=V.new(2,2,1),CFrame=CFrame.new(x,3,z)},m) make("Part",{Name="UpperTorso",Size=V.new(2,2,1),CFrame=CFrame.new(x,3,z),Transparency=0},m) local h=make("Humanoid",{Health=100,MoveDirection=V.new()},m) m.Hum=h return m end
local me=man(0,0,WS) pl.Character=me local cm=WS.CurrentCamera cm.CFrame=CFrame.lookAt(V.new(0,8,14),V.new(0,3,0)) cm.Focus=CFrame.new(0,4,0) cm.CameraType=Enum.CameraType.Custom
local duel={} D.Start({fx=fx,make=make,near=function(p) return p.Magnitude<150 end,fxPart=fxPart,fade=fade,player=pl,posing=posing,relax=function() end,applyPose=function(m,p,w) assert(w>=0 and w<=1) poses+=1 shown[m]=p end,gui=node("G",{},WS),fighters=F2,myRoot=function() return me.ch[1],me.Hum end,ringed=function() return false end,tell=function(t) said=t end,face=function() faces+=1 end,busy=function() return false end,closed=function() return closed end},duel)
local n=0 local function ok(t,c) n+=1 print((c and "ok   " or "ECHEC ")..t) end local function tick(s) for i=1,math.ceil(s/0.05) do T+=0.05 for m,p in posing do if T-p.Start>=p.Built.Length then posing[m]=nil else for j,v in (Style.Sample(p.Built,T-p.Start)) do for _,x in v do assert(x==x) end end end end step(0,0.05) cam(0.05) age(0) end end
duel.Lock() ok("personne : "..tostring(said),duel.Target()==nil and said~=nil)
local a,b,c=man(3,-20,F2),man(0,18,F2),man(0,-58,F2) duel.Lock() ok("verrouille devant, pas derrière",duel.Target()==a.ch[1]) tick(2)
local l=cm.CFrame.LookVector ok(string.format("la caméra fait face : %.2f %.2f",l.X,l.Z),l.Z<-0.9 and l.X>0.05 and l.Y<0) ok("sans bouger on reste tourné vers lui",faces>5)
a.Hum.Health=0 tick(.1) ok("mort : le suivant à moins de 30 pas",duel.Target()==b.ch[1]) b.ch[1].CFrame=CFrame.new(0,3,90) tick(.1) ok("trop loin : relâche",duel.Target()==nil)
b.ch[1].CFrame=CFrame.new(5,3,-9) mouse({UserInputType=Enum.UserInputType.MouseButton3},false) ok("clic de la molette",duel.Target()==b.ch[1]) duel.Lock() ok("même touche : relâche",duel.Target()==nil)
for _,w in {"Epee","Sabre","Lance","Poing"} do for _,m in {me,b} do m.at.Geste=w end local seen={} for k=1,4 do for _,hv in {false,true} do fx.swing({Model=me,Heavy=hv,N=k,Wind=.25,Rest=.45}) assert(duel.Until>T) local p=Style.Sample(posing[me].Built,.26) seen[string.format("%d %d %d",p.RS[1],p.RE[1],p.W[2])]=true tick(k==1 and .9 or .35) end end local q=0 for _ in seen do q+=1 end ok(w.." : "..q.." coups différents",q>=4) end
me.at.Geste="Epee" me.at.Range="Dos" tick(1) local p0=poses shown[me]=nil tick(1) ok("arme rangée : pose normale",shown[me]==nil) me.at.Range=nil tick(1) ok("arme en main : attitude",shown[me]~=nil)
fx.swing({Model=me,Heavy=false,N=1,Wind=.3,Rest=.4}) local s0=posing[me].Start fx.perfect({Kind="Parade",By=me,On=b,Pos=V.new(0,3,-2)}) tick(.3) ok("ralenti : le geste retarde",posing[me] and posing[me].Start>s0+.15) fx.perfect({Kind="Esquive",By=me,On=b,Pos=V.new(0,3,-2)}) fx.perfect({Kind="Brise",On=b,Pos=V.new(0,3,-2)}) tick(3) age(9)
b.at.Posture=60 tick(.2) local function bar() for _,x in b.ch[1].ch do if x.Name=="PostureMurim" then return x end end end ok("barre de posture",bar()~=nil) b.at.Posture=0 tick(.2) ok("vide : elle disparaît",bar()==nil)
ok("effets nettoyés : "..#folder.ch,#folder.ch==0)
'''
open('/tmp/td2.lua','w').write(d2)
