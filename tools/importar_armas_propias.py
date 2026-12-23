#!/usr/bin/env python3
"""Extrae dibujos propios de primera persona para Andújar Arcade.

Uso: python3 tools/importar_armas_propias.py
Solo presentación ficticia: no modifica simulación ni genera dibujos nuevos.
"""
from pathlib import Path
from collections import deque
import json
import argparse
import struct
import subprocess
import tempfile
from importar_romera_infernal import read_rgb, png

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes';OUT=ROOT/'armas'
SCALE=.42
LONA=(320,168)
BASE=774
TOP=350
# Los nombres describen exclusivamente la pose dibujada en cada celda.
SPEC={
 'pistola':(['reposo','reposo2','prepara','destello','retroceso','recobra','carga1','carga2','carga3','lista'],
    {'idle':['reposo','reposo2'],'fire':['destello','retroceso','recobra','prepara','lista'],'reload':['carga1','carga2','carga3','lista'],'select':['reposo','lista']}),
 'escopeta':(['reposo','prepara','destello','retroceso','abre','inserta','cierra','lista'],
    {'idle':['reposo'],'fire':['destello','retroceso','abre','cierra','lista'],'open':['abre'],'insert':['inserta'],'close':['cierra','lista'],'reload':['abre','inserta','cierra','lista'],'select':['prepara','reposo']}),
 'sierra':(['reposo','comienza','chispas','contacto1','contacto2','chispas2','recobra','reposo2'],
    {'idle':['reposo','reposo2'],'fire':['comienza','chispas','contacto1','contacto2','chispas2','recobra'],'select':['recobra','reposo']}),
 'fusil':(['reposo','destello1','destello2','recobra','carga1','carga2','carga3','lista'],
    {'idle':['reposo'],'fire':['destello1','destello2','recobra','lista'],'reload':['carga1','carga2','carga3','lista'],'select':['lista','reposo']}),
 'doble':(['reposo','destello','retroceso','recobra','abre','inserta','cierra','lista'],
    {'idle':['reposo'],'fire':['destello','retroceso','recobra'],'open':['abre'],'insert':['inserta'],'close':['cierra','lista'],'reload':['abre','inserta','cierra','lista'],'select':['lista','reposo']}),
 'desbrozadora':(['reposo','giro','chispas','barrido_izq','contacto','barrido_der','recobra','lista'],
    {'idle':['reposo','lista'],'fire':['giro','chispas','barrido_izq','contacto','barrido_der','recobra'],'select':['lista','reposo']})
}
# Fuegos dibujados: se mantiene el núcleo luminoso sin blanco de fondo.
PROTECT={('pistola','destello'):(688,535,28,25),('escopeta','destello'):(603,517,35,28),('fusil','destello1'):(338,527,40,37),('fusil','destello2'):(589,528,36,33),('doble','destello'):(106,157,13,9)}
# Humo de la celda siguiente en el margen superior izquierdo de su vecino.
IGNORE={('escopeta','destello'):[(750,350,768,439)]}
# Rectángulos ya instalados, para mantener los offsets y dimensiones exactos
# durante la mejora de transparencia (lona x,y, anchura, altura).
FIJOS={('pistola','destello'):(118,35,84,133),('escopeta','destello'):(106,16,106,152),
       ('fusil','destello1'):(108,20,104,148),('fusil','destello2'):(107,20,105,148),
       ('sierra','reposo'):(108,41,104,127),('sierra','comienza'):(107,38,106,130),
       ('sierra','chispas'):(106,32,107,136),('sierra','contacto1'):(107,24,105,144),
       ('sierra','contacto2'):(107,28,106,140),('sierra','chispas2'):(107,26,105,142),
       ('sierra','recobra'):(107,39,106,129),('sierra','reposo2'):(107,41,101,127)}

