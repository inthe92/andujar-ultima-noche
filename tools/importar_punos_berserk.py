#!/usr/bin/env python3
"""Extrae 8 poses originales de los puños Berserk, con lona FPP común.
No se dibuja ni amplía la hoja de Sebastián. Fuente original ignorada por Git.
"""
from pathlib import Path
import json
from importar_romera_infernal import png,read_rgb
from importar_armas_propias import cut_view

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
ALIAS='punos_berserk'
NAMES=['reposo','prepara_izq','golpe_izq','prepara_der','golpe_der','doble_prepara','golpe_suelo','recobra']
STATES={'idle':['reposo'],
        'fire':['prepara_izq','golpe_izq','recobra','reposo'],
        'fire_alt':['prepara_der','golpe_der','recobra','reposo'],
        'fire_area':['doble_prepara','golpe_suelo','recobra','reposo'],
        'select':['doble_prepara','reposo']}
D=2
SCALE=.96
# La línea de antebrazos original de las ocho celdas es y≈920 en la hoja.
TOP=583
BASE=921

def suavizar_cortes(frame,i,left,right):
    w,h,x,y,pixels=frame;out=bytearray(pixels)
    # La hoja corta el puño extendido de las poses 2/4 y el suelo de pose 7
    # en el borde lateral. Desvanece sólo el extremo del recorte original,
    # para no dejar una arista rectangular al centrar la textura en pantalla.
    lados={1:('l',),3:('r',),6:('l','r')}.get(i,())
    for yy in range(h):
        for xx in range(w):
            k=(yy*w+xx)*4;r,g,b,a=out[k:k+4]
            if not a:continue
            lx=x+xx;original_x=(lx-160*D)/SCALE+(left+right)/2
            sy=(y+yy-168*D)/SCALE+BASE
            f=1.
            if 'l' in lados and sy>TOP+105:f=min(f,max(0.,min(1.,(original_x-left)/20.)))
            if 'r' in lados and sy>TOP+105:f=min(f,max(0.,min(1.,(right-1-original_x)/20.)))
            if sy<TOP+24 and max(r,g,b)-min(r,g,b)<65:f*=max(0.,min(1.,(sy-TOP)/24.))
            if f<1.:out[k+3]=round(a*f*f*(3.-2.*f))
    return w,h,x,y,bytes(out)

def build():
    src=read_rgb(ROOT/'fuentes/arma-punos-berserk.jpg');assert src[:2]==(2688,1512)
    out=ROOT/'armas'/ALIAS;out.mkdir(parents=True,exist_ok=True)
    frames={};qa=[]
    for i,name in enumerate(NAMES):
        left=i*336;right=left+336
        frame=cut_view(src,(left,TOP,right,BASE),None,(),(left+right)/2,True,SCALE,density=D)
        w,h,x,y,pixels=suavizar_cortes(frame,i,left,right)
        # La tinta termina exactamente en la base de la lona y no cruza HUD.
        assert 0<=x and 0<=y and x+w<=320*D and y+h<=168*D
        path=out/(name+'.png');path.write_bytes(png(w,h,pixels))
        frames[name]={'file':f'armas/{ALIAS}/{name}.png','x':x/D,'y':y/D,'density':D}
        qa.append((w,h,x,y,pixels))
    manifest=ROOT/'armas_propias.json';data=json.loads(manifest.read_text())
    data['sets'][ALIAS]={'frames':frames,'states':STATES}
    temp=manifest.with_suffix('.punos.tmp');temp.write_text(json.dumps(data,separators=(',',':'),ensure_ascii=False));temp.replace(manifest)
    # Plancha de control, lona 320×168 (escala de pantalla), fondo oscuro,
    # con banda HUD; posiciones idénticas a las que lee el juego.
    cw,ch=320,192;W,H=cw*4,ch*2
    board=bytearray(bytes((34,32,38,255))*(W*H))
    for i,(w,h,x,y,pixels) in enumerate(qa):
        for yy in range(0,h,D):
            for xx in range(0,w,D):
                k=(yy*w+xx)*4;a=pixels[k+3]/255;dx=(i%4)*cw+(x+xx)//D;dy=(i//4)*ch+(y+yy)//D
                if not (0<=dx<W and 0<=dy<H):continue
                q=(dy*W+dx)*4;board[q:q+3]=bytes(round(pixels[k+c]*a+board[q+c]*(1-a)) for c in range(3))
        for yy in range(168,ch):
            for xx in range(cw):
                q=(((i//4)*ch+yy)*W+(i%4)*cw+xx)*4;board[q:q+4]=bytes((72,56,37,255))
    path=Path('/tmp/arcade-punos-berserk-qa.png');path.write_bytes(png(W,H,board))
    print(len(qa),'poses originales de puños',sum(w*h*4 for w,h,*_ in qa),'bytes RGBA; QA',path)

if __name__=='__main__':build()
