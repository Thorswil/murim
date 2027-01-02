# Cultivation, factions, villages (lancé à côté de test.py)
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true I.Destroy=function(s) s.gone=true end
local every={} local mk0=PL.CreateHumanoidModelFromDescriptionAsync PL.CreateHumanoidModelFromDescriptionAsync=function(...) local m=mk0(...) table.insert(every,m) return m end local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(5200,40,900)) local far=V.new(5200,40,900)
DB.Joueur_11={Version=1,Quetes={Passe=(function() local t={} for k in CFG.Entries do t[k]=true end return t end)()},Rep=30,Birth={Origin="Orphelin",Talent="Genie"},Weapon="Epee",Color=1,Res={Or=500},Keys={P="V"}} PL.PlayerAdded:Fire(PA) run(2)
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local sent={} local f0=fx.FireClient fx.FireClient=function(s,p,k,d,...) if p==PA then sent[k]=d==nil and false or d end return f0(s,p,k,d,...) end
local r,h=PA.Character.ch.HumanoidRootPart,PA.Character.ch.Humanoid local function A(k,a) run(1) return ws.OnServerInvoke(PA,k,a) end
local function go(p) r.Position=p r.CFrame=cf(p,V.new(0,0,-1)) end local function act1(k,a) act.OnServerEvent:Fire(PA,k,a) end
local function live(x) local n,l=0,{} for _,m in made do if m.ch.Humanoid.Health>0 and not m.gone and (not x or m.Name:find(x)) then n+=1 table.insert(l,m) end end return n,l end
-- calculs purs
check("24 neigong de maison, un commun, celui du Démon, six de livres et du répertoire",#CUL.NeigongOrder==32) for _,id in CUL.NeigongOrder do assert(CUL.Neigong[id],id) assert(#CUL.NeigongText(id)>3) end
local up=true local pq,ph=0,0 for R=1,7 do for S=1,3 do local c=CUL.Fresh() c.Realm,c.Stage=R,S c.Xp=0 CUL.Open(c) local q,hh=CUL.QiBonus(c),CUL.HpBonus(c) if q<pq or hh<ph then up=false end pq,ph=q,hh end end check("Qi et vie montent toujours : "..pq.." / "..ph,up)
local c=CUL.Fresh() c.Realm=7 c.Stage=3 CUL.Open(c) check("20 méridiens au bout",select(1,CUL.Opened(c))==12 and select(2,CUL.Opened(c))==8)
local function who(R,x) local c=CUL.Fresh() c.Realm=R for k,v in x or {} do c[k]=v end return c end
check("jauge exacte",CUL.Gauge(who(4),who(2)).Kind=="Exact") check("jauge insondable",CUL.Gauge(who(2),who(4)).Kind=="Insondable") check("masque : paraît faible",CUL.Gauge(who(3),who(5,{MaskedRealm=2})).Text:find("faible")~=nil) check("masque percé par +2",CUL.Gauge(who(7),who(5,{MaskedRealm=1})).Masked==true)
check("détection et tortue",CUL.Senses(who(3),nil,who(2)) and not CUL.Senses(who(3),nil,who(2,{StealthActive=true})))
check("sauvegarde folle",(function() local x=CUL.Unpack({Realm=99,Stage=0/0,Xp=-5,Injury="x",Toxicity=1e9,Neigong="Culte",MaskedRealm=9},function() return false end) return x.Realm==7 and x.Stage==1 and x.Xp==0 and x.Injury==0 and x.Toxicity==100 and x.Neigong==nil and x.MaskedRealm==nil end)())
local z,zm=CUL.Zone(CFG.Plains+V.new(-1250,40,1480)) check("Sources de la Grue x2 : "..tostring(z),zm==2) z,zm=CUL.Zone(CFG.Plains+V.new(-2780,300,2480)) check("haut du Qomolangma "..zm,zm==2.2) z,zm=CUL.Zone(CFG.Plains+V.new(-2780,20,2480)) check("en bas, rien",zm==1)
check("vitesse bornée",CFG.LightSpeed(400,400)<=53.1) check("touche nouvelle en conflit déplacée : "..tostring(last.Keys.Jauger),last.Keys.P=="V" and last.Keys.Jauger~="V" and last.Keys.Jauger~=nil)
-- la Porte et le filet
check("la Porte dépose au-dessus du sol",math.abs(CFG.Arrival.Y-CFG.Ground(CFG.Arrival.X,CFG.Arrival.Z)-4)<0.01) groundY=0 r.Position=gateP and V.new(-55,4,0) gateP.Triggered:Fire(PA) run(1) check("Porte franchie",r.Position.X==4000 and r.Position.Y>=13)
r.Position=V.new(4000,-60,560) run(3) check("sous la carte : remonté",r.Position.Y>=13) groundY=0
-- méditer
go(far) check("mortel au départ",last.Cult.Realm==1 and last.Cult.Stage==1) act1("meditate") run(1) check("médite",PA.at.Medite==true) run(20) check("XP avec le talent ("..sent.voie.Xp..")",sent.voie.Xp>26.4 and sent.voie.Xp<31.9) check("rien dans les attributs publics",(function() for k in PA.at do if k:find("Realm") or k:find("Royaume") or k:find("Cult") then return false end end return true end)())
run(30) check("deuxième stade",last.Cult.Stage==2) act1("percee") run(0.5) check("percée refusée avant le Pic",PA.at.Medite and has("remplir le stade du Pic"))
run(200) check("bloqué au Pic",last.Cult.Stage==3 and last.Cult.Realm==1 and sent.voie.Peak==true and sent.voie.Xp==120)
-- percée ratée
sent.epreuve=nil act1("percee") run(0.1) local tr=sent.epreuve check("épreuve lancée",tr and #tr.Beats==5) run(tr.Beats[#tr.Beats]+2) check("ratée : déviation",last.Cult.Injury>=29 and has("Déviation de Qi") and PA.at.Medite==false and last.Cult.Realm==1) check("vie entamée mais debout",h.Health>0 and h.Health<h.MaxHealth)
local hp=h.Health run(3) check("la déviation ronge",h.Health<hp) for k=1,3 do act1("key","L") run(0.15) end
log={} act1("key","L") run(0.15) act1("key","L") run(0.15) act1("key","H") run(1) check("techniques bloquées",has("ton souffle ne répond plus"))
-- 5 secondes
local vi for i,w in FLK.List do if w.Job=="Aubergiste" then vi=i end end
do local e=V.new(300,3,-300) end
run(50) act1("meditate") run(1) check("reprend la méditation",PA.at.Medite) run(70) check("la méditation guérit",sent.voie.Injury==0) run(30)
-- percée réussie
act1("percee") run(0.05) tr=sent.epreuve for _,b in tr.Beats do run(tr.At+b-T) act1("souffle",T) end run(2) check("percée réussie : "..CUL.Rank(last.Cult),last.Cult.Realm==2 and last.Cult.Stage==1 and last.Cult.Neigong=="Commun") check("royaume annoncé au joueur seul",sent.royaume==2) check("Qi maximum monte",PA.pr.QiMax>=120) check("vie monte",h.MaxHealth>=115)
check("neigong jamais appris refusé",not A("neigong","Culte") and not A("neigong",{}) and not A("neigong",nil))
-- interrompue
studio=true A("admin","pic") if not PA.at.Medite then act1("meditate") end run(1) act1("percee") run(1) act1("meditate") run(1) check("bouger ou être touché interrompt",has("interrompue") and last.Cult.Realm==2) run(1) check("déviation admin effacée",A("admin","deviation") and last.Cult.Injury==0)
A("admin","pic") A("admin","epiphanie") act1("meditate") run(1) act1("percee") run(20) check("épiphanie : percée assurée",last.Cult.Realm==3)
-- pilules
if PA.at.Medite then act1("meditate") end A("admin","shops") h.Health=20 for k=1,8 do h.Health=20 ws.OnServerInvoke(PA,"swallow","Sang") run(16) end check("toxicité : "..last.Cult.Toxicity,last.Cult.Toxicity>=85) h.Health=60 local ok,msg=ws.OnServerInvoke(PA,"swallow","Sang") check("pilule rejetée : "..msg,msg:find("empoisonne")~=nil and h.Health<60) run(16) local tox=last.Cult.Toxicity A("swallow","Purge") check("purge",last.Cult.Toxicity<=tox-45)
-- factions
local D=FAC.ById local function reg(id) for _,x in CFG.Relays do if x.Name==D[id].Name then go(V.new(x.X+12,(x.Y or 0)+3,x.Z+4)) end end end
check("un registre par domaine",(function() local n=0 for k in tableaux do if k:find("Registre") then n+=1 end end return n end)()==24) check("un panneau par village",tableaux.FiefSaules and tableaux.FiefPotiers and tableaux.FiefBrume and tableaux.FiefPort and tableaux.FiefTurfan)
go(far) check("trop loin",not A("join","Culte")) check("faux noms",not A("join","zz") and not A("join",{}) and not A("join",nil))
reg("Culte") ok,msg=A("join","Culte") check("rejoint le Culte : "..msg,ok and last.Faction.Id=="Culte" and last.Faction.Rank==1) check("les neuf sectes le savent",PA.at.Rancune:find("Shaolin")~=nil and PA.at.Rancune:find("Wudang")~=nil) check("pas deux factions",not A("join","ForetVerte")) last.Faction.Day=-1 check("solde une fois",A("wage") and not A("wage"))
go(far) run(1500) check("elles n'oublient pas",(tonumber(PA.at.Rancune:match("Shaolin:(%d+)")) or 0)==12)
-- les siens ne l'attaquent pas
local camp for _,c in CFG.Camps do if c.Kind=="Culte" then camp=c break end end groundY=camp.Y or 0 made={} h.MaxHealth=300 h.Health=300 go(V.new(camp.X,(camp.Y or 0)+3,camp.Z)) run(36) local n,l=0,{} for _,m in every do if m.ch.Humanoid.Health>0 and not m.gone and m.Name:find("dèle") and (m.ch.HumanoidRootPart.Position-r.Position).Magnitude<60 then n+=1 table.insert(l,m) end end check("camp du culte présent : "..n,n>=1) for _,m in l do m.ch.HumanoidRootPart.Position=r.Position+V.new(0,0,-4) end local a=h.Health run(8) check("ses frères le laissent en paix",h.Health>=a) if l[1] then local b=l[1].ch.Humanoid.Health act1("key","L") run(1) check("et il ne peut pas les frapper",l[1].ch.Humanoid.Health==b) end
-- mérite, chef
groundY=0 go(far) A("admin","merite") A("admin","merite") check("rang selon mérite et royaume : "..FAC.RankName("Culte",last.Faction.Rank),last.Faction.Rank==4) ok,msg=A("neigong","Culte") check("neigong du Culte : "..msg,ok and last.Cult.Neigong=="Culte") A("admin","merite") A("admin","merite") check("chef : il faut battre le maître",last.Faction.Rank==4)
made={} ok,msg=A("call") check("appelle ses hommes : "..msg,ok) run(1) check("deux hommes",live("de V")==2) check("pas deux fois",not A("call")) run(185) check("ils repartent",live("de V")==0)
local d=D.Culte local ar2=CFG.DomainPoint(d,d.Arena.X,d.Arena.Y,d.Arena.Z) groundY=ar2.Y go(ar2+V.new(0,3,0)) h.MaxHealth=1e6 h.Health=1e6 visit(PA,"Culte") defi.Culte.Triggered:Fire(PA) for k=1,60 do run(1) for _,m in select(2,live()) do m.ch.Humanoid:TakeDamage(1e6) end end check("devient chef du Culte",last.Faction.Rank==5 and has("a renversé"))
-- villages
groundY=0 local fief=FAC.Fief.Saules made={} log={} go(V.new(fief.X+60,3,fief.Z)) run(45) check("un raid commence",sent.raid and has("raid")==true or sent.raid~=nil and sent.raid~=false) check("trois pillards : "..live(),live()>=3) check("les villageois ont peur",(function() for _,s in FLK.Status do if s.Kind=="Peur" then return true end end end)())
local foes=select(2,live()) local g0=PA.at.Or for _,m in foes do for k=1,14 do if m.ch.Humanoid.Health>0 then m.ch.Humanoid.Health=1 go(m.ch.HumanoidRootPart.Position+V.new(0,0,3)) act1("key","L") run(0.7) end end end run(2) check("village sauvé",has("est sauf") and not sent.raid) check("récompense",PA.at.Or>g0)
go(V.new(fief.X+80,3,fief.Z)) run(5) made={} log={} check("raid admin",A("admin","raid")) run(40) check("les gardiens arrivent",live("Gardien")==2) for _,m in select(2,live("Gardien")) do m.ch.Humanoid:TakeDamage(1e6) end run(60) check("sans défense, le village paie",has("a payé le tribut") and live("Percepteur")==0)
go(V.new(fief.X+fief.Board[1],3,fief.Z+fief.Board[2])) ok,msg=A("protect","Saules") check("protéger sans secte refusé : "..msg,not ok) check("faux village",not A("protect","zz") and not A("racket",{}) and not A("tribute",nil))
ok,msg=A("racket","Saules") check("tribut exigé : "..msg,ok and PA.at.Prime>=30 and (PA.at.Rancune or ""):find("Zhongnan")~=nil) check("pas deux fois de suite",not A("racket","Saules"))
run(12) check("les protecteurs viennent",has("Embuscade")) go(far) run(30)
-- quitter
local gr ok,msg=A("quit") check("quitter le Culte : "..msg,ok and last.Faction==nil and last.Cult.Neigong~=nil)
-- sauvegarde
go(far) run(3) local R0,F0=last.Cult.Realm,last.Cult.Neigong reg("CoursDeau") ok,msg=A("join","CoursDeau") check("pirate : "..msg,ok) go(far) run(1) PL.PlayerRemoving:Fire(PA) run(2) check("tout est gardé",DB.Joueur_11.Cultivation.Realm==R0 and DB.Joueur_11.Faction.Id=="CoursDeau") PL.PlayerAdded:Fire(PA) run(3) check("et relu",last.Cult.Realm==R0 and last.Faction.Id=="CoursDeau" and last.Cult.Neigong==((F0==nil or F0=="Commun") and "CoursDeau" or F0))
check("remise à zéro",A("admin","reset") and last.Cult.Realm==1 and last.Faction==nil and h.MaxHealth==100)
'''
open('/tmp/tv.lua','w').write(m)
