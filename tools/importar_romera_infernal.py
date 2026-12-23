#!/usr/bin/env python3
"""Extrae la Romera Infernal de las dos hojas de arte aportadas por Sebastián.

Uso: python3 tools/importar_romera_infernal.py
Lee JPEG vía Pillow si está disponible, o sips de macOS + BMP sin dependencias.
Recorta celdas conocidas, elimina el blanco exterior y ancla pies/eje corporal.
"""
from pathlib import Path
from collections import deque
from statistics import median
import json
import struct
import subprocess
import tempfile
import zlib

ROOT = Path(__file__).resolve().parents[1] / 'noche/arcade/recursos_propios'
SRC = ROOT / 'fuentes'
OUT = ROOT / 'romera'


def read_rgb(path):
    try:
        from PIL import Image
    except ImportError:
        with tempfile.TemporaryDirectory() as tmp:
            bmp = Path(tmp) / 'source.bmp'
            subprocess.run(['sips', '-s', 'format', 'bmp', str(path), '--out', str(bmp)], check=True, stdout=subprocess.DEVNULL)
            b = bmp.read_bytes()
            offset = struct.unpack_from('<I', b, 10)[0]
            _, w, h, _, bpp, comp = struct.unpack_from('<IiiHHI', b, 14)
            assert bpp == 24 and comp == 0
            row = (w * 3 + 3) & ~3
            # BGR, tanto BMP superior-inferior de sips como BMP clásico.
            rows = [b[offset + ((y if h < 0 else abs(h)-1-y) * row):][:w*3] for y in range(abs(h))]
            data = bytearray().join(rows)
            data[0::3], data[2::3] = data[2::3], data[0::3]
            return w, abs(h), bytes(data)
    im = Image.open(path).convert('RGB')
    return *im.size, im.tobytes()


def png(w, h, rgba):
    def chunk(tag, b):
        return struct.pack('>I', len(b)) + tag + b + struct.pack('>I', zlib.crc32(tag+b))
    scan = b''.join(b'\x00' + rgba[y*w*4:(y+1)*w*4] for y in range(h))
    return (b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 6, 0, 0, 0))
            + chunk(b'IDAT', zlib.compress(scan, 9)) + chunk(b'IEND', b''))


def cell(image, columns, rows, col, row):
    w, h, _ = image
    return round(w*col/columns), round(h*row/rows), round(w*(col+1)/columns), round(h*(row+1)/rows)


