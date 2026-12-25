#!/usr/bin/env python3
"""Recorta las dos láminas de plataformas propulsoras en una sola textura.

Uso: python3 tools/importar_plataformas.py NARANJA.jpg AZUL.jpg
Izquierda, la naranja: impulso de calle. Derecha, la azul: la que más salta, la
que sube a los tejados. Alfa: 128 chapa, 255 fuego.
"""
import colorsys,sys
from pathlib import Path
from PIL import Image
D=Path(__file__).resolve().parents[1]/"noche/arcade/recursos_propios"
N=256
hoja=Image.new("RGBA",(N*2,N));o=hoja.load()
for i,ruta in enumerate(sys.argv[1:3]):
    im=Image.open(ruta).convert("RGB");k=im.width/1932
    R=742*k;c=966*k # hasta el canto del anillo amarillo y negro
    q=im.crop(tuple(int(v) for v in (c-R,c-R,c+R,c+R))).resize((N,N),Image.LANCZOS).load()
    for y in range(N):
        for x in range(N):
            r=((x-N/2+.5)**2+(y-N/2+.5)**2)**.5/(N/2)
            if r>1:continue
            px=q[x,y];h,s,v=colorsys.rgb_to_hsv(*(t/255 for t in px))
            # El amarillo del anillo queda fuera por la distancia al centro.
            fuego=v>.42 and r<.86 and ((s>.72 and h<.125) if i==0 else (s>.45 and .48<h<.70))
            if r>.985:px=tuple(int(t*.35) for t in px)
            o[i*N+x,y]=px+(255 if fuego else 128,)
hoja.save(D/"propulsores.png",optimize=True)
