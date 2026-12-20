"""Uniforme y rostros de la Policía Nacional para los dos cuerpos de Historia."""
from infectados import Actor, OUT, UV, paint
from PIL import Image, ImageDraw
import numpy as np
from math import sin,cos
import random

FOLDER=OUT/'policia'
# 3 × 5 letters, including the back seam.
FONT={'P':[7,5,7,4,4],'O':[7,5,5,5,7],'L':[4,4,4,4,7],'I':[7,2,2,2,7],
      'C':[7,4,4,4,7],'A':[2,5,7,5,5],'N':[5,7,7,7,5]}
def uniform(female,dead):
    # Reuse the same infected faces, skin and hair on every outfit.
    atlas=paint(female,full=True)
    for name,(u,v,w,h) in UV.items():
        key=name.rstrip('ID')
        if key in ['pelo','melena'] or (dead and key in ['cabeza','cuello','nariz','sombra']):continue
        rng=random.Random(name+str(female))
        tone=dict(camisa='233450',pierna='202e46',manga='30476b',cinto='121521',mano='282835',
                  bota='1b1b26',piel='1c1c26',tela='263552',planta='11101a',punta='151720',
                  nariz='bb805f',cuello='995e49',sombra='724133',cabeza='cb906d' if not female else 'd39d7c')
        tile=Image.new('RGB',(w,h),'#'+tone[key])
        d=ImageDraw.Draw(tile)
        def rect(c,*p):d.rectangle(p,'#'+c)
        def line(c,*p):d.line(p,'#'+c)
        def poly(c,*p):d.polygon(p,'#'+c)
        def blood(x,y,r):
            for c,spread in [('492233',1.25),('5f1421',.84),('831825',.55),('a42d26',.28)]:
                for _ in range(r*r*2):
                    a,b=int(rng.gauss(x,r*spread)),int(rng.gauss(y,r*spread))
                    rect(c,a,b,a+rng.randrange(2),b+rng.randrange(2))
            for j in range(0,r,2):
                a=x+rng.randint(-r,r)
                line('621424',a,y,a+1,y+rng.randint(r,4*r))
        def shield(x,y):
            poly('0d182c',x-6,y,x+6,y,x+6,y+9,x,y+13,x-6,y+9)
            for i,c in enumerate(['dbab50','ffde79','b56f31']):
                line(c,x-4+i,y+2,x+4-i,y+2,x+4-i,y+8,x,y+11-i,x-4+i,y+8,x-4+i,y+2)
            rect('903a2c',x-2,y+4,x+2,y+8)
            rect('f1c766',x,y+4,x,y+8)
            line('ffdc81',x-1,y,x+1,y)
            d.point((x,y-1),'#ffe090')
        def text(x,y,word,sx=1,sy=1,back=False):
            for i,letter in enumerate(word):
                for j,row in enumerate(FONT[letter]):
                    for b in range(3):
                        if not row&(4>>b):continue
                        for z in range(sx):
                            xx=x+(i*4+b)*sx+z
                            if back:xx=1+xx%(w-2)
                            line('e7ede5',xx,y+j*sy,xx,y+(j+1)*sy-1)
        if key in ['camisa','manga','pierna']:
            for _ in range(26):
                x=rng.randrange(w)
                y=rng.choice([rng.randrange(12),rng.randrange(h//2-6,h//2+6),rng.randrange(h-16,h)])
                dx=rng.randrange(4,17)*rng.choice([-1,1])
                dy=rng.randrange(-4,5)
                poly('152134',x,y,x+dx,y+dy,x+dx//2,y+dy//2+3)
                line('455a77',x,y-1,x+dx//2,y+dy//2-1)
        if key=='camisa':
            # Tactical vest, ribs, folded collar and shoulder webbing.
            for x in range(26):
                for a in [x,135-x]:
                    line('121e32',a,6,a,24)
                    line('273954',a,26,a,44)
            text(-13,10,'POLICIA',1,1,True)
            text(-15,17,'NACIONAL',1,1,True)
            for x in (0,109):
                for y in range(28,44,5):
                    rect('101c30',x,y,x+26,y+3)
                    for j in range(0,26,7):rect('2e405b',x+j,y,x+j+5,y+2)
            for x in [33,103]:
                for y in range(13,50,6):
                    rect('101829',x-5,y,x+5,y+4)
                    line('41536b',x-4,y,x+3,y)
            rect('111d30',39,10,97,46)
            rect('243650',41,11,95,44)
            for y in (28,33,38):
                rect('16253a',41,y,95,y+3)
                for x in range(42,95,7):
                    rect('32435a',x,y,x+5,y+2)
                    line('455875',x,y,x+4,y)
            for x in [42,88]:
                rect('0d1626',x,1,x+6,21)
                rect('445a76',x+1,3,x+4,11)
                rect('8b9aaa',x,9,x+5,10)
            poly('101523',54,0,82,0,68,16)
            poly('99664c' if not dead else '605149',60,0,76,0,68,6)
            poly('52688b',52,2,59,0,68,13,56,10)
            poly('465f81',84,2,77,0,68,13,80,10)
            line('111927',68,13,68,43)
            rect('091324',48,13,77,22)
            line('e7ede5',70,14,71,13)
            text(49,16,'POLICIA')
            shield(84,13)
            rect('8594a8',53,24,67,25)
            for i in [55,57,58,61,64,66]:line('303b53',i,24,i,25)
            # Radio, coiled lead and three small pouches.
            line('0c1220',47,10,43,16,44,21,49,26,50,35)
            rect('0d1524',44,30,54,46)
            rect('637884',45,32,53,35)
            rect('2bdbac',46,33,47,34)
            for y in [37,39,41]:line('465972',46,y,52,y)
            for x in [57,70,83]:
                rect('0e1828',x,35,x+11,48)
                rect('26364c',x+1,36,x+10,46)
                rect('3c5169',x,35,x+10,39)
                rect('a1a1a5',x+4,38,x+5,39)
            if dead:
                blood(78 if female else 57,6,6)
                blood(95 if female else 40,30,5)
                blood(11,17,6)
                for j in range(3):
                    x=68+j*5
                    line('654044',x-1,36,x+8,26)
                    line('070c17',x,36,x+9,26)
                    line('942130',x+2,35,x+7,29)
        elif key=='manga':
            x=35 if name.endswith('I') else 12
            rect('17243c',0,1,w,7)
            line('697a8c',0,6,w,6)
            rect('0d182c',x-8,10,x+8,29)
            rect('ac2625',x-7,11,x+7,16)
            rect('fbd048',x-7,13,x+7,14)
            shield(x,18)
            for i in range(2):
                line('121f38',x-9+i*18,32,x-9+i*18,53)
            rect('112139',0,72,w,81)
            line('496483',0,72,w,72)
            if dead:
                blood(x,39,5)
                blood(24,70,4)
        elif key=='pierna':
            x=54 if name.endswith('I') else 18
            for y in [13,33]:rect('0b1728',0,y,w,y+3)
            rect('101827',x-10,10,x+10,38)
            rect('2a384f',x-9,11,x+8,35)
            rect('3d4c61',x-10,12,x+9,17)
            rect('101521',x-2,14,x+1,21)
            for y in [43,60]:rect('111924',13,y,58,y+2)
            poly('141b2a',27,41,46,41,48,55,43,66,29,66,24,55)
            poly('303a4d',29,44,44,44,46,54,41,61,31,61,26,54)
            for y in [46,50,54]:line('556078',30,y,42,y)
            if dead and (name.endswith('I')!=female):blood(39,46,7)
        elif key=='bota':
            rect('10121b',0,31,w,39)
            for y in range(3,19,4):
                line('6b6c71',30,y,42,y+2)
                line('575665',42,y,30,y+2)
            line('4c5160',23,25,30,22,44,22,51,25)
            line('484958',0,30,w,30)
        elif key=='cinto':
            for x in range(4,w-7,15):
                rect('363841',x,0,x+10,12)
                rect('10121b',x,4,x+10,13)
                rect('6c6d71',x+4,3,x+6,5)
            rect('818893',70,1,87,12)
            rect('1e2331',72,3,85,10)
            rect('59616a',78,4,80,10)
        elif key=='mano':
            rect('101522',0,0,w,7)
            for x in [9,14,19,29,34,39]:
                line('11141a',x,18,x+1,35)
                rect('454751',x+1,14,x+3,17)
            if dead:blood(23,26,6)
        elif key=='cabeza':
            for sign in [-1,1]:
                def cheek(c,*p):
                    poly(c,*[57+sign*x if not i%2 else x for i,x in enumerate(p)])
                cheek('a56751',14,16,27,15,30,50,9,54,12,47,16,34)
                cheek('dfa780',4,31,16,28,12,35,6,35)
                cheek('905340',3,25,10,21,14,23,10,28,3,28)
                cheek('442a25',2,22,9,19,14,21,8,21,3,24)
                cheek('301d20',3,25,8,23,13,24,9,25)
                rect('d9b795',min(57+4*sign,57+10*sign),25,max(57+4*sign,57+10*sign),26)
                rect('281d1f',56+7*sign,24,58+7*sign,26)
                line('573428',57+4*sign,27,57+9*sign,27)
                cheek('894e3a',1,29,5,34,4,35,1,34)
                cheek('ae7055',4,36,9,39,11,43,8,41)
            poly('8f443e' if female else '824838',49,41,55,39,57,40,59,39,65,41,58,44)
            line('522927',50,41,63,41)
            line('f5b691',54,42,59,42)
            if not female:
                for i in range(260):
                    x,y=rng.randint(39,75),rng.randint(33,54)
                    if y>45 or abs(x-57)>10:line('825847',x,y,x,y+1)
            for i in range(w):
                y=10+rng.randrange(3)+int(max(0,abs(i-57)-12)*.97)
                line('302521',i,0,i,y)
                if i%2:line('44322d',i,0,i-1,y-4)
        a=np.array(tile,dtype=float)
        noise=np.random.default_rng(rng.randrange(10000))
        a+=noise.normal(0,3,(h,w,1))+noise.normal(0,3,((h+2)//3,(w+2)//3,1)).repeat(3,0).repeat(3,1)[:h,:w]
        a=np.clip(np.round(a/5)*5,0,255).astype('uint8')
        atlas.paste(Image.fromarray(np.pad(a,((1,1),(1,1),(0,0)),mode='edge')),(u-1,v-1))
    return atlas.quantize(192,dither=Image.Dither.NONE).convert('RGB')

class Officer(Actor):
    def pose(self,walking,phase):
        wave=sin(phase)
        pace=wave if walking else 0
        r={'Pelvis':(0,-5*pace,pace),'Columna':(1+wave,3*pace,0),'Pecho':(1,6*pace,0),
           'Cuello':(-1,0,0),'Cabeza':(-1,5*wave-4*pace,0)}
        for side,s in zip('ID',[1,-1]):
            r['Muslo'+side]=(-21*s*pace-4,0,1*s)
            r['Pierna'+side]=(6+max(0,s*cos(phase))*28 if walking else 5,0,0)
            r['Pie'+side]=(-4+11*s*pace,0,0)
            r['Brazo'+side]=(5+15*s*pace,0,-15*s)
            r['Antebrazo'+side]=(-9+wave,0,-10*s)
            r['Mano'+side]=(2,0,4*s)
        return self.grounded(r,pace)

if __name__=='__main__':
    FOLDER.mkdir(exist_ok=True)
    for female in (False,True):
        for dead in (False,True):
            model=Actor(female) if dead else Officer(female)
            model.name+='Zombi' if dead else 'Agente'
            model.export(uniform(female,dead),FOLDER,'Acecho' if dead else 'Guardia')
