#!/usr/bin/env python3
"""Actualiza sólo las celdas equivalentes del atlas 6×5, con la lámina propia."""
from pathlib import Path
import struct,zlib
from importar_romera_infernal import read_rgb,png
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
# Decodificar RGBA existente sin Pillow: conservar exactamente celdas no modificadas.
def rgba_png(path):
 b=path.read_bytes();w,h=struct.unpack_from('>2I',b,16);assert b[24:29]==bytes([8,6,0,0,0])
 i=8;data=b''
 while i<len(b):
  n=struct.unpack_from('>I',b,i)[0]
  if b[i+4:i+8]==b'IDAT':data+=b[i+8:i+8+n]
  i+=n+12
 raw=zlib.decompress(data);stride=w*4;out=bytearray();prev=bytearray(stride)
 for y in range(h):
  k=y*(stride+1);f=raw[k];row=bytearray(raw[k+1:k+stride+1])
  for x in range(stride):
   a=row[x-4] if x>=4 else 0;c=prev[x-4] if x>=4 else 0;v=prev[x]
   if f==1:m=a
   elif f==2:m=v
   elif f==3:m=(a+v)//2
   elif f==4:
    p=a+v-c;pa,pb,pc=abs(p-a),abs(p-v),abs(p-c)
    m=a if pa<=pb and pa<=pc else v if pb<=pc else c
   else:m=0;assert f==0
   row[x]=(row[x]+m)&255
  out.extend(row);prev=row
 return w,h,out
# Excluir deliberadamente los cohetes de la primera fila.
CORTES={
 0:(512,60,743,283),1:(297,104,457,264),3:(539,339,710,539),
 4:(395,601,578,820),5:(317,320,446,539),6:(783,55,971,288),
 16:(1034,295,1272,563),27:(769,337,1007,548),
 28:(630,592,905,838),29:(926,563,1168,838),
}
def recortar(img,b):
 W,H,src=img;x0,y0,x1,y1=b
 scale=min(118/(x1-x0),118/(y1-y0))
 w,h=round((x1-x0)*scale),round((y1-y0)*scale)
 result=bytearray(w*h*4)
 for y in range(h):
  for x in range(w):
   sx=min(x1-1,x0+int((x+.5)/scale));sy=min(y1-1,y0+int((y+.5)/scale))
   i=(sy*W+sx)*3;c=src[i:i+3];lo,hi=min(c),max(c)
   # Papel neutral y halo luminoso: alfa conserva el color sin un borde blanco.
   a=max(0.,min(1.,max((246-lo)/65,(hi-lo-16)/65)))
   if lo>242 or a<.08:continue
   c=[max(0,min(255,round((v-(1-a)*255)/a))) for v in c]
   k=(y*w+x)*4;result[k:k+4]=bytes((*c,round(a*255)))
 return w,h,result
def main():
 target=ROOT/'objetos_romeros.png';W,H,atlas=rgba_png(target)
 assert (W,H)==(768,640)
 im=read_rgb(ROOT/'fuentes/recompensas-nuevas.jpg');assert im[:2]==(1536,864)
 old=atlas[:]
 for i,b in CORTES.items():
  w,h,p=recortar(im,b);col=i%6*128;row=i//6*128
  for y in range(128):
   o=((row+y)*W+col)*4;atlas[o:o+512]=bytes(512)
  for y in range(h):
   o=((row+(128-h)//2+y)*W+col+(128-w)//2)*4
   atlas[o:o+w*4]=p[y*w*4:(y+1)*w*4]
 for i in set(range(30))-CORTES.keys():
  for y in range(128):
   o=((i//6*128+y)*W+i%6*128)*4
   assert atlas[o:o+512]==old[o:o+512]
 target.write_bytes(png(W,H,atlas))
 qa=bytearray(bytes((28,26,30,255))*(W*H))
 for i in range(W*H):
  a=atlas[i*4+3]/255
  qa[i*4:i*4+3]=bytes(round(atlas[i*4+c]*a+qa[i*4+c]*(1-a)) for c in range(3))
 Path('/tmp/recompensas-atlas-qa.png').write_bytes(png(W,H,qa))
 print('10 nuevos recortes, 20 celdas intactas, atlas',W,H)
if __name__=='__main__':main()