def cut(image, bounds, scale, anchor=None, ignore=(), protect=()):
    W, H, src = image
    x0, y0, x1, y1 = bounds
    assert 0 < scale <= 1, "No ampliar el arte original"
    w, h = round((x1-x0)*scale), round((y1-y0)*scale)
    # Muestreo nítido de la hoja de pixel art, sin suavizar las líneas.
    rgb = []
    protected=[]
    for y in range(h):
        sy = min(y1-1, y0 + int((y+.5)*(y1-y0)/h))
        for x in range(w):
            sx = min(x1-1, x0 + int((x+.5)*(x1-x0)/w))
            i = (sy*W+sx)*3
            protected.append(any(((sx-cx)/rx)**2+((sy-cy)/ry)**2<=1. for cx,cy,rx,ry in protect))
            # Algunas celdas del atlas nuevo solapan únicamente las puntas
            # de armas o fogonazos ajenos: conservar la propia silueta.
            rgb.append((255,255,255) if any(a<=sx<c and b<=sy<d for a,b,c,d in ignore) else tuple(src[i:i+3]))
    # Blancos neutros conectados al exterior o huecos amplios. Las pequeñas
    # altas luces interiores (ojos, metal y corazón del fuego) se conservan.
    candidate = [not protected[i] and min(c)>=222 and max(c)-min(c)<=28 for i,c in enumerate(rgb)]
    visited = bytearray(w*h)
    background = bytearray(w*h)
    for i, can in enumerate(candidate):
        if not can or visited[i]:
            continue
        visited[i] = 1
        queue = deque([i]); region=[]; outer=False
        while queue:
            a = queue.popleft(); region.append(a)
            x, y = a%w, a//w
            outer |= x==0 or x==w-1 or y==0 or y==h-1
            for b in (a-1 if x else -1, a+1 if x<w-1 else -1, a-w if y else -1, a+w if y<h-1 else -1):
                if b>=0 and candidate[b] and not visited[b]:
                    visited[b]=1;queue.append(b)
        # También transparentar huecos pequeños en la silueta. Se exceptúa
        # el núcleo luminoso del fogonazo mediante una región protegida.
        for a in region:
            background[a]=1
    rgba = bytearray(w*h*4)
    for i,c in enumerate(rgb):
        if background[i]:
            continue
        x,y=i%w,i//w
        vecinos=[yy*w+xx for yy in range(max(0,y-1),min(h,y+2)) for xx in range(max(0,x-1),min(w,x+2))]
        near=any(background[b] for b in vecinos)
        # Descontamina el blanco mezclado en los bordes JPEG. La estimación
        # local usa el color más oscuro contiguo como límite de cobertura;
        # las llamas y rojos saturados conservan su pigmento original.
        alpha=1.
        if near and min(c)>100 and not protected[i]:
            negro=min(75,min(min(rgb[b]) for b in vecinos if not background[b]))
            alpha=max(.02,min(1.,(255-min(c))/(255-negro)))
            c=tuple(max(0,min(255,round(255-(255-v)/alpha))) for v in c)
        rgba[i*4:i*4+4]=bytes((*c,round(255*alpha)))
    visible=[i for i in range(w*h) if rgba[i*4+3]>=102]
    if not visible:
        raise ValueError(f'Celda vacía {bounds}')
    l=max(0,min(i%w for i in visible)-1);r=min(w,max(i%w for i in visible)+2)
    t=max(0,min(i//w for i in visible)-1);b=min(h,max(i//w for i in visible)+2)
    # El centro horizontal de celda es el eje del torso; los pies / restos
    # se sitúan en el último píxel visible. La anchura lateral no mueve el eje.
    ox=round(w/2 if anchor is None else (anchor-x0)*w/(x1-x0))-l;oy=max(i//w for i in visible)+1-t
    trimmed=bytearray().join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b))
    return r-l,b-t,ox,oy,bytes(trimmed)


def build():
    march=read_rgb(SRC/'romera-marcha-v2.jpg')
    action=read_rgb(SRC/'romera-acciones-v2.jpg')
    assert march[:2]==(1536,2048), march[:2]
    assert action[:2]==(1536,2048), action[:2]
    # Cuerpo de marcha ~240 píxeles y cuerpo de acción ~398 píxeles.
    # Las fases de caída son ligeramente menores en la hoja nueva.
    march_scale=.882
    action_scale=.531
    death_scale=.603
    OUT.mkdir(parents=True,exist_ok=True)
    files={};frames={};walk=[];heights=[];images={}
    previous=ROOT/'romera.json'
    old_files=json.loads(previous.read_text()).get('files',{}) if previous.exists() else {}
    def save(name,img,bounds,scale,anchor=None,ignore=(),protect=()):
        w,h,ox,oy,rgba=cut(img,bounds,scale,anchor,ignore,protect)
        (OUT/(name+'.png')).write_bytes(png(w,h,rgba))
        files[name]={'file':f'romera/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,rgba)
        return {'name':name,'flip':False}
    for col in range(4):
        key=f'MARCHA{col+1}'
        walk.append(key);frames[key]={}
        for row in range(8):
            nombre=f'{key}_{row+1}'
            x0=256+col*256
            frames[key][str(row+1)]=save(nombre,march,(x0,row*256,x0+256,(row+1)*256),march_scale,x0+128)
            heights.append(files[nombre]['oy'])
    # La hoja nueva carece de separadores y hay pequeños solapes de puntas
    # de armas y fogonazos. Celdas medidas y máscaras para elementos ajenos.
    front=[((38,0,350,506),183,()),((350,0,632,506),476,((565,0,632,275),)),
           ((565,0,936,506),754,((565,275,632,506),)),((933,0,1192,506),1043,()),
           ((1198,0,1536,506),1348,())]
    side=[((33,518,330,1016),157,()),((330,518,619,1016),444,()),
          ((615,518,964,1016),739,((938,760,964,1016),)),
          ((932,518,1193,1016),1041,((932,518,966,742),)),((1200,518,1536,1016),1346,())]
    attack=[];frontal_names=[];side_names=[]
    for i, stage in enumerate(('SUBE','APUNTA','FOGONAZO','RETROCESO','RECOBRA')):
        f,s=f'ATAQUE_{stage}_F',f'ATAQUE_{stage}_L'
        fb,fx,fmask=front[i];sb,sx,smask=side[i]
        fdata=save(f,action,fb,action_scale,fx,fmask,((654,190,20,13),) if i==2 else ())
        sdata=save(s,action,sb,action_scale,sx,smask,((868,691,19,14),) if i==2 else ())
        key='ATAQUE_'+stage;attack.append(key);frontal_names.append(f);side_names.append(s)
        # La segunda fila mira a la derecha (ángulos 2–3). Reflejar al mirar
        # desde el otro costado; atrás, conservar la orientación de marcha.
        frames[key]={str(j):fdata if j==1 else (sdata if j in (2,3) else ({'name':s,'flip':True} if j in (7,8) else frames['MARCHA1'][str(j)])) for j in range(1,9)}
    pain=[]
    dano=[((148,1050,453,1523),298),((453,1050,759,1523),610),((761,1050,1051,1523),899)]
    for i,(rect,cx) in enumerate(dano):
        name=f'DANO{i+1}';pain.append(name)
        pic=save(name,action,rect,action_scale,cx)
        frames[name]={str(j):pic if j in (1,2,8) else frames['MARCHA1'][str(j)] for j in range(1,9)}
    idle=save('REPOSO',action,(1065,1050,1425,1523),action_scale,1252)
    frames['REPOSO']={str(j):idle if j==1 else frames['MARCHA1'][str(j)] for j in range(1,9)}
    death=[]
    muertos=[((28,1560,285,1980),159,((270,1830,285,1980),)),
             ((259,1560,521,1980),404,((259,1560,285,1885),)),
             ((507,1560,803,1980),662,((507,1560,522,1780),(766,1560,803,1880))),
             ((757,1560,1032,1980),897,((757,1870,803,1980),)),
             ((1031,1560,1271,1980),1152,()),((1272,1560,1525,1980),1398,())]
    for i,(rect,cx,mask) in enumerate(muertos):
        name=f'MUERTE{i+1}';death.append(name)
        frames[name]={'0':save(name,action,rect,death_scale,cx,mask)}
    ref=round(median(heights))
    manifest={'files':files,'frames':frames,'states':{'walk':walk,'idle':['REPOSO'],'attack':attack,'pain':pain,'death':death},'ref':ref}
    (ROOT/'romera.json').write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    # Eliminar únicamente antiguos PNG nuestros que ya no están referenciados.
    for key in old_files.keys()-files.keys():
        old=OUT/(key+'.png')
        old.unlink(missing_ok=True);old.with_suffix('.png.import').unlink(missing_ok=True)
    # Hoja de control sobre fondo oscuro, con posición de pie/eje coherente.
    march_rows=[[f'MARCHA{col+1}_{row+1}' for col in range(4)] for row in range(8)]
    action_rows=[frontal_names,side_names,pain+['REPOSO'],death]
    def render(rows,path):
        tw,th=334,274;W=tw*max(map(len,rows));H=th*len(rows)
        board=bytearray(bytes((34,32,38,255))*(W*H))
        for y, row in enumerate(rows):
            for x, name in enumerate(row):
                w,h,ox,oy,rgba=images[name];cx=x*tw+tw//2-ox;cy=y*th+th-8-oy
                for sy in range(h):
                    for sx in range(w):
                        dx,dy=cx+sx,cy+sy
                        if not (0<=dx<W and 0<=dy<H):continue
                        k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=rgba[k+3]/255
                        if a>=.4:
                            board[i:i+3]=bytes(round(rgba[k+c]*a+board[i+c]*(1-a)) for c in range(3))
        Path(path).write_bytes(png(W,H,board))
    render(march_rows+action_rows,'/tmp/romera-infernal-qa.png')
    render(action_rows,'/tmp/romera-infernal-acciones-qa.png')
    print('Romera Infernal v2:',len(files),'sprites, ref=',ref,'px; QA /tmp/romera-infernal-qa.png')

if __name__=='__main__':
    build()
