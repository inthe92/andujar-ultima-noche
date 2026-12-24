#!/usr/bin/env python3
"""Descontamina únicamente matte blanco confirmado en hojas originales.
No remuestrea ni modifica dimensiones/pivotes. ROIs revisadas manualmente en
las PNG y sus hojas fuente. Los centros luminosos de fuego se excluyen.
Dependencias: Pillow, NumPy, SciPy.
"""
from pathlib import Path
import argparse, json
from PIL import Image,ImageDraw
import numpy as np
from scipy import ndimage as ndi

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('root',type=Path)
p.add_argument('--qa',type=Path)
a=p.parse_args()
# x0,y0,x1,y1; 'smoke' rematea zonas de humo sobre blanco; 'flare' sólo el
# contorno pálido de un destello. Los núcleos reales son intocables.
R={
 'armas/ballesta/pickup.png': [('smoke',(81,75,106,112)),('smoke',(164,75,190,109))],
 'armas/ballesta/recobra.png': [('smoke',(152,102,178,132)),('smoke',(81,118,101,139))],
 'romero/A4_F.png': [('smoke',(97,0,114,28))],
 'romero/A4_L.png': [('smoke',(104,0,119,25))],
 'paloma/P1.png': [('smoke',(39,110,60,132)),('smoke',(58,104,68,113))],
 'romero/A3_F.png': [('flare',(0,23,59,72),(40,47,10,8))],
 'romero/A3_L.png': [('flare',(100,25,163,74),(116,48,10,8))],
 'romera/ATAQUE_FOGONAZO_F.png': [('flare',(0,30,48,74),(33,51,9,7))],
 'romera/ATAQUE_FOGONAZO_L.png': [('flare',(111,30,173,75),(127,52,10,8))],
 'cofrade/ATAQUE_FOGONAZO_F.png': [('flare',(0,45,44,84),(30,62,9,8))],
 'cofrade/ATAQUE_FOGONAZO_L.png': [('flare',(108,46,165,76),(121,60,10,7))],
 'caballo/ATAQUE_FOGONAZO_A.png': [('flare',(119,33,171,74),(128,51,9,8))],
}
# Dos centros de fogonazo del Romero quedaron perforados por el antiguo
# keying blanco. El extractor original proporciona exactamente estas dos
# cajas, escaladas y con 2px padding. Recuperar sólo el núcleo original
# de la hoja JPEG proporcionada, nunca generar un píxel nuevo.
CORES={
 'romero/A3_F.png':((576,97,921,489),(178,202),(34,41,51,54)),
 'romero/A3_L.png':((645,600,953,1000),(159,206),(108,43,121,54)),
}
stats=[];captures=[]
for name,regions in R.items():
 path=a.root/name
 before=Image.open(path).convert('RGBA')
 orig=np.array(before);arr=orig.copy();rgb=orig[:,:,:3].astype(float);al=orig[:,:,3].astype(float)/255.
 lo=rgb.min(2);chroma=rgb.max(2)-lo
 h,w=al.shape
 yy,xx=np.mgrid[:h,:w]
 dist=ndi.distance_transform_edt(al>.12)
 weight=np.zeros((h,w))
 for region in regions:
  tipo,(x0,y0,x1,y1)=region[:2]
  roi=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
  if tipo=='smoke':
   # Sólo las masas pálidas de humo medidas, con transición al color
   # original; no tratar píxeles oscuros/cálidos opacos del arma.
   pale=(lo>=145)&(chroma<=115)&(al>.06)
   wgt=np.clip((lo-145)/35,0,1)*np.clip((115-chroma)/20,0,1)
  else:
   # Seguir el borde blanco de la llamarada, protegiendo su centro
   # luminoso y las puntas amarillas saturadas.
   cx,cy,rx,ry=region[2]
   outside=((xx-cx)/rx)**2+((yy-cy)/ry)**2>=1.
   pale=(lo>=160)&(chroma<=90)&(al>.06)&outside
   wgt=np.clip((lo-160)/35,0,1)*np.clip((90-chroma)/25,0,1)*np.clip((7-dist)/4,0,1)
  weight=np.maximum(weight,np.where(roi&pale,wgt,0))
 # Matte blanco: a' se deduce del contraste con blanco, y se desmezcla
 # RGB para que el mismo humo quede suave sobre cualquier color oscuro.
 target=np.minimum(al,np.clip((255.-lo)/128.,0,1))
 new_alpha=al*(1-weight)+target*weight
 ratio=np.divide(new_alpha,al,out=np.ones_like(al),where=al>0.)
 color=np.clip(255.-(255.-rgb)/np.maximum(ratio[:,:,None],.005),0,255)
 arr[:,:,:3]=np.rint(color).astype(np.uint8)
 arr[:,:,3]=np.rint(new_alpha*255.).astype(np.uint8)
 arr[arr[:,:,3]==0,:3]=0
 # Conservar exactamente incluso RGB invisible fuera de regiones.
 changed=np.any(arr!=orig,axis=2)&(weight>0)&(target<al)
 arr[~changed]=orig[~changed]
 assert np.count_nonzero(changed)>0,name
 restored=np.zeros((h,w),dtype=bool)
 if name in CORES:
  bbox,size,(x0,y0,x1,y1)=CORES[name]
  source=a.root/'fuentes'/'romero-acciones.jpg'
  if source.exists():
   source_rgb=Image.open(source).convert('RGB').crop(bbox).resize(size,Image.Resampling.LANCZOS)
   canvas=Image.new('RGB',(w,h),(255,255,255));canvas.paste(source_rgb,(2,2))
   ref=np.array(canvas);ref_min=ref.min(2)
   roi=(xx>=x0)&(xx<x1)&(yy>=y0)&(yy<y1)
   hole=roi&(orig[:,:,3]<25)&(ref_min>=232)
   restored=ndi.binary_dilation(hole,iterations=1)&roi&(orig[:,:,3]<240)&(ref_min>=211)
   arr[restored,:3]=ref[restored];arr[restored,3]=255
  else:raise FileNotFoundError(source)
 assert np.max((arr[:,:,3].astype(int)-orig[:,:,3].astype(int))[~restored])<=0
 out=Image.fromarray(arr,'RGBA');out.save(path,optimize=True)
 assert out.size==before.size
 stats.append({'file':name,'dimensions':[w,h],'pixels':int(changed.sum()),'opaque_removed':int(((orig[:,:,3]>=200)&(arr[:,:,3]<200)&changed).sum()),'core_restored':int(restored.sum())})
 captures.append((name,before,out))
if a.qa:
 a.qa.mkdir(parents=True,exist_ok=True)
 for j in range(0,len(captures),4):
  w,h=360,360;board=Image.new('RGB',(w*4,h*2),'#24272d');d=ImageDraw.Draw(board)
  for k,(n,before,after) in enumerate(captures[j:j+4]):
   for z,im in enumerate([before,after]):
    # no upscaling for HD; small enemy sprites enlarged nearest 1.5x for QA
    f=min((w-10)/im.width,(h-24)/im.height,1.5)
    im=im.resize((round(im.width*f),round(im.height*f)),Image.Resampling.NEAREST)
    bg=Image.new('RGBA',im.size,(33,37,44,255));bg.alpha_composite(im)
    x=(k%2*2+z)*w;y=k//2*h
    board.paste(bg.convert('RGB'),(x+(w-im.width)//2,y+(h-24-im.height)//2));d.text((x+4,y+h-17),n+(' DESPUÉS' if z else ' ANTES'),fill='white')
  board.save(a.qa/f'matte-comparativa-{j//4+1}.jpg',quality=97)
 (a.qa/'stats.json').write_text(json.dumps(stats,indent=2,ensure_ascii=False))
print(json.dumps(stats,ensure_ascii=False,indent=2))
