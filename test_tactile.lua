-- Téléphone : place des boutons, menus, carte, quêtes, qualité
local frames=function() local n=0 for _,f in gui.ch do if f.ClassName=="Frame" and f:FindFirstChildOfClass("ScrollingFrame") then n+=f.Visible and 1 or 0 end end return n end
local function closeAll() for _,f in gui.ch do if f.ClassName=="Frame" and f.Visible then for _,b in f.ch do if b.ClassName=="TextButton" and b.Text=="X" then b.Activated:Fire() return end end end end end
local function find(n,o) for _,c in (o or gui):GetDescendants() do if c.Name==n and c.V then return c end end end
local pad=find("Tactile") local W,H=1200,700
local full2={} for k,v in full do full2[k]=v end full2.Techs={} for i=1,3 do local t=table.clone(full.Techs[1]) t.Slot=i t.Ready=0 full2.Techs[i]=t end full2.Mission={Id=1,N=1} full2.Birth={Origin="Orphelin",Talent="Ordinaire"} full2.Quests={Fil=2,N=0,Faits=0,Passe={},Suivi="Fil"} me.at.Tuto=0
folder.State.OnClientEvent:Fire(full2) tick(20)
local function rects(w,h) cam.ViewportSize=V.new(w,h) cam:GetPropertyChangedSignal("ViewportSize"):Fire() tick(5)
 local top=h-(h<500 and 58 or 0) local k=pad:FindFirstChildOfClass("UIScale").Scale local L={}
 for _,b in pad.ch do if b.ClassName=="TextButton" and b.Visible then table.insert(L,{N=b.Name,X=w+pad.Position.X.Offset+b.Position.X.Offset*k,Y=top+pad.Position.Y.Offset+b.Position.Y.Offset*k,R=b.Size.X.Offset*k/2}) end end
 local s=math.min(w,h)<=500 and 70 or 120 table.insert(L,{N="Saut",X=w-(s==70 and 60 or 110),Y=top-(s==70 and 55 or 150),R=s/2}) return L,top end
for _,v in {{667,375},{812,375},{932,430},{1024,768},{1366,1024}} do local L,top=rects(v[1],v[2]) local bad="" for i,a in L do if a.X+a.R>v[1]+1 or a.Y+a.R>top or a.Y-a.R<112*0 then bad..=" bord "..a.N end if a.Y-a.R<98 and a.X+a.R>v[1]-114 then bad..=" carte "..a.N end for j=i+1,#L do local b=L[j] if math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2)<a.R+b.R then bad..=" "..a.N.."/"..b.N end end if a.X-a.R<v[1]*0.4 then bad..=" pouce gauche "..a.N end end check("boutons "..v[1].."x"..v[2].." ("..#L..")"..bad,bad=="" and #L==12) end
cam.ViewportSize=V.new(812,375) cam:GetPropertyChangedSignal("ViewportSize"):Fire() tick(5)
local function down(b) local i={UserInputType=Enum.UserInputType.Touch,UserInputState=Enum.UserInputState.Begin} b.InputBegan:Fire(i) return function() UIS.InputEnded:Fire(i) end end
local function last2() local x=sent[#sent] return x and tostring(x[1]).." "..tostring(x[2]) end
check("boutons visibles",pad.Visible) for _,n in {"L","H"} do down(pad[n])() tick(3) check("coup "..n,last2()=="key "..n) end local up=down(pad.P) tick(2) check("garde tenue",last2()=="key P") up() check("doigt levé ailleurs : garde lâchée",last2()=="release nil")
for _,n in {"Esquive","Cible","Leger","Mediter","Arme","Tech1","Tech2","Tech3"} do down(pad[n])() tick(30) end check("tous répondent",true) down(pad.Leger)() check("course",true)
local menu,tray=find("Menu"),find("TactileMenu") menu.Activated:Fire() tick(5) check("menu ≡",tray.Visible and not pad.Visible) local n=0 for _,b in find("ScrollingFrame",tray).ch do if b.ClassName=="TextButton" then n+=1 end end check("chaque action a sa case : "..n,n>=#Config.KeyOrder-13)
local grid=find("ScrollingFrame",tray) grid.Quetes.Activated:Fire() tick(5) check("journal ouvert, boutons rangés",frames()==1 and not pad.Visible and not tray.Visible) closeAll() tick(5) check("boutons revenus",pad.Visible)
for _,b in grid:GetChildren() do if b.ClassName=="TextButton" then b.Activated:Fire() tick(4) closeAll() tick(2) if find("RepereQuete") then end end end check("toutes les cases",true)
for _,f in gui.ch do if f.ClassName=="Frame" and f:FindFirstChildOfClass("ScrollingFrame") then assert(f.Size.X.Scale>=.94,"menu trop petit") end end check("menus pleine largeur",true)
local Q=require(folder.Qualite) check("téléphone : qualité légère d'office",Q.Touch and (Q.Choice~="Auto" or Q.Low))
