#!/usr/bin/env python3
"""Prepara las texturas del mapa del Puente Romano.

Las láminas completas permanecen locales. Uso:
  python3 tools/importar_puente.py CARPETA
donde CARPETA contiene piedra, arboles, casas, objetos y portada (.jpg o .png).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from laminas import clave,sangra,hoja,cose
R=Path(__file__).resolve().parents[1]/'noche/arcade';D=R/'puente';D.mkdir(exist_ok=True)
def lamina(n):
    for e in('.jpg','.jpeg','.png'):
        p=Path(sys.argv[1])/(n+e)
        if p.exists():return p
    raise SystemExit('Falta la lámina '+n)
# Cuatro materiales en una lámina, cada uno hecho para repetirse.
im=Image.open(lamina('piedra')).convert('RGB');e=im.width/1932
for n,caja,o in(('sillares',(4,4,958,958),60),('zocalo',(974,4,1928,958),60),('calzada',(2,972,960,1926),44),('arena',(976,972,1866,1926),90)):
    a=np.asarray(im.crop(tuple(round(v*e) for v in caja))).astype(float)
    a=cose(a,round(o*e));a=cose(a.transpose(1,0,2),round(o*e)).transpose(1,0,2)
    print(n,a.shape);Image.fromarray(a.clip(0,255).astype('uint8')).resize((768,768),Image.LANCZOS).save(D/(n+'.webp'),quality=88,method=6)
hoja(clave(lamina('arboles'),False),4,2,(512,512),D/'arboles.webp')
hoja(clave(lamina('objetos'),True),3,2,(512,512),D/'objetos.webp')
c=clave(lamina('casas'),False);out=Image.new('RGB',(1536,1312))
for k,(x,y,x1,y1) in enumerate(((74,225,928,926),(1006,225,1856,926),(74,1158,928,1858),(1004,1158,1858,1858))):
    q=sangra(c.crop(tuple(round(v*e) for v in(x,y,x1,y1))),70).convert('RGB').resize((768,656),Image.LANCZOS);out.paste(q,(k%2*768,k//2*656))
out.save(D/'casas.webp',quality=88,method=6)
# Cartel de elegir mapa: el sauce, el arco y la rotura.
p=Image.open(lamina('portada')).convert('RGB');k=p.height/1125
p.crop((round(172*k),0,round(172*k)+p.height,p.height)).resize((768,768),Image.LANCZOS).save(R/'recursos_propios/mapas/puente.webp',quality=86,method=6)
