"""Orthographic sprite from the existing GLB: no synthesis or model edits.
Rasterizes the original positions, normals, indices and base-color texture.
Only requires numpy and Pillow, no graphics window.
"""
from pathlib import Path
import json, struct, io
from PIL import Image
import numpy as np
ROOT=Path(__file__).resolve().parents[1]
src=ROOT/'noche/objetos/ollerias/FarolaOllerias.glb'
out=ROOT/'noche/arcade/recursos_propios'
data=src.read_bytes(); sz,_=struct.unpack_from('<II',data,12)
j=json.loads(data[20:20+sz]); bs=20+sz+8; buf=data[bs:]
def acc(i):
 a=j['accessors'][i];v=j['bufferViews'][a['bufferView']]
 dims={'SCALAR':1,'VEC2':2,'VEC3':3}[a['type']]
 fmt={5126:'<f4',5125:'<u4'}[a['componentType']]
 return np.frombuffer(buf,dtype=fmt,count=a['count']*dims,offset=v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,dims)
p=acc(0);uv=acc(1); normals=acc(2);tris=acc(3).reshape(-1,3)
v=j['bufferViews'][j['images'][0]['bufferView']]
tex=np.asarray(Image.open(io.BytesIO(buf[v['byteOffset']:v['byteOffset']+v['byteLength']])).convert('RGB')).astype(np.float32)/255
# Fixed three-quarter view best represents ironwork; orthographic rotation only.
a=np.pi/4
m=np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]],dtype=np.float32)
p=p@m.T
normals=normals@m.T
# Include generous transparent padding at identical world units/pixel for both sprites.
bounds=(-.20,.20,-.98,.98)
scale=420.0
width=round((bounds[1]-bounds[0])*scale);height=round((bounds[3]-bounds[2])*scale)
xy=np.stack(((p[:,0]-bounds[0])*scale,(bounds[3]-p[:,1])*scale),axis=-1)
zbuf=np.full((height,width),np.inf,np.float32)
rgba=np.zeros((height,width,4),np.uint8)
for ids in tris:
 q=xy[ids];x0=max(0,int(np.floor(q[:,0].min())));x1=min(width-1,int(np.ceil(q[:,0].max())));y0=max(0,int(np.floor(q[:,1].min())));y1=min(height-1,int(np.ceil(q[:,1].max())))
 if x0>x1 or y0>y1:continue
 # barycentrics, sample pixel centres
 x,y=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
 v0=q[1]-q[0];v1=q[2]-q[0];det=v0[0]*v1[1]-v0[1]*v1[0]
 if abs(det)<.00001:continue
 u=((x-q[0,0])*v1[1]-(y-q[0,1])*v1[0])/det
 v=(v0[0]*(y-q[0,1])-v0[1]*(x-q[0,0]))/det
 w=1-u-v
 depth=w*p[ids[0],2]+u*p[ids[1],2]+v*p[ids[2],2]
 sub=zbuf[y0:y1+1,x0:x1+1]
 hit=(u>=0)&(v>=0)&(w>=0)&(depth<sub)
 if not np.any(hit):continue
 sub[hit]=depth[hit]
 b=np.stack((w[hit],u[hit],v[hit]),axis=-1)
 t=b@uv[ids];coord=np.clip((t*np.array([tex.shape[1]-1,tex.shape[0]-1])).round().astype(int),[0,0],[tex.shape[1]-1,tex.shape[0]-1])
 col=tex[coord[:,1],coord[:,0]]
 n=b@normals[ids];n=n/(np.linalg.norm(n,axis=1,keepdims=True)+1e-8)
 lam=np.clip(n@np.array([-.45,.65,-.61]),0,1)
 h=b@p[ids,1]
 shin=.45+.45*lam
 # Approximately bake nighttime object's original iron/amber emission without adding new geometry.
 glass=np.clip((h-.57)/.05,0,1)*np.clip((col[:,0]-.15)/.28,0,1)
 iron=col*shin[:,None]*np.array([.88,1.02,1.15])
 glow=np.clip(col*np.array([1.54,.94,.46])+np.array([.30,.16,.045]),0,1)
 shade=iron*(1-glass[:,None])+glow*glass[:,None]
 r=rgba[y0:y1+1,x0:x1+1];r[hit,:3]=np.clip(shade*255,0,255).astype(np.uint8);r[hit,3]=255
im=Image.fromarray(rgba,'RGBA')
# full card logically covers exact padding bounds, 0.4 ×1.96 model units.
im.save(out/'FarolaOllerias2D.png',optimize=True)
# Wall and ceiling lamps reuse the linterna, whose shader clips fuste below 0.46.
head=im.crop((0,0,width,round((bounds[3]-.46)*scale)))
head.save(out/'FarolaOlleriasCabeza2D.png',optimize=True)
im.crop((0,0,width,round((bounds[3]-.535091)*scale))).save(out/'FarolaOlleriasTecho2D.png',optimize=True)
print('full',im.size,'head',head.size,'nontransparent',np.count_nonzero(rgba[:,:,3]))
