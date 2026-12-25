#!/usr/bin/env python3
"""Rehace la marcha del Romero con el acabado de sus propias poses de ataque.

Vistas 1, 2 y 8: torso de A5 y piernas de A2, moviendo cada pierna entera.
Vistas 3 a 7: el dibujo de marcha original, sin contorno negro y con el color de
sus poses de ataque. Parte siempre de los PNG originales del commit ORIGEN, así
que repetirlo da el mismo resultado. Necesita Pillow y numpy.
"""
from pathlib import Path
import io, json, subprocess
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
BASE='noche/arcade/recursos_propios/'
ORIGEN='4fb066b'
ALTO,ANCHO,PIE_X,PIE_Y=240,300,150,235
CINTURA=141 # fila donde el cinturón de A5 pasa a las piernas de A2
SEPARA=146  # columna entre las dos piernas de A2
SUELO=234   # última fila de la bota apoyada en A2
CICLO=[(0,7,1),(None,0,0),(1,7,1),(None,0,0)] # pierna que sube, cuánto, y torso

def git(ruta):return subprocess.run(['git','show',f'{ORIGEN}:{BASE}{ruta}'],cwd=ROOT,check=True,stdout=subprocess.PIPE).stdout
ANTES=json.loads(git('romero.json'))

def lienzo(nombre):
 f=ANTES['files'][nombre]
 a=np.array(Image.open(io.BytesIO(git(f['file']))).convert('RGBA'))[:f['h'],:f['w']]
 c=np.zeros((ALTO,ANCHO,4),np.uint8);y,x=PIE_Y-f['oy'],PIE_X-f['ox']
 c[y:y+a.shape[0],x:x+a.shape[1]]=a
 return c

def sobre(fondo,capa):
 m=capa[...,3]>127;fondo[m]=capa[m];return fondo

def cadera(c):return 115+np.nonzero(c[130:138,115:185,3]>128)[1].mean()

def piernas(sube,cuanto,junta):
 src=lienzo('A2_F');out=np.zeros_like(src)
 for lado in (0,1):
  p=np.zeros_like(src)
  for y in range(CINTURA,ALTO):
   # A la derecha, hasta la rodilla, queda fuera la escopeta que cuelga en A2.
   x0,x1=(100,SEPARA) if lado==0 else (SEPARA,183 if y<178 else 204)
   p[y,x0:x1]=src[y,x0:x1]
  q=np.zeros_like(p);fondo=np.nonzero(p[...,3].any(1))[0].max()
  # La pierna que sostiene el cuerpo llega siempre al suelo.
  s=cuanto if lado==sube else (fondo-SUELO if sube is not None else 0)
  for y in range(CINTURA,fondo+1-s):
   t=(y-CINTURA)/(fondo-s-CINTURA)
   dx=int(round(junta*max(0,(y-160)/75)))*(1 if lado==0 else -1)
   q[y]=np.roll(p[int(round(CINTURA+t*(fondo-CINTURA)))],dx,0)
  out=sobre(q,out) if lado==sube else sobre(out,q)
 return out

def paso(torso,sube,cuanto,alza):
 a=lienzo(torso);l=piernas(sube,cuanto,12 if cuanto else 5)
 l=np.roll(l,int(round(cadera(a)-cadera(lienzo('A2_F')))),1)
 # De A5 quedan el torso, la escopeta baja y el mango de la antorcha.
 a[CINTURA:155,117:180]=0
 for y in range(155,ALTO):a[y,(112 if torso=='A5_F' else 109):]=0
 a[192:]=0
 a=np.roll(a,-alza,0)
 for k in range(alza):l[CINTURA-1-k]=l[CINTURA]
 m=l[...,3]>127;m[:CINTURA]&=a[:CINTURA,:,3]<=127
 # La escopeta pasa por delante de la pierna; el resto, por detrás.
 m[:, :117]&=a[:, :117,3]<=127
 a[m]=l[m];return a

def es_fuego(r,g,b):return (r>200)&(g>95)&(r-b>90)

def vecindad(rgb,peso,nucleo):
 num=np.zeros_like(rgb);den=np.zeros(peso.shape)
 for i in (-1,0,1):
  for j in (-1,0,1):
   p=nucleo[i+1]*nucleo[j+1]
   num+=p*np.roll(rgb*peso[...,None],(i,j),(0,1));den+=p*np.roll(peso,(i,j),(0,1))
 return num/np.maximum(den,1e-6)[...,None],den

def acabado(nombre,ref):
 c=lienzo(nombre);a=c[...,3]>127;rgb=c[...,:3].astype(float);luz=np.array([.3,.59,.11])
 dentro=np.logical_and.reduce([np.roll(a,d,e) for d,e in ((1,0),(-1,0),(1,1),(-1,1))])
 for _ in range(2): # aclara el contorno con el color de al lado
  oscuro=a&(rgb@luz<48);media,n=vecindad(rgb,(a&~oscuro).astype(float),(1,1,1))
  p=np.where(a&~dentro,.62,.34)[...,None];rgb=np.where((oscuro&(n>0))[...,None],rgb*(1-p)+media*p,rgb)
 suave,_=vecindad(rgb,a.astype(float),(1,2,1))
 rgb=np.where(a[...,None],.45*rgb+.55*suave,rgb)
 m=a&~es_fuego(*np.moveaxis(c[...,:3].astype(int),2,0))
 v=(rgb[m]-rgb[m].mean(0))*np.clip(ref.std(0)/rgb[m].std(0),.8,1.2)+ref.mean(0)
 g=(v@luz)[:,None];rgb[m]=g+(v-g)*.9
 c[...,:3]=np.clip(rgb,0,255);return c

def guardar(nombre,c,datos):
 c[c[...,3]==0]=0
 ys,xs=np.nonzero(c[...,3]);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
 Image.fromarray(c[y0:y1,x0:x1]).save(ROOT/BASE/f'romero/{nombre}.png',optimize=True)
 datos['files'][nombre]={'file':f'romero/{nombre}.png','h':int(y1-y0),'ox':int(PIE_X-x0),'oy':int(PIE_Y-y0),'w':int(x1-x0)}

def main():
 ref=np.concatenate([x[x[...,3]>200][:,:3] for x in map(lienzo,('A5_F','A1_F','A2_L'))]).astype(float)
 ref=ref[~es_fuego(*ref.T)]
 destino=ROOT/BASE/'romero.json';datos=json.loads(destino.read_text())
 for i,(sube,cuanto,alza) in enumerate(CICLO,1):
  for vista,torso in (('1','A5_F'),('2','A5_L'),('8','A5_L')):guardar(f'R{i}_{vista}',paso(torso,sube,cuanto,alza),datos)
  for vista in '34567':guardar(f'R{i}_{vista}',acabado(f'R{i}_{vista}',ref),datos)
 datos['nota']='Marcha de frente (vistas 1, 2 y 8) montada con el torso de A5 y las piernas de A2; laterales y espalda, de la hoja de marcha con el acabado de las poses de ataque. Ver tools/igualar_marcha_romero.py. Ataque original frontal y 3/4, lateral izquierdo reflejado, de espaldas usa marcha. Dolor frontal y seis etapas de muerte originales, última brasas y cenizas.'
 destino.write_text(json.dumps(datos,ensure_ascii=False,separators=(',',':')))

if __name__=='__main__':main()
