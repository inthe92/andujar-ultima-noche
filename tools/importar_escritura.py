#!/usr/bin/env python3
"""Escritura de la carreta de «La Subida»: versos en paleohebreo, el alfabeto anterior
al hebreo cuadrado (Unicode lo comparte con el fenicio), con puntos entre palabras.

Primera fila: Salmo 23,4, que con sus puntos mide 32 signos justos y cierra el círculo.
Las demás, seguidas: Génesis 1,2 · Isaías 14,9 · Salmo 130,1 · Eclesiastés 1,2 ·
Salmo 104,20 · Génesis 3,19. No se usa el nombre de Dios.

  python3 tools/importar_escritura.py NotoSansPhoenician-Regular.ttf
"""
from pathlib import Path
import sys
from PIL import Image,ImageDraw,ImageFont
COLS,FILAS,ANCHO,ALTO=32,8,24,32
SALMO='גם כי אלך בגיא צלמות לא אירא רע '
RESTO=('והארץ היתה תהו ובהו וחשך על פני תהום ' 'שאול מתחת רגזה לך לקראת בואך עורר לך רפאים '
 'ממעמקים קראתיך ' 'הבל הבלים הכל הבל ' 'תשת חשך ויהי לילה ' 'כי עפר אתה ואל עפר תשוב ')
LETRAS='אבגדהוזחטיכלמנסעפצקרשת';FINALES=dict(zip('ךםןףץ','כמנפצ'))
def main(ruta):
    assert len(SALMO)==COLS,len(SALMO)
    texto=SALMO+(RESTO*3)[:COLS*(FILAS-1)]
    fuente=ImageFont.truetype(ruta,25*4);sal=Image.new('L',(COLS*ANCHO,FILAS*ALTO),0)
    for k,c in enumerate(texto):
        celda=Image.new('L',(ANCHO*4,ALTO*4),0);d=ImageDraw.Draw(celda)
        if c==' ':d.ellipse((38,58,56,76),fill=255)
        else:
            g=chr(0x10900+LETRAS.index(FINALES.get(c,c)));x0,y0,x1,y1=d.textbbox((0,0),g,font=fuente)
            t=Image.new('L',(x1-x0+4,y1-y0+4),0);ImageDraw.Draw(t).text((2-x0,2-y0),g,font=fuente,fill=255,stroke_width=1)
            e=min(82/t.width,108/t.height,1.25);t=t.resize((round(t.width*e),round(t.height*e)))
            celda.paste(t,((ANCHO*4-t.width)//2,(ALTO*4-t.height)//2))
        celda=celda.resize((ANCHO,ALTO),Image.BOX).point(lambda v:255 if v>96 else 0)
        # De derecha a izquierda.
        sal.paste(celda,((COLS-1-k%COLS)*ANCHO,k//COLS*ALTO))
    sal.save(Path(__file__).resolve().parents[1]/'noche/arcade/subida/escritura.png',optimize=True)
if __name__=='__main__':main(sys.argv[1])
