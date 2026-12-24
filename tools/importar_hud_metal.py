#!/usr/bin/env python3
"""Extrae componentes sin letras ni cifras de la propuesta original de Sebastián.
Uso: importar_hud_metal.py HOJA.jpg; conserva el original fuera del repo.
Coordenadas de referencia 1300×731; se recortan en resolución original.
"""
from PIL import Image, ImageDraw
from pathlib import Path
import sys
im=Image.open(sys.argv[1]).convert('RGBA'); s=im.width/1300
out=Path('noche/arcade/recursos_propios/hud_metal');out.mkdir(exist_ok=True)
def crop(box):return im.crop(tuple(round(v*s) for v in box))
def maskcrop(name,box,poly=None,ellipse=None,hole=None):
 a=crop(box);m=Image.new('L',a.size,0);d=ImageDraw.Draw(m)
 def p(points):return [(round((x-box[0])*s),round((y-box[1])*s)) for x,y in points]
 def b(bb):return tuple(round((v-box[i%2])*s) for i,v in enumerate(bb))
 if poly:d.polygon(p(poly),fill=255)
 elif ellipse:d.ellipse(b(ellipse),fill=255)
 else:d.rectangle((0,0,*a.size),fill=255)
 if hole:d.ellipse(b(hole),fill=0)
 a.putalpha(m);a.save(out/(name+'.png'))
# Medallón de bronce, interior transparente para el retrato animado.
maskcrop('retrato',(273,228,433,391),[(353,231),(362,247),(380,241),(384,250),(401,249),(418,268),(416,278),(425,294),(430,308),(418,319),(421,338),(414,357),(396,365),(383,373),(369,374),(353,389),(340,372),(324,376),(310,365),(295,362),(285,345),(287,329),(275,310),(287,299),(285,280),(294,264),(309,253),(324,249),(340,245)],hole=(309,263,397,351))
maskcrop('corazon',(706,251,765,312),ellipse=(708,253,763,309))
maskcrop('escudo',(773,251,833,312),ellipse=(775,253,830,309))
maskcrop('calavera',(608,60,691,162),[(648,60),(658,76),(678,81),(672,90),(690,96),(674,106),(690,117),(674,123),(680,135),(659,141),(650,161),(641,143),(623,136),(628,125),(609,118),(628,109),(613,96),(632,89),(628,83),(642,76)])
# Extremos y tramo de chapa auténticos para marco extensible, sin rótulos.
maskcrop('ala_izq',(69,77,372,160),[(70,79),(371,79),(371,144),(98,144),(70,158)])
maskcrop('ala_der',(931,77,1232,160),[(931,79),(1230,79),(1230,158),(1203,144),(931,144)])
# Fragmento central neutro del extremo de cabecera. Nueve regiones de la
# cartela de munición, nunca incluyen sus números o palabras.
panel=crop((830,462,1228,662)); W,H=panel.size
clean=Image.new('RGBA',(W,H),(22,20,19,255));
edge=round(18*s)
# Cantos originales de la derecha; se espejan para un marco simétrico
# reutilizable y no se conserva la muesca lateral específica del arma.
for rect in [(0,0,W,edge),(0,H-edge,W,H),(W-edge,edge,W,H-edge)]:clean.paste(panel.crop(rect),rect[:2])
clean.paste(clean.crop((W-edge,0,W,H)).transpose(Image.Transpose.FLIP_LEFT_RIGHT),(0,0))
m=Image.new('L',clean.size,0)
k=round(3*s)
ImageDraw.Draw(m).polygon([(k,0),(W-k,0),(W-1,k),(W-1,H-k),(W-k,H-1),(k,H-1),(0,H-k),(0,k)],fill=255)
clean.putalpha(m)
clean.save(out/'cartela.png')
# Segmentos de brillo rojo/ámbar, sin texto ni valores baked; se dibujan
# de forma dinámica con recorte según la vida actual.
crop((500,257,669,273)).save(out/'rojo.png')
crop((500,301,608,317)).save(out/'ambar.png')
# Recorte circular del retrato propio, no modificar los ojos ni la cara.
face=Image.open('noche/arcade/recursos_propios/retrato_comic.png').convert('RGBA')
faces=Image.new('RGBA',(4*256,3*256));
for i in range(12):
 x,y=(i%4)*400,(i//4)*350
 p=face.crop((x+44,y+6,x+356,y+318)).resize((256,256),Image.Resampling.LANCZOS)
 a=Image.new('RGBA',p.size,(24,20,17,255));a.alpha_composite(p)
 m=Image.new('L',(256,256),0);ImageDraw.Draw(m).ellipse((1,1,254,254),fill=255);a.putalpha(m)
 faces.paste(a,((i%4)*256,(i//4)*256))
faces.save(out/'rostros.png')