# Marcos lógicos anteriores, conservados exactamente para las muestras HD.
FIJOS.update({
    ('escopeta','reposo'):(109,69,88,99),
    ('escopeta','prepara'):(108,64,100,104),
    ('escopeta','destello'):(106,16,106,152),
    ('escopeta','retroceso'):(100,5,112,163),
    ('escopeta','abre'):(107,25,105,143),
    ('escopeta','inserta'):(107,27,105,141),
    ('escopeta','cierra'):(107,34,105,134),
    ('escopeta','lista'):(107,69,87,99),
    ('fusil','reposo'):(109,68,79,100),
    ('fusil','destello1'):(108,20,104,148),
    ('fusil','destello2'):(107,20,105,148),
    ('fusil','recobra'):(107,17,105,151),
    ('fusil','carga1'):(107,42,105,126),
    ('fusil','carga2'):(107,42,105,126),
    ('fusil','carga3'):(107,42,105,126),
    ('fusil','lista'):(108,68,79,100),
})

def cut_view(img, bounds, protect=None, ignore=(), anchorx=None, smoke_edge=False, scale=SCALE, protect_polygon=(), density=1):
    W,H,source=img;x0,y0,x1,y1=bounds
    w,h=round((x1-x0)*scale),round((y1-y0)*scale)
    rgb=[];protected=[];coords=[]
    for y in range(h):
        sy=min(y1-1,y0+int((y+.5)*(y1-y0)/h))
        for x in range(w):
            sx=min(x1-1,x0+int((x+.5)*(x1-x0)/w));i=(sy*W+sx)*3
            rgb.append((255,255,255) if any(a<=sx<c and b<=sy<d for a,b,c,d in ignore) else tuple(source[i:i+3]))
            coords.append((sx,sy))
            core=protect is not None and ((sx-protect[0])/protect[2])**2+((sy-protect[1])/protect[3])**2<=1.
            if scale>1 and protect is not None:
                # Miniatura dither: el núcleo marfil dibujado se prolonga
                # hasta las puntas internas. Esta región sólo sigue el fuego
                # interior de la imagen fuente, nunca el papel exterior.
                poly=((91,146),(101,150),(112,151),(120,148),(116,157),(113,164),(105,165),(97,169),(94,174),(93,164),(89,157),(95,155))
                inside=False
                for a,b in zip(poly,poly[1:]+poly[:1]):
                    if (a[1]>sy)!=(b[1]>sy) and sx<(b[0]-a[0])*(sy-a[1])/(b[1]-a[1])+a[0]:inside=not inside
                core|=inside
            if protect_polygon:
                inside=False
                for a,b in zip(protect_polygon,protect_polygon[1:]+protect_polygon[:1]):
                    if (a[1]>sy)!=(b[1]>sy) and sx<(b[0]-a[0])*(sy-a[1])/(b[1]-a[1])+a[0]:inside=not inside
                core|=inside
            protected.append(core)
    # El blanco brillante del fogonazo no es fondo. Recuperar las islas
    # luminosas encerradas dentro del fuego que rodea el núcleo protegido.
    # Nunca se conserva un componente que alcanza el borde de la celda.
    if protect is not None:
        blanco={i for i,c in enumerate(rgb) if not protected[i] and min(c)>=(222 if scale>1 else 240) and max(c)-min(c)<=(35 if scale>1 else 20)}
        while blanco:
            start=blanco.pop();region=[start];todo=[start];borde=False
            while todo:
                i=todo.pop();x=i%w;y=i//w
                borde |= x==0 or x==w-1 or y==0 or y==h-1
                for j in (i-1 if x else -1,i+1 if x<w-1 else -1,i-w if y else -1,i+w if y<h-1 else -1):
                    if j in blanco:blanco.remove(j);todo.append(j);region.append(j)
            if borde or len(region)>180*density*density:continue
            if not all(abs(coords[i][0]-protect[0])<=58*SCALE*density/scale and abs(coords[i][1]-protect[1])<=59*SCALE*density/scale for i in region):continue
            # Componente luminoso pequeño y encerrado cerca del destello real.
            # Protección exacta de estos píxeles, sin rellenar la sombra ni
            # modificar los colores del dibujo original.
            for i in region:protected[i]=True
    # Los píxeles débiles conectados al exterior son humo/difusión y el blanco
    # del JPEG. El cuerpo sólido (manos, metal y madera) conserva su color.
    light=[not protected[i] and min(c)>=152 and max(c)-min(c)<=83 for i,c in enumerate(rgb)]
    exterior=bytearray(w*h);todo=deque()
    for i in range(w*h):
        x,y=i%w,i//w
        if light[i] and (x==0 or x==w-1 or y==0 or y==h-1):exterior[i]=1;todo.append(i)
    while todo:
        i=todo.popleft();x,y=i%w,i//w
        for j in (i-1 if x else -1,i+1 if x<w-1 else -1,i-w if y else -1,i+w if y<h-1 else -1):
            if j>=0 and light[j] and not exterior[j]:exterior[j]=1;todo.append(j)
    # Blanco neutro desconectado = hueco (p. ej. entre brazos o empuñadura).
    # En el núcleo del fogonazo se conserva el blanco pintado.
    background=[not protected[i] and min(c)>=(222 if scale>1 else 240) and max(c)-min(c)<=(35 if scale>1 else 20) for i,c in enumerate(rgb)]
    rgba=bytearray(w*h*4)
    for i,c in enumerate(rgb):
        if background[i]:continue
        x,y=i%w,i//w
        neighbors=[yy*w+xx for yy in range(max(0,y-1),min(h,y+2)) for xx in range(max(0,x-1),min(w,x+2))]
        near=any(background[j] or exterior[j] for j in neighbors)
        alpha=1.
        # En las hojas de motosierra la voluta azul/gris llega al límite
        # derecho recortado por la cuadrícula. Aplicar una transición
        # únicamente a ese humo neutral; las manos, dientes y carcasa cálida
        # permanecen sólidas y con sus posiciones intactas.
        humo_borde=smoke_edge and coords[i][1]<705 and x>=w-17*density and max(c)-min(c)<=70 and c[2]>=c[0]-8
        if not protected[i] and (exterior[i] or (near and min(c)>110) or humo_borde):
            # Descontaminar el blanco usando alfa variable. El humo conserva
            # translucidez real en CanvasItem, no una caja blanca opaca.
            alpha=max(0.,min(1.,(255-min(c))/126.))
            if alpha<(.12 if scale>1 else .035):continue
            c=tuple(max(0,min(255,round(255-(255-v)/alpha))) for v in c)
            # Un borde de celda de humo no debe verse como una tira cortada.
            if exterior[i]:alpha*=min(1.,(x+1)/(4.*density),(w-x)/(4.*density))
            if humo_borde:
                f=max(0.,min(1.,(w-x-1)/(13.*density)));alpha*=f*f*(3.-2.*f)
        rgba[i*4:i*4+4]=bytes((*c,round(255*alpha)))
    if scale>1:
        # La miniatura tiene puntos de compresión/difusión dispersos por el
        # papel blanco. Eliminar únicamente grupos diminutos aislados.
        remaining={i for i in range(w*h) if rgba[i*4+3]>=10}
        while remaining:
            start=remaining.pop();region=[start];todo=[start]
            while todo:
                i=todo.pop();x=i%w;y=i//w
                for yy in range(max(0,y-1),min(h,y+2)):
                    for xx in range(max(0,x-1),min(w,x+2)):
                        j=yy*w+xx
                        if j in remaining:remaining.remove(j);todo.append(j);region.append(j)
            if len(region)<=5:
                for i in region:rgba[i*4:i*4+4]=bytes(4)
    visible=[i for i in range(w*h) if rgba[i*4+3]>=10]
    if not visible:raise ValueError(f'Celda vacía {bounds}')
    l=max(0,min(i%w for i in visible)-1);r=min(w,max(i%w for i in visible)+2)
    t=max(0,min(i//w for i in visible)-1);b=min(h,max(i//w for i in visible)+2)
    # Eje en el centro de cada celda y baseline de todas las manos en y=774.
    # Nunca se centra por caja visible: el giro de las manos permanece real.
    ox=160*density-round(w/2 if anchorx is None else (anchorx-x0)*w/(x1-x0))+l;oy=168*density-h+t
    trim=bytes(bytearray().join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b)))
    # Se conserva la lona, aunque la parte más alta del humo deba recortarse.
    if oy<0:
        skip=-oy;trim=trim[skip*(r-l)*4:];t+=skip;oy=0
    return r-l,b-t,ox,oy,trim


