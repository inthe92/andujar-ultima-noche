#!/usr/bin/env python3
"""Extrae el Cofrade Infernal de las dos hojas propias de Sebastián.

Uso: python3 tools/importar_cofrade_infernal.py
Comparte el recorte/alfa/anclaje con el extractor de Romera Infernal.
"""
from pathlib import Path
from statistics import median
import json
from importar_romera_infernal import cut, png, read_rgb

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'
OUT=ROOT/'cofrade'


def build():
    march=read_rgb(SRC/'cofrade-marcha.jpg')
    action=read_rgb(SRC/'cofrade-acciones.jpg')
    assert march[:2]==action[:2]==(1536,2048)
    # Capirote/pies de marcha (~245 px) y ataques (~440 px), misma escala final.
    march_scale=.864;action_scale=.477;death_scale=.576
    OUT.mkdir(parents=True,exist_ok=True)
    files={};frames={};walk=[];heights=[];images={}
    previous=ROOT/'cofrade.json'
    old_files=json.loads(previous.read_text()).get('files',{}) if previous.exists() else {}
    def save(name,img,bounds,scale,anchor=None,ignore=(),protect=()):
        w,h,ox,oy,rgba=cut(img,bounds,scale,anchor,ignore,protect)
        (OUT/(name+'.png')).write_bytes(png(w,h,rgba))
        files[name]={'file':f'cofrade/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
        images[name]=(w,h,ox,oy,rgba)
        return {'name':name,'flip':False}
    for col in range(4):
        key=f'MARCHA{col+1}'
        walk.append(key);frames[key]={}
        for row in range(8):
            name=f'{key}_{row+1}';x0=256+col*256
            frames[key][str(row+1)]=save(name,march,(x0,row*256,x0+256,(row+1)*256),march_scale,x0+128)
            heights.append(files[name]['oy'])
    # Regiones medidas para no cortar capa, vara o fogonazo en el atlas sin rejilla.
    front=[((24,0,357,506),178,((318,291,357,506),)),
           ((310,0,632,506),468,((310,0,350,291),(565,0,632,267),(621,370,632,506))),
           ((567,0,936,506),754,((567,270,623,506),(910,300,936,506))),
           ((905,0,1192,506),1040,((905,0,937,288),)),
           ((1200,0,1536,506),1348,())]
    side=[((25,518,344,1016),158,((303,770,344,1016),)),
          ((304,518,623,1016),446,((304,518,339,780),(602,865,623,1016))),
          ((598,518,963,1016),739,((598,518,622,867),(910,780,963,1016))),
          ((900,518,1193,1016),1041,((900,518,963,779),)),
          ((1210,518,1536,1016),1346,())]
    attack=[];frontal_names=[];side_names=[]
    for i,stage in enumerate(('SUBE','APUNTA','FOGONAZO','RETROCESO','RECOBRA')):
        f,s=f'ATAQUE_{stage}_F',f'ATAQUE_{stage}_L'
        fb,fx,fmask=front[i];sb,sx,smask=side[i]
        fdata=save(f,action,fb,action_scale,fx,fmask,((651,188,23,15),) if i==2 else ())
        sdata=save(s,action,sb,action_scale,sx,smask,((868,691,20,14),) if i==2 else ())
        key='ATAQUE_'+stage;attack.append(key);frontal_names.append(f);side_names.append(s)
        frames[key]={str(j):fdata if j==1 else (sdata if j in (2,3) else ({'name':s,'flip':True} if j in (7,8) else frames['MARCHA1'][str(j)])) for j in range(1,9)}
    pain=[]
    for i,(rect,cx) in enumerate([((141,1050,461,1523),284),((462,1050,758,1523),609),((779,1050,1064,1523),911)]):
        name=f'DANO{i+1}';pain.append(name)
        pic=save(name,action,rect,action_scale,cx)
        frames[name]={str(j):pic if j in (1,2,8) else frames['MARCHA1'][str(j)] for j in range(1,9)}
    idle=save('REPOSO',action,(1066,1050,1412,1523),action_scale,1255)
    frames['REPOSO']={str(j):idle if j==1 else frames['MARCHA1'][str(j)] for j in range(1,9)}
    death=[]
    muertos=[((2,1552,303,1985),169,((274,1880,303,1985),)),
             ((268,1552,537,1985),407,((268,1552,299,1882),(518,1552,537,1985))),
             ((513,1552,804,1985),669,((513,1552,537,1900),(770,1552,804,1882))),
             ((761,1552,1037,1985),902,((761,1887,804,1985),)),
             ((1033,1552,1274,1985),1152,()),((1272,1552,1523,1985),1398,())]
    for i,(rect,cx,mask) in enumerate(muertos):
        name=f'MUERTE{i+1}';death.append(name)
        frames[name]={'0':save(name,action,rect,death_scale,cx,mask)}
    ref=round(median(heights))
    manifest={'files':files,'frames':frames,'states':{'walk':walk,'idle':['REPOSO'],'attack':attack,'pain':pain,'death':death},'ref':ref}
    previous.write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
    for key in old_files.keys()-files.keys():
        old=OUT/(key+'.png');old.unlink(missing_ok=True);old.with_suffix('.png.import').unlink(missing_ok=True)
    march_rows=[[f'MARCHA{col+1}_{row+1}' for col in range(4)] for row in range(8)]
    action_rows=[frontal_names,side_names,pain+['REPOSO'],death]
    def render(rows,path):
        tw,th=335,274;W=tw*max(map(len,rows));H=th*len(rows)
        board=bytearray(bytes((34,32,38,255))*(W*H))
        for y,row in enumerate(rows):
            for x,name in enumerate(row):
                w,h,ox,oy,rgba=images[name];cx=x*tw+tw//2-ox;cy=y*th+th-8-oy
                for sy in range(h):
                    for sx in range(w):
                        dx,dy=cx+sx,cy+sy
                        if not (0<=dx<W and 0<=dy<H):continue
                        k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=rgba[k+3]/255
                        if a>=.4:
                            board[i:i+3]=bytes(round(rgba[k+c]*a+board[i+c]*(1-a)) for c in range(3))
        Path(path).write_bytes(png(W,H,board))
    render(march_rows+action_rows,'/tmp/cofrade-infernal-qa.png')
    render(action_rows,'/tmp/cofrade-infernal-acciones-qa.png')
    print('Cofrade Infernal:',len(files),'sprites, ref=',ref,'px; QA /tmp/cofrade-infernal-qa.png')

if __name__=='__main__':build()
