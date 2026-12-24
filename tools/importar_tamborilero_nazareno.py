#!/usr/bin/env python3
"""Extrae dos hojas propias de 8 direcciones sin crear poses nuevas.
Coordenadas leídas en una previsualización 787x1050 de los JPEG originales locales 1728x2304.
"""
from pathlib import Path
from statistics import median
import json
from importar_romera_infernal import png,read_rgb
from importar_cofrade_maza import cut_pesado

ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'

# Cada fila: caja de recorte, eje del cuerpo, plano de apoyo, escala sobre JPEG.
# Los límites excluyen rótulos y piezas de las celdas vecinas.
T_VISTAS=[
 ((6,53,128,203),66,199,.66),((128,53,233,203),172,200,.66),
 ((234,53,310,203),258,199,.66),((311,53,400,203),354,200,.66),
 ((400,53,503,203),444,199,.66),((503,53,593,203),543,200,.66),
 ((593,53,666,203),635,199,.66),((666,53,785,203),723,200,.66),
]
T_ACCIONES=[
 ((28,271,198,464),103,458,.55),((210,278,481,464),297,458,.55),
 ((486,275,762,464),578,458,.55),((49,480,306,660),118,650,.55),
 ((321,478,559,665),398,649,.55),((580,468,770,663),674,650,.55),
]
T_MUERTE=[
 ((16,710,207,886),108,877,.55),((213,711,392,888),304,875,.55),
 ((401,704,587,891),488,877,.55),((598,718,765,888),683,877,.55),
 ((24,889,188,1040),106,1024,.55),((207,886,392,1040),299,1028,.55),
 ((398,886,585,1040),489,1026,.55),((591,886,777,1040),687,1024,.55),
]
N_VISTAS=[
 ((8,48,119,266),69,260,.47),((119,48,216,266),166,260,.47),
 ((216,48,297,266),253,260,.47),((297,48,395,266),338,260,.47),
 ((395,48,495,266),442,260,.47),((495,48,593,266),539,260,.47),
 ((593,48,670,266),634,260,.47),((670,48,785,266),730,260,.47),
]
N_ACCIONES=[
 ((7,338,177,550),73,541,.47),((137,341,317,550),211,541,.47),
 ((263,338,424,550),343,541,.47),((409,338,523,550),464,541,.47),
 ((524,339,669,550),584,541,.47),((670,336,783,550),729,541,.47),
]
N_MUERTE=[
 ((14,610,175,805),88,802,.47),((174,608,313,805),246,801,.47),
 ((327,609,465,805),400,801,.47),((475,610,625,805),550,801,.47),
 ((638,611,771,805),707,801,.47),((135,862,295,1011),215,1006,.47),
 ((303,861,468,1011),385,1006,.47),((475,862,641,1011),555,1006,.47),
]

def coords(rect):
 return tuple(round(v*(1728/787 if i%2==0 else 2304/1050)) for i,v in enumerate(rect))

# Sólo se enmascaran fragmentos comprobados de las figuras adyacentes.
MASCARAS={
 'tamborilero_animas':{'VISTA2':[(128,108,143,196)],'VISTA3':[(301,80,310,149)],'VISTA4':[(391,80,400,137)],'VISTA7':[(593,78,610,119)]},
 'nazareno_fuego':{'VISTA2':[(119,176,129,244)],'VISTA3':[(290,75,297,100),(292,170,297,240)],'VISTA4':[(389,172,395,247)],'VISTA5':[(487,171,495,246)],
 'ATAQUE1':[(130,417,177,550)],'ATAQUE2':[(137,341,181,419),(259,467,317,550)],
 'ATAQUE3':[(263,338,330,466),(410,455,424,550)],'ATAQUE4':[(409,338,430,455)]},
}
# Conservar centros luminosos de las ondas, sin convertir blanco real del
# fogonazo en huecos. No se toca el exterior ni se inventa pigmento.
NUCLEOS={'tamborilero_animas':{'ATAQUE2':[(365,363,7,9),(370,397,7,9)]},'nazareno_fuego':{'ATAQUE2':[(282,430,10,5)]}}

