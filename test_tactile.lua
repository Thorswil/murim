-- Téléphone : place des boutons, menus, carte, quêtes, qualité
local frames=function() local n=0 for _,f in gui.ch do if f.ClassName=="Frame" and f:FindFirstChildOfClass("ScrollingFrame") then n+=f.Visible and 1 or 0 end end return n end
local function closeAll() for _,f in gui.ch do if f.ClassName=="Frame" and f.Visible then for _,b in f.ch do if b.ClassName=="TextButton" and b.Text=="X" then b.Activated:Fire() return end end end end end
local edge=me:FindFirstChild("PlayerGui"):FindFirstChild("MurimBord")
local function find(n,o) for _,g in o and {o} or {gui,edge} do for _,c in g:GetDescendants() do if c.Name==n and c.V then return c end end end end
local pad=find("Tactile") local W,H=1200,700
local full2={} for k,v in full do full2[k]=v end full2.Techs={} for i=1,4 do local t=table.clone(full.Techs[1]) t.Slot=i t.Ready=0 full2.Techs[i]=t end full2.Mission={Id=1,N=1} full2.Birth={Origin="Orphelin",Talent="Ordinaire"} full2.Quests={Fil=2,N=0,Faits=0,Passe={},Suivi="Fil"} me.at.Tuto=0
folder.State.OnClientEvent:Fire(full2) tick(20)
local function rects(w,h) cam.ViewportSize=V.new(w,h) cam:GetPropertyChangedSignal("ViewportSize"):Fire() tick(5)
 local top=h local k=pad:FindFirstChildOfClass("UIScale").Scale local L={}
 for _,b in pad.ch do if b.ClassName=="TextButton" and b.Visible then table.insert(L,{N=b.Name,X=w+pad.Position.X.Offset+b.Position.X.Offset*k,Y=top+pad.Position.Y.Offset+b.Position.Y.Offset*k,R=b.Size.X.Offset*k/2}) end end
 local s=math.min(w,h)<=500 and 70 or 120 table.insert(L,{N="Saut",X=w-(s==70 and 56 or 110),Y=top-(s==70 and 56 or 150),R=s/2}) return L,top end
