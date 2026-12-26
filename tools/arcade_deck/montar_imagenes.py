#!/usr/bin/env python3
"""Imágenes de la biblioteca de Steam, a partir de las láminas y del logotipo. Necesita Pillow.

  python3 tools/arcade_deck/montar_imagenes.py
Necesita en tools/arcade_deck/steam/ las láminas completas, que no se suben:
  lamina-portada.* (vertical 2:3), lamina-ancha.* y lamina-heroe.* (panorámicas 21:9).
"""
from pathlib import Path
from PIL import Image
RAIZ=Path(__file__).resolve().parents[2];MARCA=RAIZ/'noche/arcade/marca';SALE=Path(__file__).resolve().parent/'steam'
NOCHE=(9,5,5)
def logo(ancho):
    im=Image.open(MARCA/'logo.png').convert('RGBA');im=im.crop(im.getchannel('A').point(lambda a:255*(a>24)).getbbox());return im.resize((ancho,round(im.height*ancho/im.width)),Image.LANCZOS)
def fundido(tam,puntos,vertical=False):
    """Máscara a tramos: [(sitio de 0 a 1, opacidad de 0 a 255)...]."""
    n=tam[1] if vertical else tam[0];m=Image.new('L',(1,n) if vertical else (n,1))
    for i in range(n):
        u=i/(n-1);v=puntos[-1][1]
        for (a,p),(b,q) in zip(puntos,puntos[1:]):
            if a<=u<=b:t=(u-a)/(b-a);t=t*t*(3-2*t);v=p+(q-p)*t;break
        m.putpixel((0,i) if vertical else (i,0),round(v))
    return m.resize(tam)
def lamina(nombre,w,h,alto=.5,zoom=1.,ancho=.5):
    """Lámina propia recortada al formato; alto y ancho dicen qué parte se conserva."""
    for p in SALE.glob('lamina-%s.*'%nombre):
        im=Image.open(p).convert('RGB');k=max(w/im.width,h/im.height)*zoom;im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS);x=round((im.width-w)*ancho);y=round((im.height-h)*alto);return im.crop((x,y,x+w,y+h))
def con_logo(f,ancho,x,y):
    """Logotipo centrado en (x,y)."""
    g=logo(ancho);f=f.convert('RGBA');f.alpha_composite(g,(round(x-g.width/2),round(y-g.height/2)));return f.convert('RGB')
def oscurecer(f,puntos,vertical):
    return Image.composite(f,Image.new('RGB',f.size,NOCHE),fundido(f.size,puntos,vertical))
def main():
    SALE.mkdir(exist_ok=True)
    f=lamina('portada',600,900)
    con_logo(oscurecer(f,[(0,255),(.58,255),(.82,95),(1,40)],True),500,300,742).save(SALE/'portada.jpg',quality=91)
    # El fondo va sin logotipo: Steam pone el suyo encima, en el cielo (ver el instalador).
    lamina('heroe',1920,620,.28).save(SALE/'heroe.jpg',quality=91)
    con_logo(oscurecer(lamina('ancha',920,430,.10,1.,1.),[(0,120),(.45,200),(.7,255),(1,255)],False),500,275,205).save(SALE/'ancha.jpg',quality=91)
    logo(900).save(SALE/'logo.png',optimize=True)
    # La misma idea para la tarjeta que sale al compartir la web.
    con_logo(oscurecer(lamina('ancha',1200,630,.10,1.,1.),[(0,120),(.45,200),(.7,255),(1,255)],False),640,360,300).save(RAIZ/'tools/arcade_web/medios/cartel.jpg',quality=86,optimize=True,progressive=True)
if __name__=='__main__':main()
