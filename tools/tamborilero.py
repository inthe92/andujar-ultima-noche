"""Adaptación del GLB The Silent Drummer de Meshy aportado por el equipo.
Uso: python3 tools/tamborilero.py /ruta/al/original.glb
"""
import hashlib
import math
from pathlib import Path
import struct
import sys
import wave

import fast_simplification
import numpy as np
from PIL import Image
from scipy import ndimage, sparse
from scipy.spatial import cKDTree
import xatlas

from infectados import Actor, OUT

FOLDER=OUT/'romeria'
S=512
SHA='0ff947e59b4a67c7a50916c732762c0d3b686afd616c4c46cacc0df710f24f16'

def norm(a):
    return a/np.maximum(np.linalg.norm(a,axis=-1,keepdims=True),1e-10)

def source(path):
    b=Path(path).read_bytes()
    # Esta escultura sin UV tiene una única primitiva. Los pivotes son específicos.
    if hashlib.sha256(b).hexdigest()!=SHA:
        raise ValueError('Se necesita el GLB original The Silent Drummer del 20 de diciembre')
    off=28+struct.unpack_from('<I',b,12)[0]
    xyz=np.frombuffer(b,dtype='<f4',count=69294*3,offset=off).reshape(-1,3).astype(float)
    tris=np.frombuffer(b,dtype='<u4',offset=off+xyz.size*4).reshape(-1,3).astype(np.int32)
    xyz[:,1]-=xyz[:,1].min()
    return xyz,tris

def axes(p,axis):
    up=norm(np.array(axis))
    side=norm(np.cross(up,[0,0,1]))
    return p@np.array([side,up,np.cross(side,up)]).T

def drum(p):
    u,v,w=axes(p,[-.47,.86,.18]).T
    return u-(.552+.054*(v-.78)),v,w-(.036-.028*(v-.78))

def parts(p):
    x,y,z=p.T
    u,v,w=drum(p)
    shell=(v>.55)&(v<1.003)&(np.hypot(u,w)<.188)&(y<1.19)&(z>.018)
    right=(x<-.175)&(y>.815)&(y<1.53)
    right|=(x<-.115)&(y>.69)&(y<.93)&(z>.071)
    left=(x>.168)&(y>1.1)&(y<1.53)
    left|=(y>1.055)&(y<1.25)&(z>.094)&(v>1.003)
    return shell,right,left

def surface(xyz,faces):
    arm=arm_mask(xyz,faces)
    atlas=xatlas.Atlas()
    atlas.add_mesh(xyz.astype('float32'),faces.astype('uint32'))
    settings=xatlas.PackOptions()
    settings.resolution=S
    settings.padding=3
    atlas.generate(pack_options=settings)
    idx,faces,uv=atlas[0]
    xyz=xyz[idx]
    # Proyecta el centro de cada texel en el triángulo original de la malla reducida.
    pos=np.zeros((S,S,3))
    mask=np.zeros((S,S),bool)
    for tri in faces:
        corners=uv[tri]*S
        lo=np.maximum(0,np.floor(corners.min(0)).astype(int))
        hi=np.minimum(S,np.ceil(corners.max(0)).astype(int))
        j,i=np.mgrid[lo[1]:hi[1],lo[0]:hi[0]]
        mat=corners[1:]-corners[0]
        if abs(np.linalg.det(mat))<1e-7:continue
        bc=(np.stack([i,j],axis=-1)+.5-corners[0])@np.linalg.inv(mat)
        ok=(bc.min(-1)>=0)&(bc.sum(-1)<=1)
        mask[j[ok],i[ok]]=True
        pos[j[ok],i[ok]]=xyz[tri[0]]+bc[ok]@(xyz[tri[1:]]-xyz[tri[0]])
    return xyz,faces,uv,pos,mask,arm[idx]

def arm_mask(pos,faces,cut=1.27):
    # La mano roza los jirones del pantalón. Separa por conectividad bajo
    # la axila antes de abrir las costuras UV, nunca por una caja envolvente.
    clipped=faces[(pos[faces,1]<cut).all(axis=1)]
    graph=sparse.coo_matrix((np.ones(clipped.size),(clipped.ravel(),
                            np.roll(clipped,1,1).ravel())),shape=(len(pos),len(pos)))
    _,component=sparse.csgraph.connected_components(graph,directed=False)
    arm=component==component[pos[:,0].argmin()]
    if pos[arm,1].min()<.67:raise ValueError("Revisar unión de la manga y los jirones")
    return arm

