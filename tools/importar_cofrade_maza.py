#!/usr/bin/env python3
"""Cofrade pesado: extrae exclusivamente las vistas y poses propias aportadas.

Uso: python3 tools/importar_cofrade_maza.py
No genera vistas, animaciones de marcha o físicas ficticias adicionales.
"""
from pathlib import Path
from statistics import median
import json
from collections import deque
from importar_romera_infernal import png,read_rgb

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'
OUT=ROOT/'cofrade_maza'

# Límites y eje de torso medidos en los originales. Las máscaras eliminan
# únicamente los fragmentos de la celda contigua en las hojas sin rejilla.
VISTAS=[
 ((0,68,263,550),146,(),((35,394,12,15),)),
 ((265,68,565,550),410,((553,415,565,550),),((512,262,14,17),)),
 ((552,68,773,550),641,((552,68,566,410),),((724,263,15,17),)),
 ((775,68,1028,550),891,(),((996,405,12,14),)),
 ((1030,68,1274,550),1151,((1254,68,1274,366),),((1241,405,12,15),)),
 ((1253,68,1536,550),1388,((1253,366,1276,500),),((1302,262,16,19),))
]
GOLPE=[
 ((30,10,282,391),133,((233,10,282,123),(260,268,282,391)),((231,154,14,19),)),
 ((232,5,471,391),350,((232,100,279,260),(232,260,266,391),(461,176,471,391)),((276,61,17,20),)),
 ((461,75,696,391),565,((688,75,696,342),),((645,303,16,18),(624,361,18,8))),
 ((683,75,931,394),796,((683,75,699,344),(924,242,931,394)),((847,315,14,17),(829,357,18,9))),
 ((922,35,1143,391),1012,((922,300,935,391),),())
]
BARRIDO=[
 ((18,413,272,768),120,((246,666,272,768),(262,585,272,666)),((224,552,15,18),)),
 ((244,413,466,768),346,((244,413,269,574),(244,645,253,768)),((413,648,16,16),)),
 ((455,413,704,770),561,((455,413,469,585),(455,680,471,768),(682,680,704,770)),((644,654,16,17),)),
 ((681,413,929,772),788,((681,413,700,651),(921,650,929,772)),((864,669,14,18),)),
 ((925,413,1135,767),1013,((925,413,936,650),),())
]
DANO=[
 ((42,800,315,1144),209,(),((91,923,15,14),(225,932,13,13))),
 ((315,800,559,1144),457,(),((351,926,13,15),)),
 ((562,800,797,1144),688,(),((603,1047,14,15),)),
 ((825,800,1042,1144),945,(),())
]
MUERTE=[
 ((3,1180,226,1505),138,((197,1458,226,1505),),((135,1290,15,14),(38,1414,12,12))),
 ((181,1180,395,1505),309,((181,1180,217,1442),),((313,1330,15,15),(212,1470,12,10))),
 ((385,1180,607,1505),480,((385,1180,400,1370),(575,1180,607,1420)),((485,1380,13,14),)),
 ((575,1180,781,1505),680,((575,1180,601,1375),(575,1420,597,1505)),((653,1378,17,17),)),
 ((771,1180,958,1505),866,((771,1180,790,1370),),((832,1405,13,14),)),
 ((960,1180,1149,1505),1050,(),((1040,1440,9,10),))
]