def conservar_lona(frame,layout):
    if layout is None:return frame
    w,h,x,y,rgba=frame;X,Y,W,H=layout
    if (x,y,w,h)==layout:return frame
    out=bytearray(W*H*4)
    l=max(x,X);r=min(x+w,X+W);t=max(y,Y);b=min(y+h,Y+H)
    for i in range(t,b):
        a=((i-y)*w+l-x)*4;dst=((i-Y)*W+l-X)*4
        out[dst:dst+(r-l)*4]=rgba[a:a+(r-l)*4]
    return W,H,X,Y,bytes(out)


def read_source_png(path):
    # sips emite BMP BGRA de 32 bits para el PNG aportado. Mantener el
    # original sin recompresión JPEG ni interpolación previa al recorte.
    try:
        from PIL import Image
        im=Image.open(path).convert('RGBA')
        white=Image.new('RGBA',im.size,(255,255,255,255))
        white.alpha_composite(im)
        return *im.size,white.convert('RGB').tobytes()
    except ImportError:
        with tempfile.TemporaryDirectory() as temp:
            bmp=Path(temp)/'source.bmp'
            subprocess.run(['sips','-s','format','bmp',str(path),'--out',str(bmp)],check=True,stdout=subprocess.DEVNULL)
            b=bmp.read_bytes()
            offset=struct.unpack_from('<I',b,10)[0]
            _,w,h,_,bpp,comp=struct.unpack_from('<IiiHHI',b,14)
            if bpp==24 and comp==0:
                return read_rgb(path)
            assert bpp==32 and comp==3 and struct.unpack_from('<4I',b,54)==(0x00ff0000,0x0000ff00,0x000000ff,0xff000000)
            rgb=bytearray()
            for y in range(abs(h)):
                p=offset+(y if h<0 else abs(h)-1-y)*w*4
                for x in range(w):
                    blue,green,red,a=b[p+x*4:p+x*4+4]
                    rgb.extend(round(255+(c-255)*a/255) for c in (red,green,blue))
            return w,abs(h),bytes(rgb)


