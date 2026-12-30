# Lot F : formations, maîtres cachés, méridiens, tribulation, pilules pures, manuscrits (serveur)
rd=lambda f:open('/home/user/murim/src/'+f).read()
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true local F=CFG.Fog
local function join(name,id,extra) local P=obj("Player",{Name=name,UserId=id,DisplayName=name}) P.Character=rig(name,V.new(0,3,0)) P.RequestStreamAroundAsync=function() end local d={Version=1,Rep=100,Seal=true,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=5000},Cultivation={Realm=4,Stage=1,Xp=0}} for k,v in extra or {} do d[k]=v end DB["Joueur_"..id]=d return P end
local soil=12 local rc=WS.Raycast WS.Raycast=function(s,f,d,...) if d.X==0 and d.Z==0 and d.Y<0 then return {Position=V.new(f.X,soil,f.Z),Instance=obj("Part"),Normal=V.new(0,1,0)} end return rc(s,f,d,...) end WS.GetPartBoundsInBox=function() return {} end OverlapParams={new=function() return {} end} CFG.Ground=function() return soil end
local old={} for i=1,#CFG.Relays do old[i]=i==3 end
local L=nil for i=1,5 do end
local PS={} for i,n in {"Alma","Bo","Cy","Di","Ed"} do PS[i]=join(n,10+i,i==2 and {Seen=old} or i==3 and {Fog="zz",Discret=7} or i==4 and {Fog=string.rep("\200",F.Chars),Discret={Tenue="x",Embleme=true}} or nil) end PL.GetPlayers=function() return PS end
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local priv={} local f0=fx.FireClient fx.FireClient=function(s,P,k,d,...) table.insert(priv,{P,k,d}) if k=="pop" or k=="tribulation" or k=="foudre" then return end return f0(s,P,k,d,...) end local pub={} local a0=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) table.insert(pub,{k,d}) return a0(s,k,d,...) end
local function got(P,k) for i=#priv,1,-1 do if priv[i][1]==P and priv[i][2]==k then return priv[i][3] end end end
for _,p in PS do PL.PlayerAdded:Fire(p) end run(3) local cx=COMM.ctx local pr=cx.profiles local A,B,Cy,D,Ed=table.unpack(PS)
local function me(P) return pr[P].ent end local function go(P,x,z,y) local r=P.Character.ch.HumanoidRootPart r.Position=V.new(x,y or 15,z) r.CFrame=cf(r.Position,V.new(0,0,-1)) end local function W(P,k,a) run(1) return ws.OnServerInvoke(P,k,a) end local function send(P,...) run(.3) act.OnServerEvent:Fire(P,...) end
local function count(t) local n=0 for _ in t do n+=1 end return n end