def cut_pesado(img,rect,scale,cx,ground,ignore,protect):
    W,H,source=img;x0,y0,x1,y1=rect
    w,h=round((x1-x0)*scale),round((y1-y0)*scale)
    rgb=[];core=[]
    for y in range(h):
        sy=min(y1-1,y0+int((y+.5)*(y1-y0)/h))
        for x in range(w):
            sx=min(x1-1,x0+int((x+.5)*(x1-x0)/w))
            q=(sy*W+sx)*3
            rgb.append((255,255,255) if any(a<=sx<c and b<=sy<d for a,b,c,d in ignore) else tuple(source[q:q+3]))
            core.append(any(((sx-cx)/rx)**2+((sy-cy)/ry)**2<=1. for cx,cy,rx,ry in protect))
    # Papel blanco a alfa, humo claro conectado al exterior con cobertura
    # gradual; los metales oscuros y los centros de llamas se conservan.
    neutral=[not core[i] and min(c)>=142 and max(c)-min(c)<=83 for i,c in enumerate(rgb)]
    background=[not core[i] and min(c)>=233 and max(c)-min(c)<=25 for i,c in enumerate(rgb)]
    exterior=bytearray(w*h);todo=deque()
    for i,n in enumerate(neutral):
        if n and (i%w in (0,w-1) or i//w in (0,h-1)):
            exterior[i]=1;todo.append(i)
    while todo:
        i=todo.popleft();x,y=i%w,i//w
        for j in (i-1 if x else -1,i+1 if x<w-1 else -1,i-w if y else -1,i+w if y<h-1 else -1):
            if j>=0 and neutral[j] and not exterior[j]:exterior[j]=1;todo.append(j)
    rgba=bytearray(w*h*4)
    for i,c in enumerate(rgb):
        if background[i]:continue
        x,y=i%w,i//w
        near=any(background[yy*w+xx] or exterior[yy*w+xx] for yy in range(max(y-1,0),min(y+2,h)) for xx in range(max(x-1,0),min(x+2,w)))
        alpha=1.
        if not core[i] and (exterior[i] or (near and min(c)>110)):
            alpha=max(0.,min(1.,(255-min(c))/126.))
            if alpha<.04:continue
            c=tuple(max(0,min(255,round(255-(255-v)/alpha))) for v in c)
        rgba[i*4:i*4+4]=bytes((*c,round(255*alpha)))
    # Eliminar restos diminutos aislados de JPEG. No borra cadenas,
    # campanas ni partículas conectadas de las poses verdaderas.
    remain={i for i in range(w*h) if rgba[i*4+3]>=102}
    while remain:
        i=remain.pop();region=[i];todo=[i]
        while todo:
            j=todo.pop();x,y=j%w,j//w
            for yy in range(max(y-1,0),min(y+2,h)):
                for xx in range(max(x-1,0),min(x+2,w)):
                    k=yy*w+xx
                    if k in remain:remain.remove(k);todo.append(k);region.append(k)
        if len(region)<=3:
            for j in region:rgba[j*4:j*4+4]=bytes(4)
    vis=[i for i in range(w*h) if rgba[i*4+3]>=102]
    l=max(0,min(i%w for i in vis)-1);r=min(w,max(i%w for i in vis)+2)
    t=max(0,min(i//w for i in vis)-1);b=min(h,max(i//w for i in vis)+2)
    ox=round((cx-x0)*w/(x1-x0))-l;oy=round((ground-y0)*h/(y1-y0))-t
    assert 0<oy<=b-t+4 and 0<=ox<=r-l,(rect,ox,oy,r-l,b-t)
    trim=b''.join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b))
    return r-l,b-t,ox,oy,trim

def build():
    vistas=read_rgb(SRC/'cofrade-maza-vistas.jpg')
    acciones=read_rgb(SRC/'cofrade-maza-acciones.jpg')
    assert vistas[:2]==(1536,864) and acciones[:2]==(1152,1536)
    OUT.mkdir(parents=True,exist_ok=True)
    files={};frames={};images={}
    manifest_path=ROOT/'cofrade_maza.json'
    old=json.loads(manifest_path.read_text()).get('files',{}) if manifest_path.exists() else {}
    def save(name,img,rect,anchor,ignore,protect,scale,ground):
        w,h,ox,oy,pixels=cut_pesado(img,rect,scale,anchor,ground,ignore,protect)
        target=OUT/(name+'.png');target.write_bytes(png(w,h,pixels))
        files[name]={'file':f'cofrade_maza/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,pixels)
        return {'name':name,'flip':False}
    pose=[]
    for i,rec in enumerate(VISTAS):
        name=f'VISTA{i+1}'
        pose.append(save(name,vistas,*rec,.54,[540,541,542,538,539,535][i]))
    def mirror(v):return {'name':v['name'],'flip':True}
    # Vistas entregadas: frente, tres cuartos derecha, perfil derecho,
    # espalda, tres cuartos espalda, tres cuartos frontal izquierda.
    direccion=[pose[0],pose[1],pose[2],pose[4],pose[3],mirror(pose[4]),mirror(pose[2]),pose[5]]
    frames['DIRECCION']={str(i+1):d for i,d in enumerate(direccion)}
    def ataque_dir(pic):
        # Ataques frontales / 3/4 auténticos. Los ángulos posteriores
        # mantienen la vista trasera real en vez de fabricar poses.
        return {str(i):pic if i in (1,2,3) else mirror(pic) if i in (7,8) else frames['DIRECCION'][str(i)] for i in range(1,9)}
    golpe=[];barrido=[]
    for etiqueta,serie,dest in [('GOLPE',GOLPE,golpe),('BARRIDO',BARRIDO,barrido)]:
        for i,rec in enumerate(serie):
            name=f'{etiqueta}{i+1}';ground=([369,368,369,367,365] if etiqueta=='GOLPE' else [751,751,751,751,749])[i];pic=save(name,acciones,*rec,.76,ground)
            frames[name]=ataque_dir(pic);dest.append(name)
    dano=[]
    for i,rec in enumerate(DANO):
        name=f'DANO{i+1}';pic=save(name,acciones,*rec,.76,[1132,1132,1132,1130][i])
        frames[name]=ataque_dir(pic)
        if i<3:dano.append(name)
    muerte=[]
    for i,rec in enumerate(MUERTE):
        name=f'MUERTE{i+1}';pic=save(name,acciones,*rec,.87,[1475,1476,1466,1467,1463,1469][i])
        frames[name]={'0':pic};muerte.append(name)
    ref=round(median([files[x['name']]['oy'] for x in pose]))
    manifest={'files':files,'frames':frames,'states':{'walk':['DIRECCION'],'idle':['DIRECCION'],'attack':golpe,'attack_sweep':barrido,'pain':dano,'death':muerte},'ref':ref}
    manifest_path.write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    for k in old.keys()-files.keys():
        p=OUT/(k+'.png');p.unlink(missing_ok=True);p.with_suffix('.png.import').unlink(missing_ok=True)
    # Pies a una línea común; la maza y las llamas quedan a su escala real.
    rows=[[x['name'] for x in pose],golpe,barrido,dano+['DANO4'],muerte]
    tw,th=280,302;W=tw*max(map(len,rows));H=th*len(rows)
    board=bytearray(bytes((34,32,38,255))*(W*H))
    for y,row in enumerate(rows):
        for x,name in enumerate(row):
            w,h,ox,oy,rgba=images[name];cx=x*tw+tw//2-ox;cy=y*th+th-8-oy
            for sy in range(h):
                for sx in range(w):
                    dx,dy=cx+sx,cy+sy
                    if not (0<=dx<W and 0<=dy<H):continue
                    k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=rgba[k+3]/255
                    if a>=.4:board[i:i+3]=bytes(round(rgba[k+c]*a+board[i+c]*(1-a)) for c in range(3))
    qa=Path('/tmp/cofrade-maza-qa.png');qa.write_bytes(png(W,H,board))
    print(len(files),'PNG originales, ref=',ref,'px; QA',qa)

if __name__=='__main__':build()
