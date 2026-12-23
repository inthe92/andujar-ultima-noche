#!/usr/bin/env python3
"""Extrae el Caballo Infernal de las hojas propias de Sebastián.

Uso: python3 tools/importar_caballo_infernal.py
Conserva las ocho direcciones, pezuñas, crin, cola y eje del cuadrúpedo.
"""
from pathlib import Path
from statistics import median
import json
from importar_romera_infernal import cut, png, read_rgb

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes';OUT=ROOT/'caballo'
# Solapes de figuras grandes en estas celdas concretas. Retira solo las
# islas desconectadas de la silueta, no la crin/cola/fogonazo conectado.
ISLAS={'ATAQUE_FOGONAZO_A':1,'ATAQUE_RETROCESO_A':10,
       'ATAQUE_PREPARA_B':10,'ATAQUE_FOGONAZO_B':8,'ATAQUE_RETROCESO_B':8,
       'MUERTE1':15,'MUERTE2':8}


def limpiar_islas(name,img):
    w,h,ox,oy,pixels=img
    if name not in ISLAS:return img
    rgba=bytearray(pixels)
    left={i for i in range(w*h) if rgba[i*4+3]>=102};components=[]
    while left:
        start=left.pop();region=[start];todo=[start]
        while todo:
            k=todo.pop();x=k%w;y=k//w
            for yy in range(max(0,y-1),min(h,y+2)):
                for xx in range(max(0,x-1),min(w,x+2)):
                    j=yy*w+xx
                    if j in left:left.remove(j);todo.append(j);region.append(j)
        components.append(region)
    components.sort(key=len,reverse=True)
    for comp in components[1:]:
        if len(comp)<round(ISLAS[name]*(1/.73)**2):continue
        for i in comp:rgba[i*4:i*4+4]=b'\x00'*4
    visible=[i for i in range(w*h) if rgba[i*4+3]>=102]
    l=max(0,min(i%w for i in visible)-1);r=min(w,max(i%w for i in visible)+2)
    t=max(0,min(i//w for i in visible)-1);b=min(h,max(i//w for i in visible)+2)
    return r-l,b-t,ox-l,oy-t,bytes(bytearray().join(rgba[(y*w+l)*4:(y*w+r)*4] for y in range(t,b)))


def build():
    march=read_rgb(SRC/'caballo-marcha.jpg');action=read_rgb(SRC/'caballo-acciones.jpg')
    assert march[:2]==(1152,1536) and action[:2]==(1536,2048)
    # Cuadrúpedo de perfil ~155px; poses de reposo de la hoja grande ~345px.
    # El caballo se eleva físicamente sobre las patas traseras en el ataque.
    march_scale=1.;action_scale=.465753;death_scale=.465753
    OUT.mkdir(parents=True,exist_ok=True)
    files={};frames={};walk=[];heights=[];images={}
    previous=ROOT/'caballo.json'
    old_files=json.loads(previous.read_text()).get('files',{}) if previous.exists() else {}
    def save(name,img,bounds,scale,anchor=None,ignore=(),protect=()):
        w,h,ox,oy,rgba=limpiar_islas(name,cut(img,bounds,scale,anchor,ignore,protect))
        (OUT/(name+'.png')).write_bytes(png(w,h,rgba))
        files[name]={'file':f'caballo/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,rgba)
        return {'name':name,'flip':False}
    for col in range(4):
        key=f'MARCHA{col+1}';walk.append(key);frames[key]={}
        for row in range(8):
            name=f'{key}_{row+1}';x0=192+col*192
            frames[key][str(row+1)]=save(name,march,(x0,row*192,x0+192,(row+1)*192),march_scale,x0+96)
            heights.append(files[name]['oy'])
    primary=[((27,0,357,513),181,((326,340,357,513),)),
             ((313,0,615,513),474,((313,0,355,345),(598,361,615,513))),
             ((590,0,983,513),748,((590,0,612,375),(872,331,983,513))),
             ((870,0,1218,513),1045,((870,0,984,270),(1200,275,1218,450))),
             ((1199,0,1536,513),1357,((1199,450,1215,513),))]
    alternate=[((20,519,317,1016),173,((301,860,317,1016),)),
               ((297,519,635,1016),451,((297,519,317,866),(602,922,635,1016))),
               ((593,519,916,1016),747,((593,519,628,871),(895,910,916,1016))),
               ((886,519,1191,1016),1041,((886,519,914,851),)),
               ((1189,519,1536,1016),1361,())]
    attack=[];attack_alt=[];first_names=[];second_names=[]
    for i,stage in enumerate(('SUBE','PREPARA','FOGONAZO','RETROCESO','RECOBRA')):
        f,s=f'ATAQUE_{stage}_A',f'ATAQUE_{stage}_B'
        fb,fx,fmask=primary[i];sb,sx,smask=alternate[i]
        fdata=save(f,action,fb,action_scale,fx,fmask,((843,181,30,14),) if i==2 else ())
        sdata=save(s,action,sb,action_scale,sx,smask)
        key='ATAQUE_'+stage;altkey=key+'_ALTERNO';attack.append(key);attack_alt.append(altkey);first_names.append(f);second_names.append(s)
        # Ambas filas son tres cuartos. Se muestran como tales por delante;
        # al otro lado se refleja el mismo dibujo. No existe ataque trasero.
        # Fogonazo real en todas las vistas delanteras durante release.
        chosen=fdata if i==2 else sdata
        frames[key]={str(j):fdata if j in (1,2) else (chosen if j==3 else ({'name':chosen['name'] if j==7 else f,'flip':True} if j in (7,8) else frames['MARCHA1'][str(j)])) for j in range(1,9)}
        frames[altkey]={str(j):sdata if j in (1,2,3) else ({'name':s,'flip':True} if j in (7,8) else frames['MARCHA1'][str(j)]) for j in range(1,9)}
    pain=[]
    for i,(rect,cx) in enumerate([((138,1050,457,1526),290),((457,1050,761,1526),607),((769,1050,1064,1526),914)]):
        name=f'DANO{i+1}';pain.append(name)
        pic=save(name,action,rect,action_scale,cx)
        # Tercer golpe original mirando a izquierda; se refleja para el lado contrario.
        frames[name]={str(j):{'name':name,'flip':(i==2) if j in (1,2,3) else (i!=2)} if j in (1,2,3,7,8) else frames['MARCHA1'][str(j)] for j in range(1,9)}
    idle=save('REPOSO',action,(1066,1050,1416,1526),action_scale,1257)
    frames['REPOSO']={str(j):idle if j in (1,2,3) else ({'name':'REPOSO','flip':True} if j in (7,8) else frames['MARCHA1'][str(j)]) for j in range(1,9)}
    # En la quinta celda de la hoja aparece una persona y NO un caballo.
    # Se excluye por completo, terminando la animación con el caballo caído
    # y humeante del cuarto dibujo y después las cenizas del sexto.
    death=[]
    muertos=[((20,1548,305,1987),166,((270,1900,305,1987),)),
             ((251,1548,538,1987),403,((251,1548,305,1878),)),
             ((508,1548,801,1987),665,((508,1548,539,1818),(785,1858,801,1987))),
             ((778,1548,1041,1987),913,((778,1548,793,1846),(1035,1548,1041,1942))),
             ((1272,1548,1525,1987),1398,())]
    for i,(rect,cx,mask) in enumerate(muertos):
        name=f'MUERTE{i+1}';death.append(name);frames[name]={'0':save(name,action,rect,death_scale,cx,mask)}
    ref=round(median(heights))
    manifest={'files':files,'frames':frames,'states':{'walk':walk,'idle':['REPOSO'],'attack':attack,'attack_alt':attack_alt,'pain':pain,'death':death},'ref':ref}
    previous.write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    for key in old_files.keys()-files.keys():
        old=OUT/(key+'.png');old.unlink(missing_ok=True);old.with_suffix('.png.import').unlink(missing_ok=True)
    march_rows=[[f'MARCHA{col+1}_{row+1}' for col in range(4)] for row in range(8)]
    action_rows=[first_names,second_names,pain+['REPOSO'],death]
    def render(rows,path):
        tw,th=280,245;W=tw*max(map(len,rows));H=th*len(rows)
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
        Path(path).write_bytes(png(W,H,board))
    render(march_rows+action_rows,'/tmp/caballo-infernal-qa.png');render(action_rows,'/tmp/caballo-infernal-acciones-qa.png')
    print('Caballo Infernal:',len(files),'sprites, ref=',ref,'px; QA /tmp/caballo-infernal-qa.png')

if __name__=='__main__':build()
