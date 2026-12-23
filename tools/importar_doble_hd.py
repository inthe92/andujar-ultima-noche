#!/usr/bin/env python3
"""Ocho poses FPP propias de la hoja HD. Sólo extracción visual del juego."""
import json
from pathlib import Path
from importar_romera_infernal import png,read_rgb
from importar_armas_propias import cut_view
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
NAMES=['reposo','destello','retroceso','recobra','abre','inserta','cierra','lista']
# El marco lógico anterior se conserva: centro por pose y base común.
CENTROS=[147.,154.,155.5,159.5,161.,163.,166.5,147.]
DENSIDAD=2
def build():
 im=read_rgb(ROOT/'fuentes/arma-doble-hd.jpg');assert im[:2]==(2048,1152)
 p=ROOT/'armas_propias.json';j=json.loads(p.read_text());grupo=j['sets']['doble']
 frames={};qa=[]
 for i,n in enumerate(NAMES):
  left=i*256;right=left+256
  # Núcleo luminoso del dibujo, y segundo destello en la misma celda.
  core=(343,523,41,37) if i==1 else None
  pol=((428,607),(443,598),(458,609),(453,630),(435,633),(427,622)) if i==1 else ()
  w,h,x,y,rgba=cut_view(im,(left,380,right,774),core,(),left+128,False,.84,pol,density=DENSIDAD)
  # No recortar la tinta: usar el rectángulo real y alinear con el centro
  # lógico de la pose antigua, en lugar de agrandar artificialmente su PNG.
  xx=round((CENTROS[i]-w/(2*DENSIDAD))*2)/2.;yy=y/DENSIDAD
  # La hoja tiene humo de estudio ya cortado por arriba y a la izquierda.
  # Suavizar solamente la difusión pálida en los extremos, no la mano.
  buf=bytearray(rgba)
  for sy in range(h):
   for sx in range(w):
    k=(sy*w+sx)*4;r,g,b,a=buf[k:k+4]
    ly=yy+sy/DENSIDAD
    if i in (1,2,3,4) and ly<68 and a:
     fade=min(1.,sx/14.,(w-1-sx)/14.)
     if i in (1,2):fade*=min(1.,sy/16.)
     # Metal oscuro/contorno fuerte no se toca; sólo halo o humo.
     if min(r,g,b)>55 or a<192:buf[k+3]=round(a*fade*fade*(3.-2.*fade))
  out=ROOT/'armas/doble'/f'{n}.png';out.write_bytes(png(w,h,buf))
  frames[n]={'file':f'armas/doble/{n}.png','x':xx,'y':yy,'density':DENSIDAD}
  assert xx>=0 and yy>=0 and xx+w/DENSIDAD<=320 and yy+h/DENSIDAD<=168
  qa.append((w,h,xx,yy,buf))
 grupo['frames']=frames;p.write_text(json.dumps(j,separators=(',',':'),ensure_ascii=False))
 # Plancha de control a escala de pantalla, dejando ver base y transparencias.
 W,H=4*320,2*168;board=bytearray(bytes((34,32,38,255))*(W*H))
 for i,(w,h,x,y,b) in enumerate(qa):
  for sy in range(0,h,2):
   for sx in range(0,w,2):
    k=(sy*w+sx)*4;a=b[k+3]/255;dx=(i%4)*320+int(x)+sx//2;dy=(i//4)*168+int(y)+sy//2
    if dy>=H or dx>=W:continue
    q=(dy*W+dx)*4;board[q:q+3]=bytes(round(b[k+c]*a+board[q+c]*(1-a)) for c in range(3))
 Path('/tmp/arcade-doble-hd-qa.png').write_bytes(png(W,H,board))
 print("8 recortes HD",[(w,h,x,y) for w,h,x,y,b in qa])
if __name__=='__main__':build()
