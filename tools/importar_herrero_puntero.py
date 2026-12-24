#!/usr/bin/env python3
"""Extrae dos hojas propias aprobadas visualmente, sin dibujar vistas nuevas.
Las orientaciones ausentes sólo pueden usar el espejo de una vista real opuesta.
"""
from pathlib import Path
from statistics import median
import json
from importar_romera_infernal import png,read_rgb
from importar_cofrade_maza import cut_pesado

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'
# (celda, eje del personaje, suelo, máscaras de fragmentos contiguos)
def r(x0,y0,x1,y1,cx,ground,mask=()):return ((x0,y0,x1,y1),cx,ground,mask)
HERRERO={
 'source':'herrero-yunque.jpg','scale':1.0,
 'views':[
 r(0,20,161,221,77,214),r(162,20,303,221,211,214),r(304,20,400,221,342,216),
 r(400,20,532,221,470,215),r(532,20,633,221,581,214),r(635,20,719,221,680,215),r(719,20,864,221,798,215)],
 'dirs':[(0,False),(1,False),(2,False),(4,True),(3,False),(4,False),(5,False),(6,False)],
 'attack':[
 r(37,267,255,484,153,478),r(303,269,550,483,393,477),r(578,268,852,483,676,477),
 r(30,525,313,707,139,698),r(331,526,608,707,434,698),r(630,526,864,707,719,700)],
 'pain':[r(0,736,229,936,107,929)],
 'death':[
 r(224,736,419,936,311,928),r(420,735,627,936,521,929),r(628,735,864,935,747,929),
 r(0,953,222,1118,109,1110),r(224,953,429,1118,322,1109),r(431,953,643,1118,530,1110),r(645,953,864,1118,752,1110)]}
PUNTERO={
 'source':'puntero-cruz.jpg','scale':.78,
 'views':[
 r(0,40,130,324,82,318),r(131,40,237,324,192,318),r(241,40,320,324,282,318),r(325,40,437,324,377,318),
 r(439,40,550,324,483,318,((540,172,550,324),)),r(551,40,661,324,593,318),r(663,40,733,324,697,318),r(734,40,864,324,795,318)],
 # La vista 6 muestra la misma orientación de asta que la 4; el cuerpo está
 # girado de espaldas pero para garantizar diagonal opuesta usamos el espejo real de 4.
 'dirs':[(0,False),(1,False),(2,False),(3,False),(4,False),(3,True),(6,False),(7,False)],
 'attack':[
 r(0,387,145,664,91,657),r(145,390,415,664,201,657,((309,529,415,664),(380,488,415,529))),
 r(291,499,452,664,355,657,((291,499,365,528),(291,528,314,550),(441,555,452,635))),r(437,491,608,664,518,657,((437,610,446,664),(590,590,608,664))),r(590,490,731,664,664,657,((700,490,731,554),(590,490,602,587))),r(699,470,864,664,786,658,((699,570,735,664),))],
 'pain':[r(0,831,145,1097,78,1090)],
 'death':[
 r(141,945,253,1097,193,1092),r(220,830,388,1097,315,1088,((220,950,255,1097),(361,1015,388,1097))),
 r(354,899,505,1097,428,1091,((354,899,382,1045),(488,935,505,1097))),r(490,862,613,1097,554,1091),
 r(612,886,733,1097,675,1091),r(734,888,864,1097,796,1091)]}

def mirror(pic):return {'name':pic['name'],'flip':not pic['flip']}

def build(alias,cfg):
    img=read_rgb(SRC/cfg['source']);assert img[:2]==(864,1152),img[:2]
    out=ROOT/alias;out.mkdir(parents=True,exist_ok=True)
    files={};frames={};images={}
    def save(name,rec,scale):
        rect,cx,ground,mask=rec
        w,h,ox,oy,pixels=cut_pesado(img,rect,scale,cx,ground,mask,())
        (out/(name+'.png')).write_bytes(png(w,h,pixels));files[name]={'file':f'{alias}/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,pixels);return {'name':name,'flip':False}
    use=set(i for i,_ in cfg['dirs'])
    views={i:save(f'VISTA{i+1}',rec,cfg['scale']) for i,rec in enumerate(cfg['views']) if i in use}
    direction=[mirror(views[i]) if flip else views[i] for i,flip in cfg['dirs']]
    frames['DIRECCION']={str(i+1):d for i,d in enumerate(direction)}
    def actdir(pic):
        return {str(i):pic if i in (1,2,3) else mirror(pic) if i in (7,8) else frames['DIRECCION'][str(i)] for i in range(1,9)}
    attack=[];pain=[];death=[]
    for etiqueta,key,seq in [('ATAQUE','attack',attack),('DANO','pain',pain),('MUERTE','death',death)]:
        for i,rec in enumerate(cfg[key]):
            name=f'{etiqueta}{i+1}';pic=save(name,rec,cfg['scale']);seq.append(name)
            frames[name]={'0':pic} if key=='death' else actdir(pic)
    ref=max(180,round(median([files[x['name']]['oy'] for x in direction])))
    manifest={'files':files,'frames':frames,'states':{'walk':['DIRECCION'],'idle':['DIRECCION'],'attack':attack,'pain':pain,'death':death},'ref':ref}
    (ROOT/(alias+'.json')).write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    assert sum(v['w']*v['h']*4 for v in files.values())<=5*1024*1024
    # QA sobre fondo oscuro, incluidas las ocho orientaciones finales con espejo real.
    rows=[direction,[{'name':n,'flip':False} for n in attack], [{'name':n,'flip':False} for n in pain+death]]
    tw,th=264,244;W=tw*max(map(len,rows));H=th*len(rows)
    board=bytearray(bytes((34,32,38,255))*(W*H))
    for y,row in enumerate(rows):
        for x,d in enumerate(row):
            w,h,ox,oy,rgba=images[d['name']];flip=d['flip'];cx=x*tw+tw//2-(w-ox if flip else ox);cy=y*th+th-8-oy
            for sy in range(h):
                for sx in range(w):
                    dx,dy=cx+(w-1-sx if flip else sx),cy+sy
                    if not (0<=dx<W and 0<=dy<H):continue
                    k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=rgba[k+3]/255
                    if a>=.4:board[i:i+3]=bytes(round(rgba[k+c]*a+board[i+c]*(1-a)) for c in range(3))
    qa=Path('/tmp/'+alias+'-qa.png');qa.write_bytes(png(W,H,board))
    print(alias,len(files),'PNG originales, ref=',ref,'px; RGBA',sum(v['w']*v['h']*4 for v in files.values()),'bytes; QA',qa)

if __name__=='__main__':
    build('herrero_yunque',HERRERO)
    build('puntero_cruz',PUNTERO)
