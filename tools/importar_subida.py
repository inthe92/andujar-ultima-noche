#!/usr/bin/env python3
"""La llama con rostro de las carretas de «La Subida», sin el magenta de la lámina.

La lámina completa se queda fuera del repositorio.

  python3 tools/importar_subida.py LAMINA.jpg
"""
from pathlib import Path
import sys
from PIL import Image
DESTINO=Path(__file__).resolve().parents[1]/'noche/arcade/subida'
LLAMA=(1525,585,1812,1101) # en la lámina, a 2000 de ancho
TAMANO=(184,330)
def sin_magenta(im):
    """Separa cada punto en pieza y fondo: así el humo pierde el tinte morado."""
    im=im.convert('RGBA');px=im.load()
    for y in range(im.height):
        for x in range(im.width):
            r,g,b,_=px[x,y];m=min(r,b)-g
            if m<=14:continue
            a=1-min(1.,m/238.)
            if a<.22:px[x,y]=(0,0,0,0);continue
            c=[max(0,min(255,round((v-(1-a)*f)/a))) for v,f in ((r,255),(g,0),(b,255))]
            if a<.86:c=[c[1]*.5,c[1],c[1]*.92] # humo
            px[x,y]=(round(min(c[0],c[1]+12)),c[1],round(min(c[2],c[1]+12)),round(255*min(1.,a*1.25)))
    return im
if __name__=='__main__':
    lam=Image.open(sys.argv[1]);k=lam.width/2000.
    sin_magenta(lam.crop([round(v*k) for v in LLAMA])).resize(TAMANO,Image.NEAREST).save(DESTINO/'llama.webp',lossless=True,method=6)
