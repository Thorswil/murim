# Fait tourner l'affichage des habitants sur un faux écran
import re,subprocess
R='/home/user/murim/'
pre=re.search(r"pre=r'''(.*?)'''",open(R+'geo.py').read(),re.S).group(1); rd=lambda f:open(R+'src/'+f).read()
lua=pre+r'''
C.__index=function(s,k) if k=="Rotation" then return mk(V.new(),s.x,s.y,s.z) end return C[k] end
V.Lerp=function(a,b,k) return a+(b-a)*k end C.__add=function(a,b) return mk(a.Position+b,a.x,a.y,a.z) end
CM.__index=CM local script={Parent={WaitForChild=function(_,n) return n end}}
local Config=(function() '''+rd('Config.lua')+''' end)() local People=(function() '''+rd('People.lua')+''' end)()
local beat,threads,now={}, {}, 5000*1200+500 local eye=V.new(4000,10,120) local moved,made=0,0
O.IsA=function() return true end O.FindFirstChild=function() end
ws.GetServerTimeNow=function() return now end ws.CurrentCamera={CFrame=CFrame.new(4000,10,120)} ws.BulkMoveTo=function(_,p,f) assert(#p==#f) moved+=#p for i,q in p do q.CFrame=f[i] end end Enum.BulkMoveMode={}
local g0=game.GetService game.GetService=function(s,n) if n=="RunService" then return {Heartbeat={Connect=function(_,f) beat[1]=f end}} end return g0(s,n) end
local task={spawn=function(f) table.insert(threads,coroutine.create(f)) end,delay=function() end,wait=function(d) return coroutine.yield(d) end}
Random.new=(function(o) return function(s) return o(s or 5) end end)(Random.new)
local require=function(m) return m=="Gens" and People or Config end
local Folk=(function() '''+rd('Folk.lua')+r''' end)()
local prompt local root=obj("Part") root.CFrame=CFrame.new(4000,3,120)
Folk.Start({make=function(c,p,par) local o=obj(c) for k,v in p do o[k]=v end o.Parent=par if c=="ProximityPrompt" then prompt=o o.Triggered={Connect=function(_,f) o.fire=f end} end return o end,label=function() return obj("L") end,busy=function() return false end,fame=function() return 0,"x" end,root=function() return root end})
local t0=os.clock() for i=1,240 do now+=1/60 beat[1]() end print("240 images : "..math.floor((os.clock()-t0)*1000/240*100)/100 .." ms par image, pièces déplacées par image "..moved//240)
local i0 for i,w in Folk.List do if w.Job=="Vendeur" then i0=i end end local cf=Folk.Now(i0,now) root.CFrame=cf ws.CurrentCamera.CFrame=cf for i=1,60 do now+=1/60 beat[1]() end print("bulle :",prompt.ObjectText) prompt.fire()
Folk.Tell({{I=i0,Kind="Terre",At=cf,Free=now+5,Say="Aïe"}}) for i=1,120 do now+=1/60 beat[1]() end Folk.Greet("Forge") for _,c in threads do for k=1,3 do assert(coroutine.resume(c)) end end
local n=0 for _,w in Folk.List do local l=People.Look(_*3+1,w.Job) n+=1 end print(n,"looks")
local seen,d={},0 for i,w in Folk.List do local l=People.Look(i*3+1,w.Extra.Style or w.Job) local k=table.concat({l.Sex,l.Age,l.Outfit,tostring(l.Hair),tostring(l.Beard),tostring(l.Hat),l.Prop,l.Set[1][1],l.Eyes,l.Brow,l.Mouth,l.Skin[1]},"/") if seen[k] then d+=1 end seen[k]=true end print("identiques",d)
end'''
open('/tmp/fs.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/fs.lua'],capture_output=True,text=True,timeout=80); print(r.stdout[-1500:],r.stderr[-900:])
