"""Modelos de vehículos. Metros, Y vertical, frontal hacia -X antes del giro."""
from pathlib import Path
from math import sin,cos,pi
import struct,json,random
OUT=Path(__file__).resolve().parents[1]/'noche/atrezzo'
MODELS={'CocheRojo':(3.75,1.63,1.44),'CochePolicia':(4.45,1.78,1.55),
 'Furgoneta':(4.4,1.83,2.01),'Ambulancia112':(5.4,2.04,2.53),
 'AmbulanciaSiniestrada':(5.28,2.04,2.53)}
rubber='141523'; trim='282938'; steel='9397a0'; white='f6eed5'; blue='163774'
red='d32e24'; amber='ff982a'; glass='213648'; sky='476581'
def face(c,*points,k=1):
    rgb=[min(1,(v*k/255)**2.2) for v in bytes.fromhex(c)]
    for i in range(1,len(points)-1):
        for p in (points[0],points[i],points[i+1]):
            xyz.append(p); colors.append(rgb)
def box(c,x,y,z,l,h,w):
    a,b=x-l/2,x+l/2; d,e=y-h/2,y+h/2; f,g=z-w/2,z+w/2
    for u in (f,g):face(c,(a,d,u),(b,d,u),(b,e,u),(a,e,u),k=.88)
    for u in (a,b):face(c,(u,d,f),(u,d,g),(u,e,g),(u,e,f),k=.76)
    for u,k in [(d,.42),(e,1.08)]:face(c,(a,u,f),(b,u,f),(b,u,g),(a,u,g),k=k)
def side(c,x,y,l,h,z):
    face(c,(x-l/2,y,z),(x+l/2,y,z),(x+l/2,y+h,z),(x-l/2,y+h,z))
def end(c,x,y,z,w,h):
    face(c,(x,y,z-w/2),(x,y,z+w/2),(x,y+h,z+w/2),(x,y+h,z-w/2))
def wheel(x,r,s):
    def point(i,radius,depth):
        t=i*pi/7
        return (x+radius*cos(t),r+radius*sin(t),s*(W+depth))
    for i in range(14):
        for a,b,da,db,c in [(r,r,-.18,.042,rubber),(r,r*.87,.042,.075,trim),
                            (.87*r,.59*r,.075,.075,rubber),(.59*r,.51*r,.075,.09,steel),
                            (.51*r,.26*r,.09,.09,trim if i%2 else steel),(.26*r,0,.09,.105,'c6bcaa')]:
            pts=[point(i,a,da),point(i+1,a,da),point(i+1,b,db),point(i,b,db)]
            face(c,*pts[:3 if b==0 else 4],k=.88+.16*sin(i*pi/7))
        if i<7:
            face(trim,point(i,r*1.03,.024),point(i+1,r*1.03,.024),point(i+1,r*1.17,.024),point(i,r*1.17,.024))
