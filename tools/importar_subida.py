#!/usr/bin/env python3
"""Láminas de la carreta de «La Subida»: piezas sin el magenta y materiales.

Las láminas completas se quedan fuera del repositorio.

  python3 tools/importar_subida.py piezas LAMINA.jpg
  python3 tools/importar_subida.py materiales LAMINA.jpg
  python3 tools/importar_subida.py linces LAMINA.jpg
"""
from pathlib import Path
import sys
from PIL import Image
DESTINO=Path(__file__).resolve().parents[1]/'noche/arcade/subida'
# Caja en la lámina (a 2000 de ancho), sitio en la hoja y escala.
PIEZAS={
 'rueda':((78,29,588,539),(4,4)),
 'canon':((1390,110,1946,502),(338,4)),
 'boca':((836,138,1164,466),(700,4)),
 'sudario':((112,598,554,1100),(4,338)),
 'estela':((852,594,1148,1098),(294,338)),
 'llama':((1525,585,1812,1101),(490,338)),
}
HOJA=(914,666);ESCALA=.64
MATERIALES=['obsidiana','basalto','hueso','lino']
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
def piezas(ruta):
    lam=Image.open(ruta);k=lam.width/2000.;hoja=Image.new('RGBA',HOJA,(0,0,0,0))
    for nombre,(caja,sitio) in PIEZAS.items():
        t=sin_magenta(lam.crop([round(v*k) for v in caja]))
        t=t.resize((round((caja[2]-caja[0])*ESCALA),round((caja[3]-caja[1])*ESCALA)),Image.NEAREST)
        hoja.paste(t,sitio);print(nombre,(*sitio,*t.size))
    hoja.save(DESTINO/'carreta.webp',lossless=True,method=6)
def materiales(ruta):
    lam=Image.open(ruta).convert('RGB');m=lam.width//2
    for i,nombre in enumerate(MATERIALES):
        x,y=i%2*m,i//2*m;lam.crop((x+3,y+3,x+m-3,y+m-3)).resize((512,512),Image.LANCZOS).save(DESTINO/f'{nombre}.webp',quality=90,method=6)
CUADRO=(400,336) # seis cuadros de galope, en 3x2
def linces(ruta):
    lam=Image.open(ruta).convert('RGB');w=lam.width/3.;h=lam.height/2.;hoja=Image.new('RGBA',(CUADRO[0]*3,CUADRO[1]*2),(0,0,0,0))
    for i in range(6):
        x,y=i%3,i//3;t=sin_magenta(lam.crop((round(x*w)+4,round(y*h)+4,round((x+1)*w)-4,round((y+1)*h)-4)).resize(CUADRO,Image.NEAREST))
        # Las plumas tiran a morado: son macizas, no humo.
        t.putdata([(max(0,r-8),g,b,255) if v>150 and max(r,g,b)<96 else (r,g,b,v) for r,g,b,v in t.getdata()])
        # Al humo le queda lila del fondo: lo claro no pasa de su verde.
        t.putdata([(min(r,round(g*.62)),g,min(b,round(g*.98)),v) if g>80 and r>g*.8 and b>g*1.04 else (r,g,b,v) for r,g,b,v in t.getdata()])
        hoja.paste(t,(x*CUADRO[0],y*CUADRO[1]))
    hoja.save(DESTINO/'lince_espalda.webp',lossless=True,method=6)
if __name__=='__main__':{'piezas':piezas,'materiales':materiales,'linces':linces}[sys.argv[1]](sys.argv[2])