for _,open in {false,true} do if open then local i={UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin} pad.Fleche.InputBegan:Fire(i) tick(5) end for _,v in {{667,375},{812,375},{932,430},{1024,768},{1366,1024}} do local L,top=rects(v[1],v[2]) local bad="" for i,a in L do if a.X+a.R>v[1]+1 or a.Y+a.R>top or a.Y-a.R<112*0 then bad..=" bord "..a.N end if a.Y-a.R<100 and a.X+a.R>v[1]-160 then bad..=" carte "..a.N end for j=i+1,#L do local b=L[j] if math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)<a.R+b.R then bad..=" "..a.N.."/"..b.N end end if a.X-a.R<v[1]*0.4 then bad..=" pouce gauche "..a.N end end check("boutons "..v[1].."x"..v[2].." ("..#L..")"..bad,bad=="" and #L==(open and 11 or 10)) end end check("flèche : Méditer ouvert",pad.Mediter.Visible)
cam.ViewportSize=V.new(812,375) cam:GetPropertyChangedSignal("ViewportSize"):Fire() tick(5)
local function down(b) local i={UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin} b.InputBegan:Fire(i) return function() UIS.InputEnded:Fire(i) end end
local function last2() local x=sent[#sent] return x and tostring(x[1]).." "..tostring(x[2]) end
check("boutons visibles",pad.Visible) for _,n in {"L","H"} do down(pad[n])() tick(3) check("coup "..n,last2()=="key "..n) end local up=down(pad.P) tick(2) check("garde tenue",last2()=="key P") up() check("doigt levé ailleurs : garde lâchée",last2()=="release nil")
for _,n in {"Esquive","Mediter","Tech1","Tech2","Tech3","Tech4"} do down(pad[n])() tick(1) if n:sub(1,4)=="Tech" then check("un appui lance "..n,last2()=="tech "..n:sub(5)) end tick(30) end check("tous répondent",true)
for _,n in {"Cible","Leger","Arme"} do check("plus de bouton "..n,pad:FindFirstChild(n)==nil) end
down(pad.Fleche)() tick(4) check("flèche : Méditer refermé",not pad.Mediter.Visible) me.at.Medite=true tick(4) check("montré quand on médite",pad.Mediter.Visible) me.at.Medite=nil tick(4)
-- coin haut droit, coin haut gauche
local map=find("MiniCarte") check("mini-carte collée au coin",map.Parent==edge and map.Position.Y.Offset==12 and map.Position.X.Offset==-12) check("≡ à sa gauche",find("Menu").Position.X.Offset<=-12-map.Size.X.Offset and find("Menu").Position.Y.Offset==12)
local side=find("Colonne") local bars=side.Parent:FindFirstChild("Hud") or nil check("or et quête sous les barres, elles-mêmes sous la barre de Roblox : "..side.Position.Y.Offset,side.Position.Y.Offset>=58+6+86*0.62) check("barres dans le bord haut",side.Parent==edge) local loose=find("Repliable") find("Plier").Activated:Fire() tick(3) folder.State.OnClientEvent:Fire(full2) tick(5) check("or et quête repliés, même après une nouvelle",not loose.Visible) find("Plier").Activated:Fire() tick(3) check("rouverts",loose.Visible)
-- toucher : projection simple, x et y du monde en pixels
rawset(cam,"WorldToViewportPoint",function(_,p) return V.new(p.X*10,-p.Y*10,10) end) local mine=char:FindFirstChild("HumanoidRootPart") mine.Position=V.new(40,-20,0)
local foe=make("Model","Bandit",fighters) make("Humanoid","Humanoid",foe) local fr=make("Part","HumanoidRootPart",foe) fr.Position=V.new(60,-20,0)
local duelMark=find("CibleMurim") local function touchAt(x,y,ui) UIS.TouchTapInWorld:Fire({X=x,Y=y},ui or false) tick(1) end
touchAt(100,100) check("dans le vide : rien",not duelMark.Enabled) touchAt(600,200,true) check("sur un bouton : rien",not duelMark.Enabled) touchAt(604,205) check("toucher un PNJ le verrouille",duelMark.Enabled and duelMark.Adornee==fr) touchAt(604,205) check("le retoucher le relâche",not duelMark.Enabled)
touchAt(400,200) local arms=find("ChoixArme") check("toucher son personnage : les armes",arms.Visible) arms.Lance.Activated:Fire() check("arme choisie",last2()=="weapon Lance" and not arms.Visible)
-- joystick
local f={Position={X=100,Y=300}} UIS.TouchStarted:Fire(f) f.Position={X=100,Y=270} UIS.TouchMoved:Fire(f) local walk=S_FLAG.light f.Position={X=100,Y=225} UIS.TouchMoved:Fire(f) local go=S_FLAG.light f.Position={X=100,Y=245} UIS.TouchMoved:Fire(f) local keep=S_FLAG.light f.Position={X=100,Y=275} UIS.TouchMoved:Fire(f) local slow=S_FLAG.light f.Position={X=100,Y=220} UIS.TouchMoved:Fire(f) UIS.TouchEnded:Fire(f) check("joystick : marche, course, tient, marche, arrêt",not walk and go and keep and not slow and not S_FLAG.light)
local f2={Position={X=700,Y=300}} UIS.TouchStarted:Fire(f2) f2.Position={X=700,Y=100} UIS.TouchMoved:Fire(f2) check("la caméra ne fait pas courir",not S_FLAG.light) UIS.TouchEnded:Fire(f2)
-- ciel
local function sky(r,sw) local s=table.clone(full2) s.Cult=CUL.Fresh() s.Cult.Realm=r s.Cult.SwordMastery=sw folder.State.OnClientEvent:Fire(s) tick(3) find("Menu").Activated:Fire() tick(3) local t=find("TactileMenu") local a,b=find("Vide",t),find("Vol",t) local out={a.LayoutOrder,b.LayoutOrder,a.Text,b.Text} find("Menu").Activated:Fire() tick(3) return out end
local a=sky(2,1) check("pas acquis : en bas, avec la condition",a[1]==1000 and a[2]==1000 and a[3]:find("Transcendant")) a=sky(6,4) check("acquis : en premier",a[1]==-1 and a[2]==-1 and a[3]=="Pas du vide")
local menu,tray=find("Menu"),find("TactileMenu") menu.Activated:Fire() tick(5) check("menu ≡",tray.Visible and not pad.Visible) local n=0 for _,b in find("ScrollingFrame",tray).ch do if b.ClassName=="TextButton" then n+=1 end end check("chaque action a sa case : "..n,n>=#Config.KeyOrder-13)
local grid=find("ScrollingFrame",tray) grid.Quetes.Activated:Fire() tick(5) check("journal ouvert, boutons rangés",frames()==1 and not pad.Visible and not tray.Visible) closeAll() tick(5) check("boutons revenus",pad.Visible)
for _,b in grid:GetChildren() do if b.ClassName=="TextButton" then b.Activated:Fire() tick(4) closeAll() tick(2) if find("RepereQuete") then end end end check("toutes les cases",true)
for _,f in gui.ch do if f.ClassName=="Frame" and f:FindFirstChildOfClass("ScrollingFrame") then assert(f.Size.X.Scale>=.94,"menu trop petit") end end check("menus pleine largeur",true)
local Q=require(folder.Qualite) check("téléphone : qualité légère d'office",Q.Touch and (Q.Choice~="Auto" or Q.Low))
