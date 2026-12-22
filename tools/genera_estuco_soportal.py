"""Texturas de cal y piedra para los soportales (sin dependencias externas)."""
from pathlib import Path
import math
import random
import struct
import zlib

SIZE = 512
SEED = 72431
ROOT = Path(__file__).resolve().parents[1] / "andujar/materiales"
rng = random.Random(SEED)

def clamp(x, lo=0.0, hi=1.0):
    return min(hi, max(lo, x))

def smooth(lo, hi, x):
    t = clamp((x-lo)/(hi-lo))
    return t*t*(3-2*t)

class Noise:
    def __init__(self, x, y=None):
        self.x, self.y = x, y or x
        self.grid = [[rng.random() for _ in range(self.x)] for _ in range(self.y)]
    def __call__(self, u, v):
        x, y = u*self.x, v*self.y
        i,j = math.floor(x),math.floor(y)
        a,b = x-i,y-j
        a,b = a*a*(3-2*a),b*b*(3-2*b)
        p,q = self.grid[j%self.y],self.grid[(j+1)%self.y]
        k,l = i%self.x,(i+1)%self.x
        return (p[k]*(1-a)+p[l]*a)*(1-b)+(q[k]*(1-a)+q[l]*a)*b

large,mid,detail,edge,grain,streak,cloud = [Noise(*s) for s in [(9,9),(22,22),(68,68),(137,137),(256,256),(30,5),(4,7)]]
warp1,warp2,fracture = Noise(18),Noise(18),Noise(21)
sites = {(i,j):(rng.uniform(.15,.85),rng.uniform(.15,.85)) for i in range(10) for j in range(10)}
def crack(u,v):
    x,y = 10*u+.31*(warp1(u,v)-.5),10*v+.31*(warp2(u,v)-.5)
    i,j = math.floor(x),math.floor(y)
    vals=[]
    for b in range(j-1,j+2):
        for a in range(i-1,i+2):
            ox,oy=sites[(a%10,b%10)]
            vals.append((a+ox-x)**2+(b+oy-y)**2)
    vals.sort()
    return vals[1]**.5-vals[0]**.5

def png(name, data):
    def chunk(tag, b):
        return struct.pack(">I",len(b))+tag+b+struct.pack(">I",zlib.crc32(tag+b)&0xffffffff)
    rows=b"".join(b"\0"+data[i:i+SIZE*3] for i in range(0,len(data),SIZE*3))
    (ROOT/name).write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",SIZE,SIZE,8,2,0,0,0))+chunk(b"IDAT",zlib.compress(rows,9))+chunk(b"IEND",b""))

def rgb(a,b,t):
    return [x+(y-x)*t for x,y in zip(a,b)]
plaster=bytearray()
stone=bytearray()
for y in range(SIZE):
    for x in range(SIZE):
        u,v=x/SIZE,y/SIZE
        a,b,c,d,e=large(u,v),mid(u,v),detail(u,v),edge(u,v),grain(u,v)
        # Discrete, chipped lime paint: sharp contour, narrow lip and exposed ochre.
        f=.49*a+.28*b+.16*c+.07*d
        t=smooth(.666,.679,f)
        lip=smooth(.647,.665,f)*(1-smooth(.666,.682,f))
        fine_crack=(1-smooth(.007,.032,crack(u,v)))*smooth(.49,.70,fracture(u,v))*(1-t)
        hairline=fine_crack*(.36+.64*smooth(.42,.60,f))
        drip=smooth(.63,.82,streak(u,v))*smooth(.32,.68,cloud(u,v))
        pale=rgb((224,211,191),(199,184,161),.22*a+.28*b+.30*c)
        under=rgb((196,166,135),(174,147,115),.25+.55*c)
        col=rgb(pale,under,t)
        col=[ch + (e-.5)*(7+10*t) + (d-.5)*(4+8*t) + lip*12 - hairline*43 - drip*13 for ch in col]
        plaster.extend(round(clamp(ch,0,255)) for ch in col)
        # Dressed limestone: subtle bedding and pores; the mortar geometry
        # and beveled transitions are controlled in shader at the actual scale.
        sediment=.52*streak(v,u)+.28*b+.20*c
        pores=smooth(.76,.92,d)*(0.4+0.6*e)
        col=rgb((201,184,158),(150,132,108),sediment)
        col=[ch+(e-.5)*7-pores*14 for ch in col]
        stone.extend(round(clamp(ch,0,255)) for ch in col)
png("soportal_estuco.png",plaster)
png("soportal_caliza.png",stone)
print("Generadas dos texturas 512², continuas.")
