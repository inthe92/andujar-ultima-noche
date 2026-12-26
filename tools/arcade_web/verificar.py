#!/usr/bin/env python3
"""Verifica límites Pages, identidades, compresión y ausencia del paquete privado."""
from pathlib import Path
import argparse, hashlib, json, os, re, struct, subprocess,tempfile,zlib
ROOT=Path(__file__).resolve().parents[2]
DIST=ROOT/'sitio/dist'; RAW=ROOT/'web'
parser=argparse.ArgumentParser();parser.add_argument('--godot',default=os.getenv('GODOT','godot'));args=parser.parse_args()
files=[p for p in DIST.rglob('*') if p.is_file()]
assert len(files)<=20000 and all(p.stat().st_size<=25*1024**2 for p in files),'Límite Cloudflare Pages'
manifest=json.loads((DIST/'version.json').read_bytes())
assets=manifest['assets'];total=0
for base in ('index.wasm','index.pck'):
 decoder=zlib.decompressobj(16+zlib.MAX_WBITS); digest=hashlib.sha256();size=0
 count=manifest['blocks'][base];assert count>=1
 for i in range(count):
  name=f'{base}.{i}.bin';assert name in assets
  data=(DIST/name).read_bytes();total+=len(data)
  raw=decoder.decompress(data);digest.update(raw);size+=len(raw)
 assert decoder.eof and not decoder.unused_data and size==manifest['sizes'][base],f'Tamaño inválido: {base}'
 assert digest.hexdigest()==hashlib.sha256((RAW/base).read_bytes()).hexdigest(),f'Binario distinto: {base}'
assert total==manifest['total'],'Total manifest incorrecto'
for name in ('index.html','index.js','arranque.js','idiomas.js','gyro.js','creditos.txt','creditos-historia.txt'):assert (DIST/name).stat().st_size>0
for name,expected in assets.items():assert hashlib.sha256((DIST/name).read_bytes()).hexdigest()[:16]==expected,f'Huella incorrecta: {name}'
# Comprobar todos los tamaños y rutas de los iconos que servirá Pages.
app=json.loads((DIST/'manifest.webmanifest').read_text())
assert app['start_url']=='./' and app['scope']=='./' and app['display']=='standalone'
html=(DIST/'index.html').read_text()
# La portada no puede apuntar a un medio que no se publique.
portada=html+(DIST/'portada.css').read_text()+(DIST/'portada.js').read_text()
medios=set(re.findall(r'medios/[\w-]+\.(?:webp|jpg|mp4|woff2)',portada))|{f'medios/{t}-{j}.webp' for t in ('jefe','cara') for j in re.findall(r'"id": "(\w+)"',portada)}
assert len(medios)>=26 and not [m for m in medios if m not in assets],f'Faltan medios de la portada: {[m for m in medios if m not in assets]}'
assert 'rel="manifest" href="manifest.webmanifest"' in html
for dim in (16,32,48,180,192,512):
 name=f'iconos/icono-{dim}.png';data=(DIST/name).read_bytes()
 assert name in assets and data[:8]==b'\x89PNG\r\n\x1a\n' and struct.unpack('>II',data[16:24])==(dim,dim),f'Icono inválido: {name}'
 if dim<=180:assert f'href="{name}"' in html
 else:assert any(i['src']==name and i['sizes']==f'{dim}x{dim}' for i in app['icons'])
