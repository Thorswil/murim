import re
def cfg():
    r=lambda f:open('/home/user/murim/src/'+f).read()
    return r('Config.lua').replace('@@TERRE@@',r('Terre.lua')).replace('@@RELIEF@@',r('Relief.lua')).replace('@@SECTES@@',r('Sectes.lua')).replace('@@EMBLEMES@@',r('Emblemes.lua')).replace('@@QIATTR@@',r('QiAttr.lua')).replace('@@SAVOIRS@@',r('Savoirs.lua')).replace('@@CORPS@@',r('Corps.lua')).replace('@@ARCANES@@',r('Arcanes.lua')).replace('@@CARTE@@',r('Carte.lua')).replace('@@TRAITES@@',r('Traites.lua')).replace('@@QUETES@@',r('Quetes.lua'))
def pre(): return re.search(r"pre=r'''(.*?)'''",open('/home/user/murim/geo.py').read(),re.S).group(1)
