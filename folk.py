# Suit chaque habitant toute une journée et vérifie qu'il ne traverse ni maison ni rempart
import re,subprocess
pre=re.search(r"pre=r'''(.*?)'''",open('geo.py').read(),re.S).group(1); rd=lambda f:open('src/'+f).read()
lua=pre+r'''
V.Lerp=function(a,b,k) return a+(b-a)*k end C.__add=function(a,b) return mk(a.Position+b,a.x,a.y,a.z) end
local script={Parent={WaitForChild=function(_,n) return n end}} local LX=(function() '''+rd('Lieux.lua')+''' end)() local Config=(function() '''+__import__('cfg').cfg()+''' end)()
local require=function(n) return n=="Lieux" and LX or Config end
local Folk=(function() '''+rd('Folk.lua')+r''' end)()
local boxes={} local X=Config.Plains.X
for _,z in Config.HouseRows do for _,c in Config.HouseColumns do for _,s in {-1,1} do table.insert(boxes,{X+s*c,z,10,8,"maison"}) end end end
for _,b in Config.City do table.insert(boxes,{X+b.Side*50,b.Z,12,12,"commerce"}) end
local bad,counts,jump={}, {}, 0
for i,w in Folk.List do local last,lt=nil,nil for t=0,1199,(w.House or w.Extra.Free) and 7.5 or 0.5 do local cf,lean,walk=Folk.Where(w,t+5000*1200) if cf then local p=cf.Position assert(p.X==p.X and p.Z==p.Z)
  if last and lt==t-0.5 and (p-last).Magnitude>8 then jump+=1 end last,lt=p,t
  for _,b in boxes do local hx,hz=math.abs(p.X-b[1]),p.Z-b[2] if hx<b[3]-0.5 and math.abs(hz)<b[4]-0.5 and b[5]=="maison" and (hx>6.5 or hz>5.5 or hz<-5 and hx>1.8) then bad[w.Job.." "..b[5]]=(bad[w.Job.." "..b[5]] or 0)+1 end end
  local lx,lz=math.abs(p.X-X),math.abs(p.Z) if math.max(lx,lz)>257 and math.max(lx,lz)<267 and math.min(lx,lz)>14 then bad[w.Job.." rempart"]=(bad[w.Job.." rempart"] or 0)+1 end
  local h=math.floor(Config.Hour(t)) counts[h]=(counts[h] or 0)+1 end end end
print("habitants",#Folk.List,"sauts",jump) for k,v in bad do print("TRAVERSE",k,v) end
for h=0,23 do if counts[h] then io=(io or "").." "..h.."h:"..math.floor(counts[h]/#Folk.List/0) end end
local s="" for h=5,23 do s..=string.format(" %dh:%d",h,(counts[h] or 0)/(h<21 and 120 or 60)) end print("dehors (moyenne)"..s)
end'''
lua=lua.replace('for h=0,23 do if counts[h] then io=(io or "").." "..h.."h:"..math.floor(counts[h]/#Folk.List/0) end end\n','')
open('/tmp/fo.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/fo.lua'],capture_output=True,text=True,timeout=80); print(r.stdout[-2500:],r.stderr[-800:])
