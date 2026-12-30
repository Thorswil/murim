# Planche des combattants : People.Wear cousu sur un faux squelette R15, puis les poses de Style.lua
# python3 poses.py [poses|tenues]
import re,subprocess,sys
mode=sys.argv[1] if len(sys.argv)>1 else 'poses'
pre=re.search(r"pre=r'''(.*?)'''",open('geo.py').read(),re.S).group(1); rd=lambda f:open('src/'+f).read()
from cfg import cfg
lua=pre+r'''
local base=C.__index C.__index=function(s,k) if k=="Rotation" then return mk(V.new(),s.x,s.y,s.z) elseif k=="UpVector" then return s.y elseif k=="LookVector" then return s.z*-1 elseif k=="RightVector" then return s.x elseif k=="X" or k=="Y" or k=="Z" then return s.Position[k] end return C[k] end
function C:Inverse() local x,y,z=V.new(self.x.X,self.y.X,self.z.X),V.new(self.x.Y,self.y.Y,self.z.Y),V.new(self.x.Z,self.y.Z,self.z.Z) local q=self.Position return mk((x*q.X+y*q.Y+z*q.Z)*-1,x,y,z) end
local memo={} local function en2(path) if not memo[path] then memo[path]=setmetatable({n=path},{__index=function(s,k) return en2(path.."."..k) end}) end return memo[path] end Enum=en2("Enum")
local CM={} CM.__index=CM function CM:Lerp(b,k) return Color3.fromRGB(self[1]+(b[1]-self[1])*k,self[2]+(b[2]-self[2])*k,self[3]+(b[3]-self[3])*k) end Color3.fromRGB=function(r,g,b) return setmetatable({r,g,b},CM) end
UDim2.new=function(a,b,c,d) return {b,d} end UDim={new=function() return {} end}
local frames,welds={},{}
Instance={new=function(c) local o=obj(c) if c=="Part" or c=="WedgePart" then o.Shape=Enum.PartType.Block table.insert(parts,o) elseif c=="Frame" then table.insert(frames,o) elseif c=="Weld" then table.insert(welds,o) end return o end}
O.IsA=function(s,c) return c==s.ClassName or c=="BasePart" and s.ClassName=="Part" end
O.Clone=function(s) local o=Instance.new(s.ClassName) for k,v in pairs(s) do o[k]=v end return o end
-- squelette R15 standard
local SZ={HumanoidRootPart={2,2,1},UpperTorso={2,1.6,1},LowerTorso={2,.4,1},Head={1.2,1.2,1.2}} local AT={HumanoidRootPart={Root={0,-1,0}},LowerTorso={Root={0,-.2,0},Waist={0,.2,0},RightHip={.5,-.2,0},LeftHip={-.5,-.2,0}},UpperTorso={Waist={0,-.8,0},Neck={0,.8,0},RightShoulder={1,.563,0},LeftShoulder={-1,.563,0}},Head={Neck={0,-.6,0}}}
for s,n in {[1]="Right",[-1]="Left"} do
 SZ[n.."UpperArm"]={1,1.169,1} SZ[n.."LowerArm"]={1,1.052,1} SZ[n.."Hand"]={1,.3,1} SZ[n.."UpperLeg"]={1,1.217,1} SZ[n.."LowerLeg"]={1,1.193,1} SZ[n.."Foot"]={1,.3,1}
 AT[n.."UpperArm"]={[n.."Shoulder"]={-.5*s,.394,0},[n.."Elbow"]={0,-.334,0}} AT[n.."LowerArm"]={[n.."Elbow"]={0,.259,0},[n.."Wrist"]={0,-.501,0}} AT[n.."Hand"]={[n.."Wrist"]={0,.125,0}}
 AT[n.."UpperLeg"]={[n.."Hip"]={0,.421,0},[n.."Knee"]={0,-.401,0}} AT[n.."LowerLeg"]={[n.."Knee"]={0,.379,0},[n.."Ankle"]={0,-.547,0}} AT[n.."Foot"]={[n.."Ankle"]={0,.102,0}}
end
local LK={{"HumanoidRootPart","LowerTorso","Root","R"},{"LowerTorso","UpperTorso","Waist","W"},{"UpperTorso","Head","Neck","N"}} for _,n in {"Right","Left"} do local c=n:sub(1,1) for _,l in {{"UpperTorso","UpperArm","Shoulder","S"},{"UpperArm","LowerArm","Elbow","E"},{"LowerArm","Hand","Wrist","W"},{"LowerTorso","UpperLeg","Hip","H"},{"UpperLeg","LowerLeg","Knee","K"},{"LowerLeg","Foot","Ankle","A"}} do table.insert(LK,{l[1]:find("Torso") and l[1] or n..l[1],n..l[2],n..l[3],c..l[4]}) end end
local function rig(at) local m=obj("Model") local L={} m.L=L m.At=at for k,s in SZ do local p=obj("Part") p.Name=k p.S=s p.A={} L[k]=p p.GetChildren=function() return {} end p.FindFirstChild=function(_,n) return p.A[n] end end
 m.FindFirstChild=function(_,n) return L[n] end m.FindFirstChildOfClass=function() end
 function m.ScaleTo(_,k) for n,p in L do p.Size=V.new(p.S[1]*k,p.S[2]*k,p.S[3]*k) for a,v in AT[n] do p.A[a.."RigAttachment"]={CFrame=CFrame.new(v[1]*k,v[2]*k,v[3]*k)} end end m.Pose({}) end
 function m.Pose(pose) L.HumanoidRootPart.CFrame=at for _,l in LK do local a,b=L[l[1]],L[l[2]] local v=pose[l[4]] or {} local t=CFrame.Angles(math.rad(v[1] or 0),math.rad(v[2] or 0),math.rad(v[3] or 0)) if l[4]=="R" then t=CFrame.new(v[4] or 0,v[5] or 0,v[6] or 0)*t end b.CFrame=a.CFrame*a.A[l[3].."RigAttachment"].CFrame*t*b.A[l[3].."RigAttachment"].CFrame:Inverse() end for _,w in welds do if w.Rig==nil then w.Rig=m end if w.Rig==m then w.Part1.CFrame=w.Part0.CFrame*w.C0 end end end
 return m end
local folder=obj("F") folder.WaitForChild=function() return nil end local Config=(function() '''+cfg()+r''' end)()
local People=(function() local script={Parent={WaitForChild=function() return 1 end}} local require=function() return Config end '''+rd('People.lua')+r''' end)()
local Style=(function() '''+rd('Style.lua')+r''' end)()
local function face(from,head) for n=from,#frames do local f=frames[n] if f.Position and f.Size and #f.Size>1 and f.Size[1]~=nil then f.Hd=head end end end
local function arm(m,w) local h=m.L.RightHand local function q(x,y,z,c,cf) local p=Instance.new("Part") p.Size=V.new(x,y,z) p.Color=c local g=Instance.new("Weld") g.Part0=h g.Part1=p g.C0=CFrame.new(0,-.15,0)*cf g.Rig=m end
 if w=="Lance" then q(.2,.2,8,Color3.fromRGB(90,40,30),CFrame.new(0,0,-1)) q(.1,.5,1.2,Color3.fromRGB(230,235,245),CFrame.new(0,0,-5.5)) elseif w~="Poing" then q(.25,.3,1.1,Color3.fromRGB(130,30,30),CFrame.new()) q(.1,w=="Sabre" and .7 or .4,3.4,Color3.fromRGB(230,235,245),CFrame.new(0,0,-2.3)) end end
local function man(x,y,turn,job,seed,w,pose,scale) local n=#welds local m=rig(CFrame.new(x,y,0)*CFrame.Angles(0,turn,0)) for i=1,n do welds[i].Rig=welds[i].Rig or 0 end local L=People.Look(seed,job) if w and L.Prop~="Maitre" then L.Prop="Aucun" end People.Wear(m,L,scale,seed) for i=n+1,#welds do welds[i].Rig=m end if w then arm(m,w) end m.Pose(pose or {}) return m end
'''
if mode=='poses': lua+=r'''
for r,w in {"Epee","Sabre","Lance","Poing"} do
 local job=({Epee="Disciple MontHua",Sabre="Disciple Peng",Lance="Garde",Poing="Disciple Shaolin"})[w]
 local list={Style.Full(Style.Stances[w]),Style.Full(Style.Guards[w])}
 for _,q in {{false,1},{false,2},{false,3},{true,1},{true,2}} do local b=Style.Swing(w,q[1],q[2],.4,.6) table.insert(list,(Style.Sample(b,.3))) table.insert(list,(Style.Sample(b,.43))) end
 for i,p in list do man(-(i-1)*6.2,-(r-1)*10,-.75,job,40+r,w,p) end
end'''
elif mode=='gardes': lua+=r'''
for r,w in {"Epee","Sabre","Lance","Poing"} do local job=({Epee="Disciple MontHua",Sabre="Disciple Peng",Lance="Garde",Poing="Disciple Shaolin"})[w]
 for i,p in {Style.Stances[w],Style.Guards[w]} do for k=0,1 do man(-((r-1)*4+(i-1)*2+k)*7+((r-1)//2)*56,-((r-1)//2)*10,k*1.1,job,40+r,w,p) end end end'''
