#!/usr/bin/env python3
"""Atlas de 48 vistas propias. Sólo extracciones artísticas para el videojuego."""
from pathlib import Path
from collections import deque
from importar_romera_infernal import read_rgb,png
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
CELL=256
# Se excluye la primera fila (revólver no equipable).
ROWS=[(190,340),(350,505),(510,665),(677,831),(836,995),(999,1152)]
def matte(img,rect):
 W,H,raw=img;x0,y0,x1,y1=rect;w,h=x1-x0,y1-y0
 rgb=[tuple(raw[((y0+y)*W+x0+x)*3:((y0+y)*W+x0+x)*3+3]) for y in range(h) for x in range(w)]
 # La sombra de estudio es clara, casi neutra y difusa. Semilla oscura o
 # coloreada; seleccionar el mayor componente de la silueta, no la sombra.
 seed={i for i,c in enumerate(rgb) if min(c)<135 or (max(c)-min(c)>31 and min(c)<205)}
 groups=[]
 while seed:
  i=seed.pop();todo=[i];group=[i]
  while todo:
   j=todo.pop();x,y=j%w,j//w
   for yy in range(max(0,y-1),min(h,y+2)):
    for xx in range(max(0,x-1),min(w,x+2)):
     k=yy*w+xx
     if k in seed:seed.remove(k);group.append(k);todo.append(k)
  groups.append(group)
 assert groups,rect
 best=max(groups,key=len);mask=bytearray(w*h)
 for i in best:mask[i]=255
 # Preservar los componentes pequeños próximos (detalles finos) y las
 # altas luces interiores, sin tapar agujeros en asas o contornos.
 for group in groups:
  if len(group)<4:continue
  if any(any(mask[yy*w+xx] for yy in range(max(0,j//w-2),min(h,j//w+3)) for xx in range(max(0,j%w-2),min(w,j%w+3))) for j in group):
   for j in group:mask[j]=255
 # Un píxel de contorno antialias; el borde se descontamina de blanco.
 # No extenderse por toda la sombra aun cuando visualmente toque los pies.
 alpha=mask[:]
 for i,c in enumerate(rgb):
  if mask[i]:continue
  x,y=i%w,i//w
  if not any(mask[yy*w+xx] for yy in range(max(0,y-1),min(h,y+2)) for xx in range(max(0,x-1),min(w,x+2))):continue
  if min(c)>242:continue
  a=max(0.,min(1.,(248-min(c))/108))
  if a>.1:alpha[i]=round(a*255)
 # Restaurar reflejos claros encerrados en la silueta; no rellenar huecos
 # grandes de asas, que están blancos en los originales.
 for i,c in enumerate(rgb):
  if alpha[i] or min(c)>235:continue
  x,y=i%w,i//w
  if all(any(mask[yy*w+xx] for xx,yy in sector) for sector in [
   [(xx,y) for xx in range(max(x-4,0),x)],[(xx,y) for xx in range(x+1,min(x+5,w))],
   [(x,yy) for yy in range(max(y-4,0),y)],[(x,yy) for yy in range(y+1,min(y+5,h))]]):
   alpha[i]=255
 vis=[i for i,a in enumerate(alpha) if a>35];l,r=min(i%w for i in vis),max(i%w for i in vis)+1
 t,b=min(i//w for i in vis),max(i//w for i in vis)+1
 pixels=bytearray((r-l)*(b-t)*4)
 for y in range(t,b):
  for x in range(l,r):
   i=y*w+x;a=alpha[i]/255
   if a<=0:continue
   c=rgb[i] if a>=.995 else [max(0,min(255,round((v-255*(1-a))/a))) for v in rgb[i]]
   k=((y-t)*(r-l)+x-l)*4;pixels[k:k+4]=bytes((*c,alpha[i]))
 return r-l,b-t,pixels
def reduced(w,h,data,scale):
 nw,nh=max(1,round(w*scale)),max(1,round(h*scale))
 out=bytearray(nw*nh*4)
 # Promedio premultiplicado, sin inventar detalle. Escala única por fila.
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
def main():
 im=read_rgb(ROOT/'fuentes/armas-suelo-vistas.jpg');assert im[:2]==(2048,1152)
 W,H=8*CELL,6*CELL;atlas=bytearray(W*H*4)
 for row,(y0,y1) in enumerate(ROWS):
  rec=[matte(im,(x*256,y0,(x+1)*256,969 if row==4 and x==0 else y1)) for x in range(8)]
  # Una escala por arma: no agrandar la vista frontal estrecha; suelo común.
  scale=min(1.,236/max(r[0] for r in rec),232/max(r[1] for r in rec))
  print(row,'escala',round(scale,3),'vistas',[(r[0],r[1]) for r in rec])
  for col,(w,h,data) in enumerate(rec):
   w,h,p=reduced(w,h,data,scale)
   x0=col*CELL+(CELL-w)//2;y0=row*CELL+240-h
   assert x0>=col*CELL+8 and y0>=row*CELL+8
   for y in range(h):
    i=((y0+y)*W+x0)*4;atlas[i:i+w*4]=p[y*w*4:(y+1)*w*4]
   assert max(p[3::4])==255 and min(p[3::4])==0
 target=ROOT/'pickups_armas_giro.png'
 target.write_bytes(png(W,H,atlas))
 qa=bytearray(bytes((34,32,38,255))*(W*H))
 for i in range(W*H):
  a=atlas[i*4+3]/255;qa[i*4:i*4+3]=bytes(round(atlas[i*4+c]*a+qa[i*4+c]*(1-a)) for c in range(3))
 Path('/tmp/arcade-armas-giro-qa.png').write_bytes(png(W,H,qa))
 print('48 vistas RGBA',W,H)
if __name__=='__main__':main()