# Cargar el PCK real en un proyecto vacío. Nunca inspeccionar el recurso local.
# Los scripts del juego sí pueden mencionar su ruta opcional; sólo importa que
# el paquete no exporte ninguna entrada debajo de ella.
with tempfile.TemporaryDirectory(prefix='verificar-arcade-pck-') as tmp:
 p=Path(tmp);(p/'project.godot').write_text('config_version=5\n[application]\nconfig/name="Verificar"\n')
 (p/'check.gd').write_text('''extends SceneTree
func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.size()!=2 or not ProjectSettings.load_resource_pack(args[0]):
  print("PCK no pudo cargarse");quit(2);return
 if DirAccess.dir_exists_absolute("res://noche/arcade/recursos_brutal") or FileAccess.file_exists("res://noche/arcade/recursos_brutal/manifest.json") or FileAccess.file_exists("res://noche/arcade/recursos_brutal/monstruos.json"):
  print("PCK contiene recursos Brutal Doom privados");quit(3);return
 if not ResourceLoader.exists("res://noche/centro.tscn") or not (load("res://noche/centro.tscn") is PackedScene):
  print("PCK no contiene el mapa");quit(4);return
 if not (load("res://noche/portada/inicio.tscn") is PackedScene):
  print("PCK no contiene entrada Arcade");quit(4);return
 var env=load("res://noche/ambiente/atmosfera.tres")
 if not env or not is_equal_approx(env.adjustment_brightness,0.95):
  print("Atmósfera web no cargada");quit(5);return
 if args[1]=="freedoom":
  var root="res://noche/arcade/recursos_freedoom/"
  if not FileAccess.file_exists(root+"manifest.json"):
   print("Falta el arsenal Freedoom en el PCK");quit(6);return
  if DirAccess.dir_exists_absolute(root+"monstruos") or FileAccess.file_exists(root+"monstruos.json"):
   print("Hay monstruos ajenos en el PCK");quit(6);return
  var weapons=JSON.parse_string(FileAccess.get_file_as_string(root+"manifest.json"))
  if not weapons is Dictionary or weapons.get("sets",{}).size()<10:
   print("Arsenal Freedoom incompleto");quit(6);return
  for group in weapons.sets.values():
   if group.frames.is_empty() or not (load(root+group.frames.values()[0].file) is Texture2D):
    print("No se pudo cargar sprite Freedoom de arma");quit(7);return
  var propios="res://noche/arcade/recursos_propios/"
  if DirAccess.dir_exists_absolute(propios+"fuentes"):
   print("Hojas originales privadas en PCK");quit(8);return
  for alias in ["romero","romera","cofrade","caballo","paloma","cofrade_maza","nodriza","serpiente","atlante","decapitado","egilona","comediante","bruja","olivo","compania","anima","trepador","trepador_mayor","tonelero","carretero","jabali","fogonero"]:
   if not FileAccess.file_exists(propios+alias+".json"):
    print("Falta el manifiesto del demonio propio: "+alias);quit(8);return
   var monstruo=JSON.parse_string(FileAccess.get_file_as_string(propios+alias+".json"))
   if not monstruo is Dictionary or monstruo.get("files",{}).is_empty():
    print("Manifiesto inválido: "+alias);quit(8);return
   for frame in monstruo.files.values():
    if not (load(propios+str(frame.file)) is Texture2D):
     print("No se pudo cargar sprite propio "+alias);quit(8);return
  print("MONSTRUOS PROPIOS OK")
  for atlas in ["balas_jefes.png","objetos_romeros.png","barriles_romeros.png","NaranjoIncendio.png","pickups_armas_giro.png","hud_metal/cartela.png","hud_metal/rostros.png","pentagrama_spawn.png","efectos_originales.png","reliquias.png","taberna.webp","leyendas.webp","proyectiles_leyendas.png","sangre.png","armas/accion_remate/corta.png","marcos/sangre.webp","marcos/fuego.webp","marcos/berserk.webp","marcos/oro.webp"]:
   if not (load(propios+atlas) is Texture2D):
    print("Falta el atlas propio "+atlas);quit(8);return
  var dimensiones={"balas_jefes.png":Vector2(512,768),"sangre.png":Vector2(512,512),"marcos/sangre.webp":Vector2(1024,576),"marcos/fuego.webp":Vector2(1024,576),"marcos/berserk.webp":Vector2(1024,576),"marcos/oro.webp":Vector2(1024,576),"leyendas.webp":Vector2(1280,720),"proyectiles_leyendas.png":Vector2(1456,112),"reliquias.png":Vector2(576,432),"taberna.webp":Vector2(1280,720),"objetos_romeros.png":Vector2(1152,960),"barriles_romeros.png":Vector2(1536,1152),"NaranjoIncendio.png":Vector2(576,1344),"hud_metal/cartela.png":Vector2(823,414),"hud_metal/rostros.png":Vector2(1024,768),"pentagrama_spawn.png":Vector2(1024,832),"efectos_originales.png":Vector2(1568,896)}
  for atlas in dimensiones:
   if load(propios+atlas).get_size()!=dimensiones[atlas]:
    print("Atlas HD incorrecto: "+atlas);quit(8);return
  var giro=load(propios+"pickups_armas_giro.png")
  if giro.get_size()!=Vector2(2048,1536):
   print("Atlas de giro de armas incorrecto");quit(8);return
  for shader in [propios+"atlas_sprite.gdshader","res://noche/arcade/naranjo_incendio.gdshader","res://noche/arcade/pentagrama.gdshader","res://noche/arcade/efectos_graficos.gdshader"]:
   if not (load(shader) is Shader):
    print("Falta el shader de atlas propio "+shader);quit(8);return
  print("ATLAS PROPIOS OK")
  var armas_propias_path=propios+"armas_propias.json"
  if not FileAccess.file_exists(armas_propias_path):
   print("Falta el manifiesto de armas propias");quit(8);return
  var armas_propias=JSON.parse_string(FileAccess.get_file_as_string(armas_propias_path))
  if not armas_propias is Dictionary or not ["pistola","escopeta","sierra","fusil","doble","desbrozadora","lanzacohetes"].all(func(alias):return armas_propias.get("sets",{}).has(alias)):
   print("Manifiesto de armas propias inválido");quit(8);return
  for alias in armas_propias.sets:
   for frame in armas_propias.sets[alias].frames.values():
    if not (load(propios+str(frame.file)) is Texture2D):
     print("No se pudo cargar un sprite de arma propia "+alias);quit(8);return
  print("ARMAS PROPIAS OK")
  if weapons.get("sounds",{}).is_empty():
   print("No hay sonidos Freedoom");quit(9);return
  for f in weapons.sounds.values():
   if not (load(root+str(f)) is AudioStream):
    print("No se pudo cargar sonido Freedoom");quit(9);return
  print("FREEDOOM PÚBLICO OK")
 print("PCK PÚBLICO OK");quit()
''')
 result=subprocess.run([args.godot,'--headless','--path',tmp,'--script',str(p/'check.gd'),'--',str(RAW/'index.pck'),'freedoom' if (ROOT/'noche/arcade/recursos_freedoom').is_dir() else 'sin-freedoom'],capture_output=True,text=True)
 print(result.stdout)
 assert result.returncode==0 and 'PCK PÚBLICO OK' in result.stdout and not re.search(r'SCRIPT ERROR:|Parse Error:|Failed loading resource',result.stdout+result.stderr,re.I),result.stderr
print(f'Pages listo: {len(files)} archivos, {len(assets)} huellas verificadas, PCK sin recursos privados.')
