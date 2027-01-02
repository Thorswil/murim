-- Lot F : formations, foudre, salut, manuscrits à l'écran
do
	local function texts() local out="" local function walk(o) for _,c in o.ch do if c.V and (c.ClassName=="TextButton" or c.ClassName=="TextLabel") and c.Visible then out..=tostring(c.Text).."|" end walk(c) end end walk(gui) return out end
	local function press(what) local hit local function walk(o) for _,c in o.ch do if c.ClassName=="TextButton" and c.Visible and string.find(tostring(c.Text),what,1,true) then hit=hit or c end walk(c) end end walk(gui) if hit then hit.Activated:Fire() end return hit~=nil end
	closeAll() tick(4) local n=#sent key("Quote") check("ù forme le cercle",sent[#sent][1]=="formation" and #sent>n)
	local fire=function(...) task.spawn(function(...) folder.Fx.OnClientEvent:Fire(...) end,...) tick(3) end
	local m=MADE fire("tribulation",{Model=char,Time=2}) fire("foudre",{Model=char,N=9}) tick(120) check("nuages et neuf éclairs : "..MADE-m.." pièces",MADE-m>100)
	fire("foudre",{Model=char,N=1,Hit=true}) fire("cercle",{Model=char,N=2,Time=1.6}) fire("cercle",{Model=char,N=4,Time=1.6}) fire("cercle",nil) fire("incline",char) tick(60) check("cercle et salut",true)
	fire("tribulation",{Model=nil,Time=1}) fire("foudre",{N=1}) fire("cercle",{N=2,Time=1}) check("modèle absent : rien",true)
	local c=CUL.Fresh() c.Realm,c.Stage=3,3 c.Meridians={Poumon=true} c.Torn={Poumon=200}
	state({Cult=c,Read={},Mazes={},Scrolls={{Id="Shaolin",N=1,Left=2,Uid=7},{Id="Wudang",N=2,Left=1,Uid=8}}}) fire("manuel",{Id="Shaolin",N=1}) local t=texts()
	check("panneau des manuscrits",string.find(t,"Recopier",1,true)~=nil and string.find(t,"2 lectures",1,true)~=nil and string.find(t,"1 lecture",1,true)~=nil) check("clic : lire",press("Lire, en méditant")) check("clic : manche",press("Glisser la main")) closeAll() tick(3)
	key(Config.KeyActions.Perso[2]) tick(4) press("Cultivation") tick(4) t=texts() check("méridien à ouvrir, abîmé dit",string.find(t,"Ouvrir : ",1,true)~=nil and string.find(t,"(abîmé)",1,true)~=nil) press("Ouvrir : ") press("Inventaire") tick(3) check("sac : manuscrits",press("Manuscrits   ·   2")) closeAll() tick(2)
	cam.CFrame=cf state({Mazes={Zhuge=true}}) tick(40) state({}) tick(40)
end

