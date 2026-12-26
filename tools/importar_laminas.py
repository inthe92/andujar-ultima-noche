#!/usr/bin/env python3
"""Láminas pintadas de Sebastián → pantallas de carga, carteles de mapa, carga de la web e icono. Necesita Pillow.

  python3 tools/importar_laminas.py CARPETA
CARPETA contiene plaza, puente, subida, santuario, coop e inicio (.jpg o .png), a tamaño completo.
"""
import sys
from pathlib import Path
from PIL import Image
RAIZ=Path(__file__).resolve().parents[1];SALE=RAIZ/'noche/arcade/recursos_propios'
# Centro del cartel cuadrado, de 0 a 1 a lo ancho.
CENTRO={'plaza':.40,'puente':.50,'subida':.53,'santuario':.50}
def abrir(d,n):
    return Image.open(next(p for p in sorted(d.glob(n+'.*')) if p.suffix.lower() in ('.jpg','.jpeg','.png','.webp'))).convert('RGB')
def main():
    d=Path(sys.argv[1]);(SALE/'carga').mkdir(exist_ok=True)
    for n in ('plaza','puente','subida','santuario','coop','inicio'):
        im=abrir(d,n);im.resize((1920,round(1920*im.height/im.width)),Image.LANCZOS).save(SALE/'carga'/(n+'.webp'),quality=86,method=6)
        if n in CENTRO:
            x=min(max(round(im.width*CENTRO[n]-im.height/2),0),im.width-im.height)
            im.crop((x,0,x+im.height,im.height)).resize((768,768),Image.LANCZOS).save(SALE/'mapas'/(n+'.webp'),quality=88,method=6)
    # La carga de la web, antes de que arranque el motor.
    abrir(d,'inicio').resize((1280,720),Image.LANCZOS).save(RAIZ/'tools/arcade_web/medios/carga.jpg',quality=84,optimize=True,progressive=True)
    # Icono: la cara de cerca, que en pequeño es lo que se lee, con las esquinas del icono anterior.
    im=abrir(d,'inicio');l=round(im.height*.56);x=round(im.width*.498-l/2);y=round(im.height*.045)
    ic=im.crop((x,y,x+l,y+l)).resize((1024,1024),Image.LANCZOS).convert('RGBA')
    v=RAIZ/'noche/arcade/marca/icono_hd.png';ic.putalpha(Image.open(v).convert('RGBA').getchannel('A'));ic.save(v,optimize=True)
    for lado in (16,32,48,180,192,512):
        p=RAIZ/('tools/arcade_web/iconos/icono-%d.png'%lado);j=ic.resize((lado,lado),Image.LANCZOS)
        if Image.open(p).mode=='RGB':f=Image.new('RGBA',j.size,(9,5,5,255));f.alpha_composite(im.crop((x,y,x+l,y+l)).resize(j.size,Image.LANCZOS).convert('RGBA'));j=f.convert('RGB')
        j.save(p,optimize=True)
if __name__=='__main__':main()