def paint(surface,mask,high,tris):
    # Luz de cavidades y pliegues de la escultura original, horneada una vez.
    a,b,c=high[tris].transpose(1,0,2)
    normals=np.zeros_like(high)
    for i in tris.T:np.add.at(normals,i,np.cross(b-a,c-a))
    normals=norm(normals)
    tree=cKDTree(high)
    _,near=tree.query(high,k=48)
    ao=np.mean(norm(high[near]-high[:,None])*normals[:,None],axis=1).sum(1)
    shade=np.clip(.92-.93*ao+.17*normals[:,1]+.05*normals[:,2],.38,1.3)
    p=surface[mask]
    dist,ix=tree.query(p,k=3)
    weight=1/(.003+dist)
    light=(weight*shade[ix]).sum(1)/weight.sum(1)
    x,y,z=p.T
    u,v,w=drum(p)
    shell,right,left=parts(p)
    right[y<1.225]=arm_mask(high,tris,1.235)[ix[y<1.225,0]]
    h,k,l=axes(p,[-.344,.864,-.368]).T
    r=np.hypot(h-.606,l-.518)
    front=z>-.075
    rng=np.random.default_rng(92)
    grain=rng.normal(size=len(p))
    noise=np.sin(67*x+19*y)*np.sin(75*z-38*y)+.55*np.sin(104*z+93*y)+.37*grain
    colors=np.empty_like(p)
    def fill(where,c):
        colors[where]=list(bytes.fromhex(c))
    def mark(where,c):
        fill(where&(noise>-.52),c)
    # Pantalón de pana oscura, costuras con alamares y botas.
    fill(slice(None),'49434a')
    fill((abs(x)>.188)&(y<1.08)&(z<-.054)&(y>.44),'2e2730')
    fill((abs(x)>.202)&(y<1.08)&(z<-.06)&(y>.45)&(y%.036<.009),'ae8050')
    fill((y<.48+.034*noise)&(np.abs(abs(x)-.162)<.052),'999580')
    mark((y<.49)&(np.sin(115*y+18*x)>.6),'634939')
    fill(y<.192,'432e2b')
    fill((y<.035)|(abs(y-.15)<.007),'1f181a')
    fill((abs(y-.125)<.008)|(abs(y-.187)<.006),'94633c')
    mark((y<.56)&(noise>1),'713125')
    # Camisa, fajín, chaquetilla y galón bordado.
    fill(y>1.07,'d3bf99')
    fill((y>1.033)&(y<1.155),'92232b')
    fill((y>1.04)&(y<1.15)&(np.sin(y*219+x*20)>.6),'4c1521')
    jacket=(y>1.241)&(~front|(abs(x)>.056+.06*(y-1.22)))|right|left
    fill(jacket,'234343')
    fill(jacket&(noise>.65),'38564e')
    edge=(abs(abs(x)-(.065+.06*(y-1.22)))<.014)&front
    fill(jacket&((abs(y-1.258)<.012)|edge),'b08a4d')
    fill(jacket&edge&(y%.027<.011),'f0cd88')
    fill((abs(x)<.031)&(y>1.44)&front,'87202a')
    fill((abs(abs(x)-.048)<.006)&(y>1.22)&(y<1.53)&front,'9b804c')
    fill((abs(x)<.013)&(abs(y-1.361)<.024)&front,'ffdf89')
    # Bandolera que cruza el pecho.
    strap=abs(x+.16-.61*(1.60-y))
    fill((strap<.027)&(y>1.1)&(y<1.61)&front,'563325')
    fill((abs(strap-.019)<.004)&(y>1.1)&(y<1.61)&front,'b38452')
    # Piel y manos. El antebrazo izquierdo está doblado encima del tambor.
    hands=(right&(y<1.034))|(left&(z>.144))
    fill((right&(abs(y-1.063)<.018))|(left&(abs(z-.118)<.016)),'be9358')
    fill(hands,'a69c7d')
    fill((right&(z>.07))|(left&(x<.045)),'97603d')
    fill(right&(z>.236),'ddac6a')
    mark(hands&(noise>0),'702326')
    # Cuerpo de madera, parches de cuero, aros, cordaje y tensores de latón.
    angle=np.arctan2(w,u)
    phase=angle*10/math.tau
    cable=abs(abs(phase%1-.5)*2-np.clip((v-.62)/.33,0,1))
    fill(shell,'762c22')
    fill(shell&(np.sin(angle*30)>.36),'9e4230')
    fill(shell&(np.sin(angle*30)>.968),'46201a')
    fill(shell&(cable<.088),'322123')
    fill(shell&(cable<.046),'e6ca82')
    fill(shell&((v<.632)|(v>.929)),'352327')
    fill(shell&((abs(v-.619)<.009)|(abs(v-.944)<.009)),'e3ad52')
    fill(shell&((v<.65)|(v>.92))&(abs(phase%1-.5)<.055),'c1843a')
    head=shell&((v>.957)|(v<.597))
    fill(head,'dfca99')
    fill(head&(np.hypot(u,w)>.146),'976330')
    mark(head&(np.hypot(u,w)<.078)&(noise>.42),'863124')
    # Cara en el eje inclinado de la cabeza. Hendiduras, dientes y ojos en sombra.
    face=(y>1.615)&(k<1.589)
    dx=h-.611
    fill(face,'a59d84')
    fill(face&((l<.48)|(abs(dx)>.076)),'322a29')
    skin=face&(l>.538)
    mouth=skin&(abs(dx)<.046)&(abs(k-1.507-.5*dx*dx)<.026+.004*noise)
    mark(skin&(k<1.52)&(k>1.445)&(abs(dx)<.053),'7a2825')
    fill(mouth,'2a1118')
    fill(mouth&(abs(k-1.508)>.009)&(dx%.011<.008),'d7c299')
    eye=((abs(dx)-.035)/.029)**2+((k-1.557)/.021)**2
    fill(skin&(eye<1.7),'564136')
    fill(skin&(eye<1.08),'22181c')
    fill(skin&(eye<.21),'ffcc76')
    fill(skin&(eye<.075),'fffacf')
    fill(skin&(abs(k-1.534)<.007)&(abs(dx)<.011),'322124')
    hat=(k>=1.588)|((k>1.56)&(r>.108)&(y>1.635))
    fill(hat,'302831')
    fill(hat&(k>1.608)&(k<1.65),'86242b')
    fill(hat&((abs(k-1.645)<.005)|(r>.178)),'b58146')
    # Salpicaduras y desgaste en los remates.
    stain=((x+.104)**2+(y-1.41)**2<.006+.0025*noise)&front
    stain|=(x<-.08)&(y<.67)&(y>.38)&(noise>.48)
    stain|=(y>1.18)&(y<1.32)&(x>.05)&(noise>1.3)
    mark(stain,'651e20')
    values=colors*(light*(1.+.069*grain+.047*noise))[:,None]
    values[skin&(eye<.16)]=[255,218,141]
    img=np.zeros((S,S,3),np.uint8)
    img[mask]=np.clip(np.round(values/6)*6,0,255)
    pad=ndimage.distance_transform_edt(~mask,return_distances=False,return_indices=True)
    return Image.fromarray(img[tuple(pad)]).quantize(192,dither=Image.Dither.NONE).convert('RGB')