else: lua+=r'''
local jobs={"Disciple MontHua","Garde Culte","Ancien Tang","Maître Namgung","Maître Shaolin","Disciple Hao","Bandit","Chef des bandits","Maître du dojo","Garde","Capitaine de la garde","Paysan"}
for i,j in jobs do for r=0,1 do man(-(i-1)*5,-r*9,r==0 and -.3 or math.pi-.3,j,i*3+1,nil,nil) end
 -- le même, version habitant, pour comparer
 local b=People.new(nil,People.Look(i*3+1,j),nil,i*3+1) local P,F={},{} b.Frame(CFrame.new(-(i-1)*5,-20.9,0)*CFrame.Angles(0,-.3,0),{Kind="Repos",T=0},P,F) for k,p in P do p.CFrame=F[k] end end'''
lua+=r'''
for _,p in parts do if p.dead or p.Transparency==1 or not p.CFrame or not p.Color then continue end local c=p.CFrame local k=p.Color local f=string.format("P %f %f %f",p.Size.X,p.Size.Y,p.Size.Z) for _,v in {c.Position,c.x,c.y,c.z} do f..=string.format(" %f %f %f",v.X,v.Y,v.Z) end print(f.." "..table.concat(k," ").." "..(p.Shape and p.Shape.n or "B")) end end'''
open('/tmp/p_'+mode+'.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/p_'+mode+'.lua'],capture_output=True,text=True); print(r.stderr[-900:],[l for l in r.stdout.splitlines() if l[0]!='P'][:8])
open('/tmp/pp_'+mode+'.txt','w').write('\n'.join(l for l in r.stdout.splitlines() if l[0]=='P'))
b=open('render.py').read(); b=b[:b.index('\nV=[')].replace('/tmp/g.txt','/tmp/pp_'+mode+'.txt')
v="view((-34,-12,-75),(-34,-15.5,0),'',W=2000,H=1150,fov=31)" if mode=='poses' else "view((-24.5,-3,-60),(-24.5,-5,0),'',W=1900,H=800,fov=22)" if mode=='gardes' else "view((-27.5,-8,-62),(-27.5,-9.5,0),'',W=1900,H=1000,fov=29)"
exec(b+"\n"+v+f".save('/tmp/{mode}.png')")
