# Quêtes (Lot G) : fil de l'histoire, contrats, épreuves d'entrée, réglage de qualité, et l'aller-retour complet d'une sauvegarde
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')].replace('local site = { offers = {} }','local site = { offers = {} } SITE=site',1)
m+=r'''
people=true local soil=12 local rc=WS.Raycast WS.Raycast=function(s,f,d,...) if d.X==0 and d.Z==0 and d.Y<0 then return {Position=V.new(f.X,soil,f.Z),Instance=obj("Part"),Normal=V.new(0,1,0)} end return rc(s,f,d,...) end
local function join(name,id,data) local P=obj("Player",{Name=name,UserId=id,DisplayName=name}) P.Character=rig(name,V.new(-900,3,900)) P.RequestStreamAroundAsync=function() end if data then DB["Joueur_"..id]=data end return P end
local function born(x) local d={Version=1,Seal=false,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=500}} for k,v in x or {} do d[k]=v end return d end
local A=join("Neuf",31,born({Quetes={}})) local B=join("Ancien",32,born({Rep=200,Cultivation={Realm=4,Stage=1,Xp=0},Faction={Id="Shaolin",Merit=0,Rank=1,Day=0},Mazes=nil})) local C=join("Milieu",33,born({Rep=10}))
local D=join("Fou",34,born({Quetes={Fil=1e9,N=0/0,Faits=-4,Passe={Shaolin="oui",zz=true,Tang=true},Entree={Id="Peng",Step=99,N="x"},Suivi={}},Discret={Qualite="Ultra"},Mission={Id=2,N=1,Until=1e18}}))
local ALL={A,B,C,D} PL.GetPlayers=function() return ALL end P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local priv={} local f0=fx.FireClient fx.FireClient=function(s,P,k,d,...) table.insert(priv,{P,k,d}) return f0(s,P,k,d,...) end
local function got(P,k) for i=#priv,1,-1 do if priv[i][1]==P and priv[i][2]==k then return priv[i][3] end end end
for _,p in ALL do PL.PlayerAdded:Fire(p) end run(3) local cx=COMM.ctx local pr=cx.profiles
local function me(P) return pr[P].ent end local function go(P,x,z,y) local r=P.Character.ch.HumanoidRootPart r.Position=V.new(x,y or 15,z) r.CFrame=cf(r.Position,V.new(0,0,-1)) end
local function to(P,ref) local x,z=CFG.QuestAt(ref,4000,900) go(P,x,z) end local function W(P,k,a) run(1) return ws.OnServerInvoke(P,k,a) end local function q(P) return pr[P].quests end
-- données : chaque but existe, chaque lieu de méditation est à portée du repère
local lost={} local function has(ref) if ref and not CFG.QuestAt(ref,4000,900) then table.insert(lost,ref) end end
for _,s in CFG.Story do has(s.At) end for _,s in CFG.Missions do has(s.At) end local houses=0 for _,l in CFG.Entries do houses+=1 for _,s in l do has(s.At) end end
check("tous les buts existent "..table.concat(lost,","),#lost==0) check("24 épreuves, une par secte",houses==24)
for _,s in CFG.Missions do if s.Sit then local x,z=CFG.QuestAt(s.At) local best=1e9 for _,h in CFG.Havens do best=math.min(best,math.sqrt((h.At.X-x)^2+(h.At.Z-z)^2)) end check(s.Id.." : on peut s'y asseoir "..math.floor(best),best<s.R) end end
local n=0 for _,k in CFG.MissionKinds do n+=#k[2] end check("chaque contrat a sa famille",n==#CFG.Missions)
for _,s in CFG.Story do assert(s.Name and s.Text and (s.Do~="Etat" or s.Need) and (s.Do~="Aller" or s.At and s.R),s.Name) end
-- parties d'avant
check("ancien : le vécu est passé, sans paie "..q(B).Fil,q(B).Fil>=5 and B.at.Or==500 and pr[B].rep==200) check("milieu : il reprend au début",q(C).Fil==1)
check("sauvegarde folle",q(D).Fil==#CFG.Story+1 and q(D).Faits==0 and q(D).Passe.Tang and not q(D).Passe.Shaolin and not q(D).Passe.zz and q(D).Entree.Step<=2 and q(D).Suivi=="Fil" and pr[D].discret.Qualite==nil)
-- fil
check("lettre",q(A).Fil==1) go(A,4000,200) run(2) check("Luoyang : étape payée",q(A).Fil==2 and A.at.Or==510 and got(A,"quete").Gold==10) run(3) check("une seule fois",A.at.Or==510)
to(A,"Alliance") run(2) check("Alliance",q(A).Fil==3 and A.at.Or==525)
SITE.mission(A,"Culte") check("mauvaise cible",q(A).N==0) for i=1,3 do SITE.mission(A,"Bandit") end check("trois bandits",q(A).Fil==4)
-- contrats
local ix={} for i,x in CFG.Missions do ix[x.Id]=i end check("numéros gardés",ix.Bandit==1 and ix.Defi==7) go(A,CFG.Siege.X,CFG.Siege.Z,CFG.Siege.Y)
local ok,t=W(A,"mission",ix.Purge) check("réservé : "..t,not ok) ok,t=W(A,"mission",ix.Express) check("pris : "..tostring(t),ok and pr[A].mission.Until~=nil and q(A).Suivi=="Contrat") for _,bad in {99,-1,1.5,"x",{}} do assert(not W(A,"mission",bad)) end
local x,z=CFG.QuestAt("#Shaolin") go(A,x,z) run(2) check("pli livré, le temps s'arrête",pr[A].mission.N==1 and pr[A].mission.Until==nil) go(A,CFG.Siege.X,CFG.Siege.Z,CFG.Siege.Y) local g=A.at.Or ok,t=W(A,"mission","rendre") run(2) check("payé, premier contrat compté",ok and q(A).Faits==1 and q(A).Fil==5 and A.at.Or==g+110+40)
ok=W(A,"mission",ix.Express) pr[A].mission.Until=os.time()-1 run(2) check("en retard : perdu",pr[A].mission==nil)
go(A,CFG.Siege.X,CFG.Siege.Z,CFG.Siege.Y) ok=W(A,"mission",ix.Cascade) to(A,"@Cascade du Dragon d'argent") run(5) check("debout : rien",pr[A].mission.N==0) for i=1,33 do me(A).meditating=true run(1) end check("30 s assis "..pr[A].mission.N,pr[A].mission.N==30)
go(A,CFG.Siege.X,CFG.Siege.Z,CFG.Siege.Y) me(A).meditating=false check("rendu",W(A,"mission","rendre"))
pr[A].cultivation.Realm=2 run(2) check("royaume vu",q(A).Fil==6) to(A,"@Cascade du Dragon d'argent") for i=1,23 do me(A).meditating=true run(1) end me(A).meditating=false check("médité à la cascade",q(A).Fil==7)
pr[A].hermits.Balayeur={N=1,At=1} run(2) check("leçon",q(A).Fil==8)
-- épreuve d'entrée
local reg=function(P,id) local x,z=CFG.QuestAt("#"..id) go(P,x+12,z+4) local y for _,r in CFG.Relays do if r.X==x and r.Z==z then y=r.Y end end if y then go(P,x+12,z+4,y+3) end end
reg(A,"MontHua") ok,t=W(A,"join","MontHua") check("d'abord l'épreuve : "..t,not ok and q(A).Entree.Id=="MontHua" and q(A).Suivi=="Entree" and pr[A].faction==nil) ok=W(A,"join","MontHua") check("insister ne sert à rien",not ok and q(A).Entree.Step==1)
for i=1,4 do SITE.mission(A,"Bandit") end check("étape 2",q(A).Entree.Step==2) for i=1,22 do me(A).meditating=true run(1) end me(A).meditating=false check("tenue",q(A).Entree.Step==3) ok,t=W(A,"join","MontHua") check("admis : "..t,ok and pr[A].faction.Id=="MontHua" and q(A).Passe.MontHua and q(A).Entree==nil) run(2) check("le fil suit",q(A).Fil==9)
C.at.Or=5 pr[C].res.Or=5 pr[C].rep=50 reg(C,"Mendiants") W(C,"join","Mendiants") ok,t=W(C,"join","Mendiants") check("sans or : "..t,not ok and q(C).Entree.Step==1) cx.addRes(C,"Or",100) ok,t=W(C,"join","Mendiants") check("don pris",not ok and q(C).Entree.Step==2 and C.at.Or==90)
ok,t=W(C,"quete","laisser") check("abandon : "..t,ok and q(C).Entree==nil) pr[C].arts.Mendiants=true ok=W(C,"join","Mendiants") check("maître battu : pas d'épreuve",ok) check("les anciens restent membres",pr[B].faction.Id=="Shaolin")
for _,bad in {5,{},"zz",false} do assert(not W(C,"quete",bad)) end W(C,"quete","Contrat") check("suivi choisi",q(C).Suivi=="Contrat") W(C,"quete","Contrat") check("repère caché",q(C).Suivi=="Rien" and CFG.QuestTracked({Quests=q(C)})==nil)
-- qualité
act.OnServerEvent:Fire(C,"qualite","Legere") run(1) check("qualité gardée",pr[C].discret.Qualite=="Legere") for _,bad in {5,{},"Ultra"} do act.OnServerEvent:Fire(C,"qualite",bad) end run(1) check("valeurs folles ignorées",pr[C].discret.Qualite=="Legere")
-- toutes les étapes ont un affichage, un but valable
for i=1,#CFG.Story+1 do local s={Quests={Fil=i,N=0,Suivi="Fil"}} CFG.QuestList(s) end for i in CFG.Missions do for _,N in {0,99} do local l=CFG.QuestList({Quests={Fil=99,N=0,Suivi="Contrat"},Mission={Id=i,N=N}}) assert(#l==1 and l[1].Text) end end for id,l in CFG.Entries do for s=1,#l+1 do local k=CFG.QuestList({Quests={Fil=99,N=0,Suivi="Entree",Entree={Id=id,Step=s,N=0}}}) assert(#k==1 and k[1].Name and k[1].At or l[s] and l[s].Do=="Battre",id) end end check("affichage de chaque quête",true)
-- aller-retour complet : on part, on revient
local p=pr[A] go(A,4321,777) p.cultivation.Realm,p.cultivation.Stage=4,2 p.cultivation.Meridians={Poumon=true,["Gros intestin"]=true} p.cultivation.Torn={Poumon=120} p.faction.Rank=5 p.faction.Merit=5000 p.cultivation.Realm=6 p.line.Heirs={{Id=99,Name="Bo",Rank="Elite",House="MontHua"}} p.wanted=75 p.mission={Id=ix.Potiers,N=0} q(A).N=2 p.dirty=true run(2)
local function flat(t,k,o) o=o or {} for a,b in t do local n=(k or "")..tostring(a) if type(b)=="table" then flat(b,n..".",o) else o[n]=b end end return o end
PL.PlayerRemoving:Fire(A) run(3) local d=DB.Joueur_31 check("écrit : lieu, prime, quêtes",d.At~=nil and d.Wanted==75 and d.Quetes.Fil>=9 and d.Mission.Id==ix.Potiers and d.Lock==nil)
local function json(t,w) local num,str=false,false for k,v in t do if type(k)=="number" then num=true else str=true end local y=type(v) assert(y=="table" or y=="number" and v==v and math.abs(v)<1e300 or y=="string" or y=="boolean",w..tostring(k).." "..y) if y=="table" then assert(getmetatable(v)==nil,w..k) json(v,w..k..".") end end assert(not (num and str),"clés mêlées "..w) end json(d,"") check("rien que du JSON",true)
local before=flat({At=d.At,C=d.Cultivation,L=d.Line,W=d.Wanted,Q=d.Quetes,M=d.Mission,F=d.Faction,Di=d.Discret}) PL.PlayerAdded:Fire(A) run(3) check("revenu : secte, quête",pr[A].faction.Id=="MontHua" and q(A).Passe.MontHua==true and pr[A].wanted==75) check("méridiens",pr[A].cultivation.Meridians.Poumon==true and pr[A].cultivation.Meridians["Gros intestin"]==true and pr[A].cultivation.Torn.Poumon~=nil)
check("dernière position "..tostring(d.At and (d.At.X or d.At[1])),pr[A].last~=nil) PL.PlayerRemoving:Fire(A) run(3) d=DB.Joueur_31 local after=flat({At=d.At,C=d.Cultivation,L=d.Line,W=d.Wanted,Q=d.Quetes,M=d.Mission,F=d.Faction,Di=d.Discret}) local diff={} for k,v in before do if after[k]~=v and not (type(v)=="number" and type(after[k])=="number" and math.abs(v-after[k])<4) then table.insert(diff,k.."="..tostring(v).."/"..tostring(after[k])) end end check("deux allers-retours, rien de perdu "..table.concat(diff," "),#diff==0)
print("ok   fin")
'''
open('/tmp/tg.lua','w').write(m)
