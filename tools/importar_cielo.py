#!/usr/bin/env python3
"""Prepara el cielo por capas de los mapas del Arcade.

Las láminas completas permanecen locales. Uso:
  python3 tools/importar_cielo.py CARPETA
donde CARPETA contiene cielo, nubarrones, sierra y rayos (.jpg o .png).
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image,ImageFilter
from laminas import clave,cose,sangra
D=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios/cielo';D.mkdir(exist_ok=True)
def lamina(n):
    for e in('.jpg','.jpeg','.png'):
        p=Path(sys.argv[1])/(n+e)
        if p.exists():return p
    raise SystemExit('Falta la lámina '+n)
def guarda(im,n,q=88):im.save(D/(n+'.webp'),quality=q,method=6,exact=True);print(n,im.size,(D/(n+'.webp')).stat().st_size//1024,'KB')
# Cielo: casa consigo mismo en horizontal. La vuelta entera son dos repeticiones.
a=np.asarray(Image.open(lamina('cielo')).convert('RGB')).astype(float);a=a[4:-4,4:-4]
W=a.shape[1];o=round(W*.16);f=np.linspace(0,1,o)[None,:,None];f=f*f*(3-2*f)
c=cose(a,o,W-o);d=a[:,:W-o].copy();d[:,:o]=a[:,W-o:]*(1-f)+a[:,:o]*f
# La costura buena entre nubes y el fundido, a medias: ni raya ni fantasma.
c=c*.5+d*.5
guarda(Image.fromarray(c.clip(0,255).astype('uint8')).resize((2048,1280),Image.LANCZOS),'boveda',90)
# Sierra: el mismo encaje, recortada por donde acaba el monte.
s=clave(lamina('sierra'),True);b=np.asarray(s).astype(float);b=b[int(b.shape[0]*.54):-4,4:-4]
W=b.shape[1];o=round(W*.10)
r=cose(b,o,W-o);s=sangra(Image.fromarray(r.clip(0,255).astype('uint8')),10)
guarda(s.resize((1536,round(s.height*1536/s.width)),Image.LANCZOS),'sierra')
# Nubarrones: seis casillas de 512; humo con borde suave, sin el verde.
im=Image.open(lamina('nubarrones')).convert('RGB');W,H=im.size;hoja=Image.new('RGBA',(1536,1024))
for k in range(6):
    i,j=k%3,k//3;m=9
    q=np.asarray(im.crop((round(i*W/3)+m,round(j*H/2)+m,round((i+1)*W/3)-m,round((j+1)*H/2)-m))).astype(float)
    R,G,B=q[...,0],q[...,1],q[...,2];v=np.clip((G-np.maximum(R,B)*1.03)/215.,0,1);al=np.clip(1-v*1.12,0,1)
    # Se resta el fondo: queda el color propio del humo.
    q=np.stack([R,np.minimum((G-255*(1-al))/np.maximum(al,.05),np.maximum(R,B)/np.maximum(al,.05)*.8),B],-1);q[...,0]/=np.maximum(al,.35);q[...,2]/=np.maximum(al,.35)
    # En el humo translúcido no puede quedar verde: ahí no hay fuego.
    fino=np.clip((.97-al)/.10,0,1);q[...,1]+=(np.minimum(q[...,1],np.maximum(q[...,0]*.36,q[...,2]))-q[...,1])*fino
    al=np.where(al<.06,0,al);t=Image.fromarray(np.concatenate([q,al[...,None]*255],-1).clip(0,255).astype('uint8'))
    ca=np.asarray(t)[...,3]>40;y,x=np.where(ca);t=t.crop((x.min(),y.min(),x.max()+1,y.max()+1));z=min(488/t.width,488/t.height);t=t.resize((round(t.width*z),round(t.height*z)),Image.LANCZOS)
    print('nube',k,round(t.width/512,3),round(t.height/512,3));hoja.alpha_composite(t,(i*512+(512-t.width)//2,j*512+(512-t.height)//2))
guarda(sangra(hoja,8),'nubarrones')
# Rayos: sobre negro, así que se suman. Cuatro casillas.
r=Image.open(lamina('rayos')).convert('RGB');W,H=r.size;hoja=Image.new('RGB',(1536,1024))
for k in range(4):
    t=r.crop((round(k*W/4)+4,round(H*.055),round((k+1)*W/4)-4,round(H*.975)));q=np.asarray(t).astype(float);q=np.clip(q-14,0,None)*255/241
    # Los bordes de la casilla, a cero: nada de resplandor cortado.
    h,w=q.shape[:2];q*=np.minimum(np.minimum(np.arange(w),np.arange(w)[::-1])/26.,1)[None,:,None];q*=np.minimum(np.minimum(np.arange(h)/14.,np.arange(h)[::-1]/14.),1)[:,None,None]
    hoja.paste(Image.fromarray(q.astype('uint8')).resize((384,1024),Image.LANCZOS),(k*384,0))
guarda(hoja,'rayos')
