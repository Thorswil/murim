import re,subprocess
t=open('/home/user/murim/murim_v31b.lua').read()
open('/tmp/all.lua','w').write(t)
L=re.findall(r'\[==\[(.*?)\]==\]',t,re.S)
for i,x in enumerate(L+[t]):
    open(f'/tmp/m{i}.lua','w').write(x); r=subprocess.run(['/home/user/luau/luau-compile','--null',f'/tmp/m{i}.lua'],capture_output=True,text=True); print(i,len(x.encode()),r.returncode,(r.stdout+r.stderr)[:300] if r.returncode else 'ok')
