# Techniques des combattants, Qi des maisons, quartiers utiles (lancé à côté de test.py)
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
-- la table
local KINDS={Petale=1,Lumiere=1,Ruban=1,Vapeur=1,Fumee=1,Flamme=1,Vent=1,Eclair=1,Roche=1,Givre=1} local good,c=true,0 for id,q in CFG.QiAttr do c+=1 if not KINDS[q.Kind] or #q.Moves~=4 or not (q.Shape>=1 and q.Shape<=8) or (q.Element and not CFG.QiElements[q.Element]) or not (id=="Alliance" or CFG.Arts[id]) then good=false print(id) end end check("QiAttr complète : "..c,good and c==25)
-- un combattant par niveau, collé au joueur une minute et demie
local LAWS=cx.law local function foe(spec,z) local _,m,hu,ro=pcall(cx.buildHuman,"X",nil,nil,spec.Health,spec.Speed,cf(V.new(3900,26.75,900+(z or 5)))) ro.Position=V.new(3900,26.75,900+(z or 5)) ro.CFrame=cf(ro.Position,V.new(0,0,-1)) hu.WalkSpeed=spec.Speed hu.MaxHealth=spec.Health hu.Health=spec.Health m.Parent=1 local e=cx.newEnt(m,hu,ro,nil) e.hitBy={} e.nextTech=0 e.boss=spec.Boss return e end
local function clear(e) for m,x in cx.ents do if x==e then cx.ents[m]=nil end end end
for i,job in {"Disciple","Garde","Ancien","Maître"} do
 go(V.new(3900,26.75,900)) h.Health=1e6 local spec=LAWS.warrior("MontHua",job,1) local e=foe(spec) ev={} local rng=Random.new(7+i) local low,stop,names=1e9,false,{} local start=T
 task.spawn(function() while not stop do cx.foeFight(e,me,spec,rng) low=math.min(low,e.qi) task.wait(0.3) end end) if i==4 then e.hum.Health=e.hum.MaxHealth*0.5 end run(90) stop=true run(5) clear(e)
 for _,x in ev do if x[1]=="cast" then names[x[2].Name]=(names[x[2].Name] or 0)+1 end end local l={} for k,v in names do table.insert(l,k.."×"..v) end table.sort(l) local casts=n("cast") local lost=1e6-h.Health
 check(string.format("niveau %d (%s) : %d techniques, %d coups simples en 90 s, %d dégâts, Qi jamais sous %d ; %s",i,job,casts,n("warn"),lost,low,table.concat(l,", ")),spec.Tier==i and low>=0 and casts>=5 and casts<=32 and n("warn")>8 and (i>1 or names["Premier bourgeon"]==casts))
