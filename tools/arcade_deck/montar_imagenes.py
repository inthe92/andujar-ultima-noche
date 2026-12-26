#!/usr/bin/env python3
"""Imágenes de la biblioteca de Steam, a partir del arte de marca. Necesita Pillow.

  python3 tools/arcade_deck/montar_imagenes.py
Si hay una lámina propia (tools/arcade_deck/steam/lamina-{portada,ancha,heroe}.*) se usa esa.
"""
from pathlib import Path
from PIL import Image,ImageDraw,ImageFilter
RAIZ=Path(__file__).resolve().parents[2];MARCA=RAIZ/'noche/arcade/marca';SALE=Path(__file__).resolve().parent/'steam'
NOCHE=(9,5,5)
def retrato():
    # El icono, sin sus esquinas redondeadas.
    im=Image.open(MARCA/'icono_hd.png').convert('RGBA');f=Image.new('RGBA',im.size,NOCHE+(255,));f.alpha_composite(im);return f.convert('RGB')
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
def cielo(w,h):
    # El propio incendio del retrato, desenfocado, de fondo.
    f=retrato().crop((60,120,964,560)).resize((w,h),Image.LANCZOS).filter(ImageFilter.GaussianBlur(w/28));return Image.blend(f,Image.new('RGB',(w,h),NOCHE),.45)
def lamina(nombre,w,h):
    for p in SALE.glob('lamina-%s.*'%nombre):
        im=Image.open(p).convert('RGB');k=max(w/im.width,h/im.height);im=im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS);x=(im.width-w)//2;y=(im.height-h)//2;return im.crop((x,y,x+w,y+h))
def poner(f,r,x,y,m):f.paste(r,(x,y),m)
def main():
    SALE.mkdir(exist_ok=True)
    # Portada vertical: el retrato entero abajo y el humo por arriba.
    f=lamina('portada',600,900)
    if f is None:
        f=cielo(600,900);r=retrato().crop((81,0,951,992)).resize((600,684),Image.LANCZOS);poner(f,r,0,216,fundido((600,684),[(0,0),(.16,255),(1,255)],True))
    f.save(SALE/'portada.jpg',quality=90)
    for nombre,w,h,alto,x,con in [('ancha',920,430,620,440,430),('heroe',1920,620,1150,900,0)]:
        f=lamina(nombre,w,h)
        if f is None:
            f=cielo(w,h);r=retrato().crop((30,14,994,770));r=r.resize((round(alto*964/756*.78),round(alto*.78)),Image.LANCZOS).crop((0,0,round(alto*964/756*.78),h));m=fundido(r.size,[(0,0),(.22,255),(.84,255),(1,0)]);poner(f,r,x,0,m)
            f=Image.composite(f,Image.new('RGB',(w,h),NOCHE),fundido((w,h),[(0,255),(.7,255),(1,120)],True))
            if con:g=logo(con);f=f.convert('RGBA');f.alpha_composite(g,(24,(h-g.height)//2));f=f.convert('RGB')
        f.save(SALE/('%s.jpg'%nombre),quality=90)
    logo(900).save(SALE/'logo.png',optimize=True)
if __name__=='__main__':main()
