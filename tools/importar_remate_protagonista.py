"""Chroma-key exact sheets supplied by user. No new poses or enemy sprites.
The generic demon from the execution sheet is excluded; paired poses with
unreliable overlap are not used. Real victims are drawn by existing renderer.
"""
from pathlib import Path
from PIL import Image,ImageDraw
import numpy as np
from scipy import ndimage as ndi
ROOT=Path(__file__).resolve().parents[1]/'noche/arcade/recursos_propios'
SRC=ROOT/'fuentes'
OUT=ROOT/'remate_protagonista'
OUT.mkdir(exist_ok=True)
CANVAS=(256,288); ANCLA=(108,278); HEIGHT=250
# Region masks are local coordinates in 672x756 cells. The hand in 1/2 is
# visible until the depicted contact; no target pixels beyond that outline.
POLYS={
 1:[(0,0),(340,0),(344,214),(372,217),(399,202),(420,204),(423,234),(406,255),(371,275),(342,295),(318,315),(318,475),(321,560),(313,625),(304,646),(311,665),(329,675),(347,684),(350,703),(0,756)],
 2:[(0,0),(345,0),(345,238),(394,247),(425,247),(444,253),(455,273),(447,292),(425,307),(391,305),(342,306),(317,326),(315,478),(319,555),(313,625),(304,646),(311,665),(329,675),(347,684),(350,703),(0,756)],
}
# Cells 3 and 4 have flame/shrapnel shared with an unrelated demon; omitting
# them retains the real hero silhouette and does not invent hidden pixels.
ATTACK=[0,1,2,5,6,7]
def key(im,poly=None):
 a=np.array(im.convert('RGB'),dtype=np.float32)
 excess=np.minimum(a[:,:,0],a[:,:,2])-a[:,:,1]
 # Pure magenta backdrop (JPEG chroma bleed) and anti-aliased boundary.
 alpha=1-np.clip((excess-22)/72,0,1)
 if poly:
  m=Image.new('L',im.size,0);ImageDraw.Draw(m).polygon(poly,fill=255)
  alpha*=np.asarray(m)/255
 # Keep the largest component of the foreground, i.e. protagonist alone.
 labels,n=ndi.label(alpha>.42,np.ones((3,3),int))
 sizes=np.bincount(labels.ravel());sizes[0]=0
 if sizes.max()==0:raise ValueError('empty pose')
 keep=labels==sizes.argmax()
 # Allow the adjacent key-softened edge, but not a disconnected target.
 keep=ndi.binary_dilation(keep,iterations=2)
 alpha*=keep
 # Suppress the magenta fringe only; original texture preserved.
 lim=a[:,:,1]+24
 a[:,:,0]=np.where(excess>30,np.minimum(a[:,:,0],lim),a[:,:,0])
 a[:,:,2]=np.where(excess>30,np.minimum(a[:,:,2],lim),a[:,:,2])
 rgba=np.concatenate((a,alpha[:,:,None]*255),2).round().astype(np.uint8)
 rgba[rgba[:,:,3]==0]=0
 return Image.fromarray(rgba,'RGBA')
def crop_cell(im,i):
 w,h=im.width//4,im.height//2
 return im.crop((i%4*w,i//4*h,(i%4+1)*w,(i//4+1)*h))
def pose(im,anchor_x,feet_y,body_h):
 # Uniform scaling and explicit ground/body pivot; attack hand extends right.
 scale=HEIGHT/body_h
 a=im.resize((round(im.width*scale),round(im.height*scale)),Image.Resampling.LANCZOS)
 c=Image.new('RGBA',CANVAS)
 c.alpha_composite(a,(round(ANCLA[0]-anchor_x*scale),round(ANCLA[1]-feet_y*scale)))
 # Remove chroma left by interpolation in fully transparent pixels.
 ar=np.array(c);ar[ar[:,:,3]==0]=0
 return Image.fromarray(ar,'RGBA')
stand=Image.open(SRC/'protagonista-8d.jpg')
attack=Image.open(SRC/'protagonista-remate.jpg')
# All eight genuine views (front, 3/4 L, side L, rear L, rear, rear R, side R, 3/4 R).
standing=Image.new('RGBA',(CANVAS[0]*4,CANVAS[1]*2))
for i in range(8):
 keyed=key(crop_cell(stand,i)); bb=keyed.getbbox()
 if not bb:raise ValueError('missing direction')
 cell=pose(keyed,(bb[0]+bb[2])*.5,bb[3],bb[3]-bb[1])
 standing.paste(cell,((i%4)*CANVAS[0],(i//4)*CANVAS[1]))
standing.save(OUT/'ocho_direcciones.png',optimize=True)
# Use body pivot (midpoint between feet), verified for each extracted cell.
pivots={0:175,1:180,2:185,5:176,6:175,7:178}
atlas=Image.new('RGBA',(CANVAS[0]*3,CANVAS[1]*2))
for j,i in enumerate(ATTACK):
 cell=crop_cell(attack,i)
 if i in POLYS:poly=POLYS[i]
 elif i in (0,5,6,7):
  # Limit broad region well before any generic demon/debris. At 0 and 5
  # tiny gap means largest-connected component keeps only protagonist.
  poly=[(0,0),(367,0),(367,756),(0,756)]
 else:raise ValueError(i)
 keyed=key(cell,poly);bb=keyed.getbbox()
 c=pose(keyed,pivots[i],bb[3],bb[3]-bb[1])
 atlas.paste(c,((j%3)*CANVAS[0],(j//3)*CANVAS[1]))
atlas.save(OUT/'golpe.png',optimize=True)