class Tamborilero(Actor):
    def __init__(self,pos,uv,faces,arm):
        self.woman=False
        self.name='Tamborilero'
        self.scale=np.ones(3)
        self.vertices=[]
        self.faces=faces
        self.bones={}
        self.parents={}
        self.bone('Pelvis',None,0,.953,0)
        self.bone('Columna','Pelvis',0,1.128,0)
        self.bone('Pecho','Columna',0,1.313,0)
        self.bone('Cuello','Pecho',0,1.554,0)
        self.bone('Cabeza','Cuello',0,1.631,0)
        for side,s in zip('ID',[1,-1]):
            self.bone('Brazo'+side,'Pecho',s*.184,1.537,0)
            self.bone('Antebrazo'+side,'Brazo'+side,s*.25,1.24,.015)
            self.bone('Mano'+side,'Antebrazo'+side,*((.158,1.16,.27) if s==1 else (-.26,1.016,.12)))
            self.bone('Muslo'+side,'Pelvis',s*.098,.938,0)
            self.bone('Pierna'+side,'Muslo'+side,s*.144,.528,-.073*s)
            self.bone('Pie'+side,'Pierna'+side,s*.174,.099,-.101*s-.034)
        drum_mask,right,left=parts(pos)
        right[pos[:,1]<1.27]=arm[pos[:,1]<1.27]
        indices=list(self.bones)
        def pair(a,b,value):
            k=min(1.,max(0.,value))
            return [indices.index(a),indices.index(b),0,0],[1.-k,k,0.,0.]
        for i,(x,y,z) in enumerate(pos):
            side='I' if x>0 else 'D'
            if z>-.025 and .66<y<.94 and x>.024:
                weights=pair('Columna','Pecho',.28)
            elif drum_mask[i]:
                # El tambor gira entero, unido por la bandolera.
                weights=pair('Columna','Pecho',.28)
            elif right[i] or left[i]:
                if right[i] and y>1.27:
                    weights=pair('Pecho','BrazoD',min((1.555-y)/.118,(-x-.17)/.053))
                elif y>1.46:weights=pair('Brazo'+side,'Pecho',(y-1.46)/.086)
                elif y>1.14 and (x<0 or z<.045):
                    weights=pair('Antebrazo'+side,'Brazo'+side,(y-1.17)/.14)
                else:
                    weights=pair('Antebrazo'+side,'Mano'+side,(z-.11)/.064 if x>0 else (1.072-y)/.08)
            elif y>1.594:weights=pair('Cuello','Cabeza',(y-1.594)/.063)
            elif y>1.521:weights=pair('Pecho','Cuello',(y-1.521)/.077)
            elif y>1.184:weights=pair('Columna','Pecho',(y-1.184)/.151)
            elif y>.964:weights=pair('Pelvis','Columna',(y-.964)/.154)
            elif y>.68:weights=pair('Muslo'+side,'Pelvis',(y-.74)/.2)
            elif y>.21:weights=pair('Pierna'+side,'Muslo'+side,(y-.442)/.171)
            else:weights=pair('Pie'+side,'Pierna'+side,(y-.117)/.08)
            self.vertices.append(([x,y,z+.124],uv[i],*weights))

    def pose(self,walking,phase):
        wave=math.sin(phase)
        pace=wave if walking else 0
        bob=math.cos(2*phase)
        rot={'Pelvis':(0,-5*pace,1.5*wave),'Columna':(3+bob,4*pace,0),
             'Pecho':(3+wave,3*pace,0),'Cuello':(8+wave,-3*pace,0),'Cabeza':(16+4*wave,5*wave,-4)}
        for side,s in zip('ID',[1,-1]):
            rot['Muslo'+side]=(-18*s*pace-3,0,1*s)
            rot['Pierna'+side]=(5+(24*max(0,s*math.cos(phase)) if walking else 0),0,0)
            rot['Pie'+side]=(8*s*pace-4,0,0)
            rot['Brazo'+side]=(4*wave+14*pace if s<0 else 0,0,-s*3)
            rot['Antebrazo'+side]=(-9+6*wave if s<0 else -2+2*bob,0,0)
            rot['Mano'+side]=(3*wave,0,0)
        return self.grounded(rot,pace)

