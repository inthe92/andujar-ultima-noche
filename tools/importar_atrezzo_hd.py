#!/usr/bin/env python3
"""Mayor definición desde las láminas originales de atrezzo; no inventa píxeles."""
from pathlib import Path
from importar_romera_infernal import read_rgb,png
from actualizar_atlas_recompensas import CORTES as NUEVOS
import ast, math
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
# Reutiliza sólo las coordenadas documentadas del extractor anterior, no sus PNG.
tree=ast.parse((Path(__file__).parent/'preparar_objetos_romeros.py').read_text())
def literal(name):
 return ast.literal_eval(next(n.value for n in tree.body if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id==name for t in n.targets)))
AREAS=literal('areas');ORDER=literal('order')
NEW=dict(NUEVOS);NEW[2]=(1025,60,1265,284)
C=192
B=384
def matte(img,rect,exclude=None):
 W,H,raw=img;x0,y0,x1,y1=rect;w,h=x1-x0,y1-y0
 data=bytearray(w*h*4)
 for y in range(h):
  for x in range(w):
   sx,sy=x+x0,y+y0
   if exclude and exclude(sx,sy):continue
   j=(sy*W+sx)*3;c=raw[j:j+3];lo,hi=min(c),max(c)
   a=max(0.,min(1.,max((246-lo)/65,(hi-lo-16)/65)))
   if lo>242 or a<.08:continue
   c=[max(0,min(255,round((v-(1-a)*255)/a))) for v in c]
   k=(y*w+x)*4;data[k:k+4]=bytes((*c,round(a*255)))
 return w,h,data
def trim(w,h,data):
 vis=[i for i in range(w*h) if data[i*4+3]>16]
 assert vis
 l,r=min(i%w for i in vis),max(i%w for i in vis)+1
 t,b=min(i//w for i in vis),max(i//w for i in vis)+1
 out=b''.join(data[(y*w+l)*4:(y*w+r)*4] for y in range(t,b))
 return r-l,b-t,out
def sample(w,h,data,scale):
 assert 0<scale<=1.
 nw,nh=max(1,round(w*scale)),max(1,round(h*scale))
 if (nw,nh)==(w,h):return w,h,data
 out=bytearray(nw*nh*4)
 for y in range(nh):
  for x in range(nw):
   points=[]
   for dy in (.25,.75):
    for dx in (.25,.75):
     a=min(w-1,int((x+dx)*w/nw));b=min(h-1,int((y+dy)*h/nh));k=(b*w+a)*4
     points.append(data[k:k+4])
   sa=sum(p[3] for p in points)
   if not sa:continue
   color=[round(sum(p[c]*p[3] for p in points)/sa) for c in range(3)]
   k=(y*nw+x)*4;out[k:k+4]=bytes((*color,round(sa/4)))
 return nw,nh,out
def paste(atlas,W,H,cell,col,row,w,h,p,y=None):
 x0=col*cell+(cell-w)//2;y0=row*cell+((cell-h)//2 if y is None else y)
 assert x0>=col*cell and y0>=row*cell and x0+w<=(col+1)*cell and y0+h<=(row+1)*cell,(col,row,w,h,y)
 for yy in range(h):
  o=((y0+yy)*W+x0)*4;atlas[o:o+w*4]=p[yy*w*4:(yy+1)*w*4]
def qa(out,W,H,atlas):
 opaque=bytearray(bytes((26,24,28,255))*(W*H))
 for i in range(W*H):
  a=atlas[i*4+3]/255
  opaque[i*4:i*4+3]=bytes(round(atlas[i*4+c]*a+opaque[i*4+c]*(1-a)) for c in range(3))
 Path(out).write_bytes(png(W,H,opaque))
def objetos():
 old=read_rgb(ROOT/'fuentes/recursos-graficos.jpg');new=read_rgb(ROOT/'fuentes/recompensas-nuevas.jpg')
 assert old[:2]==(1536,2048) and new[:2]==(1536,864)
 W,H=C*6,C*5;atlas=bytearray(W*H*4)
 for i in range(30):
  if i in NEW:raw=matte(new,NEW[i])
  else:
   name=ORDER[i];raw=matte(old,AREAS[name],(lambda x,y:x>=700 and y>=1295) if name=='vara' else None)
  w,h,p=trim(*raw)
  # Iconos de la franja pequeña permanecen nativos, no se reescalan hacia arriba.
  w,h,p=sample(w,h,p,min(1.,180/w,180/h))
  paste(atlas,W,H,C,i%6,i//6,w,h,p)
  print('objeto',i,w,h)
 (ROOT/'objetos_romeros.png').write_bytes(png(W,H,atlas))
 qa('/tmp/arcade-objetos-hd-qa.png',W,H,atlas)
def barriles():
 base=read_rgb(ROOT/'fuentes/barriles-graficos.jpg');anim=read_rgb(ROOT/'fuentes/barriles-animacion.jpg')
 assert base[:2]==(1536,2048) and anim[:2]==(2048,1152)
 frames=[(27,380,261,770),(270,380,514,770),(514,380,770,770),(770,380,1034,770),(1034,380,1296,770),(1296,380,1555,770),(1555,380,1783,770),(1783,380,2031,770)]
 variantes=[(874,101,1328,704),(96,835,485,1368),(1038,818,1475,1365)]
 W,H=B*4,B*3;atlas=bytearray(W*H*4)
 for i,area in enumerate(frames+variantes):
  if i<8:
   w,h,p=sample(*matte(anim,area),.885)
   y=359-round((752-area[1])*.885)
  else:
   w,h,p=trim(*matte(base,area));w,h,p=sample(w,h,p,min(1.,300/w,261/h));y=359-h
  paste(atlas,W,H,B,i%4,i//4,w,h,p,y)
  print('barril',i,w,h)
 (ROOT/'barriles_romeros.png').write_bytes(png(W,H,atlas))
 qa('/tmp/arcade-barriles-hd-qa.png',W,H,atlas)
if __name__=='__main__':objetos();barriles()
