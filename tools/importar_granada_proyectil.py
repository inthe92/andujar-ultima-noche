#!/usr/bin/env python3
"""Atlas de ocho poses auténticas de granada de Andújar Arcade.
Elimina el matte fucsia de JPEG, conserva art original y centra las poses
en el mismo punto de giro aproximado (centro de la franja roja).
Dependencias: Pillow, NumPy, SciPy.
"""
from pathlib import Path
import argparse
from PIL import Image,ImageDraw
import numpy as np
from scipy import ndimage as ndi

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('source',type=Path);p.add_argument('output',type=Path)
a=p.parse_args()
src=Image.open(a.source).convert('RGB');assert src.size==(2688,1512)
C=192;SCALE=.25;atlas=Image.new('RGBA',(C*4,C*2))
for i in range(8):
 x0=i%4*672;y0=i//4*756
 rgb=np.array(src.crop((x0,y0,x0+672,y0+756))).astype(float)
 exceso=np.minimum(rgb[:,:,0],rgb[:,:,2])-rgb[:,:,1]
 alpha=np.clip((240-exceso)/220,0,1);alpha[alpha<.08]=0;alpha[alpha>.96]=1
 clean=np.clip((rgb-(1-alpha[:,:,None])*np.array([250.,5.,250.]))/np.maximum(alpha[:,:,None],.01),0,255)
 partial=(alpha>0)&(alpha<.96)
 clean[:,:,2]=np.where(partial,np.minimum(clean[:,:,2],np.maximum(clean[:,:,1],clean[:,:,0]*.78)),clean[:,:,2])
 rgba=np.concatenate([clean,alpha[:,:,None]*255],axis=2).astype(np.uint8)
 labels,n=ndi.label(rgba[:,:,3]>12,np.ones((3,3)));counts=np.bincount(labels.ravel());counts[0]=0
 main=int(np.argmax(counts))
 rgba[:,:,3]=np.where(labels==main,rgba[:,:,3],0)
 rgba[rgba[:,:,3]==0,:3]=0
 # La franja roja rodea el cuerpo; no usar la anilla para fijar el pivote
 red=(rgba[:,:,3]>=200)&(clean[:,:,0]>clean[:,:,1]*1.65)&(clean[:,:,0]>clean[:,:,2]*1.35)&(clean[:,:,0]>85)
 yy,xx=np.where(red)
 assert len(xx)>300,(i,len(xx))
 # Mediana de banda roja, constante dentro de la ilustración.
 pivot=(float(np.median(xx)),float(np.median(yy)))
 frame=Image.fromarray(rgba,'RGBA');bbox=frame.getbbox();frame=frame.crop(bbox)
 frame=frame.resize((round(frame.width*SCALE),round(frame.height*SCALE)),Image.Resampling.LANCZOS)
 arr=np.array(frame);arr[arr[:,:,3]<4,3]=0;arr[arr[:,:,3]==0,:3]=0;frame=Image.fromarray(arr,'RGBA')
 dx=round(C/2+(bbox[0]-pivot[0])*SCALE);dy=round(C/2+(bbox[1]-pivot[1])*SCALE)
 assert dx>=4 and dy>=4 and dx+frame.width<=C-4 and dy+frame.height<=C-4,(i,(dx,dy),frame.size)
 visible=arr[:,:,3]>=64;resid=(np.minimum(arr[:,:,0].astype(int),arr[:,:,2])-arr[:,:,1])>60
 assert not (visible&resid).any(),(i,'matte magenta')
 atlas.alpha_composite(frame,(i%4*C+dx,i//4*C+dy))
 print('pose',i,'pivot',tuple(round(v,1) for v in pivot),'bbox',frame.size,'offset',dx,dy)
a.output.parent.mkdir(parents=True,exist_ok=True);atlas.save(a.output,optimize=True)
qa=Image.new('RGBA',atlas.size,(34,32,38,255));qa.alpha_composite(atlas);qa.convert('RGB').save(a.output.with_name('granada_proyectil_qa.jpg'),quality=96)
print(atlas.size,atlas.width*atlas.height*4,'bytes RGBA')
