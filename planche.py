import sys
from dom import *
ids=sys.argv[1:]
for i in ids:
    T=load(near=(4000+D[i][0],D[i][1]),reach=2600);f=frame(i);e,a=((0,75,-520),(0,45,60)) if i in('Shaolin','MontHua','Culte') else ((-90,95,-400),(0,20,10))
    view(T,f(e),f(a),900,560,60).save('/tmp/pl_%s.png'%i)