local FO,ME,LV=cx.formations,cx.maitres,CFG.Scroll local CT=CUL
local function dom(id) for _,d in CFG.Domains do if d.Id==id then return CFG.DomainFrame(d),d end end end
local function put(P,v,face) local r=P.Character.ch.HumanoidRootPart r.Position=v r.CFrame=cf(v,face or V.new(0,0,-1)) end
local function said(P) return tostring(got(P,"tell")) end
-- 1. le lac
local Z,zd=dom("Zhuge") local function at(x,y,z) return (Z*CFrame.new(x,y,z)).Position end
local e=me(A) e.qi=100 put(A,at(120,3,0)) run(1.2) check("dans l'eau : ralenti, le Qi fuit "..e.qi.." "..tostring(e.lost).." "..table.concat({tostring(me(A).root.Position.Y),tostring(e.climbing),tostring(e.air)},"/"),e.qi<97 and (e.lost or 0)>=1) check("prévenu : "..said(A),string.find(said(A),"brume")~=nil)
run(6) check("renvoyé à l'entrée",(me(A).root.Position-at(0,4,-272)).Magnitude<3) check("il ne sait toujours pas lire les portes",not pr[A].mazes.Zhuge)
put(A,at(0,6,-150)) e.lost=nil run(3) check("sur le pont : rien",(me(A).root.Position-at(0,6,-150)).Magnitude<1 and not pr[A].mazes.Zhuge)
put(A,at(0,6,46)) run(1.5) check("île centrale atteinte : portes apprises",pr[A].mazes.Zhuge==true) put(A,at(120,3,0)) run(7) check("l'eau ne le perd plus",(me(A).root.Position-at(120,3,0)).Magnitude<1)
pr[B].faction={Id="Zhuge",Rank=1,Merit=0} check("un membre passe",FO.safe(B,pr[B],"Zhuge")) pr[B].faction=nil check("un inconnu non",not FO.safe(B,pr[B],"Zhuge"))
check("rien ailleurs",(function() put(B,V.new(3900,33,900)) run(2) return me(B).lost==nil end)())
-- 2. le cercle
send(A,"formation") check("seul : non",string.find(said(A),"escouade")~=nil)
put(A,V.new(3900,33,900)) put(B,V.new(3905,33,900)) put(Cy,V.new(3900,33,906)) W(A,"escouade",{K="inviter",V=B.UserId}) W(B,"escouade",{K="repondre",V=true}) check("escouade faite",pr[A].band~=nil and pr[A].band==pr[B].band)
send(B,"formation") check("le meneur seul décide : "..said(B),pr[A].band.circle==nil)
me(A).qi=60 send(A,"formation") check("cercle à deux : -8 %",FO.guard(me(A))==0.92 and FO.guard(me(B))==0.92 and FO.guard(me(Cy))==1) local q=me(A).qi run(4) check("il coûte du Qi "..q.." "..me(A).qi,me(A).qi<q)
put(B,V.new(3980,33,900)) run(2.2) check("trop loin : rompu",pr[A].band.circle==nil and FO.guard(me(A))==1) put(B,V.new(3905,33,900))
send(A,"formation") check("pas tout de suite",pr[A].band.circle==nil) run(9) me(A).qi=60 send(A,"formation") check("reformé",pr[A].band.circle~=nil) me(A).qi=1 run(2) check("plus de Qi : rompu",pr[A].band.circle==nil)
run(9) me(A).qi=60 send(A,"formation") check("encore",pr[A].band.circle~=nil) W(B,"escouade",{K="quitter"}) run(1.2) check("départ : rompu",FO.guard(me(A))==1 and FO.guard(me(B))==1)
-- 3. maîtres cachés
local herm={} for i,w in cx.Folk.List do if w.Hermit then herm[w.Hermit]={I=i,W=w,At=w.Plan.Fixed.Position+V.new(0,3,0)} end end check("quatre maîtres cachés",count(herm)==4)
for id,h in herm do check(id.." : hors maison, occupé, a des mots",h.W.House==nil and h.W.Plan.Kind~=nil and cx.Folk.Where(h.W,0)~=nil) end
local H={} for _,h in CFG.Hermits do H[h.Id]=h end
local function near(P,id) put(P,herm[id].At+V.new(0,0,-4)) me(P).fought=nil me(P).light=nil me(P).air=nil pr[P].weapon="Poing" pr[P].cultivation.KillingIntent=false end
local function bows(P,id,n) for i=1,n or 3 do ME.bow(P,H[id]) run(2.8) end end
local function lesson(P,id) for i=1,3 do ME.bow(P,H[id]) if i<3 then run(2.8) end end local l=pr[P].lesson if not l then return false end for _,b in CFG.HermitRule.Beats do while T<l.At+b do run(.1) end ME.beat(P,pr[P],T) end run(1.5) return true end
near(A,"Balayeur") pr[A].weapon="Epee" me(A).sheathed=false ME.bow(A,H.Balayeur) check("lame nue : "..said(A),pr[A].bows.Balayeur==nil) pr[A].weapon="Poing" me(A).fought=T ME.bow(A,H.Balayeur) check("odeur du combat",pr[A].bows.Balayeur==nil)
near(A,"Balayeur") pr[A].grudge.Shaolin=2 ME.bow(A,H.Balayeur) check("dette envers la maison",pr[A].bows.Balayeur==nil) pr[A].grudge.Shaolin=nil
ME.bow(A,H.Balayeur) ME.bow(A,H.Balayeur) check("deux saluts trop vite n'en font qu'un",pr[A].bows.Balayeur.N==1) run(100) ME.bow(A,H.Balayeur) check("salut oublié",pr[A].bows.Balayeur.N==1) pr[A].bows={}
local xp=pr[A].body.Xp+pr[A].body.Level*1e4 check("leçon du balayeur",lesson(A,"Balayeur") and pr[A].hermits.Balayeur and pr[A].hermits.Balayeur.N==1) check("le corps a appris",pr[A].body.Xp+pr[A].body.Level*1e4>xp) near(A,"Balayeur") bows(A,"Balayeur") check("une par jour : "..said(A),pr[A].lesson==nil and pr[A].hermits.Balayeur.N==1)
near(A,"Gardien") local per=pr[A].cultivation.Perception lesson(A,"Gardien") check("Perception +1",pr[A].cultivation.Perception==math.min(10,per+1))
near(A,"Ermite") pr[A].cultivation.Stage=1 local x0=pr[A].cultivation.Xp lesson(A,"Ermite") check("le souffle avance",pr[A].cultivation.Xp~=x0 or pr[A].cultivation.Stage>1)
near(B,"Joueur") bows(B,"Joueur") check("essai raté sans rien faire",(function() run(9) return pr[B].lesson==nil and pr[B].hermits.Joueur==nil end)()) near(B,"Joueur") lesson(B,"Joueur") check("Vieux Seo apprend les huit portes",pr[B].mazes.Zhuge==true)
near(Cy,"Ermite") bows(Cy,"Ermite") put(Cy,V.new(3900,33,900)) run(1) check("s'éloigner arrête tout",pr[Cy].lesson==nil and pr[Cy].hermits.Ermite==nil)
near(Cy,"Balayeur") local hh=herm.Balayeur local want=pr[Cy].wanted cx.law.hurt(Cy,pr[Cy],hh.I,CFrame.new(hh.At.X,hh.At.Y-3,hh.At.Z),20) check("frappé : "..said(Cy),(pr[Cy].sulk.Balayeur or 0)>T and pr[Cy].wanted==want) me(Cy).fought=nil ME.bow(Cy,H.Balayeur) check("il boude",pr[Cy].bows.Balayeur==nil)
put(D,herm.Ermite.At+V.new(0,0,4)) check("jaugé : rien",ME.gauge(me(D))~=nil) put(D,V.new(3900,33,900)) check("loin : pas de réponse",ME.gauge(me(D))==nil)
-- 4. méridiens
local c=pr[A].cultivation c.Realm,c.Stage,c.Xp,c.Toxicity,c.Meridians,c.Torn=3,3,0,0,{},{} local n=CT.Allowed(c) check("à portée : "..n,n>=6 and CT.Blocked(c)==n and CT.Opened(c)==0)
put(A,V.new(3900,33,900)) me(A).fought=nil me(A).qi=100 me(A).meditating=false local ok,t=W(A,"meridien","Qi") check("debout : "..t,not ok) for _,bad in {5,"x",{},false} do assert(not W(A,"meridien",bad)) end
me(A).meditating=true local q0=CT.QiBonus(c) me(A).qi=100 ok,t=W(A,"meridien","Qi") check("ouvert : "..t.." "..me(A).qi.." "..q0.." "..CT.QiBonus(c),ok and CT.Opened(c)==1 and me(A).qi<=95 and CT.QiBonus(c)==q0+2) me(A).qi=5 run(2) me(A).qi=5 me(A).meditating=true ok,t=W(A,"meridien","Qi") check("pas assez : "..t,not ok)
pr[A].town.Pills.Qi=2 pr[A].town.Pure.Qi=1 me(A).meditating=true ok,t=W(A,"meridien","Pilule") check("à la pilule",ok and pr[A].town.Pills.Qi==1 and c.Toxicity>0 and CT.Opened(c)==2)
c.Xp=CT.Need(c) me(A).meditating=true send(A,"percee") check("percée refusée : "..said(A),pr[A].trial==nil and string.find(said(A),"bloqués")~=nil)
CT.Open(c) check("tout ouvert",CT.Blocked(c)==0 and CT.Opened(c)==12)
local full=CT.QiBonus(c) cx.meridiens=nil me(A).fought=T for i=1,3 do cx.ail(me(A),"Poison",3) end check("trois poisons : un méridien abîmé",CT.TornCount(c)==1 and CT.QiBonus(c)<full) me(A).meditating=true send(A,"percee") check("abîmé : pas de percée",pr[A].trial==nil)
me(A).fought=nil me(A).meditating=false for k in c.Torn do c.Torn[k]=6 end run(3) check("il guérit lentement",CT.TornCount(c)==1) me(A).meditating=true run(3) check("et guéri en méditant : "..said(A),CT.TornCount(c)==0 and CT.QiBonus(c)==full)
for i=1,5 do CT.Tear(c,CFG.Tear) end check("trois au plus",CT.TornCount(c)==3) c.Torn={}
-- vaincu au combat
me(A).fought=T local hum=A.Character.ch.Humanoid hum.Health=0 hum.Died:Fire() check("défaite retenue",pr[A].torn~=nil) task.spawn(function() A.CharacterAdded:Fire(A.Character) end) run(2) check("au retour : "..said(A),CT.TornCount(pr[A].cultivation)==1 and pr[A].torn==nil)
-- sauvegarde
put(A,V.new(3900,33,900)) pr[A].town.Pills.Sang=3 pr[A].town.Pure.Sang=2 pr[A].scrolls={{Id="Shaolin",N=1,Left=2,Uid=99}} PL.PlayerRemoving:Fire(A) run(1) local sv=DB.Joueur_11 check("sauvé",sv.Portes.Zhuge==true and sv.Maitres.Balayeur.N==1 and #sv.Manuscrits==1 and sv.Town.Pure.Sang==2) PL.PlayerAdded:Fire(A) run(3)
check("tout revient",pr[A].mazes.Zhuge and pr[A].hermits.Gardien.N==1 and #pr[A].scrolls==1 and pr[A].scrolls[1].Left==2 and pr[A].town.Pure.Sang==2 and CT.TornCount(pr[A].cultivation)==1 and CT.Opened(pr[A].cultivation)==11)
local un=CT.Unpack({Realm=4,Stage=3,Xp=0,Meridians={}}) check("ancienne partie : méridiens gardés",select(1,CT.Opened(un))==12 and CT.Blocked(un)==0) un=CT.Unpack({Realm=4,Stage=1,Xp=0,Paths=2,Meridians={},Torn={x=5,Poumon=1/0}}) check("nouvelle : ce qui est ouvert, pas plus",CT.Opened(un)==0 and next(un.Torn)==nil)
-- 5. tribulation
c=pr[A].cultivation c.Torn={} c.Realm,c.Stage=5,3 CT.Open(c) c.Xp=CT.Need(c) c.Toxicity,c.Injury,c.MaskedRealm=0,0,nil me(A).meditating=true me(A).fought=nil hum=A.Character.ch.Humanoid hum.Health=hum.MaxHealth
local function seen(list,k,P) local n=0 for _,x in list do if P then if x[1]==P and x[2]==k then n+=1 end elseif x[1]==k then n+=1 end end return n end
send(A,"percee") check("l'épreuve commence : "..said(A),pr[A].trial~=nil and pr[A].trial.Storm==true) check("le ciel se ferme pour tous",seen(pub,"tribulation")==1) local h0=hum.Health run(25) check("souffles manqués : la foudre blesse sans tuer",hum.Health<h0 and hum.Health>0 and seen(pub,"foudre")>=1)
c.Injury,c.MaskedRealm,c.Xp=0,3,CT.Need(c) c.Torn={} pr[A].qiSeal=nil me(A).meditating=true me(A).fought=nil local b0=seen(pub,"foudre")+seen(pub,"tribulation") run(1) if not me(A).meditating then me(A).meditating=true end send(A,"percee") if pr[A].trial then check("masqué : lui seul la voit "..b0.." "..seen(pub,"foudre").." "..seen(pub,"tribulation").." "..seen(priv,"tribulation",A).." "..tostring(c.MaskedRealm).." "..c.Realm,seen(pub,"foudre")+seen(pub,"tribulation")==b0 and seen(priv,"tribulation",A)>=1) else check("masqué : épreuve ("..said(A)..")",false) end run(25)
check("neuf coups pour le dernier royaume",CT.StormOf(7)==9 and CT.StormOf(5)==nil) studio=true ok,t=W(A,"admin","foudre") check("bouton d'essai : "..tostring(t),ok) ok,t=W(A,"admin","meridien") check("bouton méridien : "..tostring(t),ok) studio=false
-- 6. pilule pure
pr[A].town.Pills.Sang=2 pr[A].town.Pure.Sang=1 c.Toxicity=0 hum.Health=5 me(A).fought=nil run(20) c.Toxicity=0 hum.Health=5 ok,t=W(A,"swallow","Sang") check("pilule pure : poison faible "..c.Toxicity.." ("..tostring(t)..")",ok and pr[A].town.Pure.Sang==0 and pr[A].town.Pills.Sang==1 and c.Toxicity<=CT.PillToxin.Sang*0.4+0.01)
-- 7. manuscrits
local function L(P,k,v) return W(P,"livre",{K=k,V=v}) end
for _,P in {A,B,Cy,D,Ed} do me(P).fought=nil pr[P].wanted=0 pr[P].scrolls={} me(P).air=nil me(P).meditating=false end
for i,P in {A,B,Cy,D,Ed} do put(P,V.new(3900,33,900+60*i)) end
for _,bad in {5,"x",{K=5},{K="copier"},{K="copier",V={Id="x",N=1}},{K="copier",V={Id="Shaolin",N=0/0}},{K="copier",V={Id="Shaolin",N=1.5}},{K="lire",V="z"},{K="donner"},{K="jeter",V={}},{K="rien"}} do assert(not W(A,"livre",bad)) end check("demandes folles refusées",#pr[A].scrolls==0)
pr[A].copyAt=-1e9 pr[A].read.Shaolin1=true local desk do desk=obj("Model",{Name="Manuel1Shaolin"}) desk.ch.Table=obj("Part",{Name="Table",Position=V.new(3900,33,800)}) desk.FindFirstChild=function(s,n) return s.ch[n] end local ff=cx.arena.FindFirstChild cx.arena.FindFirstChild=function(s,n,...) if n=="Manuel1Shaolin" then return desk end return ff(s,n,...) end end
ok,t=L(A,"copier",{Id="Shaolin",N=1}) check("loin de l'original : "..t,not ok) put(A,V.new(3900,35,803)) local g=A:GetAttribute("Or") ok,t=L(A,"copier",{Id="Shaolin",N=1}) check("recopié : "..t,ok and #pr[A].scrolls==1 and A:GetAttribute("Or")==g-60) ok,t=L(A,"copier",{Id="Shaolin",N=1}) check("une par jour",not ok and #pr[A].scrolls==1)
put(A,V.new(3900,33,900)) put(B,V.new(3900,33,890)) local id=pr[A].scrolls[1].Uid check("on ne donne que le sien",not L(B,"donner",id)) ok,t=L(A,"donner",id) check("confié : "..t,ok and #pr[A].scrolls==0 and #pr[B].scrolls==1) check("pas deux fois",not L(A,"donner",id) and #pr[B].scrolls==1)
pr[B].cultivation.Realm=1 me(B).meditating=true ok,t=L(B,"lire",id) check("royaume trop bas : "..t,not ok) pr[B].cultivation.Realm=6 ok,t=L(B,"lire",id) check("lu : "..t,ok and pr[B].read.Shaolin1 and pr[B].scrolls[1].Left==2) me(B).meditating=false check("déjà su",not L(B,"lire",id))
-- vol : B regarde vers -Z, A est derrière
pr[B].cultivation.Perception=0 pr[A].cultivation.Realm=6 pr[A].cultivation.MaskedRealm=nil put(A,V.new(3900,33,895)) me(A).fought=nil ok,t=L(A,"voler") check("sans souffle retenu : "..t,not ok) pr[A].cultivation.StealthActive=true pr[A].cultivation.Tortoise=5
put(A,V.new(3900,33,885)) ok,t=L(A,"voler") check("de face : "..t,not ok) put(A,V.new(3900,33,895)) ok,t=L(A,"voler") check("volé : "..t,ok and #pr[A].scrolls==1 and #pr[B].scrolls==0 and pr[B].read.Shaolin1==true) check("un seul exemplaire",pr[A].scrolls[1].Uid==id)
run(9) check("il s'en aperçoit : "..said(B),string.find(said(B),"disparu")~=nil) pr[B].scrolls={{Id="Shaolin",N=1,Left=1,Uid=500}} ok,t=L(A,"voler") check("main tremblante",not ok and #pr[B].scrolls==1) run(31) pr[A].cultivation.StealthActive=true put(A,V.new(3900,33,895)) put(B,V.new(3900,33,890)) ok,t=L(A,"voler") check("à l'abri dix minutes",not ok and #pr[B].scrolls==1)
run(31) pr[B].robbedAt=0 pr[B].cultivation.Realm=7 pr[B].cultivation.Perception=10 pr[A].cultivation.Tortoise=0 pr[A].cultivation.StealthActive=true put(A,V.new(3900,33,895)) put(B,V.new(3900,33,890)) local w=pr[A].wanted ok,t=L(A,"voler") check("pris la main dans la manche : "..t,not ok and #pr[B].scrolls==1 and pr[A].wanted>w)
-- perdu en tombant
me(B).huntedBy={[A]=T+10} me(B).fought=T B.Character.ch.Humanoid.Health=0 B.Character.ch.Humanoid.Died:Fire() check("vaincu par A : le manuscrit change de main",#pr[B].scrolls==0 and #pr[A].scrolls==2)
pr[D].scrolls={{Id="Shaolin",N=1,Left=3,Uid=600}} me(D).huntedBy={} D.Character.ch.Humanoid.Health=0 D.Character.ch.Humanoid.Died:Fire() check("tombé seul : gardé",#pr[D].scrolls==1)
check("brûlé",L(A,"jeter",pr[A].scrolls[1].Uid) and #pr[A].scrolls==1)
-- essais : repartir de zéro
studio=true W(A,"admin","reset") studio=false run(1) check("remise à zéro",#pr[A].scrolls==0 and next(pr[A].hermits)==nil and next(pr[A].mazes)==nil)

-- 8. courir sur l'eau : le serveur prend le Qi
do local rc2=WS.Raycast local wet=true WS.Raycast=function(s,f,d,...) if wet and d.Y==-7 then return {Position=V.new(f.X,f.Y-3,f.Z),Material=Enum.Material.Water} end return rc2(s,f,d,...) end
local e=me(D) if D.Character.ch.Humanoid.Health<=0 then D.Character.ch.Humanoid.Health=100 end pr[Ed].cultivation.Realm=5 e=me(Ed) e.light=true e.qi=40 local a=e.qi cx.eveil.step(pr[Ed],e,1) check("sur l'eau : 5 Qi par seconde",math.abs(a-e.qi-5)<0.01) pr[Ed].cultivation.Realm=4 a=e.qi cx.eveil.step(pr[Ed],e,1) check("avant le Pic : rien",e.qi==a) pr[Ed].cultivation.Realm=5 wet=false a=e.qi cx.eveil.step(pr[Ed],e,1) check("sur terre : rien",e.qi==a) e.light=nil WS.Raycast=rc2 end

'''
open('/tmp/tf.lua','w').write(m)