def build(only=None):
    OUT.mkdir(parents=True,exist_ok=True)
    path=ROOT/'armas_propias.json'
    old=json.loads(path.read_text()).get('sets',{}) if path.exists() else {}
    # Permite ampliar el paquete sin tocar otras armas ya versionadas.
    manifest={'version':1,'origin':'Hojas de arte proporcionadas por Sebastián','sets':dict(old),'sounds':{}}
    captures={}
    for alias,(names,states) in SPEC.items():
        if only is not None and alias not in only:continue
        if alias=='doble' and (SRC/'arma-doble-hd.jpg').exists():
            # La nueva hoja original tiene su propio extractor; no regenerar
            # el antiguo recorte de miniatura al rehacer otras armas.
            from importar_doble_hd import build as build_hd
            build_hd()
            manifest['sets']['doble']=json.loads(path.read_text())['sets']['doble']
            continue
        if alias=='doble':
            img=read_source_png(SRC/'arma-doble.png');assert img[:2]==(640,360)
            top,base,scale=119,244,SCALE*2048/640
        else:
            img=read_rgb(SRC/f'arma-{alias}.jpg');assert img[:2]==(2048,1152)
            top,base,scale=TOP,BASE,SCALE
        # La motosierra se muestra ampliada; conservar dos muestras de la
        # ilustración original por píxel lógico. No reescalar el PNG anterior.
        density=2 if alias in ('sierra','escopeta','fusil') else (3 if alias=='desbrozadora' else 1)
        if alias=='desbrozadora':
            # Hoja más alta: 8 celdas de 256 × 560, baseline siempre en
            # y=856 (excluir la franja gris inferior). Muestreo nativo 90%.
            top,base,scale=296,856,.30
        scale*=density
        frames={};captures[alias]=[]
        for i,name in enumerate(names):
            x0=round(img[0]*i/len(names));x1=round(img[0]*(i+1)/len(names));anchor=(x0+x1)/2
            if alias=='doble':
                edges=(0,76,157,239,320,402,484,568,640)
                x0,x1=edges[i:i+2]
            if alias=='escopeta' and name=='retroceso':x0=752
            layout=(122,0,77,168) if alias=="desbrozadora" else FIJOS.get((alias,name))
            if layout is not None:layout=tuple(v*density for v in layout)
            w,h,x,y,rgba=conservar_lona(cut_view(img,(x0,top,x1,base),PROTECT.get((alias,name)),IGNORE.get((alias,name),()),anchor,alias in ('sierra','desbrozadora'),scale,density=density),layout)
            target=OUT/alias/(name+'.png');target.parent.mkdir(parents=True,exist_ok=True);target.write_bytes(png(w,h,rgba))
            frames[name]={'file':f'armas/{alias}/{name}.png','x':x//density,'y':y//density}
            if density>1:
                assert all(v%density==0 for v in (w,h,x,y))
                frames[name]['density']=density
                # QA lógica a escala común; PNG de juego conserva 2x reales.
                low=bytearray()
                for yy in range(0,h,density):
                    for xx in range(0,w,density):
                        i=(yy*w+xx)*4;low.extend(rgba[i:i+4])
                captures[alias].append((w//density,h//density,x//density,y//density,bytes(low)))
            else:captures[alias].append((w,h,x,y,rgba))
            assert x>=0 and y>=0 and x+w<=320*density and y+h<=168*density,(alias,name,x,y,w,h)
        manifest['sets'][alias]={'frames':frames,'states':states}
        for obsolete in old.get(alias,{}).get('frames',{}).keys()-frames.keys():
            if not isinstance(obsolete,str) or '/' in obsolete or '..' in obsolete:continue
            obsolete_file=OUT/alias/(obsolete+'.png');obsolete_file.unlink(missing_ok=True);obsolete_file.with_suffix('.png.import').unlink(missing_ok=True)
    path.write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    if not captures:
        print('Doble HD · QA /tmp/arcade-doble-hd-qa.png')
        return
    # Hoja de control: offsets exactamente los de la lona de HUD, fondo oscuro.
    cols=5;cw,ch=LONA;rows=sum((len(a)+cols-1)//cols for a in captures.values());W=cols*cw;H=rows*ch
    board=bytearray(bytes((34,32,38,255))*(W*H));row0=0
    for sprites in captures.values():
        for n,(w,h,x,y,rgba) in enumerate(sprites):
            cx=(n%cols)*cw+x;cy=(row0+n//cols)*ch+y
            for yy in range(h):
                for xx in range(w):
                    aidx=(yy*w+xx)*4;a=rgba[aidx+3]/255;bid=((cy+yy)*W+cx+xx)*4
                    board[bid:bid+3]=bytes(round(rgba[aidx+k]*a+board[bid+k]*(1-a)) for k in range(3))
        row0+=(len(sprites)+cols-1)//cols
    qa=Path('/tmp/armas-propias-qa.png' if only is None else '/tmp/arma-'+'-'.join(only)+'-qa.png')
    qa.write_bytes(png(W,H,board))
    print('Armas propias:',len(captures),'· fotogramas:',sum(map(len,captures.values())),'· QA',qa)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__);parser.add_argument('--only',action='append',choices=SPEC)
    build(parser.parse_args().only)
