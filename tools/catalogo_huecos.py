"""Catálogo de huecos visibles de los cinco atlas del Centro.
   PNG de identificadores (uno por hueco); tabla RGB de límites exactos en píxeles.
   Las máscaras respetan carpinterías, rejas y zonas opacas. Los monumentos
   leen el dibujo con Pillow."""
from pathlib import Path
import zlib,struct,json,math
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/"andujar/materiales"
TYPES={1:"comercio",2:"cafeteria",3:"vivienda",4:"oficina",5:"hueco_historico",6:"postigo_cerrado",7:"vidriera"}
def write_png(path,w,h,data,channels=1):
    def chunk(t,b):return struct.pack(">I",len(b))+t+b+struct.pack(">I",zlib.crc32(t+b)&0xffffffff)
    rows=b"".join(b"\0"+data[y*w*channels:(y+1)*w*channels] for y in range(h))
    path.write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">2I5B",w,h,8,0 if channels==1 else 2,0,0,0))+chunk(b"IDAT",zlib.compress(rows,9))+chunk(b"IEND",b""))
# Ventanas acristaladas de las láminas de monumentos, en píxeles de su atlas.
CORREOS=[(x,y,x+56,y+71) for x in (50,317,913,1179) for y in (191,321)]
CAPILLA=[(x,484,x+34,700) for x in (78,122,612,656)]
class Atlas:
    def __init__(self,name,w,h):
        self.name,self.w,self.h=name,w,h
        self.mask=bytearray(w*h);self.items=[]
    def add(self,rect,kind,panes=None,strength=220,arch=False):
        x0,y0,x1,y1=map(int,rect);i=len(self.items)+1
        assert i<256 and 0<=x0<x1<=self.w and 0<=y0<y1<=self.h
        self.items.append(dict(id=i,tipo=TYPES[kind],clase=kind,rect=[x0,y0,x1,y1],intensidad=strength))
        for a,b,c,d in panes or [rect]:
            for y in range(b,d):
                for x in range(a,c):
                    if arch:
                        # Arco semicircular: excluye las dovelas del contorno.
                        rad=(x1-x0)*.5
                        if y<y0+rad and ((x-(x0+x1)*.5)/rad)**2+((y-(y0+rad))/rad)**2>1.:continue
                    self.mask[y*self.w+x]=i
    def window(self,x0,y0,x1,y1,kind=3,strength=215,bars=True,rail=False):
        m=(x0+x1)//2; mid=(y0+y1)//2
        panes=[(x0,y0,x1,y1)]
        if bars:
            panes=[(x0,y0,m-2,mid-1),(m+2,y0,x1,mid-1),(x0,mid+1,m-2,y1),(m+2,mid+1,x1,y1)]
        self.add((x0,y0,x1,y1),kind,panes,strength)
    def shop(self,rect,kind,panes):
        self.add(rect,kind,panes,245)
    def finish(self):
        write_png(OUT/f"{self.name}_huecos.png",self.w,self.h,self.mask)
        data=bytearray(256*4*3)
        for it in self.items:
            i=it["id"];x0,y0,x1,y1=it["rect"]
            values=[(x0>>8,x0&255,x1>>8),(x1&255,y0>>8,y0&255),(y1>>8,y1&255,it["clase"]),(it["intensidad"],0,0)]
            for j,row in enumerate(values):data[(j*256+i)*3:(j*256+i+1)*3]=bytes(row)
        write_png(OUT/f"{self.name}_huecos_datos.png",256,4,data,3)
        return {"atlas":self.name,"tam":[self.w,self.h],"huecos":self.items}
a=Atlas("centro",1536,1024)
# Panel 0: balconeras con cortinas, y dos ventanas con rejas.
for x0,x1 in [(55,97),(171,214),(285,329)]:
    for y0,y1 in [(51,131),(184,266)]:a.window(x0,y0,x1,y1,strength=185)
for x0,x1 in [(46,96),(291,341)]:
    a.add((x0,359,x1,450),3,[(x,361,min(x+8,x1),450) for x in range(x0,x1,11)],170)
# Panel 1: postigos de madera intactos y escaparates.
for x0,x1 in [(447,480),(559,593),(672,706)]:
    for y0,y1 in [(34,71),(148,184),(263,298)]:a.window(x0,y0,x1,y1,6,180,False)
a.shop((404,400,748,508),1,[(424,408,508,485),(535,411,574,499),(582,411,616,499),(643,408,729,485)])
# Panel 2: ventanas residenciales y local acristalado de oficina.
for x0,x1 in [(827,883),(934,990),(1040,1097)]:
    for y0,y1 in [(53,105),(166,219),(280,333)]:a.window(x0,y0,x1,y1,3,200)
