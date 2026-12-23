#!/usr/bin/env python3
"""Recorta barriles y animación de las dos láminas locales del usuario sin texto.
Pillow y NumPy. Todos los fotogramas comparten escala y ancla del pie.
"""
from pathlib import Path
import numpy as np
from PIL import Image,ImageDraw
root=Path(__file__).resolve().parents[1]
out=root/'noche/arcade/recursos_propios'
fuentes=out/'fuentes'
base=Image.open(fuentes/'barriles-graficos.jpg').convert('RGB')
anim=Image.open(fuentes/'barriles-animacion.jpg').convert('RGB')
assert base.size==(1536,2048) and anim.size==(2048,1152)
# Los cortes comparten y=380..764 en el strip; conservar su escala y su pie.
frames=[(27,380,261,770),(270,380,514,770),(514,380,770,770),(770,380,1034,770),(1034,380,1296,770),(1296,380,1555,770),(1555,380,1783,770),(1783,380,2031,770)]
variantes=[(874,101,1328,704),(96,835,485,1368),(1038,818,1475,1365)]
labels=['entero','mecha','dañado','ruptura A','ruptura B','ruptura C','escombros','brasas','pólvora','corrosivo','azufre']

def transparente(crop):
 rgb=np.array(crop).astype(np.float32);lo=rgb.min(axis=2);sat=rgb.max(axis=2)-lo
 a=np.maximum(np.clip((246-lo)/65,0,1),np.clip((sat-16)/65,0,1))
 a[lo>242]=0;a[a<.08]=0
 rgb=np.clip((rgb-(1-a[:,:,None])*255)/np.maximum(a[:,:,None],.01),0,255)
 return Image.fromarray(np.concatenate((rgb,(255*a)[:,:,None]),axis=2).astype('uint8'),'RGBA')

C=256;cols=4;rows=3
atlas=Image.new('RGBA',(C*cols,C*rows));qa=Image.new('RGB',(cols*270,rows*280),(24,22,25));d=ImageDraw.Draw(qa)
for i in range(len(labels)):
 if i<8:
  area=frames[i];pic=transparente(anim.crop(area));factor=.59
  pic=pic.resize((round(pic.width*factor),round(pic.height*factor)),Image.Resampling.LANCZOS)
  # Todos los dibujos de la animación llegan aproximadamente al y=752.
  # El punto de anclaje común del piso queda en la fila 239 de cada celda.
  y=239-round((752-area[1])*factor)
 else:
  pic=transparente(base.crop(variantes[i-8]));pic=pic.crop(pic.getbbox());pic.thumbnail((200,174),Image.Resampling.LANCZOS)
  y=239-pic.height
 x=(C-pic.width)//2
 ax=(i%cols)*C;ay=(i//cols)*C
 atlas.paste(pic,(ax+x,ay+y))
 qx=i%cols*270;qy=i//cols*280
 qa.paste(pic,(qx+7+x,qy+y),pic)
 d.line((qx,qy+239,qx+269,qy+239),fill=(83,75,67),width=1)
 d.text((qx+3,qy+258),f'{i:02} {labels[i]}',fill=(238,218,162))
atlas.save(out/'barriles_romeros.png',optimize=True)
qa.save('/tmp/arcade-barriles-atlas-qa.png')
print('Barriles:',atlas.size,len(labels),'celdas; pivot común 239')
