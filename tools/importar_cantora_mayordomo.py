#!/usr/bin/env python3
"""Extrae las dos hojas del usuario sin sintetizar nuevas poses o vistas.

Uso: python3 tools/importar_cantora_mayordomo.py
Los originales se guardan en recursos_propios/fuentes (ignorado por Git).
Elimina solo el fondo blanco del JPEG y fragmentos ajenos a la celda,
manteniendo los efectos y las vistas realmente presentes. Los laterales
ausentes se reflejan y no se simula el ataque cuando se mira desde atrás.
"""
import json
from pathlib import Path
from statistics import median
from collections import deque
from importar_romera_infernal import read_rgb, png

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'

def pose(rect,anchor,ground,mask=(),mode=''):
    return rect,anchor,ground,mask,mode

CANTORA={
 'source':'cantora-saetas.jpg','size':(1728,2304),'scale':.60,
 # Orden verificado a ojo, no según los rótulos equivocados de la hoja:
 # frente, 3/4 frontal D, lateral D, 3/4 posterior D, espalda real, 3/4 frontal I.
 'views':[
  pose((0,100,445,464),225,452),
  pose((455,100,850,464),669,451),
  pose((942,95,1210,464),1086,449),
  pose((463,535,840,899),668,885),
  pose((875,535,1282,901),1081,887),
  pose((1320,532,1717,901),1497,886),
 ],
 'attack':[
  pose((0,1005,280,1362),165,1347),
  pose((278,1005,657,1362),427,1347,(), 'saeta'),
  pose((596,1007,918,1362),749,1347,((596,1123,645,1238),), 'aleteo'),
  pose((914,1007,1207,1362),1053,1347,((914,1144,933,1362),)),
  pose((1205,977,1423,1362),1316,1348),
  pose((1424,1006,1728,1362),1581,1350,((1424,1190,1450,1362),)),
 ],
 'death':[
  pose((30,1500,424,1855),223,1847),
  pose((461,1513,856,1855),653,1844),
  pose((899,1520,1255,1855),1080,1839),
  pose((1280,1488,1728,1855),1515,1845),
  pose((0,1890,435,2240),225,2228),
  pose((460,1890,862,2240),651,2228),
  pose((895,1907,1288,2240),1084,2228),
  pose((1300,1907,1728,2240),1507,2228),
 ],
 # Ataques no son una sola marcha lineal: preparacion, efecto, recobro.
 'states':{'attack':[1,1,2,2,6],'attack_alt':[1,5,5,6],'attack_sweep':[1,3,4,6]},
 'front_only':(5,)
}
MAYORDOMO={
 'source':'mayordomo-caos.jpg','size':(864,1152),'scale':.97,
 'views':[
  pose((0,0,222,239),121,233),
  pose((222,0,445,239),332,233),
  pose((445,0,640,239),537,233),
  pose((224,242,439,472),328,462),
  pose((640,0,864,239),744,230),
  pose((632,242,864,472),744,461),
 ],
 'attack':[
  pose((0,480,174,715),99,688,((162,606,174,715),)),
  pose((165,485,325,714),231,686,((165,485,174,604),(301,525,325,647),(319,648,325,687))),
  pose((300,485,453,712),382,686,((300,640,325,714),(445,615,453,714),(441,640,445,714))),
  pose((441,485,591,714),506,688,((441,515,456,625),(581,530,591,657),(587,657,591,687))),
  pose((577,487,737,713),634,685,((577,530,589,713),(708,487,737,608))),
  pose((705,485,864,714),785,685,((705,585,735,698),)),
 ],
 'death':[
  pose((0,720,219,943),113,930),
  pose((220,721,444,943),337,930),
  pose((444,721,643,944),537,928),
  pose((644,720,864,945),746,929),
  pose((0,941,220,1152),122,1133),
  pose((224,941,433,1152),330,1131),
  pose((438,941,665,1152),543,1125),
 ],
 'states':{'attack':[1,1,2,2,6],'attack_alt':[1,3,5,6],'attack_sweep':[1,1,4,4,6]},
 'front_only':()
}

