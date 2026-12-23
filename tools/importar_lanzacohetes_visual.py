#!/usr/bin/env python3
"""Sólo recortes y composición de ocho ilustraciones FPP ficticias aportadas."""
from pathlib import Path
import json
from importar_armas_propias import cut_view,conservar_lona
from importar_romera_infernal import png,read_rgb
from actualizar_atlas_recompensas import rgba_png,recortar
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
NAMES=['reposo','prepara','destello','retroceso','humo','recarga','recobra','lista']
STATES={'idle':['reposo'],'fire':['destello','retroceso','humo'],
        'reload':['humo','recarga','recobra','lista'],'open':['humo'],
        'insert':['recarga'],'close':['recobra','lista'],'select':['prepara','reposo']}
D=2;W,H=106*D,156*D;X,Y=107*D,12*D
# Márgenes blancos de la hoja; los antebrazos terminan en la misma línea.
EDGES=(0,252,512,768,1024,1280,1536,1792,2048)
def fade_humo(frame,n):
 w,h,x,y,rgba=frame;out=bytearray(rgba)
 # El humo ya dibujado toca un límite rectangular de su celda. Suavizamos
 # solamente difusión gris en las regiones superiores y fuera del cuerpo.
 for yy in range(h):
  for xx in range(w):
   k=(yy*w+xx)*4;r,g,b,a=out[k:k+4]
   ly=(y+yy)/D
   if n not in (2,3,4) or a==0:continue
   if ly<68 and (max(r,g,b)-min(r,g,b)<110 or n==3):
    fade=min(1.,xx/16,(w-1-xx)/16)
    if n==3 and ly<35:fade*=max(0.,min(1.,(ly-12)/23))
    out[k+3]=round(a*fade*fade*(3.-2.*fade))
 return w,h,x,y,bytes(out)
def build():
 src=read_rgb(ROOT/'fuentes/arma-lanzacohetes.jpg');assert src[:2]==(2048,1152)
 out=ROOT/'armas/lanzacohetes';out.mkdir(parents=True,exist_ok=True)
 frames={};qa=[]
 for i,n in enumerate(NAMES):
  left,right=EDGES[i:i+2]
  # Núcleos luminosos protegidos, únicamente interior del dibujo.
  core=(605,500,28,21) if i==2 else (843,452,12,17) if i==3 else None
  frame=cut_view(src,(left,380,right,770),core,(),(left+right)/2,True,.8,
      protect_polygon=((677,653),(696,648),(716,668),(734,709),(751,745),(748,767),(724,728),(705,698),(681,680)) if i==2 else (),density=D)
  frame=conservar_lona(frame,(X,Y,W,H))
  w,h,x,y,rgba=fade_humo(frame,i)
  # Todas las posiciones comparten el mismo rectángulo, sin inventar detalle.
  (out/(n+'.png')).write_bytes(png(w,h,rgba))
  frames[n]={'file':f'armas/lanzacohetes/{n}.png','x':x//D,'y':y//D+(11 if n=='recarga' else 0),'density':D}
  qa.append(rgba)
 path=ROOT/'armas_propias.json';data=json.loads(path.read_text())
 data['sets']['lanzacohetes']={'frames':frames,'states':STATES}
 path.write_text(json.dumps(data,separators=(',',':'),ensure_ascii=False))
 # La celda 2 estaba inactiva; únicamente sustituimos ese recorte en el
 # atlas de recompensas que ya ha preparado el usuario, sin ampliar textura.
 atlas_path=ROOT/'objetos_romeros.png';aw,ah,atlas=rgba_png(atlas_path);assert (aw,ah)==(768,640)
 old=atlas[:]
 fw,fh,pixels=recortar(read_rgb(ROOT/'fuentes/recompensas-nuevas.jpg'),(1025,60,1265,284))
 for yy in range(128):
  o=(yy*aw+256)*4;atlas[o:o+512]=bytes(512)
 for yy in range(fh):
  k=(((128-fh)//2+yy)*aw+256+(128-fw)//2)*4
  atlas[k:k+fw*4]=pixels[yy*fw*4:(yy+1)*fw*4]
 for yy in range(ah):
  o=yy*aw*4
  if yy>=128:assert atlas[o:o+aw*4]==old[o:o+aw*4]
  else:assert atlas[o:o+1024]==old[o:o+1024] and atlas[o+1536:o+aw*4]==old[o+1536:o+aw*4]
 atlas_path.write_bytes(png(aw,ah,atlas))
 # Plano comparativo del encuadre, con límite HUD (112% y +26 puntos).
 cw,ch=260,194;bw,bh=cw*4,ch*2;board=bytearray(bytes((34,32,38,255))*(bw*bh))
 for i,p in enumerate(qa):
  for yy in range(168):
   for xx in range(320):
    lx=(xx-160-25)/1.12+160;ly=(yy-168-26)/1.12+168-(11 if i==5 else 0)
    sx=int((lx-X/D)*D);sy=int((ly-Y/D)*D)
    if not (0<=sx<W and 0<=sy<H):continue
    dx=(i%4)*cw+xx-30;dy=(i//4)*ch+yy
    if not ((i%4)*cw<=dx<(i%4+1)*cw):continue
    k=(sy*W+sx)*4;b=(dy*bw+dx)*4;a=p[k+3]/255
    board[b:b+3]=bytes(round(p[k+c]*a+board[b+c]*(1-a)) for c in range(3))
  for yy in range(168,194):
   for xx in range(cw):
    b=(((i//4)*ch+yy)*bw+(i%4)*cw+xx)*4
    board[b:b+4]=bytes((72,56,37,255))
 Path('/tmp/lanzacohetes-visual-qa.png').write_bytes(png(bw,bh,board))
 print("8 recortes RGBA",W,H,"y atlas con celda 2 actualizada")
if __name__=='__main__':build()
