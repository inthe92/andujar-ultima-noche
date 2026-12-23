#!/usr/bin/env python3
"""Importa sólo los recursos visuales/sonoros escogidos desde un archivo local del usuario.
No instala ni ejecuta código de Brutal Doom, y no produce un paquete redistribuible.
"""
from pathlib import Path
import argparse, json, os, struct, subprocess, tempfile, zipfile

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'noche/arcade/recursos_brutal'
# Alias exclusivamente visuales del arsenal de Arcade.
def seq(prefix, chars):return [prefix+c+'0' for c in chars]
FRAMES={
 'pistola': {'idle':['PISTF0'],'fire':seq('PIST','ABCDFF'),'reload':seq('PISR','ABCDEFFFFFGHIIJKLMNNNOPQR'),'select':seq('PISS','AB')},
 'escopeta': {'idle':['SHTNA0'],'fire':seq('SHTA','ABCDE')+['SHTNA0']+seq('SHTN','BCDEFGHIJKLKJIHGFEDC')+['SHTNA0'],'open':seq('SHTN','BCDE'),'insert':seq('SSHR','AAABCDEF'),'close':seq('SHTN','FEDCBA'),'select':seq('SHSS','ABCD')},
 'sierra': {'idle':seq('SAWG','AB'),'fire':seq('CSA1','ABCDEFGHJKLMNO'),'reload':seq('SAWS','ABCDEFGH'),'select':seq('SAWS','ABCDEFGH')},
 'hacha': {'idle':['AXEGA0'],'fire':seq('AXEG','ABCDE'),'select':seq('AXES','ABCD')},
 'accion_patada': {'idle':seq('KICK','ABCDEFGHI')},
 'accion_granada': {'idle':seq('GRTH','ABCDEFG')},
 'accion_burla': {'idle':seq('SALU','ABCDE')},
 'pistola_dual': {'idle':['PI2GA0'],'fire':seq('PI2F','ABDEFGH'),'reload':seq('PISR','ABCDEFGHIIJKLMNOPQR'),'select':seq('PI2S','ABCD')},
 'fusil_dual': {'idle':['RI2GA0'],'fire':seq('RI2F','ABC'),'reload':seq('RIFR','ABCDEFGHIKLMNOPQRST'),'select':seq('RIFS','ABC')},
 'plasma_dual': {'idle':['DUPLA0'],'fire':seq('DUPL','BCDE'),'reload':seq('P2SR','ABCDEFGHIJKL'),'select':seq('PLST','ABCD')},
 'revolver': {'idle':['REVOA0'],'fire':seq('REVO','BCD'),'reload':seq('REVO','GHIJKLMR'),'select':['REVOR0','REVOA0']},
 'doble': {'idle':['SHTZA0'],'fire':seq('SHOF','ADEFGHI'),'reload':seq('SHTZ','BCDEFGHIJKLMNOPQRUVWXYZ'),'select':seq('SHTU','AB')},
 'minigun': {'idle':['CHAGA0'],'fire':seq('CHAF','ABCD')+seq('CHAE','ABCD'),'reload':seq('CHGS','ABCD'),'select':seq('CHGS','ABCD')},
 'plasma': {'idle':['PLSNA0'],'fire':seq('PLFA','ABCD'),'reload':seq('PLSR','ABCDEFGHIJKL'),'select':seq('PLST','ABCD')},
 'bfg': {'idle':['BFGNA0'],'fire':seq('BFGA','ABCDEF'),'reload':seq('BFGC','ABCD'),'select':seq('BFGS','ABCDEF')},
 'fusil': {'idle':['RIFGA0'],'fire':seq('RIFF','ABC')+['RIFGA0'],'reload':seq('RIFR','ABCDE FGGGGGGHIKLMMMMMNOPQRST'.replace(' ','')),'select':seq('RIFS','ABC')},
}
DIRS={'pistola':'PISTOL','escopeta':'SHOTGUN','sierra':'CHAINSAW','hacha':'AXE','fusil':'RIFLE','revolver':'REVOLVER','doble':'SUPERSHOTGUN','minigun':'MINIGUN','plasma':'PLASMAGUN','bfg':'BFG','pistola_dual':'PISTOL','fusil_dual':'RIFLE','plasma_dual':'PLASMAGUN','accion_patada':'MELEE','accion_granada':'GRENADE','accion_burla':'HARSHLANGUAGE'}
SOUND_MAP={'pistola':'DSPISTOL','escopeta':'SGFIRE','fusil':'DSRIFLE','cerrojo':'STGNPUMP','cartucho':'SHELL_IN','cargador':'CLIPIN','sierra_loop':'CSAWFUL','sierra_idle':'CSAWREDY','hacha':'AXECLN','revolver':'REVOFIR','doble':'SSHFIRE','minigun':'MINIGN1','plasma':'PLSM9','bfg':'BFGFIRE'}