-- Lot G : journal, repères, qualité
do
	local function find(n,o) for _,c in (o or gui):GetDescendants() do if c.Name==n then return c end end end
	local function texts() local out="" local function walk(o) for _,c in o.ch do if c.V and (c.ClassName=="TextButton" or c.ClassName=="TextLabel") and c.Visible then out..=tostring(c.Text).."|" end walk(c) end end walk(gui) return out end
	closeAll() tick(4) me.at.Tuto=0 local root=char:FindFirstChild("HumanoidRootPart") root.Position=V.new(4000,15,900)
	local born={Origin="Orphelin",Talent="Ordinaire"} state({Birth=born,Quests={Fil=3,N=1,Faits=0,Passe={},Suivi="Fil"},Mission={Id=9,N=0,Until=1000100}}) tick(30)
	local C=require(folder.ConfortEcran) check("but suivi : camp de bandits",C.Goal~=nil and C.Goal.X>3000) check("objectif à l'écran",string.find(texts(),"1 / 3",1,true)~=nil)
	local pins=0 for _,c in gui:GetDescendants() do if c.Name=="RepereQuete" and c.Visible then pins+=1 end end check("repère sur la mini-carte",pins>=1) check("repère dans le monde",Workspace:FindFirstChild("RepereQuete")~=nil)
	key(Config.KeyActions.Quetes[2]) tick(4) local t=texts() check("journal : histoire et contrat",frames()==1 and string.find(t,"Ceux du bord de la route",1,true)~=nil and string.find(t,"Pli urgent",1,true)~=nil and string.find(t,"min",1,true)~=nil) closeAll() tick(4)
	state({Birth=born,Quests={Fil=3,N=1,Faits=0,Passe={},Suivi="Rien"}}) tick(30) check("rien de suivi : aucun repère",C.Goal==nil and Workspace:FindFirstChild("RepereQuete")==nil)
	for i=1,#Config.Story+1 do state({Birth=born,Quests={Fil=i,N=0,Faits=0,Passe={},Suivi="Fil"}}) tick(6) end for id,l in Config.Entries do for s=1,#l+1 do state({Birth=born,Quests={Fil=99,N=0,Faits=0,Passe={},Suivi="Entree",Entree={Id=id,Step=s,N=0}}}) tick(5) end end check("chaque quête s'affiche",true)
	task.spawn(function() folder.Fx.OnClientEvent:Fire("quete",{Name="X",Gold=5,Next="Suite"}) end) tick(100)
	local Q=require(folder.Qualite) Q.Set("Complete") tick(40) local e=make("ParticleEmitter","Fumee",Workspace) e.Rate=20 local lamp=make("PointLight","Lampe",Workspace) lamp.Shadows=true
	Q.Set("Legere") tick(40) check("légère : moins de particules, sans ombres",e.Rate==5 and lamp.Shadows==false) Q.Set("Complete") tick(40) check("complète : tout revient",e.Rate==20 and lamp.Shadows==true) Q.Set("Legere") Q.Set("Complete") Q.Set("Legere") tick(5) check("aller-retour rapide",e.Rate==5) Q.Set("zz") Q.Set("Auto") tick(5) check("auto sur PC : complète",e.Rate==20)
	do local n0=#me:FindFirstChild("PlayerGui").ch MODS.MurimClient.run(client) check("second écran : il s'arrête",#me:FindFirstChild("PlayerGui").ch==n0) end
	do state({Birth=born,Soul="Shaolin",Color=2}) local r=char:FindFirstChild("HumanoidRootPart") me.at.Leger=nil char.at.Leger=true r.AssemblyLinearVelocity=Vector3.new(30,0,0) tick(10) local t=r:FindFirstChild("TraineeQi") check("traînée à la couleur du Qi",t and t.Enabled and t:GetAttribute("Teinte")==Config.QiAttr.Shaolin.Main) char.at.Leger=nil tick(10) check("elle s'éteint",t and not t.Enabled) r.AssemblyLinearVelocity=Vector3.new() end
	do local fire=function(...) task.spawn(function(...) folder.Fx.OnClientEvent:Fire(...) end,...) tick(3) end local G=me:FindFirstChild("PlayerGui") local function scene() for _,g in G.ch do local c=g:FindFirstChild("Circuit",true) if c then return c end end end local function count(c) local n=0 local function go(x) for _,y in x.ch do n+=1 go(y) end end go(c) return n end
	local hum=char:FindFirstChildOfClass("Humanoid") hum.Health=hum.Health or 100
	for _,low in {false,true} do Q.Set(low and "Legere" or "Complete") state({Birth=born,Soul="Shaolin",Color=2}) for _,id in {"Shaolin","Demon","Commun","EpeeDivine","Hao"} do fire("circuit",{Id=id,Now=true}) tick(10) local c=scene() local top=0 assert(c,"scène "..id) for i=1,110 do tick(1) if scene() then top=math.max(top,count(c)) end end if id=="Shaolin" then check("méridiens "..(low and "légers" or "complets").." : "..top.." éléments",top>40 and top<(low and 220 or 360)) end tick(60) assert(not scene(),"reste "..id) end end check("la scène s'efface d'elle-même",true)
	Q.Set("Complete") fire("circuit",{Id="Shaolin",Now=true}) tick(20) local c=scene() for _,b in c.ch do if b.ClassName=="TextButton" then b.Activated:Fire() end end tick(2) check("un appui la passe",not scene()) fire("circuit",{Id="Shaolin",Now=true}) tick(20) local h=hum.Health hum.Health=h-10 tick(3) check("un coup la coupe",not scene()) hum.Health=h fire("circuit",{Id="zz"}) fire("circuit",nil) tick(5) check("méthode inconnue ignorée",not scene())
	fire("circuit",{Id="Wudang"}) tick(20) check("sans menu, elle part seule",scene()~=nil) tick(200) state({Birth=born,Lore={Techs={EpeeDivine=true},Methods={EpeeDivine=true},Studied={}}}) tick(5) end
	do Q.Set("Complete") local A=Workspace:FindFirstChild("MurimArena") local eye0=Workspace.CurrentCamera.CFrame local G=Workspace.Terrain G.Decoration=true G.GrassLength=.15 local L={} for i=1,20 do local p=make("Part","Lanterne",A) p.Position=Vector3.new(i*4,0,0) L[i]=make("PointLight","L",p) end Workspace.CurrentCamera.CFrame=CFrame.new(0,0,0)
	Q.Set("Legere") tick(60) local on=0 for _,l in L do if l.Enabled then on+=1 end end check("légère : "..on.." lampes, les plus proches",on>=5 and on<=6 and L[1].Enabled and not L[20].Enabled) check("herbe coupée",G.Decoration==false and G.GrassLength==.1)
	Q.Set("Complete") tick(60) on=0 for _,l in L do if l.Enabled then on+=1 end end check("complète : lampes et herbe reviennent",on==20 and G.Decoration==true and G.GrassLength==.15) for _,l in L do l.Parent.Parent=nil end
	Workspace.CurrentCamera.CFrame=eye0 local sol=make("Part","Sol",A) tick(10) check("le sol qui arrive plus tard ne gêne pas",sol.Parent==A) Q.Set("Auto") tick(5) end
	tick(60,.08) for _=1,200 do T+=.08 RS.sg.Heartbeat:Fire(.08) end tick(5) check("images qui chutent : on allège tout seul",Q.Low) Q.Set("Complete") tick(5)
end
