#!/usr/bin/env python3
"""Extrae las ocho poses originales de la ballesta fantástica (sólo arte FPP).
Escribe el objeto set en /tmp/ballesta-set.json, sin modificar otros sets.
"""
from pathlib import Path
import json
from importar_romera_infernal import read_rgb,png
from importar_armas_propias import cut_view,conservar_lona

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'/'arma-ballesta.jpg'
OUT=ROOT/'armas'/'ballesta'
NAMES=['reposo','destello','proyectil','recobra','tensa','inserta','lista','reposo2']
# Se conservan 2 muestras reales por píxel lógico. La ilustración original
# tiene celdas de 336×462; .72 reduce sin inventar detalle. Baseline común.
DENSITY=2
SCALE=.72
TOP,BASE=550,1012


def pickup(img):
    # Únicamente partes visibles de la pose original. Se omite la empuñadura
    # que tapan las manos; no se reconstruye ni se dibuja una vuelta.
    W,H,source=img;rgb=bytearray(source)
    def cerca_cuerda(x,y):
        # Dos segmentos visibles, de extremo a centro; contorno medido.
        sy=782+(x-15)*59/154 if x<=169 else 841-(x-169)*59/151
        return abs(y-sy)<=3.4
    for y in range(650,923):
        for x in range(336):
            if y<809:continue
            izq=130 if y<884 else (137 if y<900 else 145)
            der=208 if y<890 else (205 if y<900 else 198)
            if izq<=x<=der:continue
            if 208<x<=233 and 867<=y<=880:continue
            if cerca_cuerda(x,y):continue
            k=(y*W+x)*3;rgb[k:k+3]=b"\xff\xff\xff"
    w,h,x,y,rgba=cut_view((W,H,bytes(rgb)),(0,650,336,923),None,(),168,False,.85,density=2)
    (OUT/'pickup.png').write_bytes(png(w,h,rgba))
    return w,h

def build():
    img=read_rgb(SRC);assert img[:2]==(2688,1512),img[:2]
    OUT.mkdir(parents=True,exist_ok=True)
    frames={};captures=[]
    pickup_size=pickup(img)
    for i,name in enumerate(NAMES):
        x0=i*336;x1=(i+1)*336
        protect={'destello':(502,807,21,19),'proyectil':(814,651,12,10),'tensa':(1575,837,7,8),'inserta':(1891,844,7,7)}.get(name)
        frame=cut_view(img,(x0,TOP,x1,BASE),protect,(),(x0+x1)/2,False,SCALE,density=DENSITY)
        w,h,x,y,rgba=frame
        # Los marcos lógicos siempre enteros: pad transparente si la caja
        # ajustada empieza o termina en una muestra impar; nunca reescalar.
        X=x//2*2;Y=y//2*2;R=min(640,(x+w+1)//2*2);B=min(336,(y+h+1)//2*2)
        w,h,x,y,rgba=conservar_lona(frame,(X,Y,R-X,B-Y))
        assert min(w,h)>0 and x>=0 and y>=0 and x+w<=640 and y+h<=336
        assert all(v%2==0 for v in (w,h,x,y))
        (OUT/(name+'.png')).write_bytes(png(w,h,rgba))
        frames[name]={'file':f'armas/ballesta/{name}.png','x':x//2,'y':y//2,'density':2,'logical_size':[w//2,h//2]}
        captures.append((w,h,x,y,rgba))
    states={'idle':['reposo','reposo2'],'fire':['destello','proyectil','recobra'],'reload':['recobra','tensa','inserta','lista','reposo2'],'select':['lista','reposo']}
    result={'frames':frames,'states':states}
    Path('/tmp/ballesta-set.json').write_text(json.dumps(result,separators=(',',':'),ensure_ascii=False))
    # QA a tamaño lógico exacto (320×168), sobre fondo oscuro, sin inventar arte.
    cols=4;cw,ch=320,168;W=cols*cw;H=2*ch;board=bytearray(bytes((34,32,38,255))*(W*H))
    for i,(w,h,x,y,rgba) in enumerate(captures):
        cx=i%cols*cw+x//2;cy=i//cols*ch+y//2
        for yy in range(0,h,2):
            for xx in range(0,w,2):
                k=(yy*w+xx)*4;a=rgba[k+3]/255;bid=((cy+yy//2)*W+cx+xx//2)*4
                board[bid:bid+3]=bytes(round(rgba[k+c]*a+board[bid+c]*(1-a)) for c in range(3))
    qa=Path('/tmp/ballesta-qa.png');qa.write_bytes(png(W,H,board))
    print('Pickup sólo arte visible:',pickup_size)
    print('Ballesta:',len(frames),'fotogramas,',sum(w*h*4 for w,h,*_ in captures),'bytes RGBA; QA',qa)

if __name__=='__main__':build()
