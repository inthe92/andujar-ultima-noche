#!/usr/bin/env python3
"""Exportar sólo el Arcade público: copia de trabajo aislada y lista blanca de Git."""
from pathlib import Path
import argparse, gzip, hashlib, json, os, re, shutil, subprocess, tempfile
from aligerar import aligerar

ROOT=Path(__file__).resolve().parents[2]
SELF=Path(__file__).resolve().parent
DIST=ROOT/'sitio/dist'
RAW=ROOT/'web'
BLOCK=2*1024**2
PROHIBIDO='noche/arcade/recursos_brutal/'
# Láminas de partida del HUD: el juego ya no las carga y pesan 3 MB.
SIN_USO=tuple('noche/arcade/recursos_propios/'+n for n in ('hud_referencia.png','hud_metal_referencia.jpg','retrato_comic.png'))

def run(*command, **kwargs):
 return subprocess.run(command, cwd=ROOT, check=True, **kwargs)

def run_godot(*command):
 # Godot puede devolver 0 a pesar de que una escena se haya omitido al fallar.
 # No publicar ante ningún error de script, parseo o recurso que no cargue.
 r=subprocess.run(command,cwd=ROOT,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,errors='replace')
 print(r.stdout,flush=True)
 if r.returncode or re.search(r'SCRIPT ERROR:|Parse Error:|Failed loading resource',r.stdout,re.I):
  raise SystemExit('Falló Godot durante la importación/exportación. No publicar.')

def copy_project(dst):
 # Nunca copiar .git, caché de importación, archivos de otros checkouts,
 # backups ni recursos privados. Sólo escena/recursos versionados y project.godot.
 tracked=run('git','ls-files','-z',stdout=subprocess.PIPE).stdout.decode().split('\0')
 if any(p.startswith(PROHIBIDO) or p.lower().endswith(('.pk3','.wad')) for p in tracked):
  raise SystemExit('Hay recursos Brutal Doom en Git; abortando publicación.')
 for name in tracked:
  if name!='project.godot' and not name.startswith(('noche/','andujar/')):continue
  if name.startswith(SIN_USO):continue
  if name.startswith(('noche/arcade/recursos_propios/fuentes/','noche/arcade/recursos_freedoom/monstruos/')) or name=='noche/arcade/recursos_freedoom/monstruos.json':continue
  src=ROOT/name
  if src.is_symlink():raise SystemExit('Enlace simbólico no permitido: '+name)
  if not src.is_file():raise SystemExit('Falta recurso versionado: '+name)
  dest=dst/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dest)
 p=dst/'project.godot'
 s=p.read_text()
 # Configuración exclusiva de la copia web: renderer WebGL 2 y audio en flujo.
 s,n=re.subn(r'^renderer/rendering_method="[^"]*"', 'renderer/rendering_method="gl_compatibility"',s,flags=re.M)
 if n!=1:raise SystemExit('Revisar el renderizador de project.godot.')
 # Forzar audio en flujo (1), sin precargar pistas OGG largas como muestras.
 # Configuración del proyecto exportado, no afecta el proyecto nativo.
 if '[audio]' not in s:s+='\n[audio]\n\ngeneral/default_playback_type=1\n'
 else:raise SystemExit('Revisar el ajuste de flujo de audio de la copia web.')
 p.write_text(s)
 # Compatibility convierte el color de materiales sin luz de forma distinta a
 # Forward+. Compensación web para conservar noche legible, no un efecto nuevo.
 atmosfera=dst/'noche/ambiente/atmosfera.tres'
 a=atmosfera.read_text()
 for key,value in {'adjustment_brightness':'0.95','adjustment_contrast':'1.06','ambient_light_energy':'0.31'}.items():
  a,n=re.subn(r'^'+key+r' = [0-9.]+',key+' = '+value,a,flags=re.M)
  if n!=1:raise SystemExit('Revisar ajuste de atmósfera de web: '+key)
 atmosfera.write_text(a)
 # Las fuentes importadas muestran algunos glifos de flechas como cuadrados
 # en Chromium. Sustituimos sólo esos caracteres en el HUD arcade.
 for rel in ('noche/arcade/hud.gd',):
  hud=dst/rel;hud.write_text(hud.read_text().replace('→','>').replace('←','<').replace('↑','ARRIBA'))
 shutil.copyfile(SELF/'web.cfg',dst/'export_presets.cfg')
 # La web solo ejecuta Arcade: fuera lo que únicamente carga Historia.
 aligerar(dst)
 if (dst/PROHIBIDO).exists():raise SystemExit('Recursos locales en copia web.')

