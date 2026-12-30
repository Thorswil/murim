import sys
from dom import *
A=sys.argv[1:];W,H=760,480;g=Image.new('RGB',(W*3,H*((len(A)+2)//3)))
for n,i in enumerate(A):
    T=load(near=(4000+D[i][0],D[i][1]),reach=1500);f=frame(i);g.paste(view(T,f((-110,130,-430)),f((0,22,20)),W,H,58),(n%3*W,n//3*H))
g.save('/tmp/neuf.png')
