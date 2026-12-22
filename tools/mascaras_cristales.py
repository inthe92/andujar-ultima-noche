"""Máscaras de cristales pintados en el atlas; no procesa materiales de obra."""
from pathlib import Path
import zlib, struct
ROOT=Path(__file__).resolve().parents[1]/"andujar/materiales"
def png(name,w,h,regions):
    # A media resolución, máscaras lineales sin compresión con pérdida.
    w2,h2=w//2,h//2
    data=bytearray(w2*h2)
    for x0,y0,x1,y1,v in regions:
        for y in range(max(0,y0//2),min(h2,(y1+1)//2)):
            for x in range(max(0,x0//2),min(w2,(x1+1)//2)):
                data[y*w2+x]=max(data[y*w2+x],v)
    def chunk(t,b):
        return struct.pack(">I",len(b))+t+b+struct.pack(">I",zlib.crc32(t+b)&0xffffffff)
    rows=b"".join(b"\0"+data[y*w2:(y+1)*w2] for y in range(h2))
    (ROOT/f"{name}_cristales.png").write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">2I5B",w2,h2,8,0,0,0,0))+chunk(b"IDAT",zlib.compress(rows,9))+chunk(b"IEND",b""))
r=[]
def window(x0,y0,x1,y1,v=220,mid=True):
    # Dos hojas y el parteluz no reciben la misma respuesta.
    m=(x0+x1)//2
    if mid:r.extend([(x0,y0,m-2,y1,v),(m+2,y0,x1,y1,v)])
    else:r.append((x0,y0,x1,y1,v))
# Casa blanca: cristales por encima de la barandilla.
for x0,x1 in [(55,97),(171,214),(285,329)]:
    for y0,y1 in [(51,99),(184,235)]:window(x0,y0,x1,y1,155)
# Tienda de calle: los postigos marrones arriba son madera.
for box in [(424,406,508,485),(535,411,574,499),(582,411,616,499),(643,406,729,485)]:window(*box,214,False)
# Bloque moderno y escaparates.
for x0,x1 in [(827,883),(934,990),(1040,1097)]:
    for y0,y1 in [(53,75),(166,188),(280,303)]:window(x0,y0,x1,y1,200)
for box in [(811,396,888,475),(918,422,956,497),(963,422,1002,497),(1034,396,1114,475)]:window(*box,235)
# Fachada balcones y tienda.
for x0,x1 in [(1209,1257),(1323,1371),(1435,1484)]:
    for y0,y1 in [(44,76),(158,191),(271,303)]:window(x0,y0,x1,y1,175)
for box in [(1187,422,1285,483),(1311,424,1342,482),(1351,424,1381,482),(1405,422,1507,483)]:window(*box,220,False)
# Bloque de oficinas, huecos acristalados.
for y0,y1 in [(577,631),(705,757),(828,871)]:
    for x0,x1 in [(791,815),(823,843),(848,868),(875,896),(908,932),(940,960),(967,990),(996,1018),(1030,1051),(1059,1079),(1085,1105),(1111,1131)]:
        window(x0,y0,x1,y1,230,False)
for box in [(796,897,883,990),(917,923,956,1012),(963,923,1004,1012),(1043,897,1129,990)]:window(*box,220)
# Mirador verde, balcones laterales y café.
for x0,x1 in [(1197,1234),(1455,1494)]:
    for y0,y1 in [(582,633),(719,768)]:window(x0,y0,x1,y1,165)
for x0,x1 in [(1289,1310),(1321,1342),(1350,1372),(1380,1397)]:
    for y0,y1 in [(582,638),(710,766)]:window(x0,y0,x1,y1,180,False)
for box in [(1188,914,1284,991),(1310,914,1342,988),(1351,914,1380,988),(1403,914,1505,991)]:window(*box,220,False)
png("centro",1536,1024,r)
r=[]
for x0 in [41,147,254,728,835,941]:
    window(x0,154,x0+40,201,156)
    # Excluir puertas de madera al nivel del suelo.
    if x0 not in [147,835]:window(x0,258,x0+40,306,156)
png("correos",1024,352,r)
r=[]
for x0,x1 in [(39,55),(61,78),(303,318),(325,341)]:window(x0,246,x1,345,140,False)
# Rosetón: una respuesta débil, solo los paños centrales.
window(173,200,211,235,105,False)
png("capilla",384,480,r)
