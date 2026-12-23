#!/usr/bin/env python3
"""Armas retro de Freedoom 0.13.0 (BSD-3-Clause), adaptadas al lienzo propio.
No se leen ni se copian WAD/PK3 de Doom original o Brutal Doom. Render y audio
se importan como recursos de Godot. Las mecánicas ficticias son las de Andújar.
"""
from pathlib import Path
import argparse,json,struct,zlib,wave,math
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'noche/arcade/recursos_freedoom'
W,H=320,168
class Wad:
 def __init__(self,path):
  raw=Path(path).read_bytes();magic,n,o=struct.unpack_from('<4sii',raw)
  assert magic==b'IWAD','Se requiere el IWAD oficial de Freedoom'
  self.lumps={}
  for i in range(n):
   p,size,key=struct.unpack_from('<ii8s',raw,o+i*16);self.lumps[key.rstrip(b'\0').decode()]=raw[p:p+size]
  assert 'FREEDOOM' in self.lumps,'IWAD no identificado como Freedoom'
  self.pal=self.lumps['PLAYPAL'][:768]
 def patch(self,name):
  data=self.lumps[name];w,h,ox,oy=struct.unpack_from('<hhhh',data);px=bytearray(w*h*4)
  for x in range(w):
   pos=struct.unpack_from('<I',data,8+x*4)[0];prev=-1
   while data[pos]!=255:
    top,n=data[pos:pos+2];top=top+prev if top<=prev else top;prev=top;pos+=3
    for y,pal in enumerate(data[pos:pos+n],top):
     if 0<=y<h:px[4*(y*w+x):4*(y*w+x)+4]=self.pal[pal*3:pal*3+3]+b'\xff'
    pos+=n+1
  return w,h,-ox,-oy,px

def png(path,w,h,pix):
 def chunk(kind,data):return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data)&0xffffffff)
 Path(path).write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+chunk(b'IDAT',zlib.compress(b''.join(b'\0'+pix[y*w*4:(y+1)*w*4] for y in range(h)),9))+chunk(b'IEND',b''))

def blank():return bytearray(W*H*4)
def put(im,x,y,c):
 if 0<=x<W and 0<=y<H:im[(y*W+x)*4:(y*W+x)*4+4]=bytes(c)+b'\xff' if len(c)==3 else bytes(c)
def blit(im,patch,dy=0,dx=0,mirror=False,tone=None):
 w,h,x,y,px=patch
 for j in range(h):
  for i in range(w):
   idx=(j*w+i)*4;r,g,b,a=px[idx:idx+4]
   if not a:continue
   if tone and max(r,g,b)-min(r,g,b)<35:
    r,g,b=[min(255,round(v*t)) for v,t in zip((r,g,b),tone)]
   xx=x+i+dx;xx=W-1-xx if mirror else xx
   put(im,xx,y+j+dy,(r,g,b,a))
def poly(im,pts,c):
 for y in range(max(0,min(p[1] for p in pts)),min(H,max(p[1] for p in pts)+1)):
  hits=[]
  for (x1,y1),(x2,y2) in zip(pts,pts[1:]+pts[:1]):
   if min(y1,y2)<=y+.5<max(y1,y2):hits.append(x1+(x2-x1)*(y+.5-y1)/(y2-y1))
  hits.sort()
  for a,b in zip(hits[::2],hits[1::2]):
   for x in range(math.ceil(a),math.ceil(b)):put(im,x,y,c)

