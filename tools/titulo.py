from PIL import Image,ImageFont,ImageDraw
from pathlib import Path
import random as R
R.seed(55)
f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Impact.ttf',75)
msg='ÚLTIMA NOCHE'
x,y,u,v=f.getbbox(msg);w=u-x+18;h=v-y+21
im=Image.new('RGBA',(w,h));d=ImageDraw.Draw(im);d.fontmode='1'
for o in range(7,-1,-1):
 d.text((9-x,6-y+o),msg,font=f,stroke_width=5,stroke_fill='#0b0810',fill='#2f1620')
for o in range(6,-1,-1):d.text((9-x,6-y+o),msg,font=f,stroke_width=1,stroke_fill='#d35024' if o==0 else '#59171f',fill='#7c241e' if o else '#ffffff')
for i in range(w):
 for j in range(h):
  if im.getpixel((i,j))[0]!=255:continue
  t=j/h
  k=R.randrange(-17,10)
  if im.getpixel((i,j+1))[0]<255:k=-64
  if R.random()<.033:k-=R.randint(20,129)
  im.putpixel((i,j),tuple(max(0,min(255,int(c+k))) for c in [271-20*t,261-178*t*t,214-196*t]))
for i in range(95):
 x=R.randrange(8,w-8);y=R.randrange(10,h-9)
 if im.getpixel((x,y))[0]>205:d.line((x,y,x-R.randint(0,5),y+R.randint(1,6)),fill='#451c21')
im.save(Path(__file__).resolve().parents[1]/'noche/titulo.png')
