"""8 orthographic views of the original own project meshes, preserving UV,
vertex colors and visible silhouettes. Uses exported mesh JSON from the
companion Godot headless script. No external model or image generation.

Horse sprites are rendered derivatives of Horse Rigged(Game Ready) by
abhayexe (https://sketchfab.com/abhayexe), CC BY 4.0, as documented in
noche/atrezzo/Restos/externos/abhayexe/LICENSE.txt. Changes: static pose,
nighttime rasterization, directional pixel atlas.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import json,numpy as np,sys
ROOT=Path(__file__).resolve().parents[1]
IN=Path(sys.argv[1]) if len(sys.argv)>1 else Path.home()/'Library/Application Support/Godot/app_userdata/Andujar Arcade Visual Audit'
OUT=ROOT/'noche/arcade/recursos_propios'
TEX=np.asarray(Image.open(ROOT/'noche/atrezzo/Restos/externos/abhayexe/Pelaje.png').convert('RGB')).astype(np.float32)/255
TEX=TEX**2.2
GRAIN=np.asarray(Image.open(ROOT/'andujar/materiales/superficies.png').convert('RGB')).astype(np.float32)/255
def sample(tex,uv,repeat=False):
 if repeat:uv=uv%1
 i=np.clip((uv*np.array([tex.shape[1]-1,tex.shape[0]-1])).round().astype(int),[0,0],[tex.shape[1]-1,tex.shape[0]-1])
 return tex[i[:,1],i[:,0]]
def draw(alias,w,h,ppm,a):
 records=json.loads((IN/(alias+'_mesh.json')).read_text())
 mats=[]
 elev=np.deg2rad(12.0)
 right=np.array([np.cos(a),0,-np.sin(a)])
 forward=np.array([np.sin(a)*np.cos(elev),np.sin(elev),np.cos(a)*np.cos(elev)])
 up=np.cross(forward,right)
 bounds=[]
 for src in records:
  p=np.array(src['p'],dtype=np.float32); projection=np.stack((p@right,p@up),axis=1)
  bounds.append(projection[:,1].min())
  mats.append((src,p,projection,p@forward))
 bottom=min(bounds)
 image=np.zeros((h,w,4),np.uint8)
 zbuf=np.full((h,w),-np.inf,np.float32)
 for src,p,project,distance in mats:
  q=np.stack((project[:,0]*ppm+w/2,h-5-(project[:,1]-bottom)*ppm),axis=-1)
  n=np.asarray(src['n'],dtype=np.float32); uv=np.asarray(src['uv'],dtype=np.float32)
  uv2=np.asarray(src['uv2'],dtype=np.float32); color=np.asarray(src['col'],dtype=np.float32)
  indices=np.asarray(src['idx'] if src['idx'] else range(len(p))).reshape(-1,3)
  for ids in indices:
   xy=q[ids];x0=max(0,int(np.floor(xy[:,0].min())));x1=min(w-1,int(np.ceil(xy[:,0].max())));y0=max(0,int(np.floor(xy[:,1].min())));y1=min(h-1,int(np.ceil(xy[:,1].max())))
   if x0>x1 or y0>y1:continue
   x,y=np.meshgrid(np.arange(x0,x1+1)+.5,np.arange(y0,y1+1)+.5)
   v0=xy[1]-xy[0];v1=xy[2]-xy[0];det=v0[0]*v1[1]-v0[1]*v1[0]
   if abs(det)<.00001:continue
   u=((x-xy[0,0])*v1[1]-(y-xy[0,1])*v1[0])/det;v=(v0[0]*(y-xy[0,1])-v0[1]*(x-xy[0,0]))/det;weight=1-u-v
   depth=weight*distance[ids[0]]+u*distance[ids[1]]+v*distance[ids[2]]
   sub=zbuf[y0:y1+1,x0:x1+1]
   hit=(u>=0)&(v>=0)&(weight>=0)&(depth>sub)
   if not np.any(hit):continue
   sub[hit]=depth[hit]
   b=np.stack((weight[hit],u[hit],v[hit]),axis=-1)
   xyz=b@p[ids]
   if n.size:no=b@n[ids]
   else:
    no=np.tile(np.cross(p[ids[1]]-p[ids[0]],p[ids[2]]-p[ids[0]]),(len(b),1))
   no=no/(np.linalg.norm(no,axis=1,keepdims=True)+1e-8)
   # Bake source vertex colors and mapped grain, with gentle nocturnal directional light.
   base=b@color[ids] if color.size else np.full((len(b),3),.25)
   if alias.startswith('Caballo'):
    t=b@uv[ids];cl=(b@uv2[ids])[:,0]
    art=cl>3.5
    base[art]=sample(TEX,t[art])
    if alias=='CaballoTordo':
     gray=base[art]@np.array([.299,.587,.114])
     f=np.clip((gray-.025)/.225,0,1);f=f*f*(3-2*f)*.79
     base[art]=gray[:,None]*1.3*(1-f[:,None])+np.array([.52,.51,.49])*f[:,None]
    grain=sample(GRAIN,xyz[:,[0,2]]*4.4+np.stack((xyz[:,1]*3.1,np.full(len(b),.19)),1),True)
    base*=.87+.13*grain[:,0,None]
    saddle=cl>2.5
    saddle&=~art
    border=np.minimum(np.minimum(t[:,0],1-t[:,0]),np.minimum(t[:,1],1-t[:,1]))
    trim=np.clip((.045-border)/.012,0,1)*saddle
    base=base*(1-trim[:,None])+np.array([.48,.32,.11])*trim[:,None]
   else:
    g=sample(GRAIN,np.stack((xyz[:,0]*.93,xyz[:,2]*15.3+xyz[:,1]*18.7),1),True)
    wood=np.clip((base[:,0]-base[:,1]-.04)/.14,0,1)
    base*=((1-wood)*(.92+.14*g[:,2])+wood*(.76+.33*g[:,0]+.08*g[:,2]))[:,None]
   l=np.abs(no@np.array([.4,.74,-.53]))
   f=.52+.35*l
   shade=np.clip(base*f[:,None]*np.array([.92,.98,1.05]),0,1)**(1/2.2)
   r=image[y0:y1+1,x0:x1+1];r[hit,:3]=np.clip(shade*255,0,255).astype(np.uint8);r[hit,3]=255
 return Image.fromarray(image,'RGBA')
SIZES={'CaballoCastano':(384,144,96.),'CaballoTordo':(384,144,96.),'BancoForja':(256,176,112.)}
for alias,(w,h,ppm) in SIZES.items():
 atlas=Image.new('RGBA',(w*4,h*2))
 for i in range(8):
  im=draw(alias,w,h,ppm,i*np.pi/4)
  atlas.paste(im,((i%4)*w,(i//4)*h))
 atlas.save(OUT/(alias+'8D.png'),optimize=True)
 print(alias,atlas.size)