def bounds(im):
 pts=[(i%W,i//W) for i in range(W*H) if im[i*4+3]]
 assert pts,'Frame vacío';x=min(p[0] for p in pts);y=min(p[1] for p in pts);x1=max(p[0] for p in pts)+1;y1=max(p[1] for p in pts)+1
 cropped=bytearray().join(im[(j*W+x)*4:(j*W+x1)*4] for j in range(y,y1))
 return x,y,x1-x,y1-y,cropped

def base(wad,name,idle,flash=None,shift=0,scale_tone=None,variant=None):
 im=blank();p=wad.patch(idle);dy=H-p[3]-p[1]+shift
 blit(im,wad.patch(name),dy=dy,tone=scale_tone)
 if variant=='revolver':
  # Carcasa y tambor de ciencia ficción originales dibujados sobre la base libre.
  poly(im,[(153,81+shift),(164,80+shift),(169,101+shift),(166,112+shift),(151,112+shift),(148,101+shift)],(28,33,38))
  poly(im,[(155,83+shift),(163,83+shift),(166,101+shift),(164,109+shift),(154,109+shift),(152,101+shift)],(89,96,102))
  for j in range(84+shift,104+shift,3):
   poly(im,[(154,j),(158,j),(158,j+1),(154,j+1)],(154,158,161))
  poly(im,[(150,102+shift),(166,102+shift),(165,107+shift),(151,107+shift)],(51,58,65))
 if variant=='fusil':
  # Silueta de fusil retro, alargada, carril y carcasa color verde oliva.
  if name.startswith('SHTG') and name.endswith('A0'):
   # Perspectiva central; metal, cuerpo de color oliva, cargador lateral.
   def q(points,c):poly(im,[(x,y+shift) for x,y in points],c)
   q([(155,65),(164,65),(168,105),(183,138),(182,168),(138,168),(140,139),(151,103)],(27,30,28))
   q([(156,68),(162,68),(165,106),(177,139),(176,167),(143,167),(144,139),(154,104)],(71,83,68))
   q([(157,69),(159,69),(159,106),(150,139),(150,166),(143,166),(145,139),(154,104)],(119,132,110))
   q([(161,69),(163,70),(166,108),(177,137),(175,166),(168,166),(168,139),(162,109)],(39,51,43))
   q([(153,89),(167,89),(168,96),(152,96)],(31,36,32))
   q([(154,90),(166,90),(165,93),(155,93)],(142,150,130))
   for j in range(102,131,5):
    spread=(j-102)//4
    q([(153-spread,j),(166+spread,j),(167+spread,j+2),(152-spread,j+2)],(42,52,43))
   q([(146,137),(172,137),(175,153),(171,167),(146,167)],(61,70,62))
   q([(150,139),(155,139),(154,162),(149,162)],(109,120,105))
   q([(176,133),(188,142),(196,168),(181,168)],(28,36,34))
   q([(180,137),(185,144),(191,167),(184,167)],(88,99,81))
   q([(154,65),(156,61),(162,61),(164,65),(164,70),(154,70)],(30,34,32))
   q([(158,63),(160,63),(160,68),(158,68)],(185,65,41))
 if flash:blit(im,wad.patch(flash),dy=dy-29 if variant=="fusil" else dy)
 return im

def custom(wad,action,t):
 im=blank(); # Sólo manos de Freedoom, formas nuevas de píxel hechas aquí.
 if action=='hacha':
  # Mango diagonal, hoja metálica grande. Emplea la mano libre original.
  dx=int(45*t);dy=-int(25*t)
  poly(im,[(235-dx,169+dy),(247-dx,169+dy),(207-dx,66+dy),(197-dx,63+dy)],(37,25,19))
  poly(im,[(238-dx,167+dy),(244-dx,165+dy),(203-dx,67+dy),(199-dx,67+dy)],(127,81,39))
  poly(im,[(203-dx,61+dy),(195-dx,49+dy),(160-dx,43+dy),(138-dx,22+dy),(127-dx,52+dy),(139-dx,81+dy),(170-dx,88+dy),(207-dx,73+dy)],(26,30,34))
  poly(im,[(201-dx,60+dy),(193-dx,52+dy),(159-dx,47+dy),(140-dx,28+dy),(131-dx,52+dy),(142-dx,78+dy),(169-dx,83+dy),(202-dx,71+dy)],(95,105,109))
  poly(im,[(138-dx,29+dy),(132-dx,51+dy),(143-dx,77+dy),(169-dx,83+dy),(151-dx,68+dy)],(186,197,196))
  poly(im,[(158-dx,47+dy),(169-dx,57+dy),(195-dx,61+dy),(195-dx,71+dy),(173-dx,77+dy),(151-dx,68+dy)],(64,77,82))
  # Pixel wear and rust on metal, not a flat vector fill.
  for y in range(22+dy,89+dy):
   for x in range(125-dx,209-dx):
    if not (0<=x<W and 0<=y<H):continue
    index=(y*W+x)*4;r,g,b,a=im[index:index+4]
    if not a or max(r,g,b)-min(r,g,b)>30:continue
    f=((x*43+y*97+x*y*3)%17)-8
    put(im,x,y,(max(0,min(255,r+f)),max(0,min(255,g+f)),max(0,min(255,b+f)),255))
  hand=wad.patch('PUNGA0');blit(im,hand,dy=16+int(t*4),dx=120-dx)
 elif action=='accion_patada':
  y=int(26*(1-t));x=int(12*t)
  poly(im,[(184-x,168),(266-x,168),(246-x,115+y),(226-x,82+y),(199-x,71+y),(179-x,86+y),(170-x,112+y)],(22,28,27))
  poly(im,[(192-x,166),(249-x,166),(236-x,118+y),(223-x,92+y),(204-x,84+y),(185-x,98+y)],(61,77,50))
  poly(im,[(179-x,91+y),(198-x,73+y),(225-x,86+y),(235-x,112+y),(208-x,130+y),(177-x,116+y)],(35,40,42))
  poly(im,[(185-x,90+y),(199-x,81+y),(220-x,92+y),(229-x,111+y),(208-x,120+y),(183-x,112+y)],(109,115,111))
  for i in range(4):poly(im,[(186-x,92+y+i*5),(219-x,96+y+i*5),(222-x,99+y+i*5),(188-x,95+y+i*5)],(51,61,55))
 elif action=='accion_granada':
  shift=int(23*t);hand=wad.patch('PUNGA0');blit(im,hand,dy=-7-shift,dx=42)
  poly(im,[(153,108-shift),(177,108-shift),(179,144-shift),(152,144-shift)],(56,24,13))
  poly(im,[(156,110-shift),(175,110-shift),(175,141-shift),(156,141-shift)],(163,48,30))
  poly(im,[(157,113-shift),(173,113-shift),(173,120-shift),(157,120-shift)],(232,176,81))
  poly(im,[(160,107-shift),(161,97-shift),(170,92-shift),(171,95-shift),(164,100-shift),(163,108-shift)],(162,146,101))
 else:
  p=wad.patch('PUNGD0' if t>.35 else 'PUNGA0');blit(im,p,dy=H-p[3]-p[1])
 return im

# Idles/free classic animation frames and separate muzzle flashes, then
# extra fictional variants are derived from public-domain-compatible BSD art.
SPECS={
 'pistola':('PISGA0',['PISGB0','PISGC0','PISGD0','PISGA0'],['PISFA0',None,None,None]),
 'escopeta':('SHTGA0',['SHTGA0','SHTGB0','SHTGC0','SHTGD0','SHTGA0'],['SHTFA0','SHTFB0',None,None,None]),
 'sierra':('SAWGA0',['SAWGC0','SAWGD0'],[]),
 'fusil':('SHTGA0',['SHTGA0','SHTGA0','SHTGA0'],['SHTFA0','SHTFB0',None]),
 'revolver':('PISGA0',['PISGB0','PISGC0','PISGA0'],['PISFA0',None,None]),
 'doble':('SHT2A0',['SHT2A0','SHT2B0','SHT2C0','SHT2D0','SHT2E0','SHT2F0','SHT2G0','SHT2H0','SHT2A0'],['SHT2I0','SHT2J0']),
 'minigun':('CHGGA0',['CHGGA0','CHGGB0'],['CHGFA0','CHGFB0']),
 'plasma':('PLSGA0',['PLSGA0','PLSGB0'],['PLSFA0','PLSFB0']),
 'bfg':('BFGGA0',['BFGGB0','BFGGC0','BFGGA0'],['BFGFA0','BFGFB0',None]),
}
SOUNDS={'pistola':'DSPISTOL','escopeta':'DSSHOTGN','fusil':'DSPISTOL','cerrojo':'DSSGCOCK','cartucho':'DSDBLOAD','cargador':'DSDBCLS','sierra_loop':'DSSAWFUL','sierra_idle':'DSSAWIDL','hacha':'DSPUNCH','revolver':'DSRLAUNC','doble':'DSDSHTGN','minigun':'DSPISTOL','plasma':'DSPLASMA','bfg':'DSBFG'}
def run(wad):
 OUT.mkdir(parents=True,exist_ok=True);manifest={'version':1,'origin':'Freedoom 0.13.0 (BSD-3-Clause)','sets':{},'sounds':{}}
 preview=[]
 for key,(idle,fire,flashes) in SPECS.items():
  tone=(.72,.94,.70) if key=='fusil' else (.83,.96,1.12) if key=='revolver' else None
  variant=key if key in ['fusil','revolver'] else None
  def image(name,flash=None,shift=0):return base(wad,name,idle,flash,shift,tone,variant)
  states={'idle':[image(idle)],'fire':[image(name,flashes[i] if i<len(flashes) else None,2 if i==0 else 0) for i,name in enumerate(fire)]}
  if key=='sierra':states['idle'].append(image('SAWGB0'))
  if key in ('escopeta','doble'):
   pics=[image(k) for k in fire[2:-1]] or [image(idle,shift=20)]
   for state in ('open','insert','close','reload'):states[state]=pics if state!='close' else pics[::-1]
  else:states['reload']=[image(idle,shift=q) for q in (18,36,45,36,18)]
  states['select']=[image(idle,shift=q) for q in (16,8,0)]
  manifest['sets'][key]=save_set(key,states);preview.append((key,states['idle'][0]))
  if key in ('pistola','fusil','plasma'):
   # Compose two differently shifted mirrored copies, with flash/raise from each.
   dual={}
   for name,imgs in states.items():
    dual[name]=[]
    for i,src in enumerate(imgs):
     target=blank();offset=46 if key=='pistola' else 60
     for y in range(H):
      for x in range(W):
       j=(y*W+x)*4;pixel=src[j:j+4]
       if pixel[3]:put(target,x+offset,y,pixel);put(target,W-1-x-offset,y,pixel)
     dual[name].append(target)
   manifest['sets'][key+'_dual']=save_set(key+'_dual',dual)
 for action in ('hacha','accion_patada','accion_granada','accion_burla'):
  imgs=[custom(wad,action,t) for t in (0.,.4,1.,.6,0.)]
  states={'idle':imgs[:1] if action=='hacha' else imgs,'fire':imgs[1:],'select':imgs[:1]}
  manifest['sets'][action]=save_set(action,states)
  if action=='hacha':preview.append((action,imgs[0]))
 for key,name in SOUNDS.items():
  raw=wad.lumps[name];fmt,rate,n=struct.unpack_from('<HHI',raw)
  assert fmt==3 and n<=len(raw)-8
  data=raw[8:8+n];data=data[16:-16] if len(data)>32 else data
  rel='sonidos/'+key+'.wav';p=OUT/rel;p.parent.mkdir(exist_ok=True)
  with wave.open(str(p),'wb') as f:f.setnchannels(1);f.setsampwidth(1);f.setframerate(rate);f.writeframes(data)
  manifest['sounds'][key]=rel
 (OUT/'manifest.json').write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
 print('Freedoom:',len(manifest['sets']),'grupos,',sum(len(r['frames']) for r in manifest['sets'].values()),'fotogramas',len(SOUNDS),'sonidos')
 # Preview for visual QA, not included in repository.
 w,h=W*2,H*5;buf=bytearray(bytes([29,26,34,255])*(w*h))
 for i,(key,src) in enumerate(preview):
  x0=(i%2)*W;y0=(i//2)*H
  for y in range(H):
   for x in range(W):
    j=(y*W+x)*4
    if src[j+3]:i2=((y+y0)*w+x+x0)*4;buf[i2:i2+4]=src[j:j+4]
 png('/tmp/freedoom-andujar-armas.png',w,h,buf)

def save_set(key,states):
 frames={};seq={};dupes={};dir=OUT/key;dir.mkdir(exist_ok=True)
 for state,images in states.items():
  seq[state]=[]
  for i,im in enumerate(images):
   ident=bytes(im)
   if ident in dupes:name=dupes[ident]
   else:
    name=state+str(i);x,y,w,h,px=bounds(im);rel=key+'/'+name+'.png';png(OUT/rel,w,h,px)
    frames[name]={'file':rel,'x':x,'y':y};dupes[ident]=name
   seq[state].append(name)
 return {'frames':frames,'states':seq}
if __name__=='__main__':
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('wad');a=p.parse_args();run(Wad(a.wad))
