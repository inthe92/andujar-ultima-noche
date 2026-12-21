"""Añade esqueletos a los cinco GLB del estudio. Uso: python3 tools/articular_historia.py carpeta
Requiere numpy. Los originales y sus texturas quedan intactos.
"""
from pathlib import Path
import json
import struct
import sys
import numpy as np

OUT = Path(__file__).resolve().parents[1] / 'noche/infectados/reparto'


def smooth(x):
    t = np.clip(x, 0, 1)
    return t*t*(3-2*t)


def rig(file, name):
    src = file.read_bytes()
    length = struct.unpack_from('<I', src, 12)[0]
    doc = json.loads(src[20:20+length])
    data = bytearray(src[28+length:])
    attr = doc['meshes'][0]['primitives'][0]['attributes']
    pos = doc['accessors'][attr['POSITION']]
    start = doc['bufferViews'][pos['bufferView']]['byteOffset']
    xyz = np.frombuffer(data, '<f4', count=pos['count']*3, offset=start).reshape(-1, 3).copy()
    bones, weights, bind = [], [], []
    nodes = doc['nodes']
    nodes[0].update(name=name, skin=0)
    doc['scenes'][0]['nodes'].append(1)

    def joint(label, parent, pivot, weight):
        center = np.array(pivot, dtype=float)
        offset = center
        if parent:
            i = bones.index(parent)
            offset = center - bind[i]
            nodes[i+1].setdefault('children', []).append(len(nodes))
        bones.append(label)
        bind.append(center)
        nodes.append(dict(name=label, translation=offset.tolist()))
        weights.append(weight)

    def append(a, fmt, typ):
        data.extend(bytes(-len(data) % 4))
        blob = a.tobytes()
        idx = len(doc['bufferViews'])
        doc['bufferViews'].append(dict(buffer=0, byteLength=len(blob), byteOffset=len(data)))
        data.extend(blob)
        doc['accessors'].append(dict(componentType=fmt, type=typ, count=len(a), bufferView=idx))
        return len(doc['accessors'])-1

    # Coordenadas de la vista ortográfica de referencia, expresadas en píxeles.
    bird = name == 'Paloma'
    scale = (.36 if bird else 1.) / 300
    base = xyz[:, 1].max()/2/scale + 318
    def point(u, v, z):
        return (np.array([u-318, base-v, z])*scale).tolist()

    x, y, z = xyz.T / scale
    u, v = x + 318, base - y
    if name == 'Cofrade':
        # Cerrar los dedos alrededor del asta. La palma y el metal forman
        # una malla continua en el original. Mantener el eje en u=500.
        dedos = smooth((v-306)/37)*smooth((u-506)/11)
        xyz[:,0] -= dedos*22*scale
        xyz[:,1] += dedos*14*scale
        xyz[:,2] -= dedos*5*scale
        pulgar = smooth((v-301)/25)*smooth((503-u)/9)*smooth((u-479)/7)
        xyz[:,0] += pulgar*6*scale
        xyz[:,2] -= pulgar*11*scale
        data[start:start+xyz.nbytes] = xyz.astype('<f4').tobytes()
    if bird:
        wing = smooth((abs(x)-41)/29)*smooth((383-v)/35)
        head = smooth((236-v)/36)
        joint('Cuerpo', None, point(318,310,25), 1-wing-head)
        joint('Cabeza','Cuerpo',point(318,220,53), head)
        for side, sign in [('D',-1),('I',1)]:
            tips = smooth((abs(x)-112)/62)
            w = wing*(x*sign > 0)
            joint('Ala'+side,'Cuerpo',point(318+sign*50,265,24),w*(1-tips))
            joint('Plumas'+side,'Ala'+side,point(318+sign*145,262,8),w*tips)
    else:
        cop = name == 'Policia'
        medic = name == 'Sanitario'
        civilian = name == 'Ines'
        center = 344 if cop else 319
        hip = 310 if not civilian else 272
        collar = 134 if medic else 141
        # Cada lado tiene su propio hombro, codo, cadera y rodilla.
        if cop:
            limbs = [(279,121,15,222,154,2,310,286,428,49,273,555,32),
                     (401,148,5,461,223,51,376,396,447,-29,400,554,-129)]
        elif medic:
            limbs = [(261,153,4,191,187,-6,282,264,429,22,254,555,32),
                     (381,154,3,436,225,47,357,375,448,-27,369,554,-112)]
        elif civilian:
            limbs = []
        else:
            limbs = [(244,183,-3,183,243,0,281,274,459,0,265,558,-13),
                     (391,183,-3,454,243,0,358,362,459,0,370,558,-13)]
        free = np.ones(len(x))
        motion = []
        for side, sign, row in zip(['D','I'],[-1,1],limbs):
            a,b,c,d,e,f,thigh,knee,h,depth,foot,ankle,heel = row
            # Cadenas y accesorios siguen el miembro al que están unidos.
            if cop:
                edge = (276-u if sign<0 else u-403)
                arm = smooth((edge+12)/35)*smooth((360-v)/48)
                if sign>0:
                    arm = np.where(v>250,smooth((z-48)/38)*(u>400),arm)
            elif medic:
                edge = (252-u if sign<0 else u-378)
                arm = smooth((edge+7)/28)*smooth((290-v)/49)
                if sign<0:
                    arm = np.maximum(arm,(u<237)&(v<311))
                else:
                    # El cable de la pala suelta está soldado a la pernera
                    # en el original. Solo el tramo unido al maletín sigue su asa.
                    case = (v>241)&(v<428)&(u>400)&(z>0)
                    cable = (v>307)&(v<423)&(u>259)&(z>50)&(v<396+np.maximum(0,u-275))
                    case |= (u>368)&(z>24)&(v>320)&(v<425)
                    arm = np.maximum(arm,case|cable)
            else:
                edge = 240-u if sign<0 else u-395
                arm = smooth((edge+13)/35)*smooth((387-v)/32)
                if sign>0:
                    arm = np.maximum(arm,(u>466)&((v<236)|(u>493)))
            lower = smooth(((u-d)*sign*.63+(v-e)*.75+(z-f)*.20+22)/44)
            if not (cop or medic) and sign>0:
                lower = np.where((u>466)&((v<236)|(u>493)),1.,lower)
            if medic:
                lower = np.where(v>300,1.,lower)
            arm *= free
            free -= arm
            motion.append(('Brazo'+side,'Pecho',point(a,b,c),arm*(1-lower)))
            wrist = np.zeros_like(arm)
            if sign>0 and not (cop or medic):
                # La mano y la vara giran como una sola pieza desde la muñeca.
                wrist = np.maximum(smooth((v-266)/32)*smooth((u-463)/20), (u>466)&((v<230)|(u>493)&(v<267)))

            motion.append(('Antebrazo'+side,'Brazo'+side,point(d,e,f),arm*lower*(1-wrist)))
            if sign>0 and not (cop or medic):
                motion.append(('ManoI','AntebrazoI',point(498,284,12),arm*lower*wrist))
        # Resolver las dos manos antes de las piernas. El cable del maletín
        # cruza el plano medio sin quedar ligado al muslo derecho.
        for side, sign, row in zip(['D','I'],[-1,1],limbs):
            thigh,knee,h,depth,foot,ankle,heel = row[6:]
            leg = free*(sign*(u-center)>0)*smooth((v-hip+16)/56)
            bend = smooth((v-h+33)/66)
            free -= leg
            motion.append(('Muslo'+side,'Pelvis',point(thigh,hip,-19 if cop or medic else 0),leg*(1-bend)))
            boot = smooth((v-ankle+19)/31)
            motion.append(('Pierna'+side,'Muslo'+side,point(knee,h,depth),leg*bend*(1-boot)))
            motion.append(('Pie'+side,'Pierna'+side,point(foot,ankle,heel),leg*bend*boot))
        upper = smooth((hip-v-5)/94)
        head = smooth((collar-v+8)/31)*smooth((58-abs(u-center))/20)
        if civilian:
            # La vara se queda clavada en el suelo. El vestido queda libre de cortes.
            upper *= smooth((u-234)/38)
            upper *= smooth((446-u)/40)
        joint('Pelvis',None,point(center,hip,-19 if cop or medic else 0),free*(1-upper))
        joint('Pecho','Pelvis',point(center,hip-58,0),free*upper*(1-head))
        joint('Cabeza','Pecho',point(center,collar,78 if cop else 55 if medic else 16),free*upper*head)
        for row in motion:
            joint(*row)
    w = np.stack(weights,axis=1)
    indices = np.argsort(-w,axis=1)[:,:4]
    w = np.take_along_axis(w, indices, axis=1)
    if w.shape[1]<4:
        indices = np.pad(indices,((0,0),(0,4-w.shape[1])))
        w = np.pad(w,((0,0),(0,4-w.shape[1])))
    assert np.min(w.sum(axis=1)) > .95 and w.min() >= -.00001
    w = np.maximum(w,0)
    w /= w.sum(axis=1,keepdims=True)
    attr['JOINTS_0'] = append(indices.astype('<u2'),5123,'VEC4')
    attr['WEIGHTS_0'] = append(w.astype('<f4'),5126,'VEC4')
    inv = np.repeat(np.eye(4)[None],len(bind),axis=0)
    inv[:,3,:3] = -np.array(bind)
    doc['skins'] = [dict(joints=list(range(1,len(nodes))),inverseBindMatrices=append(inv.astype('<f4'),5126,'MAT4'))]
    for img in doc['images']:
        img['name'] = name + img['name']
    doc['buffers'][0]['byteLength'] = len(data)
    text = json.dumps(doc,separators=(',',':')).encode()
    text += b' '*(-len(text)%4)
    header = struct.pack('<4sIII4s',b'glTF',2,len(text)+len(data)+28,len(text),b'JSON')
    (OUT/(name+'.glb')).write_bytes(header + text + struct.pack('<I4s',len(data),b'BIN\0') + data)


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    for num, name in [(2,'Policia'),(3,'Ines'),(4,'Sanitario'),(5,'Cofrade'),(7,'Paloma')]:
        rig(next(Path(sys.argv[1]).glob('%02d-*/*.glb'%num)),name)
