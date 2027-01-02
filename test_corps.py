# Constitutions spéciales, résistances, masque d'aura, purge, profils neufs (lancé à côté de test.py)
src=open('/home/user/murim/test_combat.py').read()
i=src.index('-- la table'); src=src[:i]+"'''\n"
ns={};exec(src.replace("open('/tmp/tc.lua','w').write(m)",""),ns);m=ns['m']
import re
S='/home/user/murim/src/'
rd=lambda f:open(S+f).read()
sv,ec=rd('Server.lua'),rd('OmbresEcran.lua');cl=''.join(rd(f) for f in __import__('os').listdir(S) if f=='Client.lua' or f.startswith('Ecran'))
assert 'SetAttribute("Vitesse", nil)' in sv and 'GetAttribute("Vitesse")' not in cl and 'state.Speed' in cl
assert 'function ctx.ACTIONS.Masque()' in ec and 'function ctx.ACTIONS.Intention()' in ec
m+=r'''
local p=cx.profiles[PA] local function near(a,b) return math.abs(a-b)<1e-6 end local function body(id) p.town.Constitution=id cx.applyBody(me,false) cx.sendState(PA) end
local function act1(k,a) run(1) act.OnServerEvent:Fire(PA,k,a) end
-- la table et le tirage
local tier,n,sum={},0,0 for id,d in CFG.Constitutions do n+=1 sum+=d.Chance tier[d.Tier]=(tier[d.Tier] or 0)+d.Chance end
check("11 constitutions + ordinaire, paliers "..tier["mythique"].." / "..tier["légendaire"].." / "..tier["épique"],n==12 and #CFG.ConstitutionOrder==12 and near(sum,100) and near(tier["mythique"],2) and near(tier["légendaire"],6) and near(tier["épique"],15)) check("pas les trois écartées",not CFG.Constitutions.ThunderBody and not CFG.Constitutions.ShadowBody and not CFG.Constitutions.TigerBlood)
local seen={} for i=0,99999 do local id=CFG.DrawBody(i/100000) seen[id]=(seen[id] or 0)+1 end local all=true for id,d in CFG.Constitutions do if math.abs((seen[id] or 0)-d.Chance*1000)>2 then all=false print(id,seen[id]) end end check("tirage conforme",all)
-- vieux profil né sans constitution, profil neuf, valeurs folles
check("né avant : un tirage gardé ("..tostring(p.town.Constitution)..")",CFG.Constitutions[p.town.Constitution]~=nil) check("Vitesse absente à l'arrivée",PA.at.Vitesse==nil)
p.town.Constitution="WindBody" PL.PlayerRemoving:Fire(PA) run(3) check("sauvée",DB.Joueur_11.Town.Constitution=="WindBody") PL.PlayerAdded:Fire(PA) run(3) p=cx.profiles[PA] check("relue",p.town.Constitution=="WindBody")
for _,bad in {"Zzz",5,{},true} do PL.PlayerRemoving:Fire(PA) run(3) DB.Joueur_11.Town.Constitution=bad PL.PlayerAdded:Fire(PA) run(3) p=cx.profiles[PA] if not (p.loaded and CFG.Constitutions[p.town.Constitution]) then check("valeur folle "..tostring(bad),false) end end
PL.PlayerRemoving:Fire(PA) run(3) DB.Joueur_11=nil PL.PlayerAdded:Fire(PA) run(3) p=cx.profiles[PA] check("profil neuf : aucun corps, purge à 0, pas de plantage",p.loaded and p.town.Constitution==nil and p.town.Pills.Purge==0 and COMM.getResist({player=PA},"Poison")==1)
for _,e in cx.ents do if e.player==PA then me=e end end studio=true
check("naissance",A("admin","naitreMarchand") and CFG.Constitutions[p.town.Constitution]~=nil) run(80) check("remise à zéro",A("admin","reset") and p.town.Constitution==nil)
A("admin","naitreMarchand") run(80) p.birth.Talent="Ordinaire" p.town.Constitution="Ordinaire" for i=1,12 do local ok,msg=A("admin","corps") if i==1 then print(msg) check("admin : corps suivant",ok and p.town.Constitution=="Celeste") end end check("le tour complet",p.town.Constitution=="Ordinaire") me.invuln=0
-- résistances
local R=function(id,k) p.town.Constitution=id return COMM.getResist(me,k) end
check("immunités",R("NineYin","Gel")==0 and R("NineYang","Brulure")==0 and R("MyriadPoison","Poison")==0) check("faiblesses",near(R("NineYin","Brulure"),1.2) and near(R("NineYang","Gel"),1.2)) check("Céleste et Diamant",near(R("Celeste","Poison"),.5) and near(R("Celeste","Brulure"),.5) and near(R("DiamondBody","Slow"),.3) and R("Ordinaire","Slow")==1)
p.cultivation.Realm=7 check("se cumule avec le corps du royaume 7",near(R("DiamondBody","Slow"),.15)) p.cultivation.Realm=1
h.MaxHealth=100 local foe0={player=nil} local function dot(id,k,d,t) p.town.Constitution=id h.Health=100 me.dotAt=0 COMM.dot(me,k,d,t,.5,k,foe0) run(4) return 100-h.Health end
check("brûlure 3x2 : "..dot("Ordinaire","Brulure",3,2)..", "..dot("NineYin","Brulure",3,2)..", "..dot("Celeste","Brulure",3,2)..", "..dot("NineYang","Brulure",3,2),dot("Ordinaire","Brulure",3,2)==6 and dot("NineYin","Brulure",3,2)==7 and dot("Celeste","Brulure",3,2)==3 and dot("NineYang","Brulure",3,2)==0)
check("un point par coup : résiste aussi",dot("Ordinaire","Brulure",1,3)==3 and dot("Celeste","Brulure",1,3)==2 and dot("NineYin","Brulure",1,3)==4)
local function slow(id,el) p.town.Constitution=id me.slowed=0 cx.slow(me,2,el) return math.max(0,me.slowed-T) end check("gel et lenteur",near(slow("NineYin","Gel"),0) and near(slow("NineYin"),2) and near(slow("NineYang","Gel"),2.4) and near(slow("DiamondBody"),.6)) me.slowed=0
-- poison infligé
local function foe() local _,m,hu,ro=pcall(cx.buildHuman,"X",nil,nil,1000,16,cf(V.new(3900,26.75,905))) ro.Position=V.new(3900,26.75,905) ro.CFrame=cf(ro.Position,V.new(0,0,-1)) hu.MaxHealth=1000 hu.Health=1000 m.Parent=1 local e=cx.newEnt(m,hu,ro,nil) e.hitBy={} return e end local b=foe()
local function give(id,k) p.town.Constitution=id b.hum.Health=1000 b.dotAt=0 COMM.dot(b,k,2,3,.5,k,me) run(4) return 1000-b.hum.Health end check("poison infligé",give("Ordinaire","Poison")==6 and give("MyriadPoison","Poison")==9 and give("MyriadPoison","Brulure")==6)
-- coups donnés et reçus
go(V.new(3900,26.75,900)) h.MaxHealth=1000 local function hit(id,o,life) p.town.Constitution=id h.Health=life or 1000 b.hum.Health=1000 b.invuln=0 b.blocking=false b.reduce=0 cx.strike(me,b,100,o) return 1000-b.hum.Health end p.weapon="Epee"
check("épée "..hit("Ordinaire",{}).." / "..hit("SwordBody",{}),hit("Ordinaire",{})==100 and hit("SwordBody",{})==110) p.weapon="Poing" check("poing : rien de plus",hit("SwordBody",{})==100) check("Yang : techniques",hit("NineYang",{Tech=true})==105 and hit("NineYang",{})==100) check("Asura blessé",hit("AsuraBody",{},1000)==100 and hit("AsuraBody",{},300)==120) hit("AsuraBody",{},300) check("Asura boit la vie : "..h.Health,h.Health>303 and h.Health<306)
local function took(id,o) p.town.Constitution=id h.Health=1000 me.invuln=0 me.reduce=0 me.blocking=false cx.strike(b,me,100,o) return 1000-h.Health end check("coups reçus",took("Ordinaire",{})==100 and took("DiamondBody",{})==85 and took("IronBody",{})==94 and took("DiamondBody",{Tech=true})==100)
-- maximums, cultivation, purge
run(8) body("Ordinaire") local h0,q0=h.MaxHealth,PA.pr.QiMax body("IronBody") check("Fer : +25 vie",h.MaxHealth==h0+25) body("OpenMeridians") check("Méridiens : +30 Qi",PA.pr.QiMax==q0+30)
p.cultivation.SwordMastery=1 body("Ordinaire") local s0=p.cultivation.SwordMastery body("SwordBody") check("épée : un niveau d'avance",s0==1 and p.cultivation.SwordMastery==2) p.cultivation.SwordMastery=1
local function medit(id) p.town.Constitution=id p.cultivation.Xp=0 p.cultivation.Toxicity=90 cx.setQi(me,0) act1("meditate") local x0,t0=p.cultivation.Xp,p.cultivation.Toxicity run(5) local x,t,q=p.cultivation.Xp-x0,t0-p.cultivation.Toxicity,me.qi act1("meditate") return x,t,q end
run(6) go(V.new(3900,26.75,900)) local x1,t1=medit("Ordinaire") local x2=medit("Celeste") local x3,t3=medit("PureLotus") print(x1,x2,x3,t1,t3) check("cultivation x1.5 et x1.15",math.abs(x2/x1-1.5)<.03 and math.abs(x3/x1-1.15)<.03) check("purge x3",math.abs(t3/t1-3)<.06) p.cultivation.Toxicity=0
local function rest(id) p.town.Constitution=id cx.setQi(me,0) me.fought=T-60 h.MaxHealth=1000 h.Health=100 local q=me.qi run(4) return me.qi-q,h.Health-100 end local a1,l1=rest("Ordinaire") local a2,l2=rest("NineYang") local a3=rest("OpenMeridians") print(a1,a2,a3,l1,l2) check("Qi plus vite",math.abs(a2/a1-1.25)<.05 and math.abs(a3/a1-1.3)<.05) check("Yang : la vie revient",l1==0 and l2>=3)
-- déviation : la même percée ratée, moins grave
local function broke(id) p.town.Constitution=id p.cultivation.Injury=0 p.qiSeal=nil A("admin","pic") if not PA.Character.at.Medite then act1("meditate") end run(1) act1("percee") run(1) act1("meditate") run(1) local i=p.cultivation.Injury p.cultivation.Injury=0 return i end local i1,i2=broke("Ordinaire"),broke("PureLotus") print(i1,i2) check("déviation moins grave",i1>25 and i2/i1>.55 and i2/i1<.65)
-- masque d'aura : aucun attribut ne change, la vitesse part en privé
p.qiSeal=nil body("Ordinaire") p.cultivation.Realm=5 local stg=p.cultivation.Stage p.cultivation.Stage=1 cx.applyBody(me,false) cx.sendState(PA) p.cultivation.Stage=stg check("vitesse en privé",near(last.Speed,1.26) and near(last.Rush,1.12) and near(last.Jump,1.5) and PA.at.Vitesse==nil) check("WalkSpeed du serveur neutre",h.WalkSpeed==16 or h.WalkSpeed==nil)
act1("masquer","suivant") check("premier appui : un royaume plus bas",p.cultivation.MaskedRealm==4) cx.applyBody(me,false) check("masqué : toujours aucun attribut Vitesse",PA.at.Vitesse==nil and PA.Character.at.Vitesse==nil) for i=1,3 do act1("masquer","suivant") end check("jusqu'au premier",p.cultivation.MaskedRealm==1 and CUL.AuraPower(p.cultivation)==1) act1("masquer","suivant") check("puis la vraie force",p.cultivation.MaskedRealm==nil)
for _,bad in {"zz",{},0/0,-3,1e9} do act1("masquer",bad) end check("valeurs folles",p.cultivation.MaskedRealm==nil) p.cultivation.Realm=1 act1("masquer","suivant") check("un mortel n'a rien à masquer",p.cultivation.MaskedRealm==nil)
act1("intention") check("intention : royaume 3 au moins",not p.cultivation.KillingIntent) p.cultivation.Realm=3 cx.setQi(me,60) act1("intention") check("intention active",p.cultivation.KillingIntent) act1("intention") check("intention coupée",not p.cultivation.KillingIntent)
-- touches
local used,twice={},false for _,id in CFG.KeyOrder do local k=CFG.KeyActions[id][2] if used[k] or table.find(CFG.KeyTaken,k) then twice=true end used[k]=true end check("touches J et I, libres",not twice and CFG.KeyActions.Masque[2]=="J" and CFG.KeyActions.Intention[2]=="I")
-- vie et Qi sous le masque : rien de public ne dit le vrai royaume
run(8) if p.cultivation.KillingIntent then act1("intention") end p.art=nil body("Ordinaire") local c=p.cultivation local function realm(r,s) c.Realm=r c.Stage=s c.Xp=0 c.Neigong="Commun" c.Meridians={} c.MaskedRealm=nil CUL.Open(c) cx.applyBody(me,true) cx.sendState(PA) end
check("Qi : aucun attribut public",PA.at.Qi==nil and PA.at.QiMax==nil and PA.pr.QiMax>0)
realm(2,1) local low=h.MaxHealth realm(6,1) local high=h.MaxHealth h.Health=high/2 local q6=PA.pr.QiMax for i=1,4 do act1("masquer","suivant") end check("masqué au 2 : vie montrée "..h.MaxHealth.." au lieu de "..high,c.MaskedRealm==2 and h.MaxHealth==low and high>low+30) check("même part de vie",math.abs(h.Health/h.MaxHealth-.5)<.03) check("le vrai Qi reste, en privé",PA.pr.QiMax==q6) check("sa vraie vie, en privé",math.abs(h.MaxHealth/last.Veil-high)<.01)
local function share(v) h.Health=h.MaxHealth me.invuln=0 me.reduce=0 me.blocking=false cx.strike(b,me,v,{}) return (h.MaxHealth-h.Health)/h.MaxHealth end local s1=share(60) h.Health=h.MaxHealth me.dotAt=0 COMM.dot(me,"Poison",4,5,.3,"Poison",b) run(3) local d1=1-h.Health/h.MaxHealth for i=1,2 do act1("masquer","suivant") end check("démasqué : vie d'origine",c.MaskedRealm==nil and h.MaxHealth==high and last.Veil==1) local s2=share(60) h.Health=h.MaxHealth me.dotAt=0 COMM.dot(me,"Poison",4,5,.3,"Poison",b) run(3) local d2=1-h.Health/h.MaxHealth print(s1,s2,d1,d2) check("on encaisse pareil",math.abs(s1-s2)<.012 and math.abs(d1-d2)<.012)
h.Health=100 for i=1,40 do act1("masquer","suivant") end check("basculer ne soigne pas : "..h.Health,h.Health<=112) c.MaskedRealm=3 cx.applyBody(me,false) A("admin","pic") c.MaskedRealm=nil realm(1,1)
'''
open('/tmp/tb.lua','w').write(m)
