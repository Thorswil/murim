# L'herbe : aucun brin sous ce qui est bâti, et la terre sous les dalles. python3 terr_test.py
import subprocess
exec(open('geo.py').read().replace("open('/tmp/g.lua','w')","open('/tmp/g0.lua','w')"))
s=open('/tmp/g0.lua').read()
s=s.replace('C.__index=C local','C.__index=function(c,k) if k=="RightVector" then return c.x elseif k=="UpVector" then return c.y elseif k=="LookVector" then return c.z*-1 end return C[k] end local',1)
s=s.replace('local function en(path) return setmetatable({n=path},{__index=function(s,k) return en(path.."."..k) end}) end','local EN={} local function en(path) if not EN[path] then EN[path]=setmetatable({n=path},{__index=function(s,k) return en(path.."."..k) end}) end return EN[path] end')
i=s.index('do local B=CONFIG.Bounds')
s=s[:i]+r'''
local VOX={} O.WriteVoxels=function(_,r,_,m,o) VOX={m=m,o=o} end
local t0=os.clock() local n=0 for _,p in parts do if not p.dead and p.CFrame and p.Position.X>1012 then RELIEF.lay(p) n+=1 end end print("pieces",n,"temps",os.clock()-t0)
local grass,cells,over,sunk,gc,lg,gr=0,0,0,0,0,0,0
for _,d in CONFIG.Domains do for a=-3,2 do for b=-3,2 do
 local x0,z0=math.floor(d.X/128)*128+a*128,math.floor(d.Z/128)*128+b*128
 RELIEF.chunk(x0,z0) if VOX.m then for i=1,32 do local ny=#VOX.m[i] for j=1,32 do local top,mat for y=ny,1,-1 do local q=VOX.m[i][y][j] if q~=Enum.Material.Air and q~=Enum.Material.Water then top,mat=y,q break end end
  local x,z=x0+(i-.5)*4,z0+(j-.5)*4 local h=RELIEF.at(x,z) if x*x+z*z<105600 then h=0 end local hit,fl=RELIEF.built(x0/4+i-1,z0/4+j-1,h) cells+=1 if mat==Enum.Material.Grass then gr+=1 end if mat==Enum.Material.LeafyGrass then lg+=1 end if mat==Enum.Material.Ground then gc+=1 end
  if hit and (mat==Enum.Material.Grass) then grass+=1 end if fl then over+=1 if fl<h then sunk+=1 end end end end end VOX={} end end end
print("cases",cells,"herbe sous le bâti",grass,"dallées",over,"dalles sous le relief",sunk,"Grass",gr,"Leafy",lg,"Ground",gc)
'''
open('/tmp/g1.lua','w').write(s)
r=subprocess.run(['/home/user/luau/luau','-O2','/tmp/g1.lua'],capture_output=True,text=True,timeout=100);print(r.stdout[-600:],r.stderr[-600:])
