#!/usr/bin/env python3
"""Recorte técnico de la lámina del usuario; elimina la cartulina blanca y textos.
Necesita Pillow y NumPy. La lámina propia completa nunca sale del directorio fuentes/.
Usar: python3 tools/preparar_objetos_romeros.py [ruta-a-la-lámina.jpg]
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image,ImageDraw

root=Path(__file__).resolve().parents[1]
out=root/'noche/arcade/recursos_propios'
source=Path(sys.argv[1]) if len(sys.argv)>1 else out/'fuentes/recursos-graficos.jpg'
im=Image.open(source).convert('RGB')
assert im.size==(1536,2048),im.size
# Coordenadas de recorte exactas, antes de los títulos/etiquetas de la lámina.
areas={
 'cartuchos':(94,1023,527,1293),'botiquin':(89,666,442,949),'bota':(546,660,855,949),
 'caliz':(1137,984,1434,1293),'sello_romero':(41,85,553,594),
 'medalla_plata':(960,656,1122,945),'medalla_bronce':(1127,645,1313,945),'medalla_cruz':(1320,658,1463,932),
 'sello_cadenas':(565,137,1082,572),'sello_cruz':(1082,125,1502,555),'vara':(615,981,991,1318),
 'rueda':(69,1396,437,1783),'hito':(464,1416,815,1782),'farol':(869,1405,1123,1766),'cruz':(1191,1403,1457,1778),
 'calavera_roja':(65,1904,193,2034),'calavera_oro':(204,1904,332,2034),'calavera_azul':(345,1904,474,2034),
 'llave_roja':(518,1904,647,2035),'llave_oro':(655,1904,786,2035),'llave_plata':(793,1904,921,2035),'llave_azul':(930,1904,1064,2035),
 'fuego':(1110,1898,1211,2033),'romero':(1237,1904,1350,2034),'demonio':(1360,1901,1480,2035)
}
order=['cartuchos','balas','celulas','botiquin','bota','caliz','sello_romero','medalla_plata','medalla_bronce','medalla_cruz','sello_cadenas','sello_cruz','vara','rueda','hito','farol','cruz','calavera_roja','calavera_oro','calavera_azul','llave_roja','llave_oro','llave_plata','llave_azul','fuego','romero','demonio']

def cut(name):
 rgb=np.array(im.crop(areas[name])).astype(np.float32)
 # La hoja tiene blanco JPEG no uniforme. Quitar el matte de fondo, incluso
 # en los huecos del sello o de la cadena. El mínimo RGB distingue la luz
 # cálida pintada del papel casi neutro. Los bordes conservan transparencia.
 lo=rgb.min(axis=2);sat=rgb.max(axis=2)-lo
 alpha=np.clip((246-lo)/65,0,1)
 alpha=np.maximum(alpha,np.clip((sat-16)/65,0,1))
 alpha[lo>242]=0
 alpha[alpha<.08]=0
 if name=='vara':
  # El remate diagonal de la vara llega al nivel de su rótulo; retirar sólo
  # la caja de texto a la derecha, sin seccionar la punta de madera.
  alpha[1295-areas[name][1]:,700-areas[name][0]:]=0
 rgb=np.clip((rgb-(1-alpha[:,:,None])*255)/np.maximum(alpha[:,:,None],.01),0,255)
 rgba=np.concatenate((rgb,(alpha*255)[:,:,None]),axis=2).astype('uint8')
 pic=Image.fromarray(rgba,'RGBA');bbox=pic.getbbox();assert bbox,name
 return pic.crop(bbox)

def variante(pic,hu):
 arr=np.array(pic.convert('RGB').convert('HSV')); a=np.array(pic.getchannel('A'))
 # Recolorear exclusivamente los detalles rojo/cobrizos, manteniendo el
 # metal desgastado, las ramas, los cierres y el dibujo original.
 mask=(arr[:,:,0]<28)&(arr[:,:,1]>105)&(arr[:,:,2]>110)&(a>80)
 arr[:,:,0][mask]=hu
 ret=Image.fromarray(arr,'HSV').convert('RGBA');ret.putalpha(Image.fromarray(a));return ret

cuts={k:cut(k) for k in areas}
cuts['balas']=variante(cuts['cartuchos'],36);cuts['celulas']=variante(cuts['cartuchos'],94)
cell=128;cols=6;rows=5
atlas=Image.new('RGBA',(cell*cols,cell*rows))
qa=Image.new('RGB',(cols*160,rows*160),(24,22,25));draw=ImageDraw.Draw(qa)
for i,key in enumerate(order):
 pic=cuts[key].copy();pic.thumbnail((120,120),Image.Resampling.LANCZOS)
 x=(i%cols)*cell+(cell-pic.width)//2;y=(i//cols)*cell+(cell-pic.height)//2
 atlas.paste(pic,(x,y))
 qx=i%cols*160;qy=i//cols*160
 qa.paste(pic,(qx+(160-pic.width)//2,qy+(134-pic.height)//2),pic)
 draw.text((qx+3,qy+137),f'{i:02} {key}',fill=(238,218,162))
atlas.save(out/'objetos_romeros.png',optimize=True)
qa.save('/tmp/arcade-objetos-atlas-qa.png')
print(f'Atlas {atlas.size}, {len(order)} recortes, {atlas.getchannel("A").getextrema()} alpha')
