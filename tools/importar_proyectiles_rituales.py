#!/usr/bin/env python3
"""Atlas de cuatro efectos ficticios, extraído de la lámina original de Sebastián."""
from pathlib import Path
from importar_romera_infernal import png,read_rgb
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
C=144
YRANGES=((0,403),(403,777),(777,1129),(1129,1512))
# La tercera hoja lleva rótulos: se excluyen antes del matte.
YRANGES_3=((90,400),(454,777),(830,1129),(1205,1512))
# Centro de la cabeza de cada efecto en vuelo: las estelas quedan a izquierda.
HEADS=[[(237,226),(575,225),(876,227),(1231,230)],
       [(232,591),(561,589),(881,593),(1237,607)],
       [(201,945),(567,945),(877,946),(1231,948)],
       [(205,1300),(570,1303),(868,1303),(1235,1303)],
       [(226,223),(557,225),(886,225),(1226,225)],
       [(193,583),(571,583),(894,585),(1257,585)],
       [(213,952),(587,953),(911,950),(1243,948)],
       [(195,1306),(555,1310),(900,1310),(1248,1310)],
       [(175,230),(579,228),(921,233),(1270,228)],
       [(167,602),(502,606),(837,605),(1173,601)],
       [(174,982),(538,982),(880,983),(1218,978)],
       [(247,1330),(607,1327),(946,1325),(1287,1329)]]
# Corazones pintados claros: proteger sólo su interior, no el halo/papel.
CORE=[[(237,227,41,33),(575,226,43,35),(875,225,18,19),(1233,230,18,20),(1520,227,38,38),(1858,226,41,38),None,None],
      [(231,599,17,14),(560,592,16,14),(881,593,16,14),(1237,608,15,15),None,(1851,589,38,32),None,None],
      [None]*8,
      [(205,1300,24,24),(573,1304,22,18),(875,1302,17,17),(1236,1302,19,20),(1519,1302,38,35),(1850,1302,39,35),None,None],
      [(226,224,12,12),(557,226,12,12),(886,226,12,12),(1226,226,12,12),(1553,225,12,12),(1858,226,26,26),None,None],
      [None,None,None,None,(1553,584,13,13),None,None,None],
      [None,None,None,None,None,(1855,947,42,38),None,None],
      [(164,1305,26,25),(465,1310,16,15),(813,1310,16,15),None,(1518,1310,28,24),(1853,1310,24,23),None,None],
      [None,None,None,None,None,(1855,231,25,24),None,None],
      [(142,632,21,21),None,None,None,None,(1849,617,23,22),None,None],
      [(174,981,15,15),(537,981,15,15),(881,982,15,15),None,(1558,982,19,19),(1852,982,25,25),None,None],
      [None,None,None,None,(1553,1339,17,17),(1858,1338,26,26),None,None]]
def sample(src,w,x,y):
    i=(y*w+x)*3;return src[i:i+3]
def pixel(c,protect):
    lo,hi=min(c),max(c);sat=hi-lo
    # Papel del JPEG; las zonas de brillo pintado permanecen opacas. El
    # resto se compone con alfa variable y se descontamina del fondo blanco.
    if protect:
        return (*c,255)
    if lo>=245 and sat<=15:return (0,0,0,0)
    a=max(0.,min(1.,max((252-lo)/145.,(sat-10)/95.)))
    if a<.043:return (0,0,0,0)
    # Conservar partes cálidas y colores propios de las nubes luminosas.
    a=max(a,min(1.,(sat-4)/70.))
    rgb=[max(0,min(255,round((q-255*(1-a))/a))) for q in c]
    return (*rgb,round(a*255))
def main():
    images=[read_rgb(ROOT/'fuentes'/n) for n in ('proyectiles-rituales.jpg','proyectiles-rituales-2.jpg','proyectiles-rituales-3.jpg')]
    assert all(im[:2]==(2688,1512) for im in images)
    aw,ah=8*C,12*C;atlas=bytearray(aw*ah*4)
    for row,(y0,y1) in enumerate(YRANGES*2+YRANGES_3):
        W,H,raw=images[row//4]
        for col in range(8):
            x0,x1=col*336,(col+1)*336
            if col<4:
                cx,cy=HEADS[row][col];ax,ay=(72 if row==9 else 101),72;scale=.385
            else:
                cx=(x0+x1)/2;cy=(y0+y1)/2;ax,ay=72,72;scale=.378
            # Incensario de cadena casi cuadrado: centro en el recipiente
            # y su cadena, sin desplazar a la derecha ni recortar el asa.
            core=CORE[row][col]
            for y in range(2,C-2):
                for x in range(2,C-2):
                    # Muestreo de la hoja real, sin ampliación. Promedio de
                    # cuatro puntos con alfa premultiplicado (reducción).
                    pts=[]
                    for dy in (-.22,.22):
                        for dx in (-.22,.22):
                            sx=round(cx+(x-ax+dx)/scale);sy=round(cy+(y-ay+dy)/scale)
                            if not (x0<=sx<x1 and y0<=sy<y1):continue
                            c=sample(raw,W,sx,sy)
                            protected=core is not None and ((sx-core[0])/core[2])**2+((sy-core[1])/core[3])**2<1.
                            p=pixel(c,protected)
                            # En las colas de humo y el borde de una celda
                            # suavizar únicamente la difusión exterior.
                            fade=max(0.,min(1.,(sx-x0)/8.,(x1-1-sx)/8.,(sy-y0)/8.,(y1-1-sy)/8.))
                            pts.append((*p[:3],round(p[3]*fade)))
                    if not pts:continue
                    sa=sum(p[3] for p in pts)
                    if sa<=0:continue
                    rgb=[round(sum(p[c]*p[3] for p in pts)/sa) for c in range(3)]
                    idx=(((row*C+y)*aw+col*C+x)*4)
                    atlas[idx:idx+4]=bytes((*rgb,round(sa/4)))
    target=ROOT/'proyectiles_rituales.png';target.write_bytes(png(aw,ah,atlas))
    qa=bytearray(bytes((34,32,38,255))*(aw*ah))
    for k in range(0,len(atlas),4):
        a=atlas[k+3]/255
        qa[k:k+3]=bytes(round(atlas[k+c]*a+qa[k+c]*(1-a)) for c in range(3))
    Path('/tmp/proyectiles-rituales-qa.png').write_bytes(png(aw,ah,qa))
    print('96 celdas RGBA,',aw,ah, '7.594 MiB, QA /tmp/proyectiles-rituales-qa.png')
if __name__=='__main__':main()