def foreign(mode,x,y,c):
    """En las saetas, la luz de una celda se compone sobre el borde de otra.
    Máscaras de color limitadas al solape real: ala oscura de la pose siguiente
    y destello claro de la anterior, sin reconstrucción de píxeles ocultos.
    """
    r,g,b=c
    if mode=='saeta' and x>=592:
        return not(1102<=y<=1240 and r>184 and g>148 and r-g>3)
    if mode=='aleteo' and x<670 and 1058<=y<=1280:
        return r>194 and g>150 and r-g>3
    return False

def extract(img,rec,scale):
    W,H,source=img; (x0,y0,x1,y1),anchor,ground,mask,mode=rec
    w,h=round((x1-x0)*scale),round((y1-y0)*scale)
    rgb=[];lit=[]
    for y in range(h):
        sy=min(y1-1,y0+int((y+.5)*(y1-y0)/h))
        for x in range(w):
            sx=min(x1-1,x0+int((x+.5)*(x1-x0)/w))
            q=(sy*W+sx)*3;c=tuple(source[q:q+3])
            masked=any(a<=sx<xend and b<=sy<yend for a,b,xend,yend in mask) or foreign(mode,sx,sy,c)
            rgb.append((255,255,255) if masked else c)
            # Nucleo del fogonazo ya dibujado, de boca a frente brillante.
            # Su luz intensa no es papel: conserva su RGB y alfa.
            width=10+.105*max(0,sx-455)
            lit.append(mode=='saeta' and not masked and 453<=sx<=627
                       and abs(sy-(1123+.20*(sx-455)))<=width and c[0]>=217 and c[1]>=173)
    # El fondo neutro del lienzo es blanco; humo y resplandores crema quedan
    # con alfa suave, no como rectángulos blancos. Piel oscura no se toca.
    neutral=[min(c)>=139 and max(c)-min(c)<=78 for c in rgb]
    paper=[not lit[i] and min(c)>=236 and max(c)-min(c)<=23 for i,c in enumerate(rgb)]
    exterior=bytearray(w*h);todo=deque()
    for i,c in enumerate(neutral):
        if c and (i%w in (0,w-1) or i//w in (0,h-1)):
            exterior[i]=1;todo.append(i)
    while todo:
        i=todo.popleft();x=i%w;y=i//w
        for j in (i-1 if x else -1,i+1 if x<w-1 else -1,i-w if y else -1,i+w if y<h-1 else -1):
            if j>=0 and neutral[j] and not exterior[j]:
                exterior[j]=1;todo.append(j)
    rgba=bytearray(w*h*4)
    for i,c in enumerate(rgb):
        if paper[i]:continue
        x,y=i%w,i//w
        near=any(paper[k] or exterior[k] for k in (yy*w+xx for yy in range(max(y-1,0),min(y+2,h)) for xx in range(max(x-1,0),min(x+2,w))))
        alpha=1.
        if not lit[i] and (exterior[i] or (near and min(c)>107)):
            alpha=max(0.,min(1.,(255-min(c))/126.))
            if alpha<.045:continue
            c=tuple(max(0,min(255,round(255-(255-v)/alpha))) for v in c)
        rgba[i*4:i*4+4]=bytes((*c,round(255*alpha)))
    # Quitar ruido de JPEG aislado de 1–2px; partículas reales mayores se conservan.
    remain={i for i in range(w*h) if rgba[i*4+3]>=110}
    while remain:
        i=remain.pop();region=[i];todo=[i]
        while todo:
            j=todo.pop();x,y=j%w,j//w
            for yy in range(max(0,y-1),min(h,y+2)):
                for xx in range(max(0,x-1),min(w,x+2)):
                    k=yy*w+xx
                    if k in remain:remain.remove(k);todo.append(k);region.append(k)
        if len(region)<=2:
            for j in region:rgba[j*4:j*4+4]=bytes(4)
    vis=[i for i in range(w*h) if rgba[i*4+3]>=76]
    if not vis:raise ValueError(('celda vacía',rec))
    l=max(0,min(i%w for i in vis)-2);r=min(w,max(i%w for i in vis)+3)
    t=max(0,min(i//w for i in vis)-2);b=min(h,max(i//w for i in vis)+3)
    # Ancla el eje del torso y el plano de pies/sombra (la Cantora levita).
    ox=max(0,min(r-l,round((anchor-x0)*w/(x1-x0))-l))
    oy=max(1,min(b-t,round((ground-y0)*h/(y1-y0))-t))
    trim=b''.join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b))
    return r-l,b-t,ox,oy,trim

def mirror(p):
    return {'name':p['name'],'flip':True}

def build(alias,data):
    img=read_rgb(SRC/data['source'])
    assert img[:2]==data['size'],img[:2]
    out=ROOT/alias;out.mkdir(parents=True,exist_ok=True)
    files={};frames={};images={}
    def save(name,rec):
        w,h,ox,oy,pixels=extract(img,rec,data['scale'])
        (out/(name+'.png')).write_bytes(png(w,h,pixels))
        files[name]={'file':f'{alias}/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,pixels)
        return {'name':name,'flip':False}
    v=[save(f'VISTA{i+1}',r) for i,r in enumerate(data['views'])]
    direccion=[v[0],v[1],v[2],v[3],v[4],mirror(v[3]),mirror(v[2]),v[5]]
    frames['DIRECCION']={str(i+1):p for i,p in enumerate(direccion)}
    action=[]
    for i,rec in enumerate(data['attack']):
        key=f'ACCION{i+1}';action.append(key);pic=save(key,rec)
        # Disparos de frente/3 cuartos de la hoja. Perfil y detrás mantienen
        # la orientación aportada; reflejarlos hacia el lado contrario es seguro.
        frames[key]={str(j):pic if j in (1,2) else (pic if i+1 in data['front_only'] else mirror(pic)) if j==8 else direccion[j-1] for j in range(1,9)}
    death=[]
    for i,rec in enumerate(data['death']):
        k=f'MUERTE{i+1}';death.append(k);frames[k]={'0':save(k,rec)}
    ref=round(median([files[x['name']]['oy'] for x in v]))
    states={'walk':['DIRECCION'],'idle':['DIRECCION'],'pain':[action[-1]],'death':death}
    for st,indices in data['states'].items():states[st]=[action[i-1] for i in indices]
    manifest={'files':files,'frames':frames,'states':states,'ref':ref}
    (ROOT/f'{alias}.json').write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    rows=[[p['name'] for p in v],action,death[:4],death[4:]]
    tw=max(257,max(max(ox,w-ox)*2 for w,h,ox,oy,pix in images.values())+12);th=max(245,max(h for w,h,ox,oy,pix in images.values())+13)
    W,H=tw*max(map(len,rows)),th*len(rows)
    board=bytearray(bytes((34,32,38,255))*(W*H))
    for y,row in enumerate(rows):
        for x,name in enumerate(row):
            w,h,ox,oy,rgba=images[name];cx=x*tw+tw//2-ox;cy=y*th+th-8-oy
            for sy in range(h):
                for sx in range(w):
                    dx,dy=cx+sx,cy+sy
                    if not (0<=dx<W and 0<=dy<H):continue
                    k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=rgba[k+3]/255
                    if a>0:board[i:i+3]=bytes(round(rgba[k+c]*a+board[i+c]*(1-a)) for c in range(3))
    qa=Path('/tmp')/f'{alias}-qa.png';qa.write_bytes(png(W,H,board))
    decoded=sum(f['w']*f['h']*4 for f in files.values())
    print(alias,len(files),'PNG, ref',ref,'px, RGBA=',decoded,'bytes; QA',qa)

if __name__=='__main__':
    build('cantora_saetas',CANTORA)
    build('mayordomo_caos',MAYORDOMO)