def redoble():
    sr=22050
    rng=np.random.default_rng(42)
    audio=np.zeros(sr)
    for start,volume in [(0,.72),(.11,.38),(.187,.6),(.26,.41),(.322,.51),(.431,1.)]:
        at=round(start*sr)
        t=np.arange(sr-at)/sr
        skin=sum(np.sin(math.tau*f*(t-.0018*np.exp(-t*90)))*np.exp(-t*decay)*gain
                 for f,decay,gain in [(103,13,1),(161,19,.52),(232,17,.32),(371,31,.14)])
        noise=rng.normal(size=len(t))
        audio[at:]+=volume*(skin+noise*(.45*np.exp(-t*160)+.12*np.exp(-t*15)))
    with wave.open(str(FOLDER/'Redoble.wav'),'wb') as out:
        out.setparams((1,2,sr,0,'NONE',''))
        out.writeframes((np.tanh(audio*.84)*27000).astype('<i2').tobytes())

if __name__=='__main__':
    high,tris=source(sys.argv[1])
    xyz,faces=fast_simplification.simplify(high,tris,target_count=3600,agg=5.)
    xyz,faces,uv,pos,mask,arm=surface(xyz,faces)
    atlas=paint(pos,mask,high,tris)
    Tamborilero(xyz,uv,faces,arm).export(atlas,FOLDER)
    redoble()