font={'1':'010110010010111','2':'111001111100111','P':'110101110100100','O':'111101101101111',
'L':'100100100100111','I':'111010010010111','C':'111100100100111','A':'010101111101101'}
def label(word,x,y,z,p,c):
    for n,ch in enumerate(word):
        for i,v in enumerate(font[ch]):
            if v=='1':side(c,x+(4*n+i%3-2*len(word)+1)*p*(1 if z>0 else -1),y-(i//3)*p,p*1.01,p*1.01,z)
def model(name):
    global xyz,colors,W
    xyz=[];colors=[];wheels={}
    parts={}
    plain=set()
    def part(key,start):
        parts[key]=range(start,len(xyz))
    def frame(p,q):
        # The four strips leave an actual opening after the pane is removed.
        for j in range(4):face(trim,p[j-1],p[j],q[j],q[j-1])
    l,w,h=MODELS[name]; W=w/2; L=l/2-.065
    amb=name.startswith('Ambulancia'); cop=name=='CochePolicia'; wreck=name.endswith('Siniestrada')
    van=amb or name=='Furgoneta'
    paint='e5ad35' if wreck else white if amb or cop else 'd7c6a9' if van else 'c62d2d'
    belt=1.09 if van else .87
    roof=h-(.16 if cop or amb else 0)
    r=.369 if amb else .33 if van else .304
    front=-L+.61 if van else -L+.67
    back=L-.79 if van else L-.69
    a=-L+(.63 if van else 1.03)
    b=a+(.68 if van else .66)
    d=L-(.92 if cop else .07 if van else .68)
    e=d-(.58 if cop else .16 if van else .39)
    # Sills, flared waist, sloping bonnet, pillars and clipped roof corners.
    box(rubber,0,.29,0,L*1.92,.17,w-.24)
    if van:box(paint,0,(belt+.31)/2,0,L*2,belt-.31,w)
    else:
        box(paint,(d-L)/2,(belt+.31)/2,0,L+d,belt-.31,w)
        # Recessed load bay, side rails and hinged boot lid.
        length=L-d
        mid=(L+d)/2
        box(paint,mid,.445,0,length,.27,w)
        for side_ in [-1,1]:box(paint,mid,.722,side_*(W-.15),length,.29,.30)
        box(paint,L-.045,.722,0,.09,.29,w-.6)
        start=len(xyz)
        box(rubber,mid,.59,0,length-.03,.025,w-.59)
        for side_ in [-1,1]:box(trim,mid,.72,side_*(W-.31),length-.04,.24,.02)
        box('393940',mid,.695,0,length-.24,.18,w-.72)
        for rib in range(-5,6):box('4b4b50',mid,.788,rib*.091,length-.25,.009,.022)
        box(trim,d+.012,.72,0,.022,.24,w-.6)
        box(trim,L-.105,.72,0,.028,.24,w-.6)
        box(trim,(a+d)/2,.88,0,d-a,.02,w-.04)
        for side_ in [-1,1]:
            for cx in [a+.95,d-.3]:
                box('323540',cx,1.,side_*.37,.12,.28,.46)
                box('494955',cx,1.19,side_*.37,.13,.14,.26)
        plain.update(range(start,len(xyz)))
        start=len(xyz)
        box(paint,mid,.879,0,length,.034,w-.52)
        box(trim,mid,.858,0,length-.05,.01,w-.58)
        box(steel,L-.015,.886,0,.042,.022,.24)
        part("Tapa",start)
        plain.update(parts["Tapa"])
    box(trim,0,.328,0,L*2+.01,.092,w+.018)
    for s in (-1,1):
        box(trim,s*(L+.019),.415,0,.092,.18,w+.04)
        box(steel,s*(L+.067),.445,0,.01,.024,w-.18)
    U=W-(.085 if van else .135)
    for x1,x2,y1,y2,w1,w2 in [(-L,a,belt,belt+.054,W,W),(a,b,belt+.054,roof-.045,W,U),
            (b,b+.08,roof-.045,roof,U,U-.04),(b+.08,e,roof,roof,U-.04,U-.04),
            (e,d,roof,belt,U-.04,W),(d,L,belt,belt,W,W)]:
        if not van and x1 in (a,e,d):continue
        face(paint,(x1,y1,-w1),(x2,y2,-w2),(x2,y2,w2),(x1,y1,w1),k=1.07)
        if not van and x1!=-L:continue
        for s in [-1,1]:
            face(paint,(x1,belt,s*W),(x1,y1,s*w1),(x2,y2,s*w2),(x2,belt,s*W),k=.89)
    # Glazing on the angled windscreens.
    def wind(start,finish,y0,y1,w0,w1,direction):
        def p(t,z):
            return (start+(finish-start)*t+.009*direction,y0+(y1-y0)*t,z*(w0+(w1-w0)*t))
        if not van:
            rim=[p(0,-1),p(0,1),p(1,1),p(1,-1)]
            pane=[p(.09,-.9),p(.09,.9),p(.91,.9),p(.91,-.9)]
            frame(rim,pane)
            start_=len(xyz)
            face(glass,*pane)
            part("Luna"+str(4 if direction<0 else 5),start_)
            return
        for lo,hi,c in [(.05,.94,rubber),(.105,.32,glass),(.32,.73,'2c455d'),(.73,.88,sky)]:
            v=.93 if c==rubber else .89
            offset=0 if c==rubber else .007*direction
            def q(t,z):
                x,y,u=p(t,z);return (x+offset,y,u)
            face(c,q(lo,-v),q(lo,v),q(hi,v),q(hi,-v))
    wind(a,b,belt+.054,roof-.045,W,U,-1)
    if not van:wind(d,e,belt,roof,W,U-.04,1)
    for s in [-1,1]:
        z=s*W
        def decal(c,x,y,l,dh,offset=.008):side(c,x,y,l,dh,z+s*offset)
        split=a+(1.33 if van else 1.04)
        top=roof-.105
        def panel(c,left,right,tl,tr,y0,y1,offset):
            def v(x,y):return (x,y,s*(W-(y-belt)*(W-U)/(roof-belt)+offset))
            face(c,v(left,y0),v(right,y0),v(tr,y1),v(tl,y1))
        stop=L-.18 if van else d-.055
        for left,right,tl,tr in [(a+.05,split,b+.04,split-.015),(split+.025,stop,split+.025,e-.04)]:
            cargo=van and left>split
            low=belt+.065
            if not van:
                def pt(x,y):return (x,y,s*(W-(y-belt)*(W-U+.04)/(roof-belt)))
                rim=[pt(a if left<split else split,belt),pt(split if left<split else d,belt),
                     pt(split if left<split else e,roof),pt(b if left<split else split,roof)]
                pane=[pt(left+.055,low),pt(right-.055,low),pt(tr-.04,top),pt(tl+.035,top)]
                frame(rim,pane)
                start_=len(xyz)
                face(glass,*pane)
                part("Luna"+str((0 if s<0 else 2)+int(left>split)),start_)
            else:
                panel(trim if not cargo else '796c61',left,right,tl,tr,low,top,.013)
                panel(paint if cargo else glass,left+.044,right-.045,tl+.033,tr-.046,low+.037,top-.037,.024)
                if not cargo:
                    panel(sky,tl+.025,tr-.06,tl+.05,tr-.06,top-.14,top-.055,.029)
                    mid=(tl+tr)/2
                    panel('537792',mid-.17,mid-.08,mid+.04,mid+.12,low+.05,top-.05,.033)
            decal(trim,right,.37,.017,belt-.37,.018)
            decal(trim,right-.128,belt-.091,.16,.038,.025)
        decal(trim,a+.08,.38,.015,belt-.38)
        decal(trim,0,.525,2*L,.057)
        if cop or amb:
            decal(blue if cop else 'e85b22',0,.66,2*L,.211,.012)
            if cop:
                for i in range(32):
                    decal(blue,-L+(i+.5)*L/16,.56+.05*(i%2),L/16,.05,.016)
                label('POLICIA',.05,.785,z+s*.023,.029,white)
            else:
                decal('ffcf31',0,.59,L*2,.056,.017)
                label('112',1.22,1.65,z+s*.04,.092,blue)
                cx=.13
                for j in range(3):
                    def cross(u,v):
                        t=j*pi/3
                        return (cx+u*cos(t)-v*sin(t),1.53+u*sin(t)+v*cos(t),z+s*.045)
                    face(blue,cross(-.085,-.37),cross(.085,-.37),cross(.085,.37),cross(-.085,.37))
                decal(white,cx,1.3,.032,.46,.05)
        # Wing mirrors, wheels and vertically stacked lamps.
        box(trim,a+.29,belt+.145,z+s*.085,.15,.13,.21)
        end(steel,a+.368,belt+.108,z+s*.105,.126,.069)
        for axle in [front,back]:
            first=len(xyz)
            wheel(axle,r,s)
            wheels.update(dict.fromkeys(range(first,len(xyz),3),axle))
        decal(red,L-.067,.62,.137,.24,.026)
        decal(amber,-L+.055,.65,.107,.116,.026)
    x=-L-.008
    end(rubber,x,.53,0,w-.1,.28)
    for i in range(4):end(steel,x-.006,.565+i*.052,0,w*.45,.014)
    end(white,x-.011,.618,0,.086,.093)
    for s in (-1,1):
        end('fff1ab',x-.008,.578,s*W*.678,w*.171,.188)
        end(amber,x-.009,.573,s*W*.873,w*.048,.185)
        end(trim,L+.007,.515,s*W*.762,.293,.337)
        for j,c in enumerate([red,white,red,amber]):end(c,L+.011,.54+j*.074,s*W*.762,.248,.067)
    for s in (-1,1):
        end(white,s*(L+.074),.366,0,.46,.108)
        for j in range(7):end(trim,s*(L+.08),.39,-.163+j*.052,.024,.059)
    if van:
        for s in (-1,1):
            box(paint,L-.016,(roof+belt)/2-.025,s*W*.462,.045,roof-belt-.07,W*.914)
            end(trim,L+.017,belt+.13,s*W*.46,W*.73,(roof-belt)*.55)
            end(glass,L+.021,belt+.16,s*W*.46,W*.66,(roof-belt)*.46)
            end(amber if amb else steel,L+.026,.87,s*W*.46,W*.89,.12)
        for i in range(-2,3):box(paint,.61,roof+.01,i*.233,1.9,.027,.038)
    if amb or cop:
        for pos in ([b+.35,L-.47] if amb else [0]):
            box(trim,pos,roof+.037,0,.235,.066,1.23)
            box(white,pos,roof+.097,0,.21,.115,1.16)
            for s in [-1,1]:
                box('1261cd',pos,roof+.11,s*.435,.23,.115,.39)
                box('6dcaff',pos,roof+.158,s*.435,.233,.025,.32)
    if wreck or name=='CocheRojo':
        rng=random.Random(33)
        for s in (-1,1):
            for i in range(57):
                x=rng.uniform(-L+.12,L-.12);y=rng.uniform(.36,belt-.03)
                side(rng.choice(['64332a','754432','c99468','36252a']),x,y,rng.uniform(.02,.14),.023,s*(W+.028))
    # Unwrap before deforming the wreck so the grille follows the bent bonnet.
    uv=[]
    row=list(MODELS).index(name)
    # Atlas coordinates for the roof edge, windscreen base, bonnet and bumper.
    nose,tail=[
      ((261,169,14,109,158,264),(762,169,14,110,110,263)),
      ((258,162,346,423,475,568),(762,163,346,421,451,566)),
      ((257,153,621,738,789,884),(762,154,621,738,738,883)),
      ((260,148,945,1076,1100,1198),(762,150,945,1076,1076,1198)),
      ((260,147,1257,1378,1418,1506),(762,148,1257,1378,1378,1506))][row]
    # Side panels use the original pixel art. Coordinates run from bonnet to tail.
    sx,ex,sy,wy,by,fw,bw,wr=[
      (27,469,36,101,192,(114,184),(400,184),37),
      (534,997,44,106,194,(599,186),(930,186),34),
      (1070,1508,12,100,193,(1132,183),(1452,183),36),
      (464,33,45,139,220,(394,216),(123,216),34),
      (995,540,47,137,215,(879,213),(617,213),32)][row]
    def lerp(a,b,t):return a+(b-a)*t
    def clamp(x):return min(1,max(0,x))
    for k in range(0,len(xyz),3):
        q,u,v=xyz[k:k+3]
        f=[u[i]-q[i] for i in range(3)]
        g=[v[i]-q[i] for i in range(3)]
        normal=[abs(f[i-2]*g[i-1]-f[i-1]*g[i-2]) for i in range(3)]
        axis=normal.index(max(normal))
        X,Y,Z=[sum(vals)/3 for vals in zip(q,u,v)]
        lateral=axis==2 and abs(Z)>.66*W
        windshield=(a-.04<X<b+.02 or (not van and e-.01<X<d+.03)) and Y>belt
        for x,y,z in (q,u,v):
            if k in plain:tex=(4,0)
            elif k in wheels:
                cx,cy=fw if wheels[k]==front else bw
                px=cx+(x-wheels[k])*wr/r*(-1 if amb else 1)
                py=cy-(y-r)*wr/r
                tex=(1+px/1536,py/1024)
            elif Y>roof+.01 or abs(Z)>W+.061:
                tex=(4,0)
            elif lateral:
                px=lerp(sx,ex,clamp((x+L)/(2*L)))
                if y>belt:py=lerp(wy,sy,clamp((y-belt)/(roof-belt)))
                else:py=lerp(by,wy,clamp((y-.31)/(belt-.31)))
                tex=((3 if (z<0) != amb else 2)+px/1536,py/1024)
            elif abs(X)>L-.085 or windshield or (axis==1 and (X<a or X>d) and Y>=belt):
                rear=X>0
                center,span,top,base,grille,bottom=tail if rear else nose
                if y>belt+.055:
                    t=clamp((y-belt-.055)/(roof-belt-.055))
                    py=lerp(base,top,t)
                else:
                    t=0
                    py=lerp(bottom,grille,clamp((y-.31)/(belt-.31)))
                    if y>=belt-.001:
                        py=lerp(grille,base,clamp((L-abs(x))/(L-d if rear else a+L)))
                px=center+span*clamp(abs(z)/(W-t*(W-U)))*(1-.19*t)*(1 if z>0 else -1)*(-1 if rear else 1)
                tex=(px/1024,py/1536)
            else:tex=(4,0)
            uv.append(tex)
    if wreck:
        # Crumple the bonnet and twist the front bumper around the impact.
        for i,(x,y,z) in enumerate(xyz):
            f=max(0,1-(x+L)/.64)*max(0,(z+.5)/1.52)
            if f>0:
                xyz[i]=(x+.46*f,y+.23*f*sin(x*9+y*7),z-.22*f)
                colors[i]=[v*(1-.83*f) for v in colors[i]]
    if amb:xyz=[(-x,y,-z) for x,y,z in xyz]
    save(name,uv,parts)
def save(name,uv,parts):
    blob=b'';views=[];access=[]
    for data in [xyz,colors,uv]:
        raw=b''.join(struct.pack('<%df'%len(p),*p) for p in data)
        views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(raw)))
        access.append(dict(bufferView=len(access),componentType=5126,count=len(data),type='VEC%d'%len(data[0]),
                           min=list(map(min,zip(*data))),max=list(map(max,zip(*data)))))
        blob+=raw
    doc=dict(asset=dict(version='2.0'),scene=0,scenes=[dict(nodes=[0])],nodes=[dict(mesh=0,name=name)],
      meshes=[dict(primitives=[dict(attributes=dict(POSITION=0,COLOR_0=1,TEXCOORD_0=2),material=0)])],
      extensionsUsed=['KHR_materials_unlit'],materials=[dict(doubleSided=True,extensions={'KHR_materials_unlit':{}})],
      buffers=[dict(byteLength=len(blob))],bufferViews=views,accessors=access)
    if parts:
        separate={i for indices in parts.values() for i in indices}
        parts={name:[i for i in range(len(xyz)) if i not in separate],**parts}
        doc['nodes']=[];doc['meshes']=[]
        for i,(key,indices) in enumerate(parts.items()):
            raw=struct.pack('<%dI'%len(indices),*indices)
            views.append(dict(buffer=0,byteOffset=len(blob),byteLength=len(raw)))
            access.append(dict(bufferView=len(views)-1,componentType=5125,count=len(indices),type='SCALAR'))
            blob+=raw
            doc['nodes'].append(dict(mesh=i,name=key))
            doc['meshes'].append(dict(primitives=[dict(attributes=dict(POSITION=0,COLOR_0=1,TEXCOORD_0=2),material=0,indices=len(access)-1)]))
        doc['scenes'][0]['nodes']=list(range(len(parts)))
        doc['buffers'][0]['byteLength']=len(blob)
    js=json.dumps(doc).encode();js+=b' '*(-len(js)%4)
    data=struct.pack('<I4s',len(js),b'JSON')+js+struct.pack('<I4s',len(blob),b'BIN\0')+blob
    (OUT/'modelos'/(name+'.glb')).write_bytes(struct.pack('<4sII',b'glTF',2,len(data)+12)+data)
    print(name,len(xyz)//3)
if __name__=='__main__':
    (OUT/'modelos').mkdir(exist_ok=True)
    for name in MODELS:model(name)
