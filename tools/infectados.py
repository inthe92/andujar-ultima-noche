"""Modelos originales para Historia. Python 3, numpy y Pillow. Un atlas y una superficie por actor."""
import io, json, math, random, struct
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parents[1] / 'noche/infectados'
UV = dict(camisa=(1,1,136,66), cabeza=(140,1,115,55), cuello=(155,195,48,16),
          pelo=(1,214,92,41), cinto=(97,215,158,14))
for i,side in enumerate('ID'):
    for part,x,y,w,h in [('pierna',1,71,73,96),('bota',1,171,73,39),
                         ('manga',155,70,48,82),('mano',155,156,48,36)]:
        UV[part+side]=(x+i*(w+3),y,w,h)
# Small shared patches for the thumbs and bridge of the nose.
chips=dict(piel='918271',sombra='59483d',nariz='8f795f',planta='211e20',punta='543c33',tela='45423f',melena='302423')
for i,name in enumerate(chips): UV[name]=(98+10*i,233,8,20)

def paint(woman,full=False):
    rng=random.Random(310+woman)
    atlas=Image.new('RGB',(256,256),'#201c1f')
    uniform='53534d' if not woman else '584b47'
    for name,(u,v,w,h) in UV.items():
        key=name.rstrip('ID')
        color=dict(camisa=uniform,manga=uniform,cabeza='a09980',cuello='766554',mano='887967',
                   pierna='393b3e',bota='392d29',cinto='372725',pelo='382925' if woman else '302727')
        tile=Image.new('RGB',(w,h),'#'+color.get(key,chips.get(key)))
        d=ImageDraw.Draw(tile)
        def poly(c,*p):d.polygon(p,fill='#'+c)
        def line(c,*p):d.line(p,fill='#'+c)
        def box(c,*p):d.rectangle(p,fill='#'+c)
        def spot(x,y,r,num,c):
            for _ in range(num):
                a,b=int(rng.gauss(x,r)),int(rng.gauss(y,r))
                d.rectangle((a,b,a+rng.randrange(2),b),fill='#'+rng.choice(c))
        def stain(x,y,r):
            for c,s in [('56312b',1.45),('421e20',1),('6a2224',.55)]:
                spot(x,y,r*s,round(3*r*r),[c])
            for i in range(-r,r,2):
                start=y+rng.randrange(r)
                line('441f20',x+i,start,x+i-1,start+rng.randrange(r*3))
        if key=='cabeza':
            # 12 longitudinal facets. Centreline runs through the bridge of the nose.
            for s in [-1,1]:
                def face(c,*p):
                    poly(c,*[57+s*x if not i%2 else x for i,x in enumerate(p)])
                face('776955',8,17,27,17,31,37,17,51,10,49,12,39,9,36,14,30)
                face('59443b',14,31,21,30,17,40,9,42)
                face('c0ad89',5,31,18,27,15,31,6,34)
                face('605245',1,22,10,18,17,22,14,29,6,32,1,29)
                face('362628',1,24,8,21,14,23,12,28,5,30,2,28)
                face('19151a',2,25,9,23,13,24,10,27,4,28)
                face('524239',1,24,11,18,16,19,8,21)
                face('d1b993',1,22,4,16,14,16,7,18)
                face('74332b',4,29,9,28,6,35)
                box('e4c57c',56+s*7,25,58+s*7,26)
                box('fff4c0',57+s*7,25,57+s*7,25)
                face('544033',1,30,4,34,6,36,1,35)
                face('423335',5,36,10,39,12,46,6,48)
                face('6f5c50',0,48,8,46,14,44,10,52,1,54)
            poly('382427',46,40,53,38,61,38,67,36,69,44,60,48,51,46)
            poly('181519',47,40,65,39,69,42,60,46,50,45)
            for x in range(49,67,2):
                if x!=63:line('c8b590',x,40,x,40+rng.randrange(1,3))
                line('8d795f',x,45,x,45-rng.randrange(2))
            if woman:
                poly('552227',49,40,54,38,64,39,68,46,63,52,54,50)
                poly('21151a',50,41,57,39,64,41,65,47,63,50,53,48)
                for x in range(53,64,2):
                    line('c6ab84',x,40,x,41+(x==55))
                line('803531',56,47,63,48)
                stain(44,23,3)
                line('52212a',47,26,48,31,46,38)
            else:
                spot(70,24,2,38,['381e1f','471e21'])
                for i in range(90):
                    x,y=rng.randint(41,73),rng.randint(38,53)
                    if y>46 or abs(x-57)>11:line('453831',x,y,x,y+1)
            if not woman:
                box('22191c',50,41,65,45)
                for x in range(51,64,3):box('baa683',x,40,x+1,41)
            stain(71,36,3)
            stain(49,47,2)
            line('4c3531',47,9,54,13,49,17,55,18)
            line('584637',66,12,60,13,62,15,55,15)
            for i in range(w):
                y=13+rng.randrange(4)+int(max(0,abs(i-57)-12)*.85)
                line('302521',i,0,i,y-(2 if not woman else 0))
            for x in range(0,w,3):
                line('45352d',x,1,x+2,rng.randint(3,10))
        elif key in ('camisa','manga','pierna'):
            trouser=key=='pierna'
            dark,mid,bright=('1e2025','282b2e','505052') if trouser else ('29272a','3a3937','6e6759')
            for x in [w//4,3*w//4]:
                line(mid,x,0,x,h)
                line(bright,x+1,0,x+1,h)
            for i in range(28):
                x=rng.randrange(w)
                y=rng.choice([rng.randrange(h//4),rng.randrange(h//2-6,h//2+6),rng.randrange(h-16,h)])
                dx=rng.choice([-1,1])*rng.randrange(4,max(6,w//4))
                dy=rng.randrange(-5,5)
                poly(mid,x,y,x+dx,y+dy,x+dx//2,y+dy//2+3)
                line(bright,x,y-1,x+dx//2,y+dy//2-1)
            if key=='camisa':
                poly('262326',51,0,85,0,67,19)
                poly('363437',46,7,56,1,69,18,57,24)
                poly('363437',90,7,80,1,67,18,79,24)
                poly('716e62',46,6,56,1,66,16,56,19)
                poly('716e62',90,6,80,1,70,16,80,19)
                poly('6b574b',57,0,79,0,68,12)
                for x in [44,78]:
                    box(mid,x,18,x+15,34)
                    box(uniform,x+1,20,x+14,32)
                    line(bright,x,18,x+14,18)
                    poly(dark,x,22,x+7,25,x+15,22)
                    box('a99576',x+7,22,x+8,23)
                line(dark,68,17,68,h)
                line(bright,67,17,67,h)
                for j in range(19,61,10):box('b39c74',68,j,69,j+1)
                stain(58 if woman else 78,10,6)
                stain(19,32,4)
                stain(88,47,3)
                for x,y in [(47,42),(99,32),(25,15)]:
                    for j in range(3):line('282324',x+j*2,y,x+6+j*2,y-6)
            elif trouser:
                line(mid,37,1,38,10,35,47,37,90)
                box(dark,11,14,25,37)
                box('404143',12,15,24,35)
                line('656054',11,17,25,17)
                spot(37,49,4,110,['66594b','4a4540','2f2c2d'])
                if name.endswith('I'):stain(42,43,4)
            else:
                box(dark,0,73,w,82)
                box(mid,0,74,w,80)
                line(bright,0,75,w,75)
                stain(28,66,4 if name.endswith('D') else 2)
        elif key=='mano':
            stain(20,25,4)
            for x in [9,14,19,32,37,42]:line('372729',x,19,x+1,35)
            for x in range(15,35,5):line('524237',x,5,x-3,13,x,22)
        elif key=='cuello':stain(27,8,4)
        elif key=='bota':
            box('201c1f',0,31,w,39)
            line('8b6a48',0,31,w,31)
            box('221e1c',29,0,43,19)
            for y in range(3,19,4):
                line('82735c',30,y,42,y+2)
                line('655341',42,y,30,y+2)
            line('956f4e',26,22,47,22)
            spot(37,28,4,22,['86664f','604e3f'])
        elif key=='cinto':
            for j in (1,12):line('68503c',0,j,w,j)
            for x in range(51,110,6):box('171618',x,6,x+1,7)
            for x in [16,54,99,137]:box('222124',x,0,x+5,h)
            box('92754b',71,1,87,12)
            box('302321',73,3,85,10)
            line('b39c6e',72,6,80,6)
        elif key=='pelo':
            for x in range(w):
                y=rng.randrange(h)
                line(rng.choice(['251d20','49372c','543e33','231d1d']),x,y,x+3,y+14)
        # Discrete clusters and a restricted value ramp, no filtered brushwork.
        a=np.array(tile,dtype=float)
        noise=np.random.default_rng(rng.randrange(10000))
        a+=noise.normal(0,4,(h,w,1))+noise.normal(0,5,((h+2)//3,(w+2)//3,1)).repeat(3,0).repeat(3,1)[:h,:w]
        a=np.clip(np.round(a/6)*6,0,255).astype('uint8')
        atlas.paste(Image.fromarray(np.pad(a,((1,1),(1,1),(0,0)),mode='edge')),(u-1,v-1))
    if full:return atlas
    # Paint at twice the target density, then quantize to a PS1-sized page.
    return atlas.resize((128,128),Image.Resampling.BOX).quantize(96,dither=Image.Dither.NONE).convert('RGB')


def quat(x=0,y=0,z=0):
    a,b,c=np.radians([x,y,z])*.5
    i,j,k=np.sin([a,b,c])
    l,m,n=np.cos([a,b,c])
    return [i*m*n-l*j*k,l*j*n+i*m*k,l*m*k-i*j*n,l*m*n+i*j*k]

class Actor:
    def __init__(self,woman):
        self.woman=woman
        self.name='Mujer' if woman else 'Hombre'
        self.scale=np.array([.92,.93,.95] if woman else [1.,1.,1.])
        self.vertices=[]
        self.faces=[]
        self.bones={}
        self.parents={}
        self.sh=.174 if woman else .195
        self.hip=.108 if woman else .099
        self.bone('Pelvis',None,0,.945,0)
        self.bone('Columna','Pelvis',0,1.08,0)
        self.bone('Pecho','Columna',0,1.32,0)
        self.bone('Cuello','Pecho',0,1.546,.014)
        self.bone('Cabeza','Cuello',0,1.62,.038)
        for side,s in zip('ID',[1,-1]):
            self.bone('Brazo'+side,'Pecho',s*self.sh,1.485,0)
            self.bone('Antebrazo'+side,'Brazo'+side,s*(self.sh+.14),1.19,.015)
            self.bone('Mano'+side,'Antebrazo'+side,s*(self.sh+.251),.966,.085)
            self.bone('Muslo'+side,'Pelvis',s*self.hip,.934,0)
            self.bone('Pierna'+side,'Muslo'+side,s*.137,.528,.027)
            self.bone('Pie'+side,'Pierna'+side,s*.16,.101,-.008)
        self.body()
        self.head()
        for side,s in zip('ID',[1,-1]):self.limbs(side,s)

    def bone(self,name,parent,x,y,z):
        self.bones[name]=self.scale*[x,y,z]
        self.parents[name]=parent

    def vertex(self,pos,part,uv,bone):
        x,y,w,h=UV[part]
        u,v=uv
        weights=[(bone,1)] if isinstance(bone,str) else [(bone[0],1-bone[2]),(bone[1],bone[2])]
        ids=[list(self.bones).index(k) for k,_ in weights]
        vals=[a for _,a in weights]
        if bone=='Cabeza':
            px,py,pz=pos
            pos=[px*(.96 if self.woman else 1.055),py-.014,pz]
        self.vertices.append((self.scale*pos,[(x+1+u*(w-2))/256,(y+1+v*(h-2))/256],ids+[0]*(4-len(ids)),vals+[0]*(4-len(vals))))
        return len(self.vertices)-1

    def tube(self,part,n,rows,cap=True):
        # Rows descend, seam at back. Interpolate the two adjacent bones at bends.
        prev=None
        for ri,row in enumerate(rows):
            x,y,z,rx,rz,bone,*extra=row
            v=extra[0] if extra else ri/(len(rows)-1)
            ring=[]
            for j in range(n+1):
                a=(j/n-.5)*math.tau
                p=[x+math.sin(a)*rx,y,z+math.cos(a)*rz]
                if len(extra)>1:extra[1](p,j%n)
                ring.append(self.vertex(p,part,(j/n,v),bone))
            if prev:
                for j in range(n):
                    self.faces.extend([(prev[j],ring[j],prev[j+1]),(prev[j+1],ring[j],ring[j+1])])
            if (cap is True and ri in (0,len(rows)-1)) or (cap=="bottom" and ri==len(rows)-1) or (cap=="top" and ri==0):
                patch={'cabeza':'melena','pelo':'melena','bota':'planta' if ri else 'punta',
                       'mano':'piel','piel':'piel'}.get(part.rstrip('ID'),'tela')
                # Keep the cap UVs out of the paintable side surfaces.
                rim=[]
                for j in range(n):
                    a=(j/n-.5)*math.tau
                    rim.append(self.vertex([x+math.sin(a)*rx,y,z+math.cos(a)*rz],patch,
                                           (.5+.5*math.sin(a),.5+.5*math.cos(a)),bone))
                for j in range(1,n-1):
                    f=(rim[0],rim[j],rim[j+1])
                    self.faces.append(f if ri==0 else f[::-1])
            prev=ring

    def facet(self,part,bone,points):
        ids=[self.vertex(p,part,uv,bone) for p,uv in zip(points,[(0,0),(0,1),(1,1),(1,0)])]
        self.faces.append(tuple(ids[:3]))
        if len(ids)==4:self.faces.append((ids[0],ids[2],ids[3]))

    def body(self):
        f=self.woman
        c,b,p='Pecho','Columna','Pelvis'
        self.tube('camisa',8,[
            (0,1.553,.01,.091,.077,c,0),(0,1.484,0,self.sh+.04,.121,c,.12),
            (0,1.361,.02 if f else .003,.19 if f else .219,.148 if f else .139,c,.31),
            (0,1.11,0,.147 if f else .175,.11,b,.68),
            (0,1.015,0,.17 if f else .181,.123,p,.85),
            (0,.887,-.004,.225 if f else .216,.152,p,1)])
        self.tube('cinto',8,[(0,1.05,0,.183 if f else .194,.13,p),(0,.99,0,.19 if f else .202,.137,p)],False)
        self.tube('cuello',6,[(0,1.69,.035,.068,.075,'Cabeza'),(0,1.598,.02,.067,.071,'Cuello'),(0,1.516,0,.083,.086,c)],False)

    def head(self):
        b='Cabeza'
        # Hairline, brow and jaw define the silhouette. Eyes and teeth live on the atlas.
        self.tube('cabeza',8,[
            (0,1.862,.025,.059,.074,b,0),(0,1.807,.028,.096,.119,b,.16),
            (0,1.755,.036,.096,.118,b,.417),(0,1.704,.048,.083,.112,b,.62),
            (0,1.658,.06,.072,.089,b,.82),(0,1.614 if self.woman else 1.63,.081,.047 if self.woman else .057,.064,b,1)])
        for s in [-1,1]:
            self.facet('nariz',b,[(0,1.756,.154),(0,1.701,.177),(.019*s,1.701,.151)][::s])
        self.facet('sombra',b,[(-.019,1.701,.151),(0,1.694,.15),(.019,1.701,.151),(0,1.701,.177)])
        if self.woman:
            self.tube('pelo',6,[(.008,1.845,-.099,.044,.039,b),(.01,1.788,-.11,.073,.064,b),(.014,1.73,-.106,.037,.036,b)])
            self.tube('pelo',6,[(0,1.765,-.049,.101,.048,b),(0,1.623,-.052,.109,.043,b)],'bottom')
            for s in [-1,1]:
                self.tube('pelo',4,[(s*.07,1.802,.002,.023,.078,b),
                                   (s*.084,1.72,.012,.026,.097,b),(s*.096,1.609,-.005,.027,.077,b)],'bottom')

    def limbs(self,side,s):
        u,l,k='Brazo'+side,'Antebrazo'+side,'Mano'+side
        a=self.sh
        def arm(x,y,z,r,b,v):
            return ((a+x)*s,y,z,r*.95,r,b,v)
        self.tube('manga'+side,6,[
            arm(-.023,1.52,0,.055,('Pecho',u,.5),0),arm(.015,1.447,0,.095,u,.14),
            arm(.14,1.19,.015,.066,(u,l,.5),.51),arm(.175,1.132,.033,.075,l,.65),
            arm(.25,.958,.085,.054,l,1)])
        self.tube('mano'+side,5,[
            ((a+.244)*s,.98,.086,.036,.042,(l,k,.5),0),
            ((a+.27)*s,.881,.097,.031,.053,k,.5),
            ((a+.25)*s,.806,.102,.018,.042,k,1)],'bottom')
        self.tube('piel',4,[((a+.25)*s,.932,.118,.023,.024,k),((a+.216)*s,.858,.16,.012,.012,k)],'bottom')
        t,n,f='Muslo'+side,'Pierna'+side,'Pie'+side
        self.tube('pierna'+side,6,[
            (s*self.hip*.92,.937,0,.091,.102,('Pelvis',t,.35),0),(s*self.hip,.838,-.009,.105,.127,t,.13),
            (s*.137,.528,.027,.08,.086,(t,n,.52),.527),(s*.145,.383,-.008,.082,.09,n,.748),
            (s*.158,.217,-.008,.069,.073,n,1)],False)
        self.tube('bota'+side,6,[(s*.156,.248,-.01,.076,.081,n,0),(s*.164,.112,.009,.071,.104,(n,f,.66),.43),
            (s*.172,.075,.061,.086,.157,f,.68),(s*.172,0,.061,.091,.158,f,1)])

    def pose(self,walking,phase):
        wave=math.sin(phase)
        pace=wave if walking else 0
        bob=math.cos(2*phase) if walking else wave
        tilt=1 if self.woman else -1
        rotations={'Pelvis':(0,-6*pace,tilt+1.6*pace),
                   'Columna':(7+1.6*bob,3*pace,0),'Pecho':(6+wave,7*pace,-2*tilt),
                   'Cuello':(8+2*bob,-3*pace,3*tilt),'Cabeza':(-15+wave,tilt*6-2*pace,tilt*5+2*wave)}
        for side,s in zip('ID',[1,-1]):
            k=s*pace
            rotations['Muslo'+side]=(-21*k-6,0,2*s)
            rotations['Pierna'+side]=(9+max(0,s*math.cos(phase))*26 if walking else 8+3*s,0,0)
            rotations['Pie'+side]=(-7+13*k,0,0)
            reach=s==tilt
            rotations['Brazo'+side]=((-51 if reach else -26)+k*14+2*wave,-s*5,-s*(14+2*bob))
            rotations['Antebrazo'+side]=(-15+4*wave,-s*7,-s*16)
            rotations['Mano'+side]=(31+6*wave,s*7,s*8)
        return self.grounded(rotations,pace)

    def grounded(self,rotations,pace):
        # Plant the lowest sole on the ground, including when the foot rolls.
        lowest=1.
        for side in 'ID':
            centre=np.zeros(3)
            rotation=np.eye(3)
            pivot=np.zeros(3)
            for joint in ['Pelvis','Muslo'+side,'Pierna'+side,'Pie'+side]:
                centre+=rotation@(self.bones[joint]-pivot)
                pivot=self.bones[joint]
                x,y,z,w=quat(*rotations[joint])
                cross=np.array([[0,-z,y],[z,0,-x],[-y,x,0]])
                rotation=rotation@(np.eye(3)+2*(w*cross+cross@cross))
            foot=list(self.bones).index(joint)
            for xyz,uv,ids,weights in self.vertices:
                if ids[0]==foot:
                    lowest=min(lowest,centre[1]+(rotation@(xyz-pivot))[1])
        return rotations,self.bones['Pelvis']+[.022*pace,-lowest,0]

    def export(self,atlas=None,folder=OUT,idle='Acecho'):
        blob=bytearray()
        views,access,nodes,animations=[],[],[],[]
        def buffer(raw):
            blob.extend(bytes(-len(blob)%4))
            views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(raw)))
            blob.extend(raw)
            return len(views)-1
        def data(values,kind='VEC3',component=5126,bounds=False):
            arr=np.array(values,dtype={5126:'<f4',5123:'<u2',5121:'u1'}[component])
            info=dict(bufferView=buffer(arr.tobytes()),componentType=component,count=len(arr),type=kind)
            if bounds: info.update(min=arr.min(axis=0).reshape(-1).tolist(),max=arr.max(axis=0).reshape(-1).tolist())
            access.append(info)
            return len(access)-1
        for bone,pos in self.bones.items():
            parent=self.parents[bone]
            nodes.append(dict(name=bone,translation=(pos-self.bones.get(parent,0)).tolist()))
            if parent:nodes[list(self.bones).index(parent)].setdefault('children',[]).append(len(nodes)-1)
        nodes.append(dict(name='Infectada' if self.woman else 'Infectado',mesh=0,skin=0))
        bind=[]
        for pos in self.bones.values():
            mat=np.eye(4)
            mat[:3,3]=-pos
            bind.append(mat.T.flatten())
        skin=dict(skeleton=0,joints=list(range(len(bind))),inverseBindMatrices=data(bind,'MAT4'))
        # Split hard edges but retain continuous shading at the joints and UV seam.
        faces=np.array(self.faces)
        pos,uv,ids,weights=zip(*self.vertices)
        xyz=np.array(pos)
        a,b,c=xyz[faces].transpose(1,0,2)
        normals=np.cross(b-a,c-a)
        normals/=np.linalg.norm(normals,axis=1)[:,None]
        shared={}
        for i,face in enumerate(faces):
            for j in face:shared.setdefault(tuple(xyz[j].round(6)),[]).append(normals[i])
        vert,indices,unique=[],[],{}
        for i,face in enumerate(faces):
            for j in face:
                ns=np.array(shared[tuple(xyz[j].round(6))])
                normal=ns[ns@normals[i]>.66].mean(axis=0)
                normal/=np.linalg.norm(normal)
                key=(j,tuple(normal.round(4)))
                if key not in unique:
                    unique[key]=len(vert)
                    vert.append((pos[j],normal,uv[j],ids[j],weights[j]))
                indices.append(unique[key])
        p,n,t,j,w=zip(*vert)
        attrs=dict(POSITION=data(p,bounds=True),NORMAL=data(n),TEXCOORD_0=data(t,'VEC2'),JOINTS_0=data(j,'VEC4',5121),WEIGHTS_0=data(w,'VEC4'))
        primitive=dict(attributes=attrs,indices=data(indices,'SCALAR',5123),material=0)
        for walk in (False,True):
            tracks=[]
            samples=[]
            times=np.linspace(0,1.42 if walk else 3.6,25)
            steps=[self.pose(walk,t*math.tau/times[-1]) for t in times]
            time=data(times,'SCALAR',bounds=True)
            def track(idx,path,out):
                tracks.append(dict(sampler=len(samples),target=dict(node=idx,path=path)))
                samples.append(dict(input=time,output=out))
            track(0,'translation',data([v for r,v in steps]))
            for i,bone in enumerate(self.bones):
                track(i,'rotation',data([quat(*r[bone]) for r,v in steps],'VEC4'))
            animations.append(dict(name=('Paso' if walk else idle)+'_loop',channels=tracks,samplers=samples))
        pic=io.BytesIO()
        (paint(self.woman) if atlas is None else atlas).save(pic,format='PNG')
        texture=buffer(pic.getvalue())
        blob.extend(bytes(-len(blob)%4))
        material=dict(name='Base'+self.name,pbrMetallicRoughness=dict(baseColorTexture=dict(index=0),metallicFactor=0,roughnessFactor=.94))
        doc=dict(asset=dict(version='2.0',generator='Andújar / infectados.py'),scene=0,
                 scenes=[dict(nodes=[0,len(nodes)-1],name=self.name)],nodes=nodes,animations=animations,
                 meshes=[dict(primitives=[primitive])],skins=[skin],materials=[material],
                 images=[dict(bufferView=texture,mimeType='image/png',name='Atlas'+self.name)],
                 textures=[dict(source=0,sampler=0)],samplers=[dict(magFilter=9728,minFilter=9728)],
                 buffers=[dict(byteLength=len(blob))],bufferViews=views,accessors=access)
        raw=json.dumps(doc,separators=(',',':'),allow_nan=False).encode()
        raw+=b' '*(-len(raw)%4)
        head=struct.pack('<4sIII4s',b'glTF',2,28+len(raw)+len(blob),len(raw),b'JSON')
        (folder/(self.name+'.glb')).write_bytes(head+raw+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
        print(self.name,len(faces),'triángulos',len(vert),'vértices')

if __name__=='__main__':
    OUT.mkdir(exist_ok=True,parents=True)
    for female in (False,True):Actor(female).export()