def empaquetar():
 if DIST.exists():shutil.rmtree(DIST)
 DIST.mkdir(parents=True)
 for file in ('index.html','portada.css','idiomas.js','portada.js','arranque.js','gyro.js','manifest.webmanifest'):shutil.copyfile(SELF/file,DIST/file)
 shutil.copytree(SELF/'iconos',DIST/'iconos')
 shutil.copytree(SELF/'medios',DIST/'medios')
 # La atribución de los recursos públicos se entrega junto con el juego.
 shutil.copyfile(ROOT/'docs/creditos.md',DIST/'creditos.txt')
 shutil.copyfile(ROOT/'docs/creditos-historia.md',DIST/'creditos-historia.txt')
 for src,name in [('COPYING.txt','freedoom-licencia.txt'),('CREDITOS-FREEDOOM.txt','freedoom-creditos.txt')]:
  licencia=ROOT/'noche/arcade/recursos_freedoom'/src
  if licencia.exists():shutil.copyfile(licencia,DIST/name)
 for f in RAW.glob('index.audio*.js'):shutil.copyfile(f,DIST/f.name)
 s=(RAW/'index.js').read_text()
 hooks={
 'loadPromise = preloader.loadPromise(`${loadPath}.wasm`, size, true);':'loadPromise = loadWasm();',
 'FS.writeFile(path,new Uint8Array(buffer))':'FS.writeFile(path,new Uint8Array(buffer),{canOwn:path==="index.pck" && buffer instanceof ArrayBuffer})',
 # El navegador puede rechazar pointer lock (p. ej. ventana no activa).
 # No cambiar la semántica: Godot puede volver a solicitarlo al hacer clic.
 'if(canvas.requestPointerLock){canvas.requestPointerLock()}':'if(canvas.requestPointerLock&&!window.arcadeTouchMode){const request=canvas.requestPointerLock();if(request&&request.catch)request.catch(()=>{})}',
 }
 for old,new in hooks.items():
  if s.count(old)!=1:raise SystemExit('Revisar hooks de la plantilla web Godot 4.7.2: '+old)
  s=s.replace(old,new)
 (DIST/'index.js').write_text(s)
 blocks={};sizes={};total=0
 for base in ('index.wasm','index.pck'):
  data=(RAW/base).read_bytes();sizes[base]=len(data)
  if base=='index.pck' and b'noche/arcade/recursos_brutal/' in data:
   # La cadena ROOT existe en el bytecode de los fallback. Verificar los índices
   # de entrada del PCK en verificar.py; no confundir código con archivos.
   print('Referencia de código a recursos opcionales detectada (verificando índice PCK).')
  packed=gzip.compress(data,compresslevel=5,mtime=0);total+=len(packed)
  blocks[base]=(len(packed)+BLOCK-1)//BLOCK
  for i in range(blocks[base]):(DIST/f'{base}.{i}.bin').write_bytes(packed[i*BLOCK:(i+1)*BLOCK])
 assets={p.relative_to(DIST).as_posix():hashlib.sha256(p.read_bytes()).hexdigest()[:16] for p in sorted(DIST.rglob('*')) if p.is_file()}
 manifest={'blocks':blocks,'total':total,'sizes':sizes,'assets':assets}
 (DIST/'version.json').write_text(json.dumps(manifest,separators=(',',':')))
 (DIST/'_headers').write_text('/version.json\n  Cache-Control: no-store\n/index.html\n  Cache-Control: no-cache\n/gyro.js\n  Cache-Control: no-cache\n/portada.css\n  Cache-Control: no-cache\n/portada.js\n  Cache-Control: no-cache\n/idiomas.js\n  Cache-Control: no-cache\n/medios/*\n  Cache-Control: public, max-age=86400\n/\n  Cache-Control: no-cache\n')
 print(f'Arcade web: {total/1e6:.1f} MB comprimidos en {sum(blocks.values())} bloques; {sizes}')

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--godot',default=os.getenv('GODOT','godot'));args=parser.parse_args()
 RAW.mkdir(exist_ok=True)
 with tempfile.TemporaryDirectory(prefix='andujar-arcade-web-') as tmp:
  dst=Path(tmp)/'project';dst.mkdir()
  copy_project(dst)
  run_godot(args.godot,'--headless','--path',str(dst),'--editor','--import')
  run_godot(args.godot,'--headless','--path',str(dst),'--export-release','Web Arcade',str(RAW/'index.html'))
 empaquetar()
 run('python3',str(SELF/'verificar.py'),'--godot',args.godot)

if __name__=='__main__':main()
