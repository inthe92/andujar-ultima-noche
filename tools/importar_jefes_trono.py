#!/usr/bin/env python3
"""Extrae las poses auténticas de Virgen de la Noche y Portador, sin redibujar."""
from pathlib import Path
from statistics import median
import json
from importar_romera_infernal import read_rgb,png
from collections import deque

# Variante del matte del cofrade pesado: humo claro interior también tiene alfa.
def cut_trono(img,rect,scale,cx,ground,ignore,protect):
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
        if not core[i] and (exterior[i] or (near and min(c)>110) or (min(c)>170 and max(c)-min(c)<55)):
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
    b=max(b,min(h,round((ground-y0)*h/(y1-y0))+1))
    ox=round((cx-x0)*w/(x1-x0))-l;oy=round((ground-y0)*h/(y1-y0))-t
    assert 0<oy<=b-t+4 and 0<=ox<=r-l,(rect,ox,oy,r-l,b-t)
    trim=b''.join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b))
    return r-l,b-t,ox,oy,trim


ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
# Coordenadas de una vista de referencia 1536x2048; los originales locales
# son 1728x2304. Se recorta directamente de la fuente mayor, no de la vista.
# rectángulo, centro del cuerpo/plataforma, línea de contacto, escala.
VIR_V=[
 (25,20,255,398,148,382),(270,20,515,398,395,386),
 (525,20,765,398,645,381),(780,20,1018,398,895,386),
 (1030,20,1260,398,1146,386),
 (25,414,255,775,148,764),(279,414,512,775,397,763),(530,414,765,775,647,767)
]
VIR_A=[
 (22,810,260,1186,148,1168),(262,820,519,1185,397,1169),
 (520,820,773,1186,648,1171),(776,820,1035,1186,895,1168),
 (1008,849,1274,1201,1140,1171),(1275,797,1518,1186,1391,1170)
]
VIR_D=[
 (36,1215,380,1627,206,1611),(391,1228,755,1627,573,1612),
 (775,1253,1128,1627,950,1612),(1129,1225,1532,1630,1325,1611),
 (112,1629,545,2031,345,2001),(552,1645,973,2035,763,2002),(982,1700,1494,2037,1230,2000)
]
POR_V=[
 (22,128,255,410,142,398),(268,130,486,410,378,401),
 (490,130,714,410,608,400),(716,130,915,410,820,398),
 (920,130,1111,410,1015,399),(1300,130,1522,410,1411,399)
]
POR_A=[
 (20,636,286,994,150,976),(281,667,529,994,407,976),
 (525,670,780,994,653,979),(775,655,1024,995,894,976),
 (1016,635,1281,996,1157,978),(1281,683,1521,996,1399,982)
]
POR_D=[
 (41,1164,395,1541,214,1522),(423,1205,767,1541,594,1529),
 (780,1191,1131,1541,946,1530),(1136,1261,1514,1541,1326,1530),
 (20,1588,508,1977,266,1962),(526,1588,1012,1977,767,1964),(1023,1627,1515,1977,1267,1962)
]

def recortar(img,item,escala,standing=False,protect=(),ignore=()):
    # Eliminar sombra de estudio de los dibujos de rotación sin borrar
    # metal oscuro ni patas. No afecta al fuego, polvo o cenizas de acciones.
    W,H,raw=img;factor=W/1536
    pos=lambda v:round(v*factor)
    x0,y0,x1,y1,cx,ground=item
    if standing:
        src=bytearray(raw)
        for y in range(pos(ground-52),pos(y1)):
            for x in range(pos(x0),pos(x1)):
                k=(y*W+x)*3;c=src[k:k+3]
                if min(c)>92 and max(c)-min(c)<28:src[k:k+3]=b'\xff\xff\xff'
        raw=bytes(src)
    # Recortar con el método compartido: matte y dematte, preservación de
    # núcleos luminosos, centro estructural y ancla de los pies.
    return cut_trono((W,H,raw),tuple(map(pos,(x0,y0,x1,y1))),escala,pos(cx),pos(ground),
                    tuple(tuple(map(pos,a)) for a in ignore),tuple(tuple(map(pos,a)) for a in protect))

