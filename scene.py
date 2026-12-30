# Auberge la nuit, dortoir, maison d'habitant, tenues et épées : aperçus
import re,subprocess
rd=lambda f:open('src/'+f).read()
p=open('ppl.py').read(); pre=re.search(r"pre=r'''(.*?)'''",open('geo.py').read(),re.S).group(1)
head=p[p.index("lua=pre+r'''")+12:p.index("local People=")]
srv='\n'.join(l[1:] if l[:1]=='\t' else l for l in rd('Tenue.lua').split('\n'))
give=srv[srv.index('local function giveWeapon'):srv.index('------------------------------------------------------------------\n-- Joueurs')]
dress=srv[srv.index('local BODY = {'):srv.index('-- Chaque coup reçu use la tenue')]
out='''local function dump(tag) for _,p in parts do if p.Transparency==1 or not p.CFrame or not p.Size then continue end local c=p.CFrame local k=p.Color or {200,200,200} local f=string.format("%s %f %f %f",tag,p.Size.X,p.Size.Y,p.Size.Z) for _,v in {c.Position,c.x,c.y,c.z} do f..=string.format(" %f %f %f",v.X,v.Y,v.Z) end print(f.." "..table.concat(k," ").." "..(p.ClassName=="WedgePart" and "Wedge" or p.Shape and (type(p.Shape)=="string" and p.Shape or p.Shape.n) or "B")) end table.clear(parts) end
C.__add=function(a,b) return mk(a.Position+b,a.x,a.y,a.z) end
'''
lua=pre+head+out+"Vector3.zero=V.new() Color3.new=function(a,b,c) return Color3.fromRGB(a*255,b*255,c*255) end\nlocal script={Parent={WaitForChild=function(_,n) return n end}} local Config=(function() "+rd('Config.lua')+" end)()\nlocal require=function() return Config end\nlocal Folk=(function() "+rd('Folk.lua')+" end)()\nlocal People=(function() "+rd('People.lua')+r''' end)()
local X=Config.Plains.X local inn=Config.CitySpot("Auberge")
local function put(from) for i,w in Folk.List do local c,_,_,kind=Folk.Where(w,from) if c and (c.Position-inn).Magnitude<34 or c and kind=="Dort" then local b=People.new(obj("M"),People.Look(i*3+1,w.Extra.Style or w.Job),1,i) local P,F={},{} b.Frame(c,{Kind=kind or "Repos",T=0.4},P,F) for k,q in P do q.CFrame=F[k] end end end end
put(5000*1200+Config.DaySecond(25)) dump("N")
local function avatar(x,town,relic,weapon)
 local lim={} local function l(n,w,h,d,px,py) local q=obj("Part") q.Size=V.new(w,h,d) q.CFrame=CFrame.new(x+px,py,0) q.Color=(n:find("Torso") and Color3.fromRGB(90,140,190)) or n:find("Leg") and Color3.fromRGB(60,70,90) or Color3.fromRGB(230,190,150) table.insert(parts,q) lim[n]=q return q end
 l("UpperTorso",2,1.6,1,0,3.2) l("LowerTorso",2,0.4,1,0,2.2) l("Head",1.2,1.2,1.2,0,4.6)
 for s,n in {[-1]="Left",[1]="Right"} do l(n.."UpperArm",1,1.17,1,s*1.5,3.4) l(n.."LowerArm",1,1.05,1,s*1.5,2.5) l(n.."Hand",1,0.3,1,s*1.5,1.9) l(n.."UpperLeg",1,1.2,1,s*.5,1.5) l(n.."LowerLeg",1,1.2,1,s*.5,.6) end
 return {player=true,model={FindFirstChild=function(_,n) return lim[n] end}} end
local town={} local cur={} local profiles={[true]=cur}
do '''+dress+give+r'''
 local ids=Config.OutfitOrder for i,id in ids do local w={Owned={[id]=100},Outfit=id,Armour=0,Blades={{Metal=(i-1)%3+1,Shape=(i-1)%4+1,Color=i,Name="x",Quality=i>3 and 95 or 50}},Hold=1} cur.town=w local e=avatar(i*5,w) e.sheathed=i%2==1 town.blade=function() return w.Blades[1] end town.dress(e,cur) giveWeapon(e,"Epee") end
 for i,q in {{"Disciple",50,0},{"Maitre",10,0},{"Voyage",100,1},{"Nuit",100,2},{"Marchand",100,3}} do cur.town={Owned={[q[1]]=q[2]},Outfit=q[1],Armour=q[3]} town.blade=function() end local e=avatar((i+6)*5,0) e.sheathed=i>2 town.dress(e,cur) giveWeapon(e,"Epee") end
 dump("A")
 for i=1,6 do local w={Blades={{Metal=i<4 and i or 2,Shape=i<5 and i or 1,Color=i+1,Name="x",Quality=i==2 and 95 or i==3 and 85 or 70}}} town.blade=function() return i<5 and w.Blades[1] or nil end cur.relic=i==5 cur.town=w local hand=obj("P") hand.CFrame=CFrame.new(0,-i*1.15,0)*CFrame.Angles(0,math.rad(90),0) hand.Size=V.new(1,1,1) giveWeapon({player=true,model={FindFirstChild=function(_,n) return n=="RightHand" and hand or nil end}},"Epee") end dump("S") end print("INN",inn.X,inn.Z,Config.City[1].Side)
local h for i,w in Folk.List do local c,_,_,kind=Folk.Where(w,5000*1200+Config.DaySecond(28)) if kind=="Dort" and not h then h=c.Position print("BED",h.X,h.Z) end end
end'''
open('/tmp/sc.lua','w').write(lua); r=subprocess.run(['/home/user/luau/luau','/tmp/sc.lua'],capture_output=True,text=True,timeout=50); print(r.stderr[-700:]); L=r.stdout.splitlines()
info=[l for l in L if l[0] in 'IB']; print(info); ix,iz,side=map(float,info[0].split()[1:]); bx,bz=map(float,info[1].split()[1:])
G=[l for l in open('/tmp/g.txt') if l[0]=='P' and l.split()[0]=='P']
near=lambda l,x,z,r:(lambda w:abs(float(w[4])-x)<r and abs(float(w[6])-z)<r)(l.split())
base=open('render.py').read(); base=base[:base.index('\nV=[')]
def shot(name,lines,views):
    open('/tmp/sc_%s.txt'%name,'w').write('\n'.join(l.strip() for l in lines)); open('/tmp/sc_%s.py'%name,'w').write(base.replace('/tmp/g.txt','/tmp/sc_%s.txt'%name)+'\n'+'\n'.join("view(%s,%s,'',W=1100,H=620,fov=%d).save('/tmp/sc_%s%d.png')"%(e,a,f,name,i) for i,(e,a,f) in enumerate(views)))
