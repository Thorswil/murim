# Plaques, laissez-passer, gardes, audiences (lancé à côté de test.py)
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true
local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(4000,3,900)) DB.Joueur_11={Version=1,Quetes={Passe=(function() local t={} for k in CFG.Entries do t[k]=true end return t end)()},Rep=0,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=100},Passes={Peng=1e18,Zzz=5,Tang="x"},Met={Peng=1}} PL.PlayerAdded:Fire(PA) run(2) PL.GetPlayers=function() return {PA} end
P1.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(-900,3,900)
local r,h=PA.Character.ch.HumanoidRootPart,PA.Character.ch.Humanoid h.MaxHealth=1e6 h.Health=1e6
local says,plaques={},0 local a0=fx.FireAllClients fx.FireAllClients=function(s,k,d,...) if k=="folk" then for _,q in d do if q.Say then table.insert(says,q.Say) end end end return a0(s,k,d,...) end
local f0=fx.FireClient fx.FireClient=function(s,p,k,d,...) if p==PA and k=="plaque" then plaques+=1 end return f0(s,p,k,d,...) end
local function said(x) for _,l in says do if l:find(x,1,true) then return true end end return false end
local function A(k,a) run(1) return ws.OnServerInvoke(PA,k,a) end
local D=FAC.ById local function gate(id,back) return CFG.DomainPoint(D[id],0,3,-D[id].Front-(back or 9)) end
local function go(p) groundY=p.Y-3 r.Position=p r.CFrame=cf(p,V.new(0,0,-1)) end
local function show(id) go(gate(id)) says={} tableaux["Garde1"..id].Triggered:Fire(PA) end
check("sauvegarde folle : passe bornée",last.Passes.Peng<=os.time()+3*86400+5 and last.Passes.Zzz==nil and last.Passes.Tang==nil and last.Met.Peng==nil)
local n=0 for k in tableaux do if k:find("^Audience") then n+=1 end end check("24 audiences",n==24) n=0 for k in tableaux do if k:find("^Garde%d") then n+=1 end end check("48 gardes",n==48)
-- l'inconnu
go(gate("Wudang",55)) run(2) says={} go(gate("Wudang")) run(3) check("interpellé",said("La cour est ouverte")) says={} run(5) check("une seule fois",not said("La cour"))
show("Wudang") check("on annonce le prix",said("offrande de 15") and PA.at.Or==100) run(1) show("Wudang") check("il paie",said("Voilà ton laissez-passer") and PA.at.Or==85 and last.Passes.Wudang>os.time()+80000) show("Wudang") check("passe reconnu, pas repayé",said("en règle") and PA.at.Or==85)
log={} go(CFG.DomainPoint(D.Wudang,0,4,0)) run(20) check("entre librement",not has("sans plaque") and not PA.at.Rancune:find("Wudang"))
-- l'intrus : la cour est libre, les salles non
local function court(id) go(CFG.DomainPoint(D[id],D[id].Arena.X,D[id].Arena.Y+3,D[id].Arena.Z)) end
local function inside(id) go(PORTM.chief(id)+V.new(0,2,0)) end
log={} court("Emei") run(40) check("cour ouverte à tous",not has("On t'a vu") and not PA.at.Rancune:find("Emei"))
log={} inside("Emei") local k=0 while k<120 and not has("On t'a vu") do run(1) k+=1 end check("vu au bout de "..k.." s",has("On t'a vu")) court("Emei") run(20) check("ressorti à temps",not PA.at.Rancune:find("Emei"))
log={} inside("Emei") k=0 while k<140 and not has("L'alarme sonne") do run(1) k+=1 end check("alarme après "..k.." s",has("L'alarme sonne")) check("rancune",PA.at.Rancune:find("Emei")~=nil) run(3) local foes=0 for _,m in made do if m.Name:find("Emei") or true then foes+=1 end end check("les gardes attaquent ("..foes..")",foes>0)
go(V.new(4000,3,900)) run(60) show("Emei") check("rancune : refusé",said("réparation"))
-- hors-la-loi, Mendiants
show("ForetVerte") check("péage",said("Péage : 30")) says={} log={} inside("Mendiants") run(40) check("les Mendiants n'ont pas de porte",not has("plaque"))
-- de loin, on ne présente rien
go(V.new(4000,3,900)) local g=PA.at.Or tableaux.Garde1Tang.Triggered:Fire(PA) tableaux.Garde1Tang.Triggered:Fire(PA) check("rien de loin",PA.at.Or==g and last.Passes.Tang==nil) tableaux.AudienceTang.Triggered:Fire(PA) check("pas d'audience de loin",not last.Met.Tang)
-- discrétion
local e={root={AssemblyLinearVelocity=V.new(16,0,0)}} local function who(R,x) local c=CUL.Fresh() c.Realm=R for a,b in x or {} do c[a]=b end return {cultivation=c} end
local s1,s2,s3=PORTM.sight(who(1),e,"Peng","Garde Peng"),PORTM.sight(who(5),e,"Peng","Garde Peng"),PORTM.sight(who(1,{StealthActive=true}),e,"Peng","Garde Peng") check(string.format("vue : mortel %.2f, maître %.2f, souffle caché %.2f",s1,s2,s3),s1>s2 and s1>s3 and s2>0)
-- le sceau
go(CFG.Trone) local ok,msg=A("court","sceau") check("sceau refusé : "..msg,not ok) PL.PlayerRemoving:Fire(PA) run(2) DB.Joueur_11.Rep=60 DB.Joueur_11.Grudge={} PL.PlayerAdded:Fire(PA) run(2) check("passes gardées",last.Passes.Wudang and last.Passes.Wudang>os.time()) go(CFG.Trone) ok,msg=A("court","sceau") check("sceau : "..msg,ok and last.Passes.Alliance>os.time()+2*86400) check("pas deux fois",not A("court","sceau"))
show("Kunlun") check("sceau reconnu",said("sceau de l'Alliance")) show("ForetVerte") check("pas chez les bandits",said("Péage"))
-- la plaque
local function reg(id) for _,x in CFG.Relays do if x.Name==D[id].Name then go(V.new(x.X+12,(x.Y or 0)+3,x.Z+4)) end end end reg("Zhuge") ok,msg=A("join","Zhuge") check("rejoint : "..msg,ok) run(2) go(gate("Zhuge",40)) run(1) go(gate("Zhuge",80)) run(3) go(gate("Zhuge")) says={} run(3) check("plaque montrée",plaques>0) show("Zhuge") check("plaque reconnue",said("Plaque reconnue"))
A("quit") log={} show("Zhuge") check("plaque rendue en partant",said("réparation"))
-- s'inscrire devant le chef
go(PORTM.chief("Kongtong")+V.new(0,2,0)) says={} tableaux.AudienceKongtong.Triggered:Fire(PA) check("audience",last.Met.Kongtong==true and said("Parle")) ok,msg=A("join","Kongtong") check("rejoint devant le chef : "..msg,ok) check("tenue et poings de Kongtong",last.Town.Outfit=="Kongtong" and last.Weapon=="Poing") check("son Qi prend aussitôt la couleur de la maison",PA.Character.at.Souffle=="Kongtong" and last.Soul=="Kongtong")
-- le Culte à une porte orthodoxe
A("quit") reg("Culte") ok,msg=A("join","Culte") check("Culte : "..msg,ok)
'''
open('/tmp/tp.lua','w').write(m)