def build(alias,source,vistas,acciones,muertes,order,scales,attacks,pain):
    img=read_rgb(ROOT/'fuentes'/source);assert img[:2]==(1728,2304),img[:2]
    out=ROOT/alias;out.mkdir(parents=True,exist_ok=True)
    files={};frames={};images={}
    def save(name,item,scale,standing=False,protect=(),ignore=()):
        w,h,ox,oy,pixels=recortar(img,item,scale,standing,protect,ignore)
        if name in ('MUERTE5','MUERTE6','MUERTE7'):
            # La nube ya llega a un borde de la propia ilustración. Un
            # gradiente al alfa en sus primeros píxeles evita un corte recto.
            rgba=bytearray(pixels)
            for y in range(min(14,h)):
                for x in range(w):
                    k=(y*w+x)*4;r,g,b,a=rgba[k:k+4]
                    if max(r,g,b)-min(r,g,b)<65:
                        f=y/14.;rgba[k+3]=round(a*f*f*(3.-2.*f))
            pixels=bytes(rgba)
        (out/(name+'.png')).write_bytes(png(w,h,pixels))
        files[name]={'file':f'{alias}/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,pixels)
        return {'name':name,'flip':False}
    v=[save(f'VISTA{i+1}',x,scales[0],True) for i,x in enumerate(vistas)]
    def mirror(pic):return {'name':pic['name'],'flip':True}
    dirs=[mirror(v[-k-1]) if k<0 else v[k] for k in order]
    frames['DIRECCION']={str(i+1):d for i,d in enumerate(dirs)}
    a=[]
    for i,item in enumerate(acciones):
        n=f'ACCION{i+1}'
        # Transparentar la pincelada vecina en celdas que se tocan, no las
        # partículas verdaderas de la pose. Ajustes limitados al borde.
        masks=()
        if alias=='virgen_noche' and i==1:masks=((508,1030,519,1185),)
        if alias=='virgen_noche' and i==3:masks=((1009,1055,1035,1186),)
        if alias=='virgen_noche' and i==4:masks=((1008,849,1040,1064),)
        if alias=='portador_trono' and i==0:masks=((268,707,286,840),(271,924,286,994))
        if alias=='portador_trono' and i==2:masks=((525,670,541,844),)
        if alias=='portador_trono' and i==3:masks=((1005,655,1024,730),)
        pic=save(n,item,scales[1],i in ((0,1,3,5) if alias=="virgen_noche" else (0,1,3,4,5)),ignore=masks)
        # Pose frontal/3-4 original y espejo para la otra vista delantera.
        # Perfil puro y espalda mantienen rotaciones reales si no hay un
        # ataque desde esa perspectiva en la hoja.
        frames[n]={str(j):pic if j in (1,2) else mirror(pic) if j==8 else frames['DIRECCION'][str(j)] for j in range(1,9)}
        a.append(n)
    d=[]
    for i,item in enumerate(muertes):
        n=f'MUERTE{i+1}';pic=save(n,item,scales[2],i==0)
        frames[n]={'0':pic};d.append(n)
    # No existe hoja de marcha: una vista por dirección y bob del juego.
    states={'walk':['DIRECCION'],'idle':['DIRECCION'],
            'attack':[a[i] for i in attacks[0]],'attack_alt':[a[i] for i in attacks[1]],
            'attack_sweep':[a[i] for i in attacks[2]],'pain':[a[i] for i in pain],
            'death':d}
    ref=round(median([files[x['name']]['oy'] for x in v]))
    data={'files':files,'frames':frames,'states':states,'ref':ref}
    (ROOT/(alias+'.json')).write_text(json.dumps(data,separators=(',',':'),ensure_ascii=False))
    rows=[[q['name'] for q in v],a,d]
    # QA por plano a un tamaño legible, anclas de suelo alineadas.
    tw,th=278,350;W=tw*max(map(len,rows));H=th*len(rows)
    board=bytearray(bytes((34,32,38,255))*(W*H))
    for y,row in enumerate(rows):
        for x,name in enumerate(row):
            w,h,ox,oy,rgba=images[name];cx=x*tw+tw//2;cy=y*th+th-18
            k=min(.75,(tw-12)/w,(th-28)/h)
            for sy in range(round(h*k)):
                for sx in range(round(w*k)):
                    dx,dy=round(cx-ox*k)+sx,round(cy-oy*k)+sy
                    if not (x*tw<=dx<(x+1)*tw and y*th<=dy<(y+1)*th):continue
                    p=(min(h-1,int(sy/k))*w+min(w-1,int(sx/k)))*4;b=(dy*W+dx)*4;a_=rgba[p+3]/255
                    board[b:b+3]=bytes(round(rgba[p+c]*a_+board[b+c]*(1-a_)) for c in range(3))
    qa=Path('/tmp/'+alias+'-qa.png');qa.write_bytes(png(W,H,board))
    print(alias,len(files),'PNG',ref,'px ref, QA',qa)

if __name__=='__main__':
    # Virgen: frente, 3/4 frontal derecho, perfil derecho, 3/4 espalda
    # derecha, espalda, 3/4 espalda izquierda, perfil izq, 3/4 frontal izq.
    # Se omite la vista trasera repetida de la primera línea.
    build('virgen_noche','virgen-noche.jpg',VIR_V,VIR_A,VIR_D,
          [0,7,6,3,5,4,2,1],(.56,.56,.54),([0,3,5],[0,2,4,5],[0,1,5]),[5])
    # La supuesta Back-Left repite Back-Right. Reusar sólo la vista genuina
    # en espejo, igual que el perfil izquierdo que falta en la hoja.
    build('portador_trono','portador-trono.jpg',POR_V,POR_A,POR_D,
          [0,1,2,3,4,-4,-3,5],(.78,.68,.59),([0,1,2,5],[0,4,5],[0,3,5]),[5])
