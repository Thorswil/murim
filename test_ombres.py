# Plaques, laissez-passer, gardes, audiences (lancé à côté de test.py)
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true
local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(4000,3,900)) DB.Joueur_11={Version=1,Quetes={Fil=99},Rep=0,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=100},Passes={Peng=1e18,Zzz=5,Tang="x"},Met={Peng=1}} PL.PlayerAdded:Fire(PA) run(2) PL.GetPlayers=function() return {PA} end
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

-- espionnage
local function tp(net) go(OMBM.net[net]+V.new(0,3,0)) end
local TGT local f1=fx.FireClient fx.FireClient=function(s,p,k,d,...) if p==PA and k=="cible" then TGT=d end return f1(s,p,k,d,...) end local function TARGET() return TGT and TGT.Who end
local NOSPY={} for _,d in CFG.Domains do if not FAC.Open[d.Id] and not OMBM.papers[d.Id] then table.insert(NOSPY,d.Id) end end check("des papiers partout "..table.concat(NOSPY,","),#NOSPY==0)
local flatrooms={} for _,d in CFG.Domains do if #OMBM.rooms[d.Id]==0 then table.insert(flatrooms,d.Id) end end check("des salles partout "..table.concat(flatrooms,","),#flatrooms==0)
local out={} for _,d in CFG.Domains do local c=PORTM.chief(d.Id) if not OMBM.inside(d.Id,c+V.new(0,1,0)) then table.insert(out,d.Id) end end check("chefs dans une salle, sauf : "..table.concat(out,","),#out<=1)
local bad={} for _,d in CFG.Domains do if not OMBM.inside(d.Id,OMBM.papers[d.Id]) then table.insert(bad,d.Id) end end check("papiers dans une salle "..table.concat(bad,","),#bad==0)
local far={} for _,d in CFG.Domains do if ESP.Target("Hao","Ecouter",d.Id) then local a,b=PORTM.chief(d.Id),OMBM.papers[d.Id] local dy,dx=a.Y-b.Y,((a.X-b.X)^2+(a.Z-b.Z)^2)^.5 table.insert(far,string.format("%s %.0f/%.0f",d.Id,dy,dx)) end end print("PAPIERS",table.concat(far," "))
local ok,msg=A("spyjob",{Net="Hao",Kind="Voler",Id="Tang"}) check("trop loin : "..msg,not ok)
tp("Hao") check("cible folle",not A("spyjob",{Net="Hao",Kind="Voler",Id="Zzz"}) and not A("spyjob",{Net="Hao",Kind={},Id=0/0}) and not A("spyjob",nil) and not A("spyjob",{Net="Culte",Kind="Voler",Id="Shaolin"}) and not A("spyplate",{Id="Tang",Grade=9}) and not A("spyplate",{Id="Tang",Grade=0/0}) and not A("spyrounds",{Net="Alliance",Id="Tang"}))
ok,msg=A("spyjob",{Net="Hao",Kind="Voler",Id="Tang"}) check("mission : "..msg,ok and last.Spy.Job.Kind=="Voler") check("une seule",not A("spyjob",{Net="Hao",Kind="Suivre",Id="Tang"}))
ok,msg=A("spyplate",{Id="Tang",Grade=2}) check("pas assez de confiance : "..msg,not ok) ok,msg=A("spyplate",{Id="Tang",Grade=1}) check("plaque : "..msg,ok and PA.at.Or==60) ok,msg=A("spyrounds",{Net="Hao",Id="Tang"}) check(msg,ok and PA.at.Or==35)
ok,msg=A("disguise") check("déguisé : "..msg,ok and last.Spy.Plate.On)
show("Tang") check("garde trompé",said("Plaque en règle"))
-- voler, déguisé
go(OMBM.second.Hao+V.new(0,3,0)) local g0=PA.at.Or check("au vallon, le même réseau",A("spyrounds",{Net="Hao",Id="Peng"}) and PA.at.Or<g0) check("il ne vend pas les siens",not ESP.Target("Hao","Voler","Hao")) go(OMBM.second.Hao+V.new(60,3,0)) check("mais pas de loin",not A("spyrounds",{Net="Hao",Id="Peng"})) A("admin","or") log={} go(OMBM.papers.Tang) run(1) tableaux.PapiersTang.Triggered:Fire(PA) check("papiers volés",last.Spy.Job.Done==true) ok=A("spyreport","Hao") check("pas de rapport de loin",not ok) check("ne paie pas les autres",(function() tp("Mendiants") return not A("spyreport","Mendiants") end)())
tp("Hao") local g=PA.at.Or ok,msg=A("spyreport","Hao") check("rapport : "..msg,ok and PA.at.Or>g and last.Spy.Trust==1 and last.Spy.Job==nil) check("repos",not A("spyjob",{Net="Hao",Kind="Voler",Id="Tang"}))
-- démasqué
log={} go(PORTM.chief("Tang")+V.new(0,2,0)) local k=0 while k<200 and not has("Démasqué") do run(1) k+=1 end check("démasqué après "..k.." s",has("Démasqué")) check("plaque confisquée, recherché",last.Spy.Plate==nil and PA.at.Rancune:find("Tang")~=nil)
go(V.new(4000,3,900)) run(70) A("pardon","Tang")
-- la Tortue
act.OnServerEvent:Fire(PA,"tortue") run(1) check("mortel : refusé",has("royaume")) PL.PlayerRemoving:Fire(PA) run(2) DB.Joueur_11.Cultivation={Realm=4,Stage=1,Xp=0} DB.Joueur_11.Grudge={} DB.Joueur_11.Rep=60 PL.PlayerAdded:Fire(PA) run(2) log={}
act.OnServerEvent:Fire(PA,"tortue") run(1) check("Tortue",PA.Character.at.Tortue==true) local q0=PA.pr.Qi run(5) check("coûte du Qi : "..q0.." puis "..PA.pr.Qi,PA.pr.Qi<q0) r.AssemblyLinearVelocity=V.new(40,0,0) run(1.2) check("courir la coupe",PA.Character.at.Tortue==nil) r.AssemblyLinearVelocity=V.new()
act.OnServerEvent:Fire(PA,"tortue") run(1) k=0 while PA.Character.at.Tortue and k<400 do run(1) k+=1 end check("plus de Qi au bout de "..k.." s",k<400 and k>10) run(40)
local function hold(cloak) log={} h.Health=1e6 if cloak then act.OnServerEvent:Fire(PA,"tortue") end go(PORTM.chief("Namgung")+V.new(0,2,0)) local k=0 while k<60 and not has("On t'a vu") do run(1) k+=1 end go(V.new(4000,3,900)) run(45) return k end
local a,b=hold(false),hold(true) check("vu en "..a.." s à découvert, "..b.." s en Tortue",b>a)
-- écouter, suivre
tp("Hao") run(60) ok,msg=A("spyjob",{Net="Hao",Kind="Suivre",Id="Wudang"}) check(msg,ok) run(1) local who=TARGET() check("quelqu'un à suivre",who~=nil) for i=1,60 do local c=FLK.Now(who,T) if c then r.Position=c.Position+V.new(20,0,0) end run(1) if last.Spy.Job.Done then break end end check("suivi",last.Spy.Job.Done==true) tp("Hao") check("payé",A("spyreport","Hao"))
run(61) ok,msg=A("spyjob",{Net="Hao",Kind="Ecouter",Id="Shaolin"}) check(msg,ok) go(V.new(PORTM.chief("Shaolin").X,OMBM.papers.Shaolin.Y,PORTM.chief("Shaolin").Z)) k=0 while k<60 and not last.Spy.Job.Done and last.Spy.Job do run(1) k+=1 if last.Spy.Job==nil then break end end check("écouté d'en dessous en "..k.." s",last.Spy.Job and last.Spy.Job.Done==true)
-- sauvegarde
local s0=DB.Joueur_11 PL.PlayerRemoving:Fire(PA) run(2) check("mission gardée",DB.Joueur_11.Spy.Job~=nil and DB.Joueur_11.Spy.Trust==2) DB.Joueur_11.Grudge={} PL.PlayerAdded:Fire(PA) run(2) check("mission relue",last.Spy.Job and last.Spy.Job.Done==true) tp("Hao") A("spyreport","Hao")
-- agent double
tp("Alliance") ok,msg=A("mole","Alliance") check("infiltré : "..msg,ok and last.Faction.Id=="Culte" and last.Spy.Mole.In=="Culte") check("le Culte n'emploie pas une taupe de l'Alliance",(function() tp("Culte") return not A("spyjob",{Net="Culte",Kind="Voler",Id="Shaolin"}) end)()) check("on ne démissionne pas",not A("quit"))
run(61) tp("Alliance") ok,msg=A("spyjob",{Net="Alliance",Kind="Voler",Id="Culte"}) check(msg,ok) go(OMBM.papers.Culte) run(1) tableaux.PapiersCulte.Triggered:Fire(PA) check("volé au Culte",last.Spy.Job and last.Spy.Job.Done) tp("Alliance") ok,msg=A("spyreport","Alliance") check(msg,ok and last.Spy.Mole.N==1 and last.Spy.Mole.Heat>0)
PL.PlayerRemoving:Fire(PA) run(2) PL.PlayerAdded:Fire(PA) run(2) check("taupe relue",last.Spy.Mole and last.Spy.Mole.For=="Alliance" and last.Faction.Id=="Culte") tp("Alliance") ok,msg=A("mole","Alliance") check("rentré : "..msg,ok and last.Faction==nil and last.Spy.Mole==nil and not PA.at.Rancune:find("Culte"))
-- taupe démasquée
run(5) ok=A("mole","Alliance") run(61) A("spyjob",{Net="Alliance",Kind="Ecouter",Id="Culte"}) h.MaxHealth=1e6 h.Health=1e6 log={} for i=1,3 do go(PORTM.chief("Culte")+V.new(0,2,0)) if last.Spy.Job and last.Spy.Job.Done then break end run(8) end k=0 while k<120 and last.Spy.Mole and not (last.Spy.Job and last.Spy.Job.Done) do run(1) k+=1 end check("taupe : écoute ou se fait prendre ("..tostring(last.Spy.Mole==nil)..", "..k.." s)",last.Spy.Mole==nil and last.Faction==nil or last.Spy.Job.Done)
run(1) PL.PlayerRemoving:Fire(PA) run(2) local D0=DB.Joueur_11 D0.Grudge={} D0.Spy={Trust=3,Breath=0,Job={Net="Alliance",Kind="Voler",Id="Culte"},Mole={For="Alliance",In="Culte",Heat=60,N=2,Keep={Id="Wudang",Merit=50,Rank=2,Day=0}}} D0.Faction={Id="Culte",Merit=0,Rank=1,Day=0} PL.PlayerAdded:Fire(PA) run(2) check("taupe chargée",last.Spy.Mole~=nil) h.MaxHealth=1e6 h.Health=1e6 log={} go(PORTM.chief("Culte")+V.new(0,2,0)) k=0 while k<200 and last.Spy.Mole do run(1) k+=1 end check("taupe démasquée après "..k.." s",has("couverture est tombée") and last.Faction.Id=="Wudang" and last.Spy.Job==nil and PA.at.Rancune:find("Culte")~=nil)
-- sauvegarde folle
local w=ESP.Unpack({Trust=0/0,Breath=1e9,Plate={Id="Zzz",Grade=1,Until=1e18},Job={Net="Culte",Kind="Voler",Id="Tang"},Mole={For="Alliance",In="Shaolin",Heat=1e9}},{Id="Shaolin"},os.time()) check("sauvegarde folle",w.Trust==0 and w.Plate==nil and w.Job==nil and w.Mole==nil and w.Breath<=600)
'''
open('/tmp/tq.lua','w').write(m)
