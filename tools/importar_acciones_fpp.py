#!/usr/bin/env python3
"""Extrae las poses originales FPP de patada, granada y remate.
No reconstruye poses ni dibuja animaciones. Pillow/NumPy/SciPy.
Lona lógica 320×168, dos muestras por punto, base común bajo HUD.
"""
from pathlib import Path
import argparse,json
from PIL import Image,ImageDraw
import numpy as np
from scipy import ndimage as ndi

p=argparse.ArgumentParser(description=__doc__)
p.add_argument('--patada',type=Path,required=True)
p.add_argument('--granada',type=Path,required=True)
p.add_argument('--remate',type=Path,required=True)
p.add_argument('--output',type=Path,required=True)
p.add_argument('--manifest',type=Path,required=True)
a=p.parse_args()
W,H=640,336
SPECS={
 'accion_patada':(a.patada,['inicio','eleva','extiende','suela','impacto','recoge','baja','retira'],.25,104,'magenta'),
 'accion_granada':(a.granada,['prepara','anilla','alza','lanza','vuelo','recoge','manos','lista'],.37,98,'blanco'),
 'accion_remate':(a.remate,['acerca','agarra','sujeta','golpe','estalla','rompe','humo','manos'],.22,86,'alfa')
}

def remove_dust(rgba,min_size):
 alpha=rgba[:,:,3]
 labels,n=ndi.label(alpha>12,np.ones((3,3)));counts=np.bincount(labels.ravel())
 counts[0]=0
 rgba[:,:,3]=np.where(counts[labels]>=min_size,alpha,0)
 rgba[rgba[:,:,3]==0,:3]=0
 return rgba

def key_magenta(im):
 rgb=np.asarray(im.convert('RGB')).astype(float)
 # Fuchsia robusta a la compresión JPEG. Eliminar únicamente exceso
 # de rojo y azul simultáneo frente al verde; blanco/amarillo de impacto
 # y marrones/verdes propios permanecen.
 exceso=np.minimum(rgb[:,:,0],rgb[:,:,2])-rgb[:,:,1]
 alpha=np.clip((240-exceso)/220,0,1)
 alpha[alpha<.08]=0
 alpha[alpha>.96]=1
 clean=np.clip((rgb-(1-alpha[:,:,None])*np.array([250.,5.,250.]))/np.maximum(alpha[:,:,None],.01),0,255)
 # En mezcla parcial se elimina residual magenta del matte; no se tocan
 # colores de superficie opacos.
 partial=(alpha>0)&(alpha<.96)
 clean[:,:,2]=np.where(partial,np.minimum(clean[:,:,2],np.maximum(clean[:,:,1],clean[:,:,0]*.78)),clean[:,:,2])
 rgba=np.concatenate([clean,alpha[:,:,None]*255],axis=2).astype(np.uint8)
 return remove_dust(rgba,12)

def key_white(im):
 rgb=np.asarray(im.convert('RGB')).astype(float)
 lo=rgb.min(2);hi=rgb.max(2)
 light=(lo>=145)&((hi-lo)<=85)
 edges=np.zeros(lo.shape,dtype=bool);edges[0,:]=light[0,:];edges[-1,:]=light[-1,:];edges[:,0]=light[:,0];edges[:,-1]=light[:,-1]
 exterior=ndi.binary_propagation(edges,mask=light)
 bg=(lo>=234)&((hi-lo)<=30)
 near=ndi.binary_dilation(bg|exterior,np.ones((3,3)))
 edge=exterior|(near&(lo>110))
 alpha=np.ones(lo.shape)
 alpha[edge]=np.clip((255-lo[edge])/118,0,1)
 alpha[bg]=0;alpha[alpha<.07]=0
 clean=np.clip((rgb-(1-alpha[:,:,None])*255)/np.maximum(alpha[:,:,None],.01),0,255)
 rgba=np.concatenate([clean,alpha[:,:,None]*255],axis=2).astype(np.uint8)
 return remove_dust(rgba,8)

def raw_alpha(im):
 rgba=np.array(im.convert('RGBA'))
 rgba[:,:,3]=np.where(rgba[:,:,3]>=10,rgba[:,:,3],0)
 return remove_dust(rgba,8)

manifest={};qa=Image.new('RGB',(320*4,(168+18)*6),(34,32,38));draw=ImageDraw.Draw(qa)
for g,(path,names,scale,x0,key) in SPECS.items():
 src=Image.open(path);assert src.size==(2688,1512)
 frames={};folder=a.output/'armas'/g;folder.mkdir(parents=True,exist_ok=True)
 for i,name in enumerate(names):
  if key=='blanco':bbox=(336*i,550,336*(i+1),1012)
  else:bbox=(672*(i%4),756*(i//4),672*(i%4+1),756*(i//4+1))
  frame=src.crop(bbox);rgba={'magenta':key_magenta,'blanco':key_white,'alfa':raw_alpha}[key](frame)
  im=Image.fromarray(rgba,'RGBA');im=im.resize((round(im.width*scale*2),round(im.height*scale*2)),Image.Resampling.LANCZOS)
  arr=np.array(im);arr[arr[:,:,3]<4,3]=0;arr[arr[:,:,3]==0,:3]=0;im=Image.fromarray(arr,'RGBA')
  lona=Image.new('RGBA',(W,H));lona.paste(im,(round(x0*2),H-im.height))
  bb=lona.getbbox();assert bb
  l,t,r,b=bb;l=l//2*2;t=t//2*2;r=min(W,(r+1)//2*2);b=min(H,(b+1)//2*2)
  cropped=lona.crop((l,t,r,b));cropped.save(folder/(name+'.png'),optimize=True)
  frames[name]={'file':f'armas/{g}/{name}.png','x':l//2,'y':t//2,'density':2,'logical_size':[(r-l)//2,(b-t)//2]}
  board=Image.new('RGBA',(W,H),(34,32,38,255));board.alpha_composite(lona);board=board.resize((320,168),Image.Resampling.LANCZOS).convert('RGB')
  group_id=list(SPECS).index(g);col=i%4;row=group_id*2+i//4;qa.paste(board,(col*320,row*186));draw.text((col*320+5,row*186+169),g+' '+name,fill='white')
  assert cropped.getextrema()[3][0]==0 and cropped.getextrema()[3][1]>230
  if key=='magenta':
   c=np.array(cropped);visible=c[:,:,3]>=64;resid=(np.minimum(c[:,:,0].astype(int),c[:,:,2])-c[:,:,1])>60
   assert not (visible&resid).any(),(g,name,'magenta visible')
 manifest[g]={'frames':frames,'states':{'idle':names[:-1] if g=='accion_granada' else names}}
a.manifest.write_text(json.dumps(manifest,ensure_ascii=False,separators=(',',':')))
qa.save(a.manifest.parent/'acciones-fpp-qa.jpg',quality=94)
print('24 poses auténticas, manifest',a.manifest)
for g,s in manifest.items():print(g,sum(f['logical_size'][0]*f['logical_size'][1]*16 for f in s['frames'].values()),'RGBA bytes')
