"""Publicación estática del juego. Comprimir y fragmentar el WASM y PCK."""
from pathlib import Path
import atrezzo
import hashlib,gzip,json,os,shutil,subprocess
root=Path(__file__).resolve().parents[1]
src=root/'web'
dest=root/'sitio/dist'
dest.mkdir(exist_ok=True,parents=True)
for name in ["index.html","qrcode.js","equipo.js","peerjs.min.js","peerjs-LICENSE.txt","arranque.js","creditos.html"]:shutil.copyfile(root/"tools"/name,dest/name)
shutil.copyfile(root/"noche/titulo.png",dest/"titulo.png")
shutil.copyfile(root/"tools/plaza-espana.jpg",dest/"plaza-espana.jpg")
launcher=root/('Jugar.bat' if os.name=='nt' else 'Jugar.command')
subprocess.run([str(launcher),'--headless','--export-release','Web'],cwd=root,check=True)
if (root/'revision/armas.mp4').is_file():
 shutil.copyfile(root/'revision/armas.mp4',dest/'armas.mp4')
 shutil.copyfile(root/'tools/armas.html',dest/'armas.html')
if (root/'revision/policia.mp4').is_file():
 shutil.copyfile(root/'revision/policia.mp4',dest/'policia.mp4')
if (root/'revision/plano-centro.png').is_file():
 shutil.copyfile(root/'revision/plano-centro.png',dest/'plano-centro.png')
# Limpiar copias de exportaciones anteriores sin tocar los originales.
for song in ("romeria.ogg", "hierro-de-abril.ogg"):
 (dest/song).unlink(missing_ok=True)
atrezzo.web(atrezzo.scenes_data())
parts={}
amount=0
for name in ['index.wasm','index.pck']:
 data=gzip.compress((src/name).read_bytes(),compresslevel=5,mtime=0)
 amount+=len(data)
 chunks=range(0,len(data),5500000)
 parts[name]=len(chunks)
 for j,index in enumerate(chunks):(dest/f'{name}.{j}.bin').write_bytes(data[index:index+5500000])
for f in src.glob('index.audio*.js'):shutil.copyfile(f,dest/f.name)
s=(src/'index.js').read_text(encoding='utf-8')
assert 'return fetch(file).then(function (response)' in s
(dest/'index.js').write_text(s.replace('return fetch(file).then(function (response)','return loadBlock(file).then(function (response)'),encoding='utf-8')
(dest/'partes.js').write_text('const blocks='+json.dumps(parts)+', total='+str(amount)+';')
files=['index.js','qrcode.js','equipo.js','peerjs.min.js','arranque.js']
files.extend(f'{name}.{i}.bin' for name,count in parts.items() for i in range(count))
assets={name:hashlib.sha256((dest/name).read_bytes()).hexdigest()[:16] for name in files}
(dest/'version.json').write_text(json.dumps(dict(blocks=parts,total=amount,assets=assets)))
print(parts,amount)
