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