a.shop((806,392,1121,507),4,[(811,398,848,475),(852,398,888,475),(918,422,956,497),(963,422,1002,497),(1034,398,1073,475),(1077,398,1114,475)])
# Panel 3: balcones y café azul.
for x0,x1 in [(1209,1257),(1323,1371),(1435,1484)]:
    for y0,y1 in [(44,111),(158,226),(271,340)]:a.window(x0,y0,x1,y1,3,196)
a.shop((1166,417,1522,510),2,[(1187,422,1285,483),(1311,424,1342,482),(1351,424,1381,482),(1405,422,1507,483)])
# Panel 4: colegio con contraventanas y soportales arqueados, sin atravesar madera.
for x0,x1 in [(56,96),(172,211),(286,324)]:
    for y0,y1 in [(581,661),(715,783)]:a.window(x0,y0,x1,y1,6,175,False)
for x0,x1 in [(34,118),(148,232),(263,349)]:
    a.add((x0,870,x1,1016),5,[(x,875,min(x+9,x1),1016) for x in range(x0,x1,12)],180,True)
# Panel 5: convento, rejas y rosetón; no modifica el portón.
for x0,x1 in [(419,467),(683,733)]:
    for y0,y1 in [(603,678),(842,918)]:
        a.add((x0,y0,x1,y1),5,[(x,y0,min(x+7,x1),y1) for x in range(x0,x1,10)],178)
a.add((554,589,598,632),7,[(558,595,593,627)],132)
# Panel 6: oficina, cada tramo de cuatro cristales comparte estancia.
for y0,y1 in [(577,631),(705,757),(828,871)]:
    for group in [[(791,815),(823,843),(848,868),(875,896)],[(908,932),(940,960),(967,990),(996,1018)],[(1030,1051),(1059,1079),(1085,1105),(1111,1131)]]:
        a.add((group[0][0],y0,group[-1][1],y1),4,[(x,y0,z,y1) for x,z in group],224)
a.shop((786,895,1140,1019),4,[(796,901,883,990),(917,923,956,1012),(963,923,1004,1012),(1043,901,1129,990)])
# Panel 7: balcones laterales, mirador de dos plantas, café rojo.
for x0,x1 in [(1197,1234),(1455,1494)]:
    for y0,y1 in [(582,667),(719,801)]:a.window(x0,y0,x1,y1,3,192)
for y0,y1 in [(581,638),(710,766)]:
    a.add((1289,y0,1397,y1),3,[(x,y0,z,y1) for x,z in [(1289,1310),(1321,1342),(1350,1372),(1380,1397)]],200)
a.shop((1166,909,1522,1021),2,[(1188,914,1284,991),(1310,914,1342,988),(1351,914,1380,988),(1403,914,1505,991)])
catalog=[a.finish()]
# Monumentos: el hueco es el vidrio pintado, no la reja ni la carpintería que lo
# cruza, así que la máscara se lee del propio dibujo (ni lo negro ni lo claro).
def vidrios(a,rect,kind,strength,desde,tope):
    x0,y0,x1,y1=rect
    a.add(rect,kind,[(x0,y0,x0,y0)],strength);i=len(a.items)
    for y in range(y0,y1):
        for x in range(x0,x1):
            r,g,b,alfa=a.dibujo.getpixel((x,y))
            if alfa>127 and desde<=max(r,g,b)<tope and b>=r-10:a.mask[y*a.w+x]=i
def monumento(name):
    from PIL import Image
    dibujo=Image.open(ROOT/f"andujar/atlas/{name}.png").convert("RGBA")
    a=Atlas(name,*dibujo.size);a.dibujo=dibujo
    return a
a=monumento("correos")
for rect in CORREOS:vidrios(a,rect,4,185,54,96)
catalog.append(a.finish())
# Las galerías del palacio traen sus puertas pintadas: sólo se ahueca lo acristalado.
a=monumento("palacio")
vidrios(a,(610,218,680,314),5,205,40,96)
catalog.append(a.finish())
a=monumento("capilla")
for rect in CAPILLA:vidrios(a,rect,7,148,38,104)
vidrios(a,(334,384,434,486),7,135,38,96)
catalog.append(a.finish())
a=monumento("san_miguel")
for rect in [(126,550,168,622),(132,848,154,902)]:a.add(rect,5,strength=175,arch=True)
catalog.append(a.finish())
(ROOT/"docs/memoria/catalogo-huecos-centro.json").write_text(json.dumps(catalog,ensure_ascii=False,indent=2)+"\n")
from collections import Counter
for c in catalog:print(c["atlas"],len(c["huecos"]),dict(Counter(i["tipo"] for i in c["huecos"])))
