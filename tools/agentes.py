"""Uniforme y rostros de la Policía Nacional para los dos cuerpos de Historia."""
from infectados import Actor, OUT, UV, paint
from PIL import Image, ImageDraw
import numpy as np
from math import sin,cos
import random

# These 3 monochrome lookup tables are baked offline. A single albedo atlas
# carries all lighting detail into the game, including fabric and leather grain.
from pathlib import Path
CLOTH=(np.fromfile(Path(__file__).with_name('tejidos.bin'),np.uint8).reshape(3,128,128).astype(float)-128)/39

def baked(tile,name,dead):
    rgb=np.asarray(tile,dtype=float)
    h,w,_=rgb.shape
    y,x=np.mgrid[:h,:w].astype(float)
    part=name.rstrip('ID')
    right=name.endswith('D')
    # Colour thresholds protect the badge, lettering and flag from the navy dye.
    red,green,blue=rgb.transpose(2,0,1)
    fabric=(blue>red)&(blue<166)
    def g(z,r):
        return np.exp(-.5*(z/r)**2)
    def fold(x0,y0,dx,dy,depth,width):
        t=np.clip(((x-x0)*dx+(y-y0)*dy)/(dx**2+dy**2),0,1)
        z=y-y0-dy*t-width*np.sin(t*np.pi)
        edge=np.sin(t*np.pi)**.64
        return depth*edge*(.66*g(z+1.55*width,width)-g(z,width*.85))
    # Reference patches on the photographed cotton, seam and leather samples.
    fine=CLOTH[1][(y.astype(int)+31)%128,x.astype(int)%128]
    leather=CLOTH[2][(y.astype(int)+15)%128,(x.astype(int)+11)%128]
    seam=CLOTH[0][(y*.83).astype(int)%128,((x-w*.25)*.92+52).astype(int)%128]
    crease=CLOTH[0][((y*1.14+28)%128).astype(int),((x*.65+65)%126).astype(int)]
    if part in ['camisa','manga','pierna','cuello','tela','bota','mano','piel','cinto']:
        light=np.ones_like(y)
        grain=fine*.065
        if part in ['camisa','manga','pierna','tela']:
            rgb[fabric]*=np.array([.78,.76,.70])
            rgb[fabric]+=np.array([2,3,6])
            if part=='camisa':
                # Broad contact shadows under the collar, straps, vest and belt.
                light+=.17*g(y-6,5)-.28*g(y-1,4)-.36*g(y-49,1.4)-.39*g(y-58,2)
                light-=.36*(g(x-33,6)+g(x-103,6))
                light+=.20*g(x-60,18)*g(y-25,17)
                for q in (10,24,34,40,47):
                    light+=.16*g(y-q+.9,.64)-.18*g(y-q-.65,.7)
                for q in (41,54,67,81,94):
                    light+=.21*(g(x-q,.68)-g(x-q-1,.85))*g(y-41,7)
                grain+=.09*crease
            elif part=='pierna':
                light+=.18*g(x-34,8)-.3*g(x-5,10)-.48*g(y-5,6)-.35*g(y-94,5)
                for args in [(21,9,26,10,.63,2),(22,18,19,-3,.43,1),(24,35,23,9,.65,2.1),
                             (27,39,20,1,.65,1),(22,56,36,13,.83,2),(9,64,28,5,.64,1.4),
                             (25,70,26,-6,.62,1.7),(27,81,29,-5,.55,2),(18,84,38,7,.82,1.6),
                             (25,92,25,-5,.73,1.1),(2,40,18,6,.45,1.5),(49,72,17,5,.5,1.4)]:
                    light+=fold(*args)
                grain+=seam*.17
            elif part=='manga':
                light+=.28*g(y-9,6)-.24*g(y-38,4)-.28*g(y-74,4)
                light-=.46*g(x-(34 if right else 13),5)
                for args in [(11,14,24,10,.53,1.8),(15,26,24,-6,.6,1.6),(10,32,28,10,.81,1.5),
                             (12,38,23,8,.93,2.1),(9,49,32,-7,.89,2),(9,55,33,-7,.54,1.5),
                             (16,63,18,6,.68,1.8),(3,72,36,-4,.79,1.2),(32,34,14,6,.62,1.7)]:
                    light+=fold(*args)
                grain+=.15*crease
            else:
                grain+=.1*seam
        else:
            grain=leather*.17
            if part=='bota':
                light+=1.3*g(x-33,10)*g(y-24,2.2)+.55*g(y-7,1)-.55*g(y-20,2)
                light+=fold(4,14,22,4,.72,1.3)+fold(49,16,15,-3,.74,1.3)
            if part=='mano':light+=.62*g(y-16,3)-.4*g(y-9,2)
            if part=='cinto':light+=.55*g(y-2,1.1)-.33*g(y-11,1.4)
        scale=np.clip(light+grain,.22,1.78)
        rgb*=np.where(fabric,scale,.65+.35*scale)[:,:,None]
        if dead:
            blood=(red>blue*1.6)&(red>green*2.)&(red<200)
            rgb[blood]*=[.79,.82,.8]
            if part in ['pierna','manga','camisa','bota']:
                soil=(g(y-h+6,h*.16)*(.54+.35*seam+.22*leather)+.15*crease).clip(0,1)
                rgb+=soil[:,:,None]*[23,13,6]
    elif part=='cabeza':
        sun=1+.09*g(x-57,10)-.17*g(y-51,5)-.11*g(y-11,3)
        for side in (-1,1):
            sun-=.21*g(x-57-side*8,6)*g(y-23,2)
            sun-=.16*g(x-57-side*12,4)*g(y-37,5)
        rgb*=sun[:,:,None]
        if not dead:rgb*=np.array([.88,.91,.93])
    return np.clip(rgb,0,255)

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
        def text(x,y,word,back=False):
            for letter in word:
                small=not back and letter in "ILCO"
                mask=dict(I=[4,4,4,4,4],L=[4,4,4,4,6],C=[6,4,4,4,6],O=[6,5,5,5,6])
                for j,row in enumerate(mask[letter] if small else FONT[letter]):
                    for b in range(3):
                        if row&(4>>b):
                            xx=1+(x+b)%(w-2) if back else x+b
                            d.point((xx,y+j),'#ccd5d5' if back else '#a7b3b9')
                x+=4 if not small or letter=="O" else 2 if letter=="I" else 3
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
            text(-13,10,'POLICIA',True)
            text(-15,17,'NACIONAL',True)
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
            poly('27364b',52,2,59,0,68,13,56,10)
            line('5d7087',58,1,56,9,65,11)
            poly('283a51',84,2,77,0,68,13,80,10)
            line('657486',77,1,79,9,71,11)
            line('8991a1',68,7,68,11)
            line('111927',68,13,68,43)
            # Reflective two-line mark and flag, radiused plate carrier.
            for q in [39,93]:
                for j in range(12,44,2):line('677486',q,j,q+1,j)
            rect('101b2c',45,13,74,28)
            text(48,14,'POLICIA')
            text(46,20,'NACIONAL')
            shield(82,14)
            line('a5212d',48,26,70,26)
            line('ecb34b',48,27,70,27)
            line('a5212d',48,28,70,28)
            for x in (74,90):
                line('47556f',x,12,x,26)
                line('081326',x+1,12,x+1,26)
            rect('8594a8',75,30,87,31)
            for i in [76,78,79,82,84,86]:line('303b53',i,30,i,31)
            for x in (0,121):
                rect('b5242b',x,23,x+14,25)
                line('f0b949',x,24,x+14,24)
            # Radio, coiled lead and three small pouches.
            line('0c1220',47,10,42,16,42,21,44,27,48,35)
            rect('0a121d',42,4,51,13)
            for j in [6,8,10]:line('4e5e6f',44,j,49,j)
            line('324457',44,12,48,12)
            rect('0d1524',44,30,54,46)
            rect('637884',45,32,53,35)
            rect('2bdbac',46,33,47,34)
            for y in [37,39,41]:line('465972',46,y,52,y)
            for x in [57,70,83]:
                rect('0e1828',x,35,x+11,48)
                rect('26364c',x+1,36,x+10,46)
                rect('3c5169',x,35,x+10,39)
                rect('a1a1a5',x+4,38,x+5,39)
                line('141d2a',x+1,45,x+10,45)
                line('5a6477',x+1,40,x+10,40)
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
            # Reinforced fabric over the knee, no rigid external pads.
            for yy in (42,62):
                line('141e30',23,yy,37,yy+2,49,yy)
                line('384762',23,yy+1,37,yy+3,49,yy+1)
            line('111b2c',x,39,x-1,93)
            line('4a5b74',x+1,39,x,93)
            for yy in range(41,93,3):d.point((x,yy),'#6b7380')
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
        a=baked(tile,name,dead)
        noise=np.random.default_rng(rng.randrange(10000))
        a+=noise.normal(0,2,(h,w,1))+noise.normal(0,1,((h+2)//3,(w+2)//3,1)).repeat(3,0).repeat(3,1)[:h,:w]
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
