#!/usr/bin/env python3
"""Recorta la lámina de la Bomba Infernal: pintura del modelo 3D e icono.

Uso: python3 tools/importar_bomba_atomica.py LAMINA.jpg
La lámina completa se queda en local; al juego sólo llegan los dos recortes.
"""
import random,sys
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
D=Path(__file__).resolve().parents[1]/"noche/arcade/recursos_propios"
im=Image.open(sys.argv[1]).convert("RGB").resize((2304,1728),Image.LANCZOS)
random.seed(5)

# --- Pintura: 1024x512, el morro arriba. El alfa 255 marca lo que luce solo.
W,H=1024,512
p=im.crop((0,0,2304,1152)).resize((W,H),Image.BOX)
q=p.load();CHAPA=128
rojo=[im.getpixel((x,y)) for x in range(410,480,3) for y in range(1152+70,1152+190,3)]
rojo=sorted((c for c in rojo if c[0]>130 and c[1]<62 and c[2]<62),key=sum);rojo=rojo[len(rojo)*2//3]
acero=(150,146,142)
def tono(c,k):return tuple(max(0,min(255,int(v*k))) for v in c)
BORDE=102 # aquí empieza la banda de peligro
bajo=[[random.random() for _ in range(33)] for _ in range(9)]
def suave(x,y):
    a=x/W*32;b=y/BORDE*8;i,j=int(a),int(b);u,v=a-i,b-j
    f=lambda r,s:bajo[r%9][s%32]
    return (f(j,i)*(1-u)+f(j,i+1)*u)*(1-v)+(f(j+1,i)*(1-u)+f(j+1,i+1)*u)*v
grano={}
for y in range(BORDE):
    for x in range(W):
        g=grano.setdefault((x//3,y//3),random.random());s=suave(x,y)
        if y<20:c=tono(acero,.70+.45*s+.10*g)
        elif y<26:c=(20,14,14)
        else:
            c=tono(rojo,.86+.30*s+.08*g)
            if g>.985:c=(58,16,12)                 # desconchones
            elif s>.86 and g>.62:c=tono((112,30,20),.8+.4*g)
        q[x,y]=c
for x in range(W):q[x,BORDE-2]=q[x,BORDE-1]=(18,14,12)
a=Image.new("L",(W,H),CHAPA);al=a.load()
for cx in (0,512,1024):
    for y in range(140,262):
        for x in range(max(0,cx-104),min(W,cx+104)):
            r,g,b=q[x,y]
            if r>176 and r-b>96:al[x,y]=255
p=p.quantize(112,Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert("RGBA");p.putalpha(a);p.save(D/"bomba_atomica.png",optimize=True)

# --- Icono: las cuatro bombas pintadas, sin la pared de detrás.
CUERPO=[(147,346),(150,318),(160,280),(175,235),(195,190),(225,140),(254,98),(263,90),(276,70),(292,49),(312,33),(345,18),(385,10),(420,12),
        (456,26),(482,49),(501,78),(511,110),(516,150),(513,195),(503,215),(484,244),(473,264),(446,302),(412,342),(370,376),(332,402),(302,421),(298,432),(278,440)]
COLA=[[(252,430),(263,470),(269,505),(256,526),(196,576),(166,576),(28,482),(20,472),(84,380),(95,374),(168,366)],
      [(272,432),(279,456),(284,522),(268,542),(204,576),(166,576),(10,474),(0,462),(66,368),(80,363),(160,358)]]
F=96;hoja=Image.new("RGBA",(F*4,F))
for i,cola in enumerate((0,1,0,1)):
    c=im.crop((i*576,1152,i*576+576,1728));m=Image.new("L",(576,576));ImageDraw.Draw(m).polygon(CUERPO+COLA[cola],fill=255)
    # Se reduce sin arrastrar el color de la pared al borde.
    pre=Image.composite(c,Image.new("RGB",c.size,(12,8,8)),m).resize((F-4,F-4),Image.BOX)
    m=m.resize((F-4,F-4),Image.BOX).point(lambda v:255 if v>127 else 0)
    celda=Image.new("RGBA",(F,F));celda.paste(pre,(2,2),m)
    borde=celda.getchannel("A").filter(ImageFilter.MaxFilter(3))
    fondo=Image.new("RGBA",(F,F),(12,7,7,255));fondo.putalpha(borde);fondo.alpha_composite(celda)
    hoja.paste(fondo,(i*F,0))
hoja.save(D/"bomba_infernal.png",optimize=True)
