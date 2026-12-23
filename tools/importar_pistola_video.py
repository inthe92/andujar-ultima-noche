#!/usr/bin/env python3
"""Corte visual de una animación de videojuego proporcionada por Sebastián.

Fuentes privadas: recursos_propios/fuentes/arma-pistola-video.mp4.
Usa Swift/AVFoundation en macOS, o --frames PATH con fotogramas ya decodificados.
No modifica simulación, geometría ni características de armas.
"""
from pathlib import Path
import argparse,json,subprocess,tempfile
from importar_armas_propias import ROOT,read_source_png,cut_view
from importar_romera_infernal import png

# Una pasada real, 25 muestras por segundo. Selección visual; la hoja
# registra una recarga inmediatamente después del disparo, no un segundo tiro.
POSES={
 'reposo':39,'destello':41,'retroceso1':43,'retroceso2':45,
 'recarga01':47,'recarga02':51,'recarga03':55,'recarga04':61,
 'recarga05':63,'recarga06':67,'recarga07':71,'recarga08':75,
 'recarga09':79,'recarga10':83,'recarga11':87,'recarga12':91,
 'recarga13':95,'lista':100
}
STATES={'idle':['reposo'], 'fire':['destello','retroceso1','retroceso2','reposo'],
 'reload':[f'recarga{i:02d}' for i in range(1,14)]+['lista','reposo'],
 'select':['lista','reposo']}

def read_frame(path,flash=False):
 w,h,b=read_source_png(path)
 assert (w,h)==(512,1112)
 # El área blanca ocupa exactamente y=412..699. Suavísima textura del
 # fondo no debe aparecer en pantalla: únicamente los tonos casi blancos
 # neutros se neutralizan fuera del fogonazo protegido posteriormente.
 data=bytearray(b)
 for y in range(432,700):
  for x in range(40,512):
   i=(y*w+x)*3;c=b[i:i+3]
   if flash and 229<=x<=326 and 465<=y<=568:continue
   if min(c)>=243 and max(c)-min(c)<=14:data[i:i+3]=b'\xff\xff\xff'
 return (w,h,bytes(data))

def build(frames,install=False):
 captures=[];meta={}
 for name,i in POSES.items():
  imp=read_frame(frames/f'{i:04d}.png',name=='destello')
  protect=(275,515,29,25) if name=='destello' else None
  # Proyección constante. Línea inferior y las manos están alineadas
  # por sus coordenadas reales, no por el centro de cada silueta.
  # Contorno interior real de la estrella: impide que se vean hojas
  # o edificios a través de su blanco luminoso (sin conservar sus bordes
  # de papel blanco/difusión exterior).
  estrella=((242,485),(273,496),(305,482),(301,514),(319,536),
            (301,542),(247,556),(252,531),(237,514),(249,512)) if protect else ()
  w,h,x,y,rgba=cut_view(imp,(40,432,512,700),protect,(),286,False,.625,estrella)
  assert x>=0 and y>=0 and x+w<=320 and y+h<=168,(name,x,y,w,h)
  captures.append((name,w,h,x,y,rgba))
  meta[name]={'file':f'armas/pistola/{name}.png','x':x,'y':y}
  if install:
   path=ROOT/meta[name]['file'];path.parent.mkdir(parents=True,exist_ok=True)
   path.write_bytes(png(w,h,rgba))
 # Verificación visual de todos los fotogramas, fondo real oscuro.
 cols=5;W=320*cols;H=168*((len(captures)+cols-1)//cols)
 board=bytearray(bytes((34,32,38,255))*(W*H))
 for n,(_,w,h,x,y,rgba) in enumerate(captures):
  cx=(n%cols)*320+x;cy=(n//cols)*168+y
  for yy in range(h):
   for xx in range(w):
    aidx=(yy*w+xx)*4;a=rgba[aidx+3]/255;bid=((cy+yy)*W+cx+xx)*4
    board[bid:bid+3]=bytes(round(rgba[aidx+k]*a+board[bid+k]*(1-a)) for k in range(3))
 Path('/tmp/andujar-pistola-video-qa.png').write_bytes(png(W,H,board))
 if install:
  path=ROOT/'armas_propias.json';manifest=json.loads(path.read_text())
  old=manifest['sets']['pistola']['frames']
  manifest['sets']['pistola']={'frames':meta,'states':STATES}
  path.write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
  for d in old.values():
   if d['file'] in [v['file'] for v in meta.values()]:continue
   p=ROOT/d['file'];p.unlink(missing_ok=True);p.with_suffix('.png.import').unlink(missing_ok=True)
 print(len(captures),'fotogramas reales · /tmp/andujar-pistola-video-qa.png')

if __name__=='__main__':
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('--frames',type=Path);p.add_argument('--install',action='store_true');args=p.parse_args()
 if args.frames:build(args.frames,args.install)
 else:
  with tempfile.TemporaryDirectory() as temp:
   folder=Path(temp)
   subprocess.run(['swift',str(Path(__file__).with_name('extraer_pistola_video.swift')),str(ROOT/'fuentes/arma-pistola-video.mp4'),str(folder),*[str(i) for i in POSES.values()]],check=True)
   build(folder,args.install)
