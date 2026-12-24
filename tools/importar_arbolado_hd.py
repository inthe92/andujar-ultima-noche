#!/usr/bin/env python3
"""Extrae las cuatro especies de las dos hojas RGBA originales de Seba.
Dependencias reproducibles: python3 -m pip install pillow numpy scipy.
No dibuja árboles, llamas ni estados nuevos. Conserva escala de la hoja sana
para su correspondiente pose de incendio; alinea ambas por centro del tronco."""
from pathlib import Path
import argparse
from PIL import Image
import numpy as np
from scipy import ndimage as ndi

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--sanos',type=Path,required=True)
p.add_argument('--llamas',type=Path,required=True)
p.add_argument('--salida',type=Path,required=True)
p.add_argument('--cenizas',type=Path)
p.add_argument('--salida-cenizas',type=Path)
a=p.parse_args()
W,H,REF,GROUND=480,640,448,632

atlas=Image.new('RGBA',(W*4,H*2));scales=[]
for fila,path in enumerate([a.sanos,a.llamas]):
 src=np.array(Image.open(path).convert('RGBA'));alpha=src[:,:,3]
 assert src.shape==(1512,2688,4)
 lab,n=ndi.label(alpha>=64,np.ones((3,3)));counts=np.bincount(lab.ravel());counts[0]=0
 ids=np.argsort(counts)[-4:][::-1]
 regions=ndi.find_objects(lab)
 ids=sorted(ids,key=lambda i:(regions[i-1][1].start+regions[i-1][1].stop)/2)
 mask=np.isin(lab,ids)
 dist,nearest=ndi.distance_transform_edt(~mask,return_indices=True)
 nearest_lab=lab[tuple(nearest)]
 for col,i in enumerate(ids):
  yy,xx=np.where(lab==i);bottom=int(yy.max())+1
  trunk=xx[yy>=bottom-22]
  cx=int(np.median(trunk))
  top=int(yy.min())
  if fila==0:scales.append(REF/(bottom-top))
  scale=scales[col]
  # Alpha original ya existe; se atenúa exclusivamente el papel/sombra
  # exterior y se limita el halo de etiquetas a la especie más cercana.
  radius=12 if fila==0 else 52
  keep=(nearest_lab==i)&(dist<=radius)
  rgba=src.copy()
  if fila==0:
   opacity=np.clip((alpha.astype(float)-64)*255/191,0,255).astype(np.uint8)
  else:
   opacity=np.where(alpha>=9,alpha,0)
  rgba[:,:,3]=np.where(keep,opacity,0).astype(np.uint8)
  rgba[rgba[:,:,3]==0,:3]=0
  im=Image.fromarray(rgba,'RGBA');bbox=im.getbbox();im=im.crop(bbox)
  neww=round(im.width*scale);newh=round(im.height*scale)
  im=im.resize((neww,newh),Image.Resampling.LANCZOS)
  dst=(W//2+round((bbox[0]-cx)*scale),GROUND+round((bbox[1]-bottom)*scale))
  if not (dst[0]>=3 and dst[1]>=3 and dst[0]+neww<=W-3 and dst[1]+newh<=H-3):
   raise ValueError(f'La celda {fila},{col} no cabe: {dst}, {im.size}')
  atlas.alpha_composite(im,(col*W+dst[0],fila*H+dst[1]))
  print(fila,col,'base',cx,bottom,'scale',round(scale,4),'bounds',im.size,'offset',dst)
a.salida.parent.mkdir(parents=True,exist_ok=True)
atlas.save(a.salida,optimize=True)
qa=Image.new('RGBA',atlas.size,(30,33,38,255));qa.alpha_composite(atlas);qa.thumbnail((1400,900));qa.convert('RGB').save(a.salida.parent/'arbolado-hd-qa.jpg',quality=95)
print(atlas.size,'RGBA bytes',atlas.width*atlas.height*4)

if a.cenizas:
 assert a.salida_cenizas
 src=np.array(Image.open(a.cenizas).convert('RGBA'));alpha=src[:,:,3]
 assert src.shape==(1512,2688,4)
 lab,n=ndi.label(alpha>=64,np.ones((3,3)));counts=np.bincount(lab.ravel());counts[0]=0
 ids=np.argsort(counts)[-8:]
 rects=ndi.find_objects(lab);ids=sorted(ids,key=lambda i:(rects[i-1][0].start+rects[i-1][0].stop)/2)
 ids=sorted(ids[:4],key=lambda i:rects[i-1][1].start)+sorted(ids[4:],key=lambda i:rects[i-1][1].start)
 dist,nearest=ndi.distance_transform_edt(~np.isin(lab,ids),return_indices=True)
 nearest_lab=lab[tuple(nearest)]
 W,H,REF,GROUND=352,480,320,472
 ash=Image.new('RGBA',(W*4,H*2));scales=[]
 for j,i in enumerate(ids):
  row,col=divmod(j,4)
  yy,xx=np.where(lab==i);bottom=int(yy.max())+1;top=int(yy.min())
  cx=int(np.median(xx[yy>=bottom-22]))
  if row==0:scales.append(.95*REF/(bottom-top))
  scale=scales[col]
  keep=(nearest_lab==i)&(dist<=16)
  rgba=src.copy()
  rgba[:,:,3]=np.where(keep,np.clip((alpha.astype(float)-24)*255/231,0,255),0).astype(np.uint8)
  rgba[rgba[:,:,3]==0,:3]=0
  im=Image.fromarray(rgba,'RGBA');bbox=im.getbbox();im=im.crop(bbox)
  im=im.resize((round(im.width*scale),round(im.height*scale)),Image.Resampling.LANCZOS)
  dst=(W//2+round((bbox[0]-cx)*scale),GROUND+round((bbox[1]-bottom)*scale))
  assert dst[0]>=3 and dst[1]>=3 and dst[0]+im.width<=W-3 and dst[1]+im.height<=H-3,(row,col,dst,im.size)
  ash.alpha_composite(im,(col*W+dst[0],row*H+dst[1]))
  print('ceniza',row,col,'size',im.size,'offset',dst)
 ash.save(a.salida_cenizas,optimize=True)
 qa=Image.new('RGBA',ash.size,(35,38,43,255));qa.alpha_composite(ash);qa.thumbnail((1400,900));qa.convert('RGB').save(a.salida_cenizas.parent/'arbolado-cenizas-qa.jpg',quality=95)
 print(ash.size,'RGBA bytes',ash.width*ash.height*4)
