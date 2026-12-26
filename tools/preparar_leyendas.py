#!/usr/bin/env python3
"""Recorta las láminas de los jefes de leyenda (4x2 figuras sobre verde #00FF00).
Necesita Pillow, NumPy y SciPy. Las láminas completas no se versionan.
Usar: python3 tools/preparar_leyendas.py carpeta-con-las-láminas [carpeta-de-revisión]
La carpeta contiene <jefe>1.png (vistas), <jefe>2.png (ataques) y <jefe>3.png (muerte).
Egilona y el Ánima traen los ataques y la muerte juntos en su lámina 2.
"""
from pathlib import Path
import json,sys
import numpy as np
from PIL import Image
from scipy import ndimage

RAIZ=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
ANCHO,ALTO=2576,1449
COLORES=160
ESCALA=2 # el dibujo trae cada píxel ampliado
# suelo: línea de los pies en cada fila. tiro: jefe, lámina 2 y figura del proyectil.
JEFES={
 'nodriza':{'suelo':(690,1414)},
 'serpiente':{'suelo':(664,1390)},
 'atlante':{'suelo':(692,1416)},
 'decapitado':{'suelo':(684,1412)},
 'egilona':{'suelo':(686,1406)},
 'comediante':{'suelo':(688,1414)},
 'bruja':{'suelo':(688,1412)},
 'olivo':{'suelo':(698,1422)},
 'compania':{'suelo':(690,1412)},
 'anima':{'suelo':(668,1394)},
}
# Celdas de proyectiles_leyendas.png: llaves, veneno, piedra, cabeza, peste, calavera, aceitunas y llama. Después, las raíces y las dos bolas de fuego del Fogonero, que salen de sus láminas y no de aquí.
TIROS=[('nodriza',7,None),('serpiente',7,None),('atlante',5,(1105,1000,1270,1160)),('decapitado',7,None),('comediante',7,None),('bruja',7,None),('olivo',7,None),('compania',7,None)]
CELDA=112
# Manchas de suelo que Gemini pintó en verde oscuro bajo algunos cuerpos.
def quitar_verde(im):
 r,g,b=[im[...,i].astype(float) for i in range(3)]
 exceso=g-np.maximum(r,b)
 k=np.clip(exceso/235.,0,1);k[k<.06]=0
 a=1-k;sa=np.maximum(a,.05)
 r,g,b=r/sa,(g-k*255)/sa,b/sa
 g=np.where(k>0,np.minimum(g,.60*r+.40*b),g)
 return np.stack([r,g,b],-1).clip(0,255),a

def figuras(ruta):
 im=Image.open(ruta).convert('RGB')
 if im.size!=(ANCHO,ALTO):im=im.resize((ANCHO,ALTO),Image.LANCZOS)
 rgb,a=quitar_verde(np.asarray(im))
 ys,xs=ALTO//ESCALA,ANCHO//ESCALA
 p=np.concatenate([rgb*a[...,None],a[...,None]],-1)[:ys*ESCALA,:xs*ESCALA].reshape(ys,ESCALA,xs,ESCALA,4).mean((1,3))
 al=p[...,3];col=(p[...,:3]/np.maximum(al,.01)[...,None]).clip(0,255)
 # El resplandor de las llamas sobre el verde deja un cerco oliva: fuera también.
 r,g,b=col[...,0],col[...,1],col[...,2]
 fuera=(al<.55)|((al<.88)&(b<.45*r)&(g>.52*r)&(r<235))
 # Cada mancha pertenece a la figura en la que cae su centro, no al corte recto.
 marcas,n=ndimage.label(~fuera,structure=np.ones((3,3)))
 areas=ndimage.sum(~fuera,marcas,range(1,n+1));centros=ndimage.center_of_mass(~fuera,marcas,range(1,n+1))
 duenos=np.full(n+1,-1)
 for i,(area,(cy,cx)) in enumerate(zip(areas,centros),1):
  if area>=5:duenos[i]=min(3,int(cx*4/xs))+4*min(1,int(cy*2/ys))
 celdas=duenos[marcas];celdas[fuera]=-1
 return col,celdas

# Una paleta corta por dibujo: es pixel art, no se nota y pesa menos de la mitad.
def paleta(rgba,zona):
 liso=rgba[...,:3].copy();liso[~zona]=rgba[...,:3][zona].mean(0).astype('uint8')
 im=Image.fromarray(liso).quantize(COLORES,Image.Quantize.MEDIANCUT,dither=Image.Dither.NONE).convert('RGB')
 fuera=np.dstack([np.asarray(im),zona*255]).astype('uint8');fuera[~zona]=0
 return Image.fromarray(fuera)

def recorte(col,celdas,i,suelo):
 ys,xs=np.nonzero(celdas==i)
 x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1
 pie=round(suelo/ESCALA)
 if y1-pie>5:pie=y1-5 # escombros y ceniza se apoyan por su borde
 y1=max(y1,pie+1)
 zona=celdas[y0:y1,x0:x1]==i
 rgba=np.dstack([col[y0:y1,x0:x1],zona*255.]).astype('uint8');rgba[~zona]=0
 cx=round((i%4+.5)*celdas.shape[1]/4)
 return paleta(rgba,zona),int(cx-x0),int(pie-y0)

