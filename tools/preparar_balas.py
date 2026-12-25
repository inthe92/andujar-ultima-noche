#!/usr/bin/env python3
"""Atlas de las lluvias de los jefes: 4 fotogramas por fila, celdas de 128 px.

Uso: preparar_balas.py lámina_balas lámina_aro_e_impacto
Filas: calavera, ojo, alma de hielo, ola de lava, aro de aviso e impacto.
Las láminas originales (fondo verde) se quedan en local.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
C=128
SALIDA=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios/balas_jefes.png'
# Altura de la celda (0 a 1) que debe caer en el centro de la bala.
CENTRO=[.60,.62,.505,.43,.5,.5]

def recortar(im,gris):
 a=np.asarray(im.convert('RGB')).astype(np.float32)/255
 r,g,b=a[...,0],a[...,1],a[...,2]
 if gris:
  # Gris mezclado con verde puro: la mezcla se despeja exacta.
  v=(r+b)*.5;alfa=np.clip(1-(g-v),0,1);c=np.where(alfa>.02,v/np.maximum(alfa,.02),0)
  rgb=np.repeat(np.clip(c,0,1)[...,None],3,2)
 else:
  m=np.maximum(r,b);alfa=np.clip(1-(g-m)*1.6,0,1)
  rgb=np.stack([r,np.minimum(g,m),b],-1)
 alfa=np.where(alfa<.12,0,alfa)
 return rgb,alfa

def celda(rgb,alfa,x,y,lado,centro):
 # Se aísla la celda antes de desplazarla, para no traer la fila vecina.
 p=np.zeros((lado,lado,4),np.float32);t=np.concatenate([rgb*alfa[...,None],alfa[...,None]],-1)[y:y+lado,x:x+lado]
 d=round((centro-.5)*lado)
 if d>=0:p[:lado-d]=t[d:]
 else:p[-d:]=t[:lado+d]
 capas=[np.asarray(Image.fromarray(p[...,k]).resize((C,C),Image.BOX)) for k in range(4)]
 q=np.stack(capas,-1);A=q[...,3:]
 q[...,:3]=np.where(A>.01,q[...,:3]/np.maximum(A,.01),0)
 return q

def main(balas,aro):
 hoja=np.zeros((C*6,C*4,4),np.float32)
 for ruta,filas,base,gris in ((balas,4,0,False),(aro,2,4,True)):
  im=Image.open(ruta);rgb,alfa=recortar(im,gris);lado=im.width//4
  for f in range(filas):
   for k in range(4):
    q=celda(rgb,alfa,k*lado,f*(im.height//filas),lado,CENTRO[base+f])
    if gris:q[...,3]=q[...,3]/max(.35,q[...,3].max())
    # Borde duro, como el resto del arte.
    q[...,3]=(q[...,3]>(.5 if not gris else .42)).astype(np.float32)
    hoja[(base+f)*C:(base+f+1)*C,k*C:(k+1)*C]=q
 Image.fromarray((np.clip(hoja,0,1)*255+.5).astype(np.uint8),'RGBA').save(SALIDA,optimize=True)
 print(SALIDA.name,hoja.shape[1],hoja.shape[0],SALIDA.stat().st_size//1024,'KB')

if __name__=='__main__':main(*sys.argv[1:3])
