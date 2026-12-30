import re,subprocess
t=open('/home/user/murim/murim_v34.lua').read()
open('/tmp/all.lua','w').write(t)
L=re.findall(r'\[==\[(.*?)\]==\]',t,re.S)
for i,x in enumerate(L+[t]):
    open(f'/tmp/m{i}.lua','w').write(x); r=subprocess.run(['/home/user/luau/luau-compile','--null',f'/tmp/m{i}.lua'],capture_output=True,text=True); print(i,len(x.encode()),r.returncode,(r.stdout+r.stderr)[:300] if r.returncode else 'ok')
# Aucune variable inconnue, et chaque module du serveur reçoit bien tout ce qu'il lit dans S
STD=set('game workspace script math string table os task coroutine utf8 bit32 debug buffer print warn error assert pcall xpcall ipairs pairs next select type typeof tostring tonumber unpack require setmetatable getmetatable rawget rawset rawequal rawlen Instance Enum Vector3 Vector2 CFrame Color3 UDim2 UDim BrickColor Random Ray RaycastParams OverlapParams TweenInfo NumberSequence NumberSequenceKeypoint ColorSequence ColorSequenceKeypoint NumberRange Rect Region3 tick time PhysicalProperties DateTime Font shared PathWaypoint'.split())
for i in range(len(L)+1):
    r=subprocess.run(['/home/user/luau/luau-compile','--text','-O0','-g0',f'/tmp/m{i}.lua'],capture_output=True,text=True,errors='replace').stdout
    g=set(re.findall(r"[GS]ETGLOBAL \S+ \S+ \['([^']+)'\]",r))|{x.split('.')[0] for x in re.findall(r"GETIMPORT \S+ \S+ \[([^\]]+)\]",r)}
    if g-STD:print(i,'INCONNU',sorted(g-STD))
srv=open('/home/user/murim/src/Server.lua').read();given=set()
for m in re.finditer(r'share\(\{(.*?)\}\)|part\("(\w+)"\)',srv,re.S):
    if m.group(1):given|=set(re.findall(r'(\w+) = ',m.group(1)))
    else:
        body=re.search(r'\{ "'+m.group(2)+r'", \[==\[(.*?)\]==\]',t,re.S).group(1)
        lack=set(re.findall(r'\bS\.(\w+)',body))-given
        if lack:print(m.group(2),'MANQUE',sorted(lack))