P=['P'+l[1:] for l in L if l[0]=='N']; A=['P'+l[1:] for l in L if l[0]=='A']; S=['P'+l[1:] for l in L if l[0]=='S']
s=side; cx=s*50+4000
W=lambda x,y,z:(cx+s*z, y+0.0, iz-s*x) # à vérifier : local -> monde
import sys
if len(sys.argv)>1: W=eval(sys.argv[1])
low=[l for l in G if near(l,cx,iz,26) and float(l.split()[5])<11.5]
shot('inn',low+P,[(W(-1,8.5,-12.5),W(1.5,2,4),80),(W(-2,7.5,14),W(-3,1.5,21),95)])
shot('cith',low+P,[(W(11.6,6.4,-2.6),W(8.6,3.2,3),74)])
shot('sword',S,[((-2.2,-4,-9.5),(-2.2,-4,0),42)])
fz=102; fx_=4050
WF=lambda x,y,z:(4000+50+z,y,fz-x)
shot('forge',[l for l in G if near(l,4050,fz,16) and float(l.split()[5])<11],[(WF(.6,6.8,0),WF(5,3.8,-6.4),70)])
shot('look',A,[((32.5,5,-34),(32.5,2.8,0),44),((32.5,5,34),(32.5,2.8,0),44),((-3,4.5,-9),(8,3,0),50)])
