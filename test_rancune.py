# Rancunes des sectes, ralenti, relais en altitude (lancé à côté de test.py)
import re,subprocess
src=open('/home/user/murim/test.py').read().replace("open('/tmp/t.lua','w').write(mock)","")
ns={};exec(src,ns);m=ns['mock'];m=m[:m.index('local hp=function()')]
m+=r'''
people=true local every={} local mk0=PL.CreateHumanoidModelFromDescriptionAsync PL.CreateHumanoidModelFromDescriptionAsync=function(...) local m=mk0(...) table.insert(every,m) return m end
local PA=obj("Player",{Name="V",UserId=11,DisplayName="V"}) PA.Character=rig("V",V.new(4000,3,900)) DB.Joueur_11={Version=1,Rep=30,Birth={Origin="Orphelin",Talent="Ordinaire"},Techs={},Weapon="Epee",Color=1,Res={Or=500}} PL.PlayerAdded:Fire(PA) run(2)
PL.GetPlayers=function() return {PA} end
P1.Character.ch.HumanoidRootPart.Position=V.new(900,3,900) P2.Character.ch.HumanoidRootPart.Position=V.new(900,3,900)
local r,h=PA.Character.ch.HumanoidRootPart,PA.Character.ch.Humanoid local function A(k,a) run(1) return ws.OnServerInvoke(PA,k,a) end
local D={} for _,d in CFG.Domains do D[d.Id]=d end
local function pick(id,job) for i,w in FLK.List do if w.House==id and w.Job:find(job) and FLK.Now(i,T) then return i end end end
local function face(i) local c=FLK.Now(i,T) r.Position=c.Position+V.new(0,3,4) r.CFrame=cf(r.Position,V.new(0,0,-1)) end
local function live(job) local n,l=0,{} for _,m in made do if m.ch.Humanoid.Health>0 and not m.gone and (not job or m.Name:find(job)) then n+=1 table.insert(l,m) end end return n,l end
I.Destroy=function(s) s.gone=true end
local all=0 for _,d in CFG.Domains do if pick(d.Id,"^Disciple") and pick(d.Id,"^Maître") and pick(d.Id,"^Garde") then all+=1 end end check("chaque maison a disciples, gardes et maître : "..all,all==24)
local i=pick("Culte","^Disciple") groundY=D.Culte.Y face(i) made={} act.OnServerEvent:Fire(PA,"key","L") run(0.4)
check("frapper un fidèle : recherché par le Culte ("..tostring(PA.at.Rancune)..")",PA.at.Rancune=="Culte:15") check("pas de prime à Luoyang",PA.at.Prime==0)
check("il ne tombe pas, il se bat",(function() for k,s in FLK.Status do if s.Kind=="Parti" and FLK.List[k].House=="Culte" then return true end end end)()) h.MaxHealth=1e6 h.Health=1e6 run(4) local n=live() check("la maison se lève : "..n,n>=2 and n<=4) check("aucun garde de Luoyang",live("Luoyang")==0)
for _,m in select(2,live()) do m.ch.Humanoid:TakeDamage(1e5) check("genou à terre",m.at.Genou==true and m.ch.HumanoidRootPart.Anchored==true) break end
r.Position=r.Position+V.new(300,0,0) run(1) local _,l=live("·") for _,m in l do m.ch.HumanoidRootPart.Position=r.Position+V.new(20,0,0) end run(3) check("ils suivent loin (700)",live()>=1) r.Position=V.new(4000,3,900) run(4) check("hors de portée, ils renoncent",live("·")==0)
-- reconnu en revenant
run(30) log={} face(pick("Culte","^Garde")) run(4) check("reconnu en revenant",has("se lève contre toi"))
-- battu : jeté dehors
h.MaxHealth=100 h.Health=100 local o=PA.at.Or local before=tonumber(PA.at.Rancune:match("Culte:(%d+)")) local dead=false h.Died:Connect(function() dead=true end)
for k=1,300 do local _,l=live("·") for _,m in l do local q=m.ch.HumanoidRootPart q.Position=r.Position+V.new(0,0,3) q.CFrame=cf(q.Position,V.new(0,0,-1)) end run(0.2) if has("On te jette") then break end end
local out=CFG.DomainPoint(D.Culte,0,0,-D.Culte.Front-40) check("vaincu : jeté devant la porte, vivant",not dead and has("On te jette") and math.abs(r.Position.X-out.X)<1 and math.abs(r.Position.Z-out.Z)<1 and h.Health>=40) check("bourse allégée : "..(PA.at.Or-o),PA.at.Or<o and PA.at.Or>=o-80)
local after=tonumber((PA.at.Rancune or ""):match("Culte:(%d+)") or 0) check("rancune "..before.." puis "..after,after<=before/2+2)
-- payer
run(1) for id,p in {Shaolin=1} do face(pick("Shaolin","^Ancien")) groundY=D.Shaolin.Y act.OnServerEvent:Fire(PA,"key","L") run(0.4) end check("deux sectes à la fois",PA.at.Rancune:find("Shaolin") ~=nil) r.Position=V.new(4000,3,900) h.MaxHealth=1e6 h.Health=1e6 run(3)
check("payer de loin refusé",not A("pardon","Shaolin") and not A("pardon","zz") and not A("pardon",{}) and not A("pardon",nil) and not A("pardon","Tang")) r.Position=CFG.DomainPoint(D.Shaolin,0,3,-D.Shaolin.Front) PA.at.x=1 local ok,msg=A("pardon","Shaolin") check("payer à la porte : "..msg,ok and not PA.at.Rancune:find("Shaolin"))
-- sauvegarde
r.Position=V.new(4000,3,100) PL.PlayerRemoving:Fire(PA) run(1) DB.Joueur_11.Grudge={Culte=200,xx=5,Tang=0/0,Peng=-3} PL.PlayerAdded:Fire(PA) run(2) check("rancune gardée, valeurs folles écartées : "..PA.at.Rancune,PA.at.Rancune=="Culte:200")
-- embuscade au loin
r.Position=V.new(4000,3,-900) made={} log={} h.MaxHealth=1e6 h.Health=1e6 groundY=0 run(75) check("chasseurs en embuscade",has("Embuscade") and live()>=2) local s="" for _,m in made do s..=m.Name.." " end check("ce sont eux : "..s,live("Chasseur")>=1)
r.Position=V.new(4000,3,900) run(3) made={} run(120) check("oubli avec le temps : "..PA.at.Rancune,tonumber(PA.at.Rancune:match("%d+"))<=197)
-- à Luoyang, un habitant : toujours la garde
local v for i,w in FLK.List do if w.Job=="Aubergiste" then v=i end end groundY=0 face(v) act.OnServerEvent:Fire(PA,"key","L") run(0.4) check("à Luoyang, la loi de Luoyang",PA.at.Prime==20)
r.Position=V.new(900,3,900) run(40)
-- hameau lointain
local hm for i,w in FLK.List do local c=FLK.Now(i,T) if not w.House and c and (c.Position-CFG.Plains).Magnitude>1500 then hm=i break end end if hm then local pr=PA.at.Prime made={} face(hm) act.OnServerEvent:Fire(PA,"key","L") run(8) check("hameau : prime sans garde ("..FLK.List[hm].Job..")",PA.at.Prime>pr and live("Luoyang")==0) end
-- défi en cours : les spectateurs ne comptent pas
r.Position=V.new(4000,3,900) h.Health=1e6 run(20) local a=CFG.DomainPoint(D.Peng,D.Peng.Arena.X,D.Peng.Arena.Y,D.Peng.Arena.Z) r.Position=a+V.new(0,3,0) visit(PA,"Peng") defi.Peng.Triggered:Fire(PA) run(3) face(pick("Peng","^Disciple")) act.OnServerEvent:Fire(PA,"key","L") run(0.4) check("pendant un défi, pas de rancune",not PA.at.Rancune:find("Peng")) r.Position=V.new(4000,3,900) run(12)
-- arts : ralentir, poison
PL.PlayerRemoving:Fire(PA) run(1) DB.Joueur_11.Arts={Kunlun={N=1,At=0}} DB.Joueur_11.Art="Kunlun" DB.Joueur_11.Wanted=0 PL.PlayerAdded:Fire(PA) run(2) made={} local camp for _,c in CFG.Camps do if c.Kind=="Culte" then camp=c break end end groundY=camp.Y or 0 r.Position=V.new(camp.X,(camp.Y or 0)+3,camp.Z) h.MaxHealth=1e6 h.Health=1e6 run(33) local l={} for _,m in every do if m.ch.Humanoid.Health>0 and not m.gone and (m.ch.HumanoidRootPart.Position-r.Position).Magnitude<60 then table.insert(l,m) end end check("camp du culte à sa hauteur : "..#l,#l>=camp.Count) local foe=l[1] foe.ch.Humanoid.Health=1e5 foe.ch.HumanoidRootPart.Position=r.Position+V.new(0,0,-4) r.CFrame=cf(r.Position,V.new(0,0,-1)) local ws0=foe.ch.Humanoid.WalkSpeed act.OnServerEvent:Fire(PA,"key","H") local sl=false for k=1,12 do run(0.1) if foe.ch.Humanoid.WalkSpeed<ws0 then sl=true end end run(3) check("Vent des neiges ralentit puis relâche "..ws0,sl and foe.ch.Humanoid.WalkSpeed==ws0)
local g0=tonumber((PA.at.Rancune or ""):match("Culte:(%d+)") or 0) for _,m in l do m.ch.Humanoid.Health=1 end for k=1,14 do r.CFrame=cf(r.Position,V.new(0,0,-1)) for _,m in l do if m.ch.Humanoid.Health>0 then m.ch.HumanoidRootPart.Position=r.Position+V.new(0,0,-4) end end act.OnServerEvent:Fire(PA,"key","L") run(0.8) end local g1=tonumber((PA.at.Rancune or ""):match("Culte:(%d+)") or 0) check("battre ses fidèles fâche le Culte : "..g0.." puis "..g1,g1>g0)
-- relais en altitude
r.Position=V.new(CFG.Relays[2].X,3,CFG.Relays[2].Z) run(3) local hi for k,rel in CFG.Relays do if (rel.Y or 0)>60 then hi=k end end check("relais inconnu refusé",not A("travel",hi)) PL.PlayerRemoving:Fire(PA) run(1) DB.Joueur_11.Seen={} for k=1,#CFG.Relays do DB.Joueur_11.Seen[k]=true end PL.PlayerAdded:Fire(PA) run(2) r.Position=V.new(CFG.Relays[2].X,3,CFG.Relays[2].Z) local ok,msg=A("travel",hi) check("voyage en altitude : "..msg.." y="..r.Position.Y,ok and r.Position.Y==CFG.Relays[hi].Y+4)
'''
open('/tmp/tr.lua','w').write(m)
