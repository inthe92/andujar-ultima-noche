#!/usr/bin/env python3
"""Corta únicamente las seis poses de la nueva hoja FPP entregada por Seba."""
from pathlib import Path
import json
from importar_romera_infernal import read_rgb,png
from importar_armas_propias import cut_view,conservar_lona

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'/'arma-ballesta-revision.jpg'
OUT=ROOT/'armas'/'ballesta'
# Los límites caen en los pasillos blancos. El anclaje es el centro de las
# puntas del arco, no la mano ni una caja de tamaño variable.
SPEC=[
 ('inserta',0,338,169,None),
 ('tensa',338,680,504,None),
 ('reposo',680,1029,847,None),
 ('destello',1029,1371,1195,(1197,511,36,35)),
 ('recobra',1371,1713,1536,None),
 ('reposo2',1713,2048,1882,None),
]
def build():
    img=read_rgb(SRC);assert img[:2]==(2048,1152),img[:2]
    frames={}
    for name,l,r,anchor,protect in SPEC:
        frame=cut_view(img,(l,393,r,774),protect,(),anchor,False,.86,density=2)
        w,h,x,y,rgba=frame
        X=x//2*2;Y=y//2*2;R=min(640,(x+w+1)//2*2);B=min(336,(y+h+1)//2*2)
        w,h,x,y,rgba=conservar_lona(frame,(X,Y,R-X,B-Y))
        assert x>=0 and y>=0 and x+w<=640 and y+h<=336
        (OUT/(name+'.png')).write_bytes(png(w,h,rgba))
        frames[name]={'file':f'armas/ballesta/{name}.png','x':x//2,'y':y//2,'density':2,'logical_size':[w//2,h//2]}
    stages={'idle':['reposo'],'empty':['reposo2'],'fire':['destello','recobra','reposo2'],'reload':['tensa','inserta','reposo'],'select':['reposo']}
    m=ROOT/'armas_propias.json';data=json.loads(m.read_text())
    data['sets']['ballesta']={'frames':frames,'states':stages}
    m.write_text(json.dumps(data,separators=(',',':'),ensure_ascii=False)+'\n')
    print('Ballesta:',len(frames),'poses de la hoja nueva.')
if __name__=='__main__':build()
