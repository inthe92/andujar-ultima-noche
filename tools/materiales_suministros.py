from PIL import Image,ImageDraw,ImageFont
import numpy as np
im=Image.new('RGB',(256,256),'#201d1b')
d=ImageDraw.Draw(im)
w='#e4d7b4';k='#171f20';gold='#ce9d55';teal='#215057';red='#8e2c23';green='#1a5646'
def txt(x,y,text,n,c):
 d.text((x,y),text,font=ImageFont.truetype('/System/Library/Fonts/Supplemental/Impact.ttf',n),anchor='mm',fill=c)
for i,color in enumerate([teal,red,green]):
 y=i*80
 d.rectangle((0,y,159,y+79),color,outline=w,width=2)
 d.rectangle((4,y+4,155,y+75),outline=gold)
 if i==2:
  d.rectangle((0,y,159,y+79),w,outline='#847a67',width=2)
  d.rectangle((5,y+5,154,y+74),outline=green,width=2)
  d.rectangle((12,y+13,66,y+67),green)
  d.rectangle((32,y+20,46,y+60),w)
  d.rectangle((19,y+33,59,y+47),w)
  txt(109,y+29,'BOTIQUÍN',19,green)
  txt(109,y+48,'URGENCIAS',12,k)
  txt(109,y+62,'A N D Ú J A R',9,green)
 else:
  d.polygon([(5,y+5),(77,y+5),(50,y+74),(5,y+74)],w)
  txt(31,y+29,'9' if not i else '12',42,color)
  txt(30,y+59,'MM' if not i else 'CAL.',14,k)
  txt(114,y+17,'S I E R R A',12,gold)
  txt(110,y+38,'LUGER' if not i else 'MONTE',25,w)
  d.line((72,y+55,147,y+55),gold)
  txt(106,y+64,'15    •    FMJ' if not i else '9    •    70 MM',12,w)
 d.rectangle((164,y,251,y+78),color,outline=gold,width=2)
 for j in range(3):
  x=182+j*23
  if i==2:
   d.rectangle((178,y+31,237,y+46),w);d.rectangle((200,y+9,215,y+68),w)
  else:
   d.rectangle((x-6,y+26,x+6,y+65),gold if not i else '#d95035',outline=k)
   d.rectangle((x-7,y+55,x+7,y+66),gold,outline=k)
   d.rectangle((x-4,y+26,x-2,y+52),w)
   if not i:d.ellipse((x-5,y+12,x+5,y+32),'#dc864d')
rng=np.random.default_rng(42)
data=np.array(im,dtype=float)
data+=rng.normal(0,8,(256,256,1))
for j in range(470):
 x,y=rng.integers(0,252,2)
 data[y,x:x+rng.integers(1,5)]*=rng.choice([.5,1.35])
data[242:]=255
# Poly Haven, CC0. Diffuse maps via https://polyhaven.com/a/<name>
import urllib.request,json
from pathlib import Path
def material(name):
 path=Path('/tmp/'+name+'.jpg')
 if not path.exists():
  url=json.load(urllib.request.urlopen('https://api.polyhaven.com/files/'+name))['Diffuse']['1k']['jpg']['url']
  urllib.request.urlretrieve(url,path)
 a=np.array(Image.open(path).convert('L').resize((256,256)),float)
 return np.clip((a-a.mean())/max(1,a.std()),-3,2)[:,:,None]
metal=material('metal_plate_02')
rust=material('rusty_painted_metal')
grain=material('brown_leather')
atlas=np.zeros((512,512,3))
atlas[:256,:256]=data*(.97+.1*grain+.07*rust)
atlas[160:240,:256]= (data*(.98+.14*metal+.1*rust))[160:240]
atlas[:256,256:]=205+metal*31+rust*12
atlas[256:,:256]=204+grain*21+rust*14
im=Image.new('RGB',(256,256),'#9d2318')
d=ImageDraw.Draw(im)
for y in [0,128]:
 d.rectangle((0,y+3,255,y+124),w,outline=gold,width=4)
 txt(128,y+45,'BENGALA',48,red)
 txt(128,y+88,'S O S    •    R O J A',19,k)
atlas[256:,256:]=np.array(im)*(.98+.1*metal+.05*rust)
Image.fromarray(np.uint8(np.clip(atlas,0,255))).save('noche/suministros/etiquetas.png')
