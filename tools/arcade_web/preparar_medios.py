#!/usr/bin/env python3
"""Rehace los medios de la portada web desde el arte del juego.

No forma parte de la exportación: el resultado se versiona en medios/.
Necesita Pillow, fonttools y brotli. Los vídeos se hacen aparte (ver la nota
docs/cambios/2026-12-25-portada-web.md).
"""
from pathlib import Path
import io,json
from PIL import Image
from fontTools import subset
ROOT=Path(__file__).resolve().parents[2]
ARTE=ROOT/'noche/arcade/recursos_propios'
SALIDA=Path(__file__).resolve().parent/'medios'
JEFES=['olivo','bruja','compania','nodriza','serpiente','atlante','decapitado','comediante','virgen_noche']

def abrir(p):return Image.open(p).convert('RGBA')
def guardar(im,nombre,**k):
 im.save(SALIDA/nombre,'WEBP',method=6,**k);print(nombre,im.size,(SALIDA/nombre).stat().st_size//1024,'KB')

def tira(alias):
 """Ocho vistas en orden de giro y los gestos de ataque, con los pies alineados."""
 d=json.loads((ARTE/f'{alias}.json').read_text())
 giro=[d['frames']['DIRECCION'][str(i)] for i in range(1,9)]
 poses=[(q['name'],q['flip']) for q in giro]+[(n,False) for n in dict.fromkeys(d['states']['attack']+d['states']['attack_alt']) if n in d['files']][:4]
 datos=[]
 for nombre,flip in poses:
  f=d['files'][nombre];im=abrir(ARTE/f['file']);ox=f['ox']
  if flip:im=im.transpose(Image.FLIP_LEFT_RIGHT);ox=im.width-ox
  datos.append((im,ox,f['oy']))
 izq=max(o for _,o,_ in datos);der=max(i.width-o for i,o,_ in datos)
 arr=max(o for *_,o in datos);aba=max(i.height-o for i,_,o in datos)
 w=2*max(izq,der);h=arr+aba;hoja=Image.new('RGBA',(w*len(datos),h))
 for n,(im,ox,oy) in enumerate(datos):hoja.alpha_composite(im,(n*w+w//2-ox,arr-oy))
 guardar(hoja,f'jefe-{alias}.webp',quality=82,alpha_quality=90)
 mini=datos[0][0];mini=mini.crop(mini.getbbox());c=int(min(mini.width,mini.height)*.62)
 x=(mini.width-c)//2;cara=mini.crop((x,0,x+c,c)).resize((112,112),Image.LANCZOS)
 guardar(cara,f'cara-{alias}.webp',quality=80)
 return {'n':len(datos),'w':w,'h':h}

def fuente():
 o=subset.Options();o.flavor='woff2';o.layout_features=['*'];o.name_IDs=['*'];o.notdef_outline=True
 f=subset.load_font(str(ROOT/'noche/tipos/cormorantgaramond.ttf'),o);s=subset.Subsetter(o)
 s.populate(unicodes=[*range(0x20,0x7f),*range(0xa0,0x180),0x2013,0x2014,0x2018,0x2019,0x201c,0x201d,0x2026,0x2022,0xd7]);s.subset(f)
 b=io.BytesIO();subset.save_font(f,b,o);(SALIDA/'cormorant.woff2').write_bytes(b.getvalue());print('cormorant.woff2',len(b.getvalue())//1024,'KB')

if __name__=='__main__':
 SALIDA.mkdir(exist_ok=True)
 print(json.dumps({a:tira(a) for a in JEFES}))
 logo=abrir(ROOT/'noche/arcade/marca/logo.png');logo=logo.crop(logo.getbbox());logo.thumbnail((1200,1200),Image.LANCZOS);guardar(logo,'logo.webp',quality=84)
 guardar(abrir(ARTE/'iconos_armas.png'),'armas.webp',quality=84)
 guardar(abrir(ARTE/'balas_jefes.png').crop((0,0,512,512)),'balas.webp',lossless=True)
 guardar(abrir(ARTE/'hud_metal/cartela.png'),'marco.webp',quality=88)
 guardar(Image.open(ARTE/'leyendas.webp').convert('RGB'),'archivo.webp',quality=80)
 fuente()
