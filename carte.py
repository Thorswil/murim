# Rend la carte à l'écran du jeu, à partir du vrai code de World.lua
import subprocess,sys
from cfg import *
from PIL import Image,ImageDraw,ImageFont
w=open('/home/user/murim/src/World.lua').read()
body=w[w.index('	local PARCH, BROWN'):w.index('	home = dot(frame, 0, 0')]
lua=pre()+' local Config=(function() '+cfg()+''' end)()
local P=Config.Plains
local n=0 local objs={}
local U={} function U.new(a,b,c,d) return {a,b,c,d} end local UDim2=U local UDim={new=function() return 0 end}
local Vector2={new=function(a,b) return {a,b} end}
local function col(c) local r=c and (c.R and (c.R<=1.001 and {c.R*255,c.G*255,c.B*255} or {c.R,c.G,c.B}) or {c[1],c[2],c[3]}) or {0,0,0} return string.format("%d %d %d",r[1] or 0,r[2] or 0,r[3] or 0) end
local Color3={fromRGB=function(a,b,c) return {R=a,G=b,B=c} end}
local E=setmetatable({},{__index=function(t,k) return setmetatable({},{__index=function(_,j) return j end}) end}) local Enum=E
local function make(c,p,parent) p.C=c p.P=parent p.MouseEnter={Connect=function() end} p.MouseLeave=p.MouseEnter table.insert(objs,p) return p end
local function label(p,parent) return make("TextLabel",p,parent) end
local function round() end local function stroke() end
local gui={} local INK,RED,PAPER=Color3.fromRGB(20,16,18),Color3.fromRGB(170,40,35),Color3.fromRGB(240,230,210)
local function myRoot() end local state={Seen={}} local task={wait=function() end,spawn=function() end}
local RunService,UserInputService
'''+body+'''
paint(sheets[1],MIDDLE,HALF)
local function abs(o) if not o.Size or o==frame then return 0,0,1 end local x,y,s=0,0,1 if o.P and o.P~=frame and o.P~=gui then x,y,s=abs(o.P) end
 local w,h=o.Size[1]*s,o.Size[3]*s local px,py=(o.Position and o.Position[1] or 0)*s,(o.Position and o.Position[3] or 0)*s local a=o.AnchorPoint or {0,0} return x+px-a[1]*w,y+py-a[2]*h,w,h end
for _,o in objs do if (o.C=="Frame" or o.C=="TextLabel") and o~=frame and o.Size then local p=o local bad=false while p do if p==sheets[2].Frame then bad=true end p=p.P end
 if not bad and o~=sheets[1].Frame then local x,y,w,h=abs(o) print(o.ZIndex or 1,o.C,x,y,w,h,o.Rotation or 0,o.C=="Frame" and col(o.BackgroundColor3) or col(o.TextColor3 or PAPER),o.BackgroundTransparency or 0,o.Text or "") end end end
end'''
open('/tmp/c.lua','w').write(lua);o=subprocess.run(['/home/user/luau/luau','-O2','/tmp/c.lua'],capture_output=True,text=True,timeout=60);print(o.stderr[:600])
N=1400;im=Image.new('RGB',(N,N),(226,206,164));d=ImageDraw.Draw(im,'RGBA')
import math
rows=[l.split('\t') for l in o.stdout.splitlines()]
rows=[r for r in rows if len(r)>9];rows.sort(key=lambda r:float(r[0]));print(len(rows))
F='/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf'
import glob
cjk=(glob.glob('/usr/share/fonts/**/*CJK*',recursive=True)+[F])[0]
for r in rows:
    z,c=r[0],r[1];x,y,w,h=[float(v)*N for v in r[2:6]];rot=float(r[6]);cc=tuple(int(v) for v in r[7].split());
    if c=='Frame':
        cx,cy=x+w/2,y+h/2;a=math.radians(rot);p=[(cx+math.cos(a)*u-math.sin(a)*v,cy+math.sin(a)*u+math.cos(a)*v) for u,v in ((-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2))]
        if z=='33': d.ellipse((x,y,x+w,y+h),fill=cc,outline=(92,62,40),width=2)
        else: d.polygon(p,fill=cc+(int(255*(1-float(r[8]))),))
    else:
        t=r[9];f=ImageFont.truetype(cjk if ord(t[0])>0x3000 else F,max(6,int(h*.78)));b=d.textlength(t,font=f)
        if b>w: f=ImageFont.truetype(f.path,max(5,int(h*.78*w/b)));b=d.textlength(t,font=f)
        d.text((x+w/2-b/2,y+h*0.05),t,font=f,fill=cc)
im.save('/tmp/carte.png')
