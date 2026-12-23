#!/usr/bin/env python3
"""Importa sprites Doom del PK3 local del usuario. No ejecuta ni redistribuye código del mod."""
from pathlib import Path
import argparse, json, re, struct, tempfile, subprocess, zipfile
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'noche/arcade/recursos_brutal'
# Directorio, prefijo, caminar, atacar, daño, muerte (prefijo independiente si aplica).
SPEC={
 'zombi':('ZOMBIEMAN','POSR','ABCD','EF','G','POSR','HIJKL'),
 'escopetero':('SHOTGUNGUY','SPOS','ABCD','EF','G','SPOS','HIJKL'),
 'imp':('IMP','TROO','ABCD','EFG','H','TROO','JKLM'),
 'pinky':('DEMON','SARG','ABCD','EFG','H','SARG','IJKLMN'),
 'caco':('CACODEMON','HEAD','A','BCD','EF','HEAD','GHIJKL'),
 'revenant':('REVENANT','SKEL','ABCDEF','GHI','L','SKEL','MNOP'),
 'baron':('BRUISERS','BARO','ABCD','EFG','H','BOH3','ABCDEFGH'),
 'cyber':('CYBERDEMON','CYBR','ABCD','EFG','H','CYBR','IJKLMNOP'),
}
def info(data):
 if not data.startswith(b'\x89PNG\r\n\x1a\n'):return None
 w,h=struct.unpack_from('>II',data,16)
 pos=8
 while pos+12<=len(data):
  length,typ=struct.unpack_from('>I4s',data,pos)
  if typ==b'grAb' and length==8:
   return w,h,*struct.unpack_from('>ii',data,pos+8)
  pos+=length+12
 return w,h,w//2,h
def importer(path):
 OUT.mkdir(parents=True,exist_ok=True)
 (OUT/'.gdignore').touch()
 manifest={}
 with zipfile.ZipFile(path) as z:
  for alias,(folder,prefix,walk,attack,pain,death_prefix,death) in SPEC.items():
   files={}
   groups={}
   for entry in z.infolist():
    n=entry.filename
    if not n.startswith('SPRITES/MONSTERS/'+folder+'/') or n.endswith('/'):continue
    name=n.rsplit('/',1)[1].split('.')[0].upper()
    if name in files:continue
    match=re.fullmatch(r'([A-Z0-9]{4})([A-Z])([0-8])(?:([A-Z])([0-8]))?',name)
    if not match:continue
    pf,a,ang,b,ang2=match.groups()
    if not ((pf==prefix and a in walk+attack+pain) or (pf==death_prefix and a in death)):continue
    data=z.read(entry);attrs=info(data)
    if attrs is None:continue
    rel=f'monstruos/{alias}/{name}.png'
    target=OUT/rel;target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(data)
    w,h,ox,oy=attrs
    files[name]={'file':rel,'w':w,'h':h,'ox':ox,'oy':oy}
    for letter,angle,mirror in [(a,ang,False),(b,ang2,True)]:
     if letter is None:continue
     key=pf+letter
     groups.setdefault(key,{})[int(angle)]={'name':name,'flip':mirror}
   states={}
   for key,seq,pf in [('walk',walk,prefix),('attack',attack,prefix),('pain',pain,prefix),('death',death,death_prefix)]:
    states[key]=[pf+c for c in seq if pf+c in groups]
   if not states['walk'] or not states['attack'] or not states['death']:
    print('Faltan grupos:',alias,states);continue
   first=groups[states['walk'][0]].get(1) or next(iter(groups[states['walk'][0]].values()))
   ref=files[first['name']]['h']
   manifest[alias]={'files':files,'frames':groups,'states':states,'ref':ref}
  # Sonidos originales de zombis y marines poseídos presentes en el mod.
  for folder,allowed in [
   ('ZOMBIES',('ZCSIT','DSPODTH')),('POssesedMarines',('ZSPACT','ZSPDTH'))]:
   for n in z.namelist():
    if not n.startswith('SOUNDS/MONSTERS/'+folder+'/'):continue
    name=n.rsplit('/',1)[1].split('.')[0].upper()
    if not name.startswith(allowed):continue
    data=z.read(n)
    if data[:4]!=b'OggS':continue
    target=OUT/'monstruos'/'voces'/(name+'.ogg')
    target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(data)
 (OUT/'monstruos.json').write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
 print('Monstruos locales:',len(manifest),'· fotogramas:',sum(len(v['files']) for v in manifest.values()))
 return manifest
if __name__=='__main__':
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('archivo',type=Path);args=p.parse_args()
 if args.archivo.suffix.lower()=='.rar':
  with tempfile.TemporaryDirectory() as tmp:
   subprocess.run(['bsdtar','-xf',str(args.archivo.resolve()),'-C',tmp,'brutalv21.pk3'],check=True)
   importer(Path(tmp)/'brutalv21.pk3')
 else:importer(args.archivo)