def find_offset(png):
 pos=8
 while pos+12<=len(png):
  length,typ=struct.unpack_from('>I4s',png,pos)
  if typ==b'grAb' and length==8:return list(struct.unpack_from('>ii',png,pos+8))
  pos+=length+12
 return [0,0]

def importar(src):
 OUT.mkdir(parents=True,exist_ok=True)
 (OUT/'.gdignore').touch()
 manifest={'version':1,'sets':{},'sounds':{}}
 with zipfile.ZipFile(src) as z:
  for key,states in FRAMES.items():
   directory='SPRITES/WEAPONS/'+DIRS[key]+'/'
   paths={os.path.basename(n).split('.')[0].upper():n for n in z.namelist() if n.startswith(directory) and not n.endswith('/')}
   found={}
   for name in set(v for ls in states.values() for v in ls):
    n=paths.get(name)
    if n is None:
     print('Sin fotograma opcional:',key,name);continue
    data=z.read(n)
    if not data.startswith(b'\x89PNG\r\n\x1a\n'):
     print('Formato no PNG:',n);continue
    rel=f'{key}/{name}.png';p=OUT/rel;p.parent.mkdir(exist_ok=True);p.write_bytes(data)
    ox,oy=find_offset(data)
    found[name]={'file':rel,'x':-ox,'y':-oy}
   manifest['sets'][key]={'frames':found,'states':{state:[name for name in names if name in found] for state,names in states.items()}}
  sounds={os.path.basename(n).split('.')[0].upper():n for n in z.namelist() if n.startswith('SOUNDS/COMBAT/WEAPONS/') and not n.endswith('/')}
  for alias,name in SOUND_MAP.items():
   n=sounds.get(name)
   if not n:continue
   data=z.read(n);ext='.ogg' if data[:4]==b'OggS' else ('.wav' if data[:4]==b'RIFF' and data[8:12]==b'WAVE' else '')
   if not ext:continue
   rel='sonidos/'+alias+ext;p=OUT/rel;p.parent.mkdir(exist_ok=True);p.write_bytes(data);manifest['sounds'][alias]=rel
  (OUT/'CREDITOS_ORIGINALES.txt').write_bytes(z.read('DetailedCredits.txt'))
 (OUT/'manifest.json').write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
 print('Importación local:',sum(len(v['frames']) for v in manifest['sets'].values()),'fotogramas,',len(manifest['sounds']),'sonidos')

if __name__=='__main__':
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('archivo',type=Path);a=p.parse_args()
 if a.archivo.suffix.lower()=='.rar':
  with tempfile.TemporaryDirectory() as tmp:
   # Se extrae exclusivamente el PK3 de la lista verificada, no otros miembros.
   subprocess.run(['bsdtar','-xf',str(a.archivo.resolve()),'-C',tmp,'brutalv21.pk3'],check=True)
   importar(Path(tmp)/'brutalv21.pk3')
 else:importar(a.archivo)
