"""Ropa de romería sobre los cuerpos compartidos de Historia. Ejecutar con Python 3."""
import math
import random

import numpy as np
from PIL import Image, ImageDraw

from agentes import CLOTH, Officer, baked, uniform
from infectados import Actor, OUT, UV, paint

FOLDER=OUT/'romeria'
STYLE=[('Fajin','Verde','Bordado'),('Grana','Turquesa','Manton')]
EXTRA={'sombrero':(170,233,38,21),'medalla':(211,233,20,21),'clavel':(234,233,20,21)}
FALDA=(1,71,149,96)
FLORES=['ba152a','f1d398','9f3869']
DRESS=['a51e2e','207775','bc7124']
JACKET=['d2c4a6','4e5436','822c24']
SASH=['a72129','50381e','116365']

def traje(female,dead,style):
    # All clothing is painted independently of the face in the same UV space.
    atlas=paint(female,True) if dead else uniform(female,False)
    cols=DRESS if female else JACKET
    color=cols[style]
    edge=['4b131c','0d3433','603420'][style] if female else ['856949','262922','46191d'][style]
    sash=color if female else SASH[style]
    hat=['211f25','82613a','c09556'][style]
    zones=dict(UV,**EXTRA)
    if female:zones['falda']=FALDA
    for name,(u,v,w,h) in zones.items():
        key=name.rstrip('ID')
        if key in ['cabeza','pelo','melena','cuello','nariz','sombra']:continue
        if female and key=='pierna':continue
        rng=random.Random(name+str(style))
        base={'camisa':color,'cinto':sash,'tela':color,'manga':color if female or style==1 else 'd2c4a6',
              'pierna':['443940','514137','47392f'][style],'bota':edge if female else '3b2821',
              'punta':'392620','planta':'231c1b','mano':'938372' if dead else 'bb8364',
              'piel':'86735e' if dead else 'bb8364','falda':color,'medalla':'403a30',
              'clavel':FLORES[style],'sombrero':hat}[key]
        tile=Image.new('RGB',(w,h),'#'+base)
        d=ImageDraw.Draw(tile)
        def rect(c,*p):d.rectangle(p,'#'+c)
        def line(c,*p):d.line(p,'#'+c)
        def poly(c,*p):d.polygon(p,'#'+c)
        def dot(c,x,y,r):d.ellipse((x-r,y-r,x+r,y+r),'#'+c)
        def lace(y0):
            for x in range(w):
                y=y0+round(1.7*math.sin(math.tau*x/9))
                line('4b2623',x,y-2,x,y+2)
                line('d3b88a',x,y-1,x,y+1)
                if x%3!=0:d.point((x,y),'#fff1c8')
        def roses(cx,cy):
            for x,y in [(-5,-1),(5,1),(-3,4),(2,-4)]:
                line('63804c',cx,cy,cx+x,cy+y)
                line('365639',cx,cy+1,cx+x,cy+y+1)
            dot('602233',cx,cy,3)
            for x,y in [(-2,-1),(1,-2),(2,1),(-1,2)]:dot('c5474a',cx+x,cy+y,1)
            dot('ffad76',cx,cy,1)
        def wound(x,y,r):
            for c,sd in [('492324',1.22),('56171f',.78),('871c21',.44)]:
                for _ in range(2*r*r):
                    i,j=round(rng.gauss(x,r*sd)),round(rng.gauss(y,r*sd))
                    rect(c,i,j,i+rng.randrange(2),j+1)
            for i in range(-r,r,3):
                line('631720',x+i,y,x+i-1,y+rng.randint(r,4*r))
        if female and key in ['camisa','manga','falda']:
            step=9 if key=='falda' else 8
            for y in range(3,h,step):
                for x in range(2+4*((y//step)%2),w,step):
                    dot('ecd9b4' if style!=2 else '71371e',x,y,1 if key!='falda' else 2)
        if key=='camisa':
            if female:
                poly('47302a',43,0,94,0,68,24)
                poly('947562' if dead else 'c48e6e',48,0,88,0,68,20)
                for s in (-1,1):
                    for i in range(12):
                        x=68+s*(23-2*i)
                        dot('f4dcb3',x,2*i,2)
                        dot('9a754c',x,2*i+1,1)
                if style==2:
                    poly('191d20',89,0,111,0,90,25,41,46,26,38,72,17)
                    for i in range(11):
                        x=39+i*5
                        y=43-i*2
                        line('252128',x,y,x-5,y+10+i%4)
                        line('573d2c',x,y,x-3,y+7)
                    for i in range(5):roses(42+11*i,33-5*i)
                    for x in range(0,30,11):roses(x,10+x//2)
                    for x in range(110,136,10):roses(x,12)
            else:
                rect('c9b895',49,0,87,55)
                line('776452',68,0,68,56)
                for y in range(19,54,7):
                    dot('523b2b',68,y,1)
                    d.point((68,y-1),'#fff4bf')
                for s in [-1,1]:
                    def side(c,*points):
                        poly(c,*[68+s*x if not i%2 else x for i,x in enumerate(points)])
                    if style:
                        side(color,20,0,12,0,6,37,9,53,25,53)
                        side('39312a',19,0,10,3,7,37,18,17,14,13,22,9)
                        side('77744e' if style==1 else 'a75036',19,2,12,3,9,29,17,17,13,13,21,9)
                        for i in range(8):
                            x=68+s*int(13-i*.82)
                            dot('ca9848',x,12+i*4,1)
                            if style==2:line('f7c265',x+2*s,11+i*4,x+4*s,13+i*4,x+2*s,15+i*4)
                        line('c69c61',68+14*s,36,68+25*s,34)
                    side('80654b',12,0,1,7,10,16,16,5)
                    side('ebdaba',12,0,2,6,9,12,15,4)
                scarf=['8c2224','365236','903120'][style]
                poly(scarf,57,0,68,7,79,0,72,12,78,26,69,20,63,23,65,13)
                line('401816',62,7,71,13,74,22)
                line('c49f66',58,1,68,9,78,1)
                for i in range(3):
                    line('78634c',45,44+i*4,59,48+i*3)
                    line('907a64',81,51-i*4,91,47-i*5)
            if dead:
                wound(85 if female else 51,9,6)
                wound(15,26,5)
                wound(73,51,3)
            # Silver cord of the brotherhood.
            for s in [-1,1]:
                for i in range(30):
                    x=68+s*round((1-i/30)*15)
                    line('392b2c',x-1,i+1,x+1,i+1)
                    d.point((x,i+1),'#ede1c5' if i%2 else '#8a8b86')
        if key=='medalla':
            for c,r in [('41352e',10),('efe4c0',9),('7e807a',8),('bab6a6',7),('4d5152',6)]:
                dot(c,10,10,r)
            for j in range(12):
                a=j*math.tau/12
                dot('f5efd4',10+round(8*math.cos(a)),10+round(8*math.sin(a)),0)
            poly('e8dfb9',10,6,5,14,15,14)
            poly('969479',10,9,9,13,13,13)
            rect('302a27',9,6,11,8)
            line('ecd38a',8,5,12,5)
            line('ecd38a',10,3,10,6)
        if key=='cinto':
            for y in (1,5,9,13):line(edge if female else '49232a',0,y,60,y+2,130,y-1,158,y)
            if style==1 and not female:
                rect('b08b50',69,1,88,12)
                rect('3b2920',72,3,85,10)
                line('ddc480',68,7,79,7)
            else:
                for x in range(3,154,6):line('d6a168',x,1,x+2,2,x+4,1)
        if key=='manga':
            if female:
                for y in (23,31,43):lace(y)
                rect('867564' if dead else 'bd8368',0,48,w,h)
                if style==2:roses(36 if name.endswith('I') else 12,13)
            else:
                for y in [57,61,65]:line('756452',0,y,w,y+4)
                rect('94806c' if dead else 'c78b6e',0,69,w,h)
            if dead:wound(25,57 if female else 39,5)
        if key=='falda':
            for y in (38,63,89):
                lace(y)
                for j in range(0,w,5):dot('edd9b9',j,y+4,1)
            if dead:
                for x,y in [(92,22),(49,70),(16,46)]:wound(x,y,5)
        if key=='pierna':
            line('272025',18,1,18,95)
            for y in range(6,84,8):dot('bd9762',18,y,1)
            for y in (40,52,84):line('685647',27,y,46,y-4)
            if dead:wound(36,48 if name.endswith('I') else 24,5)
        if key=='bota':
            rect('191719',0,31,w,39)
            line('a48261',0,30,w,30)
            line('956951',26,19,44,19)
            if female:
                rect('948271' if dead else 'ca9878',0,0,w,13)
                rect(edge,0,7,w,9)
                dot('e5bc69',32,8,2)
        if key=='mano':
            for x in [9,14,19,29,34,39]:line('593c30',x,18,x+1,35)
            if dead:wound(23,27,6)
        if key=='sombrero':
            rect('17161c',0,8,w,13)
            line('71543b',0,13,w,13)
            line('b19460' if style else '5d5853',0,17,w,17)
        if key=='clavel':
            for i in range(8,-1,-1):
                a=i*2.35
                cx,cy=10+round(math.cos(a)*i*.67),10+round(math.sin(a)*i*.67)
                dot('662929' if style!=1 else '8e6443',cx,cy,4)
                dot(FLORES[style],cx,cy-1,3)
                line('f5b883' if style!=1 else 'fff2c6',cx-2,cy-3,cx+1,cy-3)
        if key in ('manga','pierna','mano','bota'):
            a=baked(tile,name,dead)
        else:
            a=np.asarray(tile,dtype=float)
        y,x=np.mgrid[:h,:w]
        grain=CLOTH[1][y%128,x%128]
        if key=='falda':
            pleat=(x*math.tau*18/w+.6*np.sin(y*.13))
            a*=np.clip(.83+.25*np.sin(pleat)+.1*np.cos(2*pleat)+.08*grain,.32,1.3)[:,:,None]
            for j in (0,44,69,94):
                a*=(1-.48*np.exp(-((y-j)/4.)**2))[:,:,None]
        elif key=='camisa':
            value=.94+.085*grain+.07*CLOTH[0][y,(x+47)%128]-.35*np.cos((x-34)*math.tau/68)**8
            value-=.32*np.exp(-((y-53)/4)**2)
            a*=value[:,:,None]
        elif key in ('sombrero','cinto'):a*=(.92+grain*.08)[:,:,None]
        result=np.clip(np.round(a/5)*5,0,255).astype('uint8')
        atlas.paste(Image.fromarray(np.pad(result,((1,1),(1,1),(0,0)),mode='edge')),(u-1,v-1))
    return atlas.quantize(192,dither=Image.Dither.NONE).convert('RGB')

class Pilgrim(Actor):
    def __init__(self,female,dead):
        self.dead=dead
        super().__init__(female)
        self.name='Romera' if female else 'Romero'
        if dead:self.name+='Zombi'
        self.disc('medalla','Pecho',(0,1.278,.16 if female else .143),.063,.073,10)
        if female:
            for i in range(5):
                a=i*math.tau/5
                self.disc('clavel','Cabeza',(-.082+.034*math.cos(a),1.826+.031*math.sin(a),.094),.041,.039,6)
            self.disc('clavel','Cabeza',(-.078,1.827,.123),.046,.044,8)
            def frill(p,i):
                r=.94 if i%2 else 1.05
                p[0]*=r
                p[2]*=r
                p[1]+=.024*(i%2)+.055*math.cos(i*math.tau/16)
            def tier(y,r,v,edge=False):
                return (0,y,0,r,r*.96,'Vuelo',v,frill if edge else lambda p,i:None)
            self.tube('falda',16,[
                tier(.987,.2,0),tier(.79,.239,.2),tier(.64,.257,.29),
                tier(.53,.342,.45,True),tier(.534,.29,.48),
                tier(.348,.398,.71,True),tier(.35,.349,.74),
                tier(.157,.456,.984,True),tier(.174,.378,1)],False)
        else:
            self.tube('sombrero',12,[(0,1.958,.014,.078,.099,'Cabeza',0),
                (0,1.944,.014,.098,.113,'Cabeza',.15),(0,1.822,.02,.108,.122,'Cabeza',.66),
                (0,1.819,.02,.222,.223,'Cabeza',.8),(0,1.804,.02,.223,.223,'Cabeza',.9),
                (0,1.806,.02,.085,.098,'Cabeza',1)],'top')
            self.facet('cinto','Pelvis',[(-.154,1.033,.079),(-.231,.71,.13),(-.162,.727,.129),(-.087,1.034,.137)])
            self.facet('cinto','Pelvis',[(-.111,1.023,.133),(-.161,.768,.144),(-.099,.796,.154),(-.055,1.014,.146)])

    def pose(self,walking,phase):
        return super().pose(walking,phase) if self.dead else Officer.pose(self,walking,phase)

    def disc(self,part,bone,centre,rx,ry,n):
        x,y,z=centre
        mid=self.vertex((x,y,z+.016),part,(.5,.5),bone)
        back=self.vertex((x,y,z-.029),part,(.5,.5),bone) if part=='clavel' else None
        prev=None
        for i in range(n+1):
            c=math.cos(math.tau*i/n)
            s=math.sin(math.tau*i/n)
            j=self.vertex((x+c*rx,y+s*ry,z),part,(.5+c*.5,.5-s*.5),bone)
            if prev is not None:
                self.faces.append((mid,prev,j))
                if back is not None:self.faces.append((back,j,prev))
            prev=j

    def vertex(self,pos,part,uv,bone):
        if bone=='Vuelo':
            # El vuelo reparte el paso entre las dos piernas, sin abrir una costura central.
            x,y,z=pos
            left=.5+.36*x/math.hypot(x,z)
            swing=min(.95,max(0,(.987-y)*2.65))
            shin=min(.63,max(0,(.56-y)*1.75))
            index=super().vertex(pos,part,uv,'Pelvis')
            _,_,ids,weights=self.vertices[index]
            names=['MusloI','MusloD','PiernaI','PiernaD' if shin else 'Pelvis']
            ids[:]=[list(self.bones).index(k) for k in names]
            if shin:
                weights[:]=[(1-shin)*left,(1-shin)*(1-left),shin*left,shin*(1-left)]
            else:
                weights[:]=[swing*left,swing*(1-left),0,1-swing]
            return index
        if part=='tela' and bone=='Cabeza':part,uv='sombrero',(uv[0],uv[1]*.28)
        if self.woman:
            if part.startswith('pierna'):
                # The skirt occupies the former trouser section of the atlas.
                x,y,z=pos
                part='cuello'
                pos=(x*.89,y,z*.76)
            if part.startswith('manga'):
                x,y,z=pos
                if uv[1]>.62:
                    a=(self.sh+.175 if y>1.1 else self.sh+.25)*(1 if x>0 else -1)
                    pos=(a+(x-a)*.74,y,z)
        return super().vertex(pos,part,uv,bone)

if __name__=='__main__':
    FOLDER.mkdir(exist_ok=True)
    for female in (False,True):
        for dead in (False,True):
            textures=[traje(female,dead,j) for j in range(3)]
            UV.update(EXTRA,falda=FALDA)
            actor=Pilgrim(female,dead)
            for key in [*EXTRA,'falda']:del UV[key]
            actor.export(textures[0],FOLDER,'Acecho' if dead else 'Guardia')
            for j in (1,2):textures[j].save(FOLDER/(actor.name+STYLE[female][j]+'.png'))
