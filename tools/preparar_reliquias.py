#!/usr/bin/env python3
"""Recorta la lámina de doce reliquias (fondo verde, 4x3) y prepara el fondo de La Taberna.
Necesita Pillow y NumPy. Las láminas completas no se versionan.
Usar: python3 tools/preparar_reliquias.py lámina-iconos.png fondo-taberna.png
      python3 tools/preparar_reliquias.py --mas lámina-iconos-2.jpg reliquias_2.png
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image

C=144 # tamaño real de cada dibujo: la lámina trae cada píxel ampliado
out=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'

def reliquias(ruta,nombre='reliquias.png'):
 im=Image.open(ruta).convert('RGB')
 if im.size!=(C*8,C*6):im=im.resize((C*8,C*6),Image.LANCZOS)
 im=np.asarray(im).astype(float);r,g,b=im[...,0],im[...,1],im[...,2]
 verde=g-np.maximum(r,b)
 k=np.clip(verde/np.percentile(verde,90),0,1);k[k<.10]=0
 a=1-k;sa=np.maximum(a,.05)
 r,g,b=r/sa,(g-k*255)/sa,b/sa
 # El resplandor pintado sobre verde vuelve a ser naranja, y el humo, gris.
 g=np.where(k>0,np.minimum(g,.62*r+.38*b),g)
 p=np.stack([r*a,g*a,b*a,a],-1).reshape(C*3,2,C*4,2,4).mean((1,3))
 al=p[...,3];p=np.concatenate([(p[...,:3]/np.maximum(al,.01)[...,None]).clip(0,255),np.full(al.shape+(1,),255.)],-1).astype('uint8')
 p[al<.55]=0
 atlas=Image.new('RGBA',(C*4,C*3))
 for i in range(12):
  x,y=(i%4)*C,(i//4)*C;c=Image.fromarray(p[y:y+C,x:x+C]);c=c.crop(c.getbbox())
  atlas.paste(c,(x+(C-c.width)//2,y+(C-c.height)//2))
 atlas.save(out/nombre,optimize=True)

def taberna(ruta):
 Image.open(ruta).convert('RGB').resize((1280,720),Image.LANCZOS).save(out/'taberna.webp',quality=88,method=6)

if __name__=='__main__':
 if sys.argv[1]=='--mas':reliquias(sys.argv[2],sys.argv[3])
 else:reliquias(sys.argv[1]);taberna(sys.argv[2])