end
check("un disciple sur trois est interne",LAWS.warrior("MontHua","Disciple",3).Tier==2 and LAWS.warrior("MontHua","Disciple",4).Tier==1)
-- lame de Qi : distance, mur, saut de côté
local spec=LAWS.warrior("Glace","Maître",1) local e=foe(spec,30) local rng=Random.new(3) COMM.far(e,me,spec,rng,30) run(3) e.gapAt=0 h.Health=1e6 ev={} task.spawn(function() COMM.far(e,me,spec,rng,30) end) run(3) check("lame de Qi : "..(1e6-h.Health).." dégâts à 30 pas, ralenti par le givre",n("lame")==1 and h.Health<1e6 and n("statut")>=1 and PA.Character.at.Ralenti==nil)
e.gapAt=0 e.cool={} e.qi=200 h.Health=1e6 ev={} task.spawn(function() COMM.far(e,me,spec,rng,30) end) run(0.9) go(V.new(3912,26.75,900)) run(2) check("on l'évite en s'écartant",n("lame")==1 and h.Health==1e6) go(V.new(3900,26.75,900))
e.gapAt=0 e.cool={} e.qi=200 wallHit={Position=V.new(3900,26.75,920)} ev={} task.spawn(function() COMM.far(e,me,spec,rng,30) end) run(3) wallHit=nil check("un mur l'arrête",n("lame")==1 and h.Health==1e6)
e.gapAt=0 e.cool={} e.qi=5 check("sans Qi, rien",COMM.far(e,me,spec,rng,30)==false and n("lame")==1) clear(e)
-- pas léger : la vitesse revient
spec=LAWS.warrior("MontHua","Disciple",1) e=foe(spec,15) local w0=e.hum.WalkSpeed COMM.far(e,me,spec,rng,15) local fast=e.hum.WalkSpeed cx.slow(e,1) run(3) check("pas léger "..w0.." puis "..fast.." puis "..e.hum.WalkSpeed,fast>w0*2 and e.hum.WalkSpeed==w0) clear(e)
-- éléments
cx.profiles[PA].town.Constitution="Ordinaire" h.MaxHealth=100 h.Health=4 e=foe(LAWS.warrior("Tang","Garde",1)) me.invuln=0 COMM.element(e,me,"Tang") COMM.element(e,me,"Tang") run(5) check("le poison ne tue pas et ne se cumule pas : "..h.Health,h.Health>0) h.Health=100 COMM.element(e,me,"Tang") COMM.element(e,me,"Tang") run(5) check("6 dégâts en tout",h.Health==94) COMM.element(e,me,"MontHua") COMM.element(e,me,nil) COMM.element(e,me,"zz") clear(e) h.MaxHealth=1e6 h.Health=1e6
-- le Qi du joueur prend la couleur de l'art porté ; la lueur respecte ce qu'il montre
local p=cx.profiles[PA] p.art="Glace" p.cultivation.Realm=5 me.fought=T me.useAt=T me.sheathed=false run(1) check("souffle et lueur",PA.Character.at.Souffle=="Glace" and PA.Character.at.Lame==2) p.cultivation.MaskedRealm=2 me.fought=T run(1) check("aura masquée : aucune lueur",PA.Character.at.Lame==nil) p.cultivation.MaskedRealm=nil p.cultivation.StealthActive=true me.fought=T run(1) check("souffle caché : aucune lueur",PA.Character.at.Lame==nil) p.cultivation.StealthActive=false p.cultivation.Realm=1 p.art=nil
-- bibliothèque
run(10) go(V.new(4000,3,0)) log={} manuels.Manuel1MontHua.Triggered:Fire(PA) check("manuel scellé pour l'étranger",has("scellé") and not last.Read.MontHua1) p.faction={Id="MontHua",Merit=0,Rank=1,Day=0} manuels.Manuel1MontHua.Triggered:Fire(PA) check("rang 1 : premier manuel",last.Read.MontHua1) log={} manuels.Manuel3MontHua.Triggered:Fire(PA) check("rang 1 : troisième refusé",not last.Read.MontHua3 and has("Le sceau tient bon")) p.faction.Rank=4 manuels.Manuel2MontHua.Triggered:Fire(PA) manuels.Manuel2MontHua.Triggered:Fire(PA) check("perception une seule fois",p.cultivation.Perception==2) cx.setQi(me,1e9) local q0=me.qi manuels.Manuel3MontHua.Triggered:Fire(PA) cx.setQi(me,1e9) check("+15 Qi : "..q0.." puis "..me.qi,me.qi==q0+15) go(V.new(4400,3,0))
-- alchimie
local W=CFG.Workshops local alch,forge=W[2].CF.Position,W[1].CF.Position local ok,msg=A("brew","Qi") check("chaudron de loin : "..msg,not ok) go(alch+V.new(0,3,0)) run(8) p.faction=nil ok,msg=A("brew","Qi") check("chaudron, étranger : "..msg,not ok) p.faction={Id="MontHua",Merit=0,Rank=4,Day=0} check("recette folle",not A("brew","zz") and not A("brew",{}) and not A("brew",nil)) p.res.Or=200
local function brew(off) local g,s=p.res.Or,p.town.Pills.Qi local ok,msg=A("brew","Qi") assert(ok,msg) local at=p.brew.At for _,b in CFG.Brew.Beats do run(math.max(0,at+b+off-T)) act.OnServerEvent:Fire(PA,"souffle",T) end run(2) return p.town.Pills.Qi-s,g-p.res.Or end
local a,b=brew(0) check("feu parfait : +"..a.." pour "..b.." or",a==2 and b==9 and p.brew==nil and PA.Character.at.Forge==nil) a=brew(0.45) check("feu raté : +"..a,a==0) ok=A("brew","Qi") check("deux à la fois",not A("brew","Sang")) go(alch+V.new(15,3,0)) run(8) check("quitter le feu perd tout",p.brew==nil and p.town.Pills.Qi==2) p.town.Pills.Qi=10 check("bourse pleine",not A("brew","Qi"))
-- forge de la secte
go(forge+V.new(0,3,0)) run(8) p.res.Fer=500 p.res.Or=5000 ok,msg=A("smith",{Metal=1,Shape=1,Color=1,Name="Givre"}) print("forge",ok,msg) check("forge de la secte ouverte",me.forging~=nil and me.forging.Spot>=3) TOWNLEAVE=true me.forging=nil me.root.Anchored=false me.invuln=0
-- grotte
local cave=CFG.Caves[1] local z,name=nil,nil name,z=CUL.Zone(cave.At) check("grotte : "..tostring(name).." ×"..tostring(z),z==2.6) local _,up=CUL.Zone(cave.At+V.new(0,30,0)) check("pas depuis le palais",up~=2.6) check("percée plus douce",QUAM.calm(cave.At)==1.25 and QUAM.calm(V.new(0,0,0))==1)
-- sauvegarde
DB.Joueur_11=nil PL.PlayerRemoving:Fire(PA) run(3) check("manuels sauvés",DB.Joueur_11.Read.MontHua3==true) DB.Joueur_11.Read={MontHua1=true,MontHua9=true,x={}} PL.PlayerAdded:Fire(PA) run(3) local k=0 for _ in last.Read do k+=1 end check("manuels relus, valeurs folles écartées",last.Read.MontHua1 and k==1)
'''
open('/tmp/tc.lua','w').write(m)
