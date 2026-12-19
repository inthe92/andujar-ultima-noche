"""Atlas de 256 × 128. Perfil a 40 píxeles por metro y franja inferior para la cola."""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random

rng=Random(625)
im=Image.new("RGB",(256,128),"#e6e4cc")
d=ImageDraw.Draw(im)
black="#101622"
dark="#082e28"
jade="#006045"
gold="#ffcb52"
ivory="#fff5da"

def box(x,y,w,h,c):
    d.rectangle((x,y,x+w-1,y+h-1),fill=c)

def line(coords,c):
    d.line(coords,fill=c)

for y,c in [(0,"#428267"),(4,jade),(10,dark),(13,ivory),(19,"#e8e7d8"),(36,"#bac8bd"),(39,black),(40,"#21815d"),(42,jade),(51,"#004531"),(59,dark),(61,gold),(62,black),(63,"#247556"),(67,"#10553e"),(74,"#083628"),(80,"#102325"),(85,black)]:
    box(0,y,256,88-y,c)
for x in [36,68,124,145,194,228]:
    box(x,12,1,61,"#213a35")
    for y in range(16,74,7):
        box(x+2,y,1,1,ivory)
        box(x+2,y+1,1,1,black)
for x in [74,93,112,151,171]:
    box(x,70,12,2,black)
    box(x,72,11,1,"#a1aca2")
for x in range(33,59,4):
    box(x,19,3,14,black)
    box(x,19,1,13,"#687875")
for x,w in [(72,24),(99,22),(150,40),(196,31)]:
    h=21 if x<150 else 25
    box(x-2,11,w+4,h+5,black)
    box(x,13,w,h,"#0e2031")
    box(x,14,w,6,"#264259")
    box(x,14,w,1,"#90c3c4")
    box(x,12+h,w,1,"#3b5f6b")
    for offset in [0,1,2,6]:
        line([(x+14+offset,15),(x+2+offset,27)],"#4e7788")
    box(x+2,29,w-4,2,"#182337")
    box(x+3,35,7,2,black)
for y in (19,30,38):
    box(127,y,9,2,black)
    box(128,y,6,1,ivory)
for x in [18,232]:
    box(x,42,6,3,"#f46b48")
    box(x,42,3,2,ivory)
# Galones y distintivo dorado en el panel trasero.
for dx in range(3):
    line([(34+dx,44),(48+dx,57)],gold)
    line([(34+dx,57),(48+dx,44)],gold)
box(37,41,10,2,gold)
for x in [37,41,45]:
    box(x,39,2,3,gold)
for y in [65,77]:
    for x in range(9,240,6):box(x,y,1,1,"#b8bbae")
for y,c in zip([88,92,97,102,108,111,118,123],["#568f78",jade,dark,ivory,"#f9ce54",jade,dark,black]):
    box(0,y,256,128-y,c)
for x in range(12,255,26):
    box(x,88,1,36,"#32524c")
    for y in range(92,123,6):box(x+2,y,1,1,ivory)
for i in range(2200):
    x,y=rng.randrange(256),rng.randrange(128)
    factor=rng.choice([.79,.88,1.08,1.12])
    im.putpixel((x,y),tuple(min(255,round(k*factor)) for k in im.getpixel((x,y))))
glyphs={'G':[15,16,16,23,17,17,15],'U':[17,17,17,17,17,17,14],'A':[14,17,17,31,17,17,17],'R':[30,17,17,30,20,18,17],'D':[30,17,17,17,17,17,30],'I':[14,4,4,4,4,4,14],'C':[15,16,16,16,16,16,15],'V':[17,17,17,17,17,10,4],'L':[16,16,16,16,16,16,31]}
for x,char in enumerate("GUARDIA CIVIL"):
    for y,bits in enumerate(glyphs.get(char,[])):
        for k in range(5):
            if bits&(16>>k):box(52+x*12+k*2,43+y*2,2,2,ivory)
im.save(Path(__file__).resolve().parents[1]/"noche/ambiente/guardia.png")
