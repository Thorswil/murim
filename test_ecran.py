# Joue l'écran de la cultivation (VoieEcran + fiche) dans un faux Roblox permissif
import sys; sys.path.insert(0,'/home/user/murim')
from cfg import cfg
rd=lambda f:open('/home/user/murim/src/'+f).read()
lua=r'''
local T=100 local math2=math
local any any=setmetatable({},{__index=function() return any end,__call=function() return any end,__add=function() return any end,__sub=function() return any end,__mul=function() return any end})
local V={} V.__index=function(s,k) return k=="Position" and s or k=="Magnitude" and 1 or k=="Unit" and s or V[k] end function V.new(x,y,z) return setmetatable({X=type(x)=="number" and x or 0,Y=type(y)=="number" and y or 0,Z=type(z)=="number" and z or 0},V) end V.__div=function(a) return a end V.__unm=V.__div function V:Dot() return 1 end V.__add=function(a,b) return a end V.__sub=function(a,b) return a end V.__mul=function(a,b) return a end V.zero=V.new() V.Angles=function() return V.new() end V.lookAt=function() return V.new() end
function V:Lerp() return self end V.fromRGB=function(r,g,b) return V.new(r,g,b) end
local Vector3,Vector2,UDim2,UDim,CFrame,Color3,NumberRange,NumberSequence,NumberSequenceKeypoint,ColorSequence,TweenInfo=V,V,V,V,V,V,V,V,V,V,V local Enum=any
local signals={} local function sig(name) local s={h={}} function s:Connect(f) table.insert(s.h,f) return any end s.Once=s.Connect function s:Fire(...) for _,f in s.h do f(...) end end return s end
local I={} local function make(class,p,parent) local o=setmetatable({ClassName=class,ch={},at={},sg={}},I) for k,v in p or {} do rawset(o,k,v) end o.Parent=parent if parent then table.insert(parent.ch,o) end return o end
I.__index=function(s,k) if I[k] then return I[k] end if k=="Activated" or k=="MouseButton1Down" or k=="InputBegan" then s.sg[k]=s.sg[k] or sig() return s.sg[k] end return nil end
function I:IsA(n) return self.ClassName==n or n=="GuiObject" end function I:GetChildren() return table.clone(self.ch) end function I:FindFirstChild(n) for _,c in self.ch do if c.Name==n then return c end end end function I:FindFirstChildOfClass(n) for _,c in self.ch do if c.ClassName==n then return c end end end function I:Destroy() self.Parent=nil end
function I:GetAttribute(k) return self.at[k] end function I:SetAttribute(k,v) self.at[k]=v if self.on and self.on[k] then self.on[k]:Fire() end end function I:GetAttributeChangedSignal(k) self.on=self.on or {} self.on[k]=self.on[k] or sig() return self.on[k] end function I:GetPropertyChangedSignal() return sig() end function I:Play() end
local jobs={} local task={wait=function() coroutine.yield() end,delay=function(_,f,...) f(...) end,spawn=function(f,...) local c=coroutine.create(f) assert(coroutine.resume(c,...)) table.insert(jobs,c) end}
local os={clock=function() return T end,time=function() return 1000000 end}
local Workspace=make("W",{}) Workspace.GetServerTimeNow=function() return T end local Lighting=make("L",{}) local step=sig() local TweenService={Create=function() return {Play=function() end} end}
local RunService={RenderStepped=step} local Debris={AddItem=function() end} local UIS={InputBegan=sig(),KeyboardEnabled=true}
local game={GetService=function(_,n) return ({TweenService=TweenService,RunService=RunService,Workspace=Workspace,Lighting=Lighting,Debris=Debris,UserInputService=UIS})[n] end}
local Config=(function() '''+cfg()+r'''
end)()
local SC={Parent={WaitForChild=function(_,n) return n end}}
local CUL=(function() local script,require=SC,function() return Config end '''+rd('Cultivation.lua')+r'''
end)() local FAC=(function() local script,require=SC,function() return Config end '''+rd('Factions.lua')+r'''
end)()
local ESP=(function() local script={Parent={WaitForChild=function(_,n) return n end}} local require=function(n) return n=="Factions" and FAC or Config end '''+rd('Espions.lua')+r'''
end)() local function req(n) if n=="Espions" then return ESP elseif n=="Habitants" then return {Now=function() return {Position=V.new()} end} end return n=="Cultivation" and CUL or n=="Factions" and FAC or Config end
local ECR=(function() local script,require=SC,req '''+rd('VoieEcran.lua')+r'''
end)()
local gui,player=make("Gui",{}),make("Player",{DisplayName="V"}) local texts={}
local INK,PAPER,RED,OFF,GREY=V.new(1),V.new(2),V.new(3),V.new(4),V.new(5) local KEYCOLOR={L=V.new(),P=V.new(),H=V.new()}
local label=function(p,q) return make("TextLabel",p,q) end local button=function(p,q) local b=make("TextButton",p,q) make("UICorner",{},b) return b end local function round() end
local panels={}
local function panel(id,t) local ui={order=0,f={},Frame=make("Frame",{Visible=true}),List=make("List",{})} ui.Message={} panels[id]=ui function ui.next() ui.order+=1 return ui.order end function ui.onRefresh(f) table.insert(ui.f,f) end function ui.refresh() for _,f in ui.f do f() end end
 function ui.title(t) return label({Text=t,LayoutOrder=ui.next()},ui.List) end function ui.note(_,g) local l=label({LayoutOrder=ui.next()},ui.List) ui.onRefresh(function() l.Text=assert(g()) table.insert(texts,l.Text) end) end function ui.choices(o,g,s) ui.next() ui.pick=s end function ui.input() end function ui.say() end return ui end
local function big(ui,text,color,run) local b=button({LayoutOrder=ui.next()},ui.List) b.Activated:Connect(run) ui.onRefresh(function() local t=text() b.Visible=t~=nil b.Text=t or "" if t then table.insert(texts,t) end end) return b end
local asked={} local function ask(_,k,a) table.insert(asked,k) end local sent={}
local state={Cult=CUL.Fresh(),Faction={Id="Culte",Rank=4,Merit=300,Day=0},Fiefs={Saules=0},Birth={Origin="Orphelin",Talent="Genie"},Techs={},Weapon="Epee",Town={Pills={},Armours={},Blades={},Owned={},Manuals={},Bank=0,Armour=0,Hold=0},Arts={}}
local fx={ring=function() end,shake=function() end,announce=function(a,b) assert(a and b) table.insert(texts,a.." / "..b) end,feuds=function() return {} end} local ACTIONS={} local shown
local keyName,keyOf=function(k) return k end,function(id) return Config.KeyActions[id][2] end local function keyed(t) return (t:gsub("%[(%w+)%]",function(id) return Config.KeyActions[id] and keyOf(id) end)) end
local LEC=(function() local script,require=SC,req '''+rd('LigneeEcran.lua')+r'''
end)() LEC({make=make,label=label,button=button,round=round,stroke=round,fx=fx,gui=gui,player=player,INK=INK,PAPER=PAPER,RED=RED,OFF=OFF,GREEN=KEYCOLOR.L,ACTIONS=ACTIONS,touch=function() return false end,keyed=keyed,big=big,ask=ask,panel=panel,state=function() return state end,send=function(k,a) table.insert(sent,k) end,free=function() return true end,setPanel=function(id) shown=id panels[id].refresh() end})
ECR({touch=function() return false end,make=make,label=label,button=button,round=round,stroke=round,fx=fx,gui=gui,player=player,INK=INK,PAPER=PAPER,RED=RED,OFF=OFF,GREEN=KEYCOLOR.L,ACTIONS=ACTIONS,keyed=keyed,big=big,ask=ask,panel=panel,state=function() return state end,send=function(k,a) table.insert(sent,k) end,free=function() return true end,setPanel=function(id) shown=id panels[id].refresh() end})
local beat=sig() RunService.Heartbeat=beat local OEC=(function() local script,require=SC,req '''+rd('OmbresEcran.lua')+r'''
end)()
OEC({make=make,label=label,button=button,round=round,fx=fx,gui=gui,player=player,PAPER=PAPER,RED=RED,OFF=OFF,GREEN=KEYCOLOR.L,ACTIONS=ACTIONS,big=big,ask=ask,panel=panel,state=function() return state end,send=function(k,a) table.insert(sent,k) end,free=function() return true end,setPanel=function(id) shown=id panels[id].refresh() end})
local function tick() for _,c in jobs do if coroutine.status(c)~="dead" then assert(coroutine.resume(c)) end end end
player.at.Medite=true for R=1,7 do for S=1,3 do state.Cult.Realm=R state.Cult.Stage=S CUL.Open(state.Cult) fx.voie({Realm=R,Stage=S,Xp=30,Injury=R*10,Toxicity=R*14,Zone="Sources",Mult=2,Rate=3.3,Peak=S==3,Epiphany=T+5}) end end
fx.epreuve({At=T,Beats={2.5,4,5},Window=0.3,Need=2,Realm=3}) for k=1,60 do T+=0.1 step:Fire(0.1) if k==25 then ACTIONS.Percee() fx.souffle({I=1,Good=true}) end end fx.epreuve(nil) ACTIONS.Percee() ACTIONS.Jauger()
local char=make("Model",{}) local rp=make("Part",{Name="HumanoidRootPart",Position=V.new()},char) make("Part",{Name="Head"},char) player.Character=char task.wait=function() end
fx.epiphanie(char,60) fx.deviation(char) fx.percee(char,true) fx.percee(nil) for R=2,7 do fx.royaume(R) end fx.jauge({Model=char,Text="x",Kind="Vague"}) fx.jauge({})
fx.raid({Name="Saules",By="Forêt",Until=T+9}) task.wait=coroutine.yield tick() fx.raid(nil) tick() fx.serment({Id="Culte",Rank="Fidèle"}) fx.chef({Name="Chef",Id="Culte"})
for _,d in Config.Domains do for rk=1,5 do state.Faction={Id=d.Id,Rank=rk,Merit=50,Day=0} fx.panneau("faction",d.Id) end end for _,f in FAC.Fiefs do fx.panneau("fief",f.Id) end assert(shown=="fief") state.Faction=nil fx.panneau("faction","Culte") fx.panneau("fief","Potiers") fx.panneau("faction","zz")
ACTIONS.Tortue() assert(sent[#sent]=="tortue") char.at.Tortue=true beat:Fire(.1) char.at.Tortue=nil beat:Fire(.1) for v=0,100,5 do fx.soupcon(v) end fx.cible({Pos=V.new(),Text="Voler"}) beat:Fire(.1) fx.cible({Who=3,Text="Suivre"}) beat:Fire(.1) fx.cible(nil) beat:Fire(.1)
for _,net in ESP.NetOrder do for _,sp in {{Trust=0},{Trust=9,Plate={Id="Tang",Grade=1,Until=2e6,On=true}},{Trust=3,Job={Net=net,Kind="Ecouter",Id="Culte",Done=false}},{Trust=3,Job={Net=net,Kind="Voler",Id="Shaolin",Done=true},Mole={For="Alliance",In="Culte",N=3,Heat=2}}} do state.Spy=sp fx.reseau(net) assert(shown=="reseau") for _,b in panels.reseau.List.ch do if b.ClassName=="TextButton" and b.Visible then b.Activated:Fire() panels.reseau.refresh() end end end end state.Spy={Trust=2,Plate={Id="Tang",Grade=1,Until=2e6,On=false},Mole={For="Alliance",In="Culte",N=3,Heat=2}}
-- la fiche entière
local folder={WaitForChild=function(_,n) return n end} local require=req local stateEvent={OnClientEvent=sig()} local UserInputService=UIS local Players,workshop,hud,setPanel,openSlot,flag=nil,nil,gui,function() end,function() end,{}
local function mine() return state.Town end local GREEN=V.new() local function myRoot() return rp,{Health=50,MaxHealth=100} end local function seqText() return "" end
do '''+rd('Sheet.lua')+r'''
end
state.Faction={Id="Culte",Rank=2,Merit=50,Day=0} local me=panels.me for R=1,7 do state.Cult.Realm=R for _,t in {"Statut","Voie","Sac","Techs","Touches"} do me.pick(t) me.refresh() end end state.Faction=nil state.Cult.Injury=0 state.Cult.Toxicity=0 me.pick("Voie") me.refresh()
local n=0 local longest="" for _,t in texts do n+=1 assert(not t:find("nil"),t) if #t>#longest then longest=t end end print("ok   écran : "..n.." textes, "..#sent.." demandes") print("ok   le plus long : "..#longest)
for _,x in {"Costume et plaque","agent double","rondes","déguisement","Infiltré","percée","Deuxième"} do local f=false for _,t in texts do if t:find(x) then f=true end end if not f then print("ECHEC texte absent "..x) end end
'''
open('/tmp/te.lua','w').write(lua)
