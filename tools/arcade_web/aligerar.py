"""Quita de la copia web lo que solo usa Historia. Nunca toca el repositorio.

La web arranca siempre en Arcade (arena.gd, `arcade_mode`), pero comparte
scripts con Historia. Hay dos casos:
 FUERA   se carga con load() solo en Historia: se borra de la copia.
 VACIAS  está atado con preload() en un script común: la ruta debe existir,
         así que se deja una imagen transparente de 4×4 con la misma ruta.
"""
from pathlib import Path
import json, struct, zlib

FUERA=(
 # Capas del mapa y distrito que Arcade no monta.
 'andujar/atlas/arboles.png','andujar/atlas/casas.png','andujar/atlas/hitos.png',
 'andujar/atlas/publico.png','andujar/atlas/cielo.png','andujar/atlas/coches.png','andujar/sprites.png',
 'andujar/colon_feria/*.png',
 # Narración, música y sonido de Historia.
 'noche/rusty_piano_drones.mp3','noche/romeria.ogg','noche/intro/narracion.mp3','noche/vigilia.wav',
 # Atlas de enemigos y fauna anteriores a los demonios propios.
 'noche/horda.png','noche/cofrades.png','noche/huida.png','noche/miliciano.png','noche/sanitario.png',
 'noche/arsenal.png','noche/mauser.png','noche/zippo.png','noche/escopeta.png','noche/arcade/referencia_hud.jpg',
)
VACIAS=(
 'noche/medalla/*.png','noche/intro/*.webp','noche/infectados/**/*.png',
 'noche/romeros.png','noche/rescate.png','noche/policia.png','noche/suministros/etiquetas.png',
)
FAROLA='noche/objetos/ollerias/FarolaOllerias.glb'

def _png(w=4,h=4,rgba=(0,0,0,0)):
 def bloque(tipo,datos):
  return struct.pack('>I',len(datos))+tipo+datos+struct.pack('>I',zlib.crc32(tipo+datos))
 fila=b'\0'+bytes(rgba)*w
 return b'\x89PNG\r\n\x1a\n'+bloque(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+bloque(b'IDAT',zlib.compress(fila*h))+bloque(b'IEND',b'')

def _webp(w=4,h=4,rgba=(0,0,0,0)):
 # VP8L sin transformaciones ni caché; cada canal es un código de un símbolo.
 bits=0;n=0
 def pon(valor,cuantos):
  nonlocal bits,n
  bits|=valor<<n;n+=cuantos
 pon(0x2f,8);pon(w-1,14);pon(h-1,14);pon(1,1);pon(0,3)
 pon(0,1);pon(0,1);pon(0,1) # sin transformaciones, caché ni metacódigos
 for simbolo in (rgba[1],rgba[0],rgba[2],rgba[3],0):
  pon(1,1);pon(0,1);pon(1,1);pon(simbolo,8)
 datos=bits.to_bytes((n+7)//8,'little')
 trozo=b'VP8L'+struct.pack('<I',len(datos))+datos+b'\0'*(len(datos)%2)
 return b'RIFF'+struct.pack('<I',4+len(trozo))+b'WEBP'+trozo

def _farola(ruta):
 # farolas_2d.gd sustituye esta malla por un sprite al montar la calle.
 # Se conserva un triángulo con el mismo nodo, material y límites.
 b=ruta.read_bytes();n=struct.unpack('<I',b[12:16])[0]
 j=json.loads(b[20:20+n]);a=j['accessors'][j['meshes'][0]['primitives'][0]['attributes']['POSITION']]
 lo,hi=a['min'],a['max']
 pos=struct.pack('<9f',*lo,*hi,lo[0],hi[1],lo[2]);normal=struct.pack('<9f',*(0,0,1)*3)
 uv=struct.pack('<6f',0,0,1,1,0,1);indices=struct.pack('<3I',0,1,2);imagen=_png()
 binario=b'';vistas=[]
 for datos in (pos,normal,uv,indices,imagen):
  vistas.append({'buffer':0,'byteOffset':len(binario),'byteLength':len(datos)})
  binario+=datos+b'\0'*(-len(datos)%4)
 nuevo={'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':j['nodes'],
  'meshes':[{'primitives':[{'attributes':{'POSITION':0,'NORMAL':1,'TEXCOORD_0':2},'indices':3,'material':0}]}],
  'materials':[{'doubleSided':True,'pbrMetallicRoughness':{'baseColorTexture':{'index':0}},'normalTexture':{'index':0}}],
  'textures':[{'source':0}],'images':[{'mimeType':'image/png','bufferView':4}],
  'accessors':[{'bufferView':0,'componentType':5126,'count':3,'type':'VEC3','min':lo,'max':hi},
   {'bufferView':1,'componentType':5126,'count':3,'type':'VEC3'},{'bufferView':2,'componentType':5126,'count':3,'type':'VEC2'},
   {'bufferView':3,'componentType':5125,'count':3,'type':'SCALAR'}],
  'bufferViews':vistas,'buffers':[{'byteLength':len(binario)}]}
 texto=json.dumps(nuevo).encode();texto+=b' '*(-len(texto)%4)
 ruta.write_bytes(struct.pack('<III',0x46546C67,2,28+len(texto)+len(binario))+struct.pack('<II',len(texto),0x4E4F534A)+texto+struct.pack('<II',len(binario),0x004E4942)+binario)

def aligerar(dst,color=(0,0,0,0)):
 """Devuelve los bytes retirados. `color` sirve para delatar usos en pantalla."""
 dst=Path(dst);antes=0;despues=0
 for patron in FUERA:
  rutas=sorted(dst.glob(patron))
  if not rutas:raise SystemExit('aligerar: no hay nada en '+patron)
  for ruta in rutas:
   antes+=ruta.stat().st_size;ruta.unlink()
   Path(str(ruta)+'.import').unlink(missing_ok=True)
 for patron in VACIAS:
  rutas=sorted(dst.glob(patron))
  if not rutas:raise SystemExit('aligerar: no hay nada en '+patron)
  for ruta in rutas:
   antes+=ruta.stat().st_size
   ruta.write_bytes((_webp if ruta.suffix=='.webp' else _png)(rgba=color));despues+=ruta.stat().st_size
 ruta=dst/FAROLA;antes+=ruta.stat().st_size;_farola(ruta);despues+=ruta.stat().st_size
 print(f'Copia web aligerada: {(antes-despues)/1e6:.1f} MB de Historia fuera.')
 return antes-despues
