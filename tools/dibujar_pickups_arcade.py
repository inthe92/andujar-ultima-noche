"""Siluetas arcade ficticias, originales del proyecto, no planos de armas reales."""
from pathlib import Path
import struct,zlib
W=H=288;C=96
img=bytearray(W*H*4)
def plot(i,x,y,c):
 x+=i%3*C;y+=i//3*C
 if 0<=x<W and 0<=y<H:img[(y*W+x)*4:(y*W+x)*4+4]=bytes(c)+(b'\xff' if len(c)==3 else b'')
def poly(i,points,c):
 for y in range(min(y for x,y in points),max(y for x,y in points)):
  hits=[]
  for (x1,y1),(x2,y2) in zip(points,points[1:]+points[:1]):
   if min(y1,y2)<=y+.5<max(y1,y2):hits.append(x1+(x2-x1)*(y+.5-y1)/(y2-y1))
  hits.sort()
  for a,b in zip(hits[::2],hits[1::2]):
   for x in range(int(a+.5),int(b+.5)):plot(i,x,y,c)
def box(i,x,y,w,h,col):
 poly(i,[(x,y),(x+w,y),(x+w,y+h),(x,y+h)],(18,19,23));poly(i,[(x+2,y+2),(x+w-2,y+2),(x+w-2,y+h-2),(x+2,y+h-2)],col)
 poly(i,[(x+2,y+2),(x+w-2,y+2),(x+w-2,y+4),(x+2,y+4)],tuple(min(v+45,255) for v in col))
steel=(102,111,118);wood=(118,73,43);dark=(66,76,82);green=(72,111,85);amber=(177,116,45)
# Nine game icons: shotgun, saw, axe, rifle, revolver, double, minigun, plasma, BFG.
box(0,8,50,24,17,wood);box(0,25,40,44,12,wood);box(0,30,35,58,8,steel);box(0,40,49,26,10,wood)
box(1,10,36,36,25,amber);box(1,45,43,43,13,steel);box(1,15,28,21,10,dark)
for x in range(47,86,6):box(1,x,40,4,19,dark)
poly(2,[(12,77),(18,83),(70,31),(65,25)],wood);poly(2,[(56,29),(72,11),(90,13),(88,39),(72,46)],steel);poly(2,[(72,11),(90,13),(88,39),(84,37),(84,18)],(187,199,192))
box(3,8,49,23,17,wood);box(3,28,39,44,15,green);box(3,69,41,20,8,steel);box(3,43,52,12,15,dark);box(3,29,33,12,6,steel)
box(4,23,39,48,13,steel);box(4,38,34,21,23,dark);poly(4,[(24,48),(38,51),(35,73),(21,73),(15,65)],wood);box(4,70,42,12,7,steel)
box(5,8,51,25,16,wood);box(5,27,42,43,11,wood);box(5,30,33,58,9,steel);box(5,36,43,52,9,dark);box(5,46,53,24,9,wood)
box(6,12,40,35,23,dark);box(6,23,31,20,10,amber);box(6,40,34,48,9,steel);box(6,42,45,46,9,steel);box(6,42,56,46,9,steel);box(6,74,32,8,35,dark)
box(7,11,42,31,20,green);box(7,36,33,43,27,dark);box(7,75,38,14,18,steel);box(7,43,37,29,7,(75,209,221));box(7,43,50,29,6,(75,209,221));box(7,19,60,15,9,dark)
box(8,10,38,32,28,green);box(8,37,27,43,41,dark);box(8,71,35,18,25,green);box(8,45,32,22,10,(100,217,85));box(8,45,51,22,10,(100,217,85));box(8,26,66,21,8,steel)
def chunk(k,d):return struct.pack('>I',len(d))+k+d+struct.pack('>I',zlib.crc32(k+d)&0xffffffff)
out=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios/pickups_armas.png'
out.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',W,H,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+img[y*W*4:(y+1)*W*4] for y in range(H)),9))+chunk(b'IEND',b''))