def jefe(alias,datos,carpeta,revision):
 salida=RAIZ/alias;salida.mkdir(exist_ok=True)
 files={};frames={};muestra=[]
 juntas=not (carpeta/f'{alias}3.png').exists()
 for hoja,nombre in ((1,'VISTA'),(2,'ACCION'),(3,'MUERTE')):
  if hoja==3 and juntas:continue
  col,celdas=figuras(carpeta/f'{alias}{hoja}.png')
  for i in range(8):
   if hoja==2 and (alias,i) in [(t[0],t[1]) for t in TIROS if t[2] is None]:continue
   im,ox,oy=recorte(col,celdas,i,datos['suelo'][i//4])
   n=f'{nombre}{i+1}' if hoja!=2 or not juntas or i<4 else f'MUERTE{i-3}'
   im.save(salida/(n+'.png'),optimize=True)
   files[n]={'file':f'{alias}/{n}.png','w':im.width,'h':im.height,'ox':ox,'oy':oy};muestra.append((n,im,ox,oy))
 # El juego gira al revés que la lámina: 3 mira a la derecha y 7 a la izquierda.
 v=[1,8,7,6,5,4,3,2]
 frames['DIRECCION']={str(k+1):{'name':f'VISTA{n}','flip':False} for k,n in enumerate(v)}
 for n in files:
  if n.startswith('ACCION'):frames[n]={str(k):frames['DIRECCION'][str(k)] if k in (4,5,6) else {'name':n,'flip':False} for k in range(1,9)}
  elif n.startswith('MUERTE'):frames[n]={'0':{'name':n,'flip':False}}
 muertes=sorted(n for n in files if n.startswith('MUERTE'))
 estados={'walk':['DIRECCION'],'idle':['DIRECCION'],'attack':['ACCION1','ACCION2'],'attack_alt':['ACCION3','ACCION4'],'pain':['ACCION4' if juntas else 'ACCION7'],'death':muertes}
 if juntas:estados['attack_alt']=['ACCION3']
 ref=int(np.median([files[f'VISTA{i}']['oy'] for i in range(1,9)]))
 (RAIZ/(alias+'.json')).write_text(json.dumps({'files':files,'frames':frames,'states':estados,'ref':ref},separators=(',',':')))
 print(alias,'ref',ref,'px')
 if revision:
  W,H=330,380;t=Image.new('RGB',(W*8,H*3),(58,50,66))
  for k,(n,im,ox,oy) in enumerate(muestra):
   fila={'V':0,'A':1,'M':2}[n[0]];x=(int(n[-1])-1)*W+W//2-ox;y=fila*H+H-20-oy;t.paste(im,(x,y),im)
  t.save(revision/(alias+'.png'))

# Las raíces que revientan el suelo salen de la pose en la que el olivo las clava.
def raices(carpeta):
 col,celdas=figuras(carpeta/'olivo2.png')
 x0,y0,x1,y1=[c//ESCALA for c in (668,1276,838,1428)]
 zona=celdas[y0:y1,x0:x1]==5
 yy,xx=np.mgrid[y0:y1,x0:x1]*ESCALA
 zona&=(yy>1412)|((xx-770)*115<(yy-1284)*68+300)
 marcas,n=ndimage.label(zona);zona=marcas==1+np.argmax(ndimage.sum(zona,marcas,range(1,n+1)))
 rgba=np.dstack([col[y0:y1,x0:x1],zona*255.]).astype('uint8');rgba[~zona]=0
 return Image.fromarray(rgba)

def tiros(carpeta,revision):
 atlas=Image.new('RGBA',(CELDA*(len(TIROS)+1),CELDA))
 im=raices(carpeta);atlas.paste(im,(len(TIROS)*CELDA+(CELDA-im.width)//2,CELDA-im.height))
 for k,(alias,i,caja) in enumerate(TIROS):
  col,celdas=figuras(carpeta/f'{alias}2.png')
  if caja:
   fuera=np.ones(celdas.shape,bool);x0,y0,x1,y1=[c//ESCALA for c in caja];fuera[y0:y1,x0:x1]=False
   celdas=np.where(fuera,-1,celdas)
   marcas,n=ndimage.label(celdas==i);celdas=np.where(marcas==1+np.argmax(ndimage.sum(celdas==i,marcas,range(1,n+1))),i,-1)
  ys,xs=np.nonzero(celdas==i);y0,y1,x0,x1=ys.min(),ys.max()+1,xs.min(),xs.max()+1
  zona=celdas[y0:y1,x0:x1]==i;rgba=np.dstack([col[y0:y1,x0:x1],zona*255.]).astype('uint8');rgba[~zona]=0
  im=Image.fromarray(rgba)
  if max(im.size)>CELDA:im.thumbnail((CELDA,CELDA),Image.LANCZOS)
  atlas.paste(im,(k*CELDA+(CELDA-im.width)//2,(CELDA-im.height)//2))
 atlas.save(RAIZ/'proyectiles_leyendas.png',optimize=True)
 if revision:atlas.save(revision/'tiros.png')

if __name__=='__main__':
 carpeta=Path(sys.argv[1]);revision=Path(sys.argv[2]) if len(sys.argv)>2 else None
 for alias,datos in JEFES.items():
  if (carpeta/f'{alias}2.png').exists():jefe(alias,datos,carpeta,revision)
 tiros(carpeta,revision)
