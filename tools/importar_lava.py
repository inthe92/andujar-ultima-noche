#!/usr/bin/env python3
"""Prepara la lava de todos los mapas del Arcade.

Las láminas completas permanecen locales. Uso:
  python3 tools/importar_lava.py CARPETA
donde CARPETA contiene lava y salpicaduras (.jpg o .png).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from laminas import clave,hoja,cose
D=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios/lava';D.mkdir(exist_ok=True)
def lamina(n):
    for e in('.jpg','.jpeg','.png'):
        p=Path(sys.argv[1])/(n+e)
        if p.exists():return p
    raise SystemExit('Falta la lámina '+n)
im=Image.open(lamina('lava')).convert('RGB');e=im.width/1932
# corriente, costra y orilla se repiten; la caída aún no tiene sitio en ningún mapa.
for n,caja in(('corriente',(3,3,962,962)),('costra',(970,3,1928,962)),('orilla',(970,970,1928,1928))):
    a=np.asarray(im.crop(tuple(round(v*e) for v in caja))).astype(float);o=round(80*e)
    a=cose(a,o);a=cose(a.transpose(1,0,2),o).transpose(1,0,2)
    print(n,a.shape);Image.fromarray(a.clip(0,255).astype('uint8')).resize((768,768),Image.LANCZOS).save(D/(n+'.webp'),quality=88,method=6)
# Las burbujas traen pintado su charco: queda por debajo del nivel de la lava.
s=np.asarray(clave(lamina('salpicaduras'),True)).astype(float)
# En la lava el verde nunca manda: fuera el resto del fondo entre las gotas.
s[...,1]=np.minimum(s[...,1],34+np.clip(s[...,0]-120,0,None)*1.45)
hoja(Image.fromarray(s.astype('uint8')),4,2,(384,384),D/'salpicaduras.webp')