def build(alias,source,vistas,acciones,muerte,config):
 img=read_rgb(SRC/source)
 assert img[:2]==(1728,2304)
 out=ROOT/alias;out.mkdir(parents=True,exist_ok=True)
 files={};frames={};images={}
 def save(name,rec):
  rect,cx,ground,scale=rec
  ignore=[coords(x) for x in MASCARAS.get(alias,{}).get(name,[])]
  protect=[coords(x) for x in NUCLEOS.get(alias,{}).get(name,[])]
  w,h,ox,oy,pixels=cut_pesado(img,coords(rect),scale,round(cx*1728/787),round(ground*2304/1050),ignore,protect)
  (out/(name+'.png')).write_bytes(png(w,h,pixels))
  files[name]={'file':f'{alias}/{name}.png','w':w,'h':h,'ox':ox,'oy':oy}
  images[name]=(w,h,ox,oy,pixels)
  return {'name':name,'flip':False}
 poses=[save(f'VISTA{i+1}',rec) for i,rec in enumerate(vistas)]
 frames['DIRECCION']={str(i+1):p for i,p in enumerate(poses)}
 aa=[]
 for i,rec in enumerate(acciones):
  name=f'ATAQUE{i+1}';pic=save(name,rec);aa.append(name)
  # Sólo se usa la pose frontal/3-4 original en las vistas correspondientes.
  # En perfiles o espalda se reutilizan las vistas reales, no se sintetiza.
  dirs=frames['DIRECCION'].copy()
  for ang in config['angles'][i]:dirs[str(ang)]=pic
  frames[name]=dirs
 dd=[]
 for i,rec in enumerate(muerte):
  name=f'MUERTE{i+1}';frames[name]={'0':save(name,rec)};dd.append(name)
 states={'walk':['DIRECCION'],'idle':['DIRECCION'],'attack':[aa[i] for i in config['attack']],
         'attack_alt':[aa[i] for i in config['alt']], 'death':dd}
 if 'sweep' in config:states['attack_sweep']=[aa[i] for i in config['sweep']]
 ref=round(median([files[x['name']]['oy'] for x in poses]))
 manifest={'files':files,'frames':frames,'states':states,'ref':ref}
 (ROOT/(alias+'.json')).write_text(json.dumps(manifest,separators=(',',':'),ensure_ascii=False))
 # Comparativa de siluetas y poses sobre fondo oscuro, con suelo común.
 rows=[[x['name'] for x in poses],aa[:3],aa[3:],dd[:4],dd[4:]]
 tw,th=480,300;W=tw*max(map(len,rows));H=th*len(rows)
 board=bytearray(bytes((34,32,38,255))*(W*H))
 for y,row in enumerate(rows):
  for x,name in enumerate(row):
   w,h,ox,oy,pixels=images[name];cx=x*tw+tw//2-ox;cy=y*th+th-8-oy
   # línea común visual para revisar anclas
   for sx in range(x*tw,(x+1)*tw):
    z=((y*th+th-8)*W+sx)*4;board[z:z+4]=bytes((70,70,80,255))
   for sy in range(h):
    for sx in range(w):
     dx,dy=cx+sx,cy+sy
     if not (0<=dx<W and 0<=dy<H):continue
     k=(sy*w+sx)*4;i=(dy*W+dx)*4;a=pixels[k+3]/255
     if a>=.4:board[i:i+3]=bytes(round(pixels[k+c]*a+board[i+c]*(1-a)) for c in range(3))
 qa=Path('/tmp/'+alias+'-qa.png');qa.write_bytes(png(W,H,board))
 print(alias,len(files),'PNG originales, ref=',ref,'px; RGBA',sum(item['w']*item['h']*4 for item in files.values()),'bytes; QA',qa)

if __name__=='__main__':
 build('tamborilero_animas','tamborilero-animas.jpg',T_VISTAS,T_ACCIONES,T_MUERTE,{'angles':[(1,2,8),(1,2),(1,2),(1,2,3),(1,2,8),(1,2,8)],'attack':[0,0,1,2,5],'alt':[0,0,3,3,5],'sweep':[0,0,4,4,5]})
 build('nazareno_fuego','nazareno-fuego.jpg',N_VISTAS,N_ACCIONES,N_MUERTE,{'angles':[(1,2,8),(1,2),(1,2,8),(1,2,8),(1,2,8),(1,2,8)],'attack':[0,0,1,1,5],'alt':[0,0,3,4,5],'sweep':[0,0,2,2,5]})
