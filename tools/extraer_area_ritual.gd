extends SceneTree
# 24 celdas del JPEG propio 2688×1512. Desproyección de la elipse original
# y eliminación de matte blanco. Ninguna pose o partícula nueva.
const ROOT="res://noche/arcade/recursos_propios/"
const C=224
const COLS=6
const ROWS=4
const SRC_W=448
const SRC_H=378
const SX=.40
const SY=.64
const CENTRO=Vector2(112,140)
const ORIGEN_Y=[216.,224.,220.,224.]
func quitar_blanco(c:Color,interior:bool)->Color:
 var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
 var chroma=mx-mn
 var hot=smoothstep(.04,.18,c.r-c.b)*smoothstep(.76,.97,c.r)*smoothstep(.47,.67,c.g)
 var alpha=clampf(maxf(maxf((1.-mn)*.95,chroma*1.36),hot*.86),0.,1.)
 if interior and mn<.40:alpha=maxf(alpha,lerpf(.98,.70,smoothstep(.16,.40,mn)))
 if alpha<.045:return Color.TRANSPARENT
 alpha*=smoothstep(.045,.15,alpha)
 if alpha<.012:return Color.TRANSPARENT
 var matte=maxf(alpha,1.-mn)
 var col=Color(clampf((c.r-1.+matte)/matte,0.,1.),clampf((c.g-1.+matte)/matte,0.,1.),clampf((c.b-1.+matte)/matte,0.,1.),alpha)
 var neutro=(1.-smoothstep(.045,.15,chroma))*smoothstep(.35,.72,mn)
 if neutro>0. and hot<.1:
  col=col.lerp(Color(.42,.39,.37,alpha*.88),neutro)
 if hot>0.:
  col=col.lerp(Color(c.r,c.g,maxf(.10,c.b*.67),alpha),hot*.9)
  col.a=alpha
 return col
func nucleo(src:Image,x:int,y:int,left:int,top:int,c:Color)->bool:
 if minf(c.r,minf(c.g,c.b))<.88:return false
 var lados=0
 for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  for dist in [3,6,9,12,16]:
   var p=Vector2i(x,y)+dir*dist
   if p.x<left or p.x>=left+SRC_W or p.y<top or p.y>=top+SRC_H:continue
   var q=src.get_pixelv(p)
   if q.r-q.b>.16 and q.r>.65:lados+=1;break
 return lados>=3
func _initialize():
 var src=Image.load_from_file(ROOT+"fuentes/area-ritual.jpg")
 if not src or src.get_size()!=Vector2i(SRC_W*COLS,SRC_H*ROWS):quit(1);return
 var atlas=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8)
 var preview=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8);preview.fill(Color("#29252c"))
 for row in ROWS:
  for col in COLS:
   var celda=Image.create_empty(C,C,false,Image.FORMAT_RGBA8)
   for y in range(2,C-2):
    var sy=roundi((float(y)-CENTRO.y)/SY+ORIGEN_Y[row])
    if sy<2 or sy>=SRC_H-2:continue
    for x in range(2,C-2):
     var sx=roundi((float(x)-CENTRO.x)/SX+SRC_W*.5)
     if sx<2 or sx>=SRC_W-2:continue
     var px=sx+col*SRC_W;var py=sy+row*SRC_H
     var c=src.get_pixel(px,py)
     var recorte=quitar_blanco(c,Vector2(x,y).distance_to(CENTRO)<74.)
     # Los destellos blancos rodeados por pigmento de fuego son parte del
     # efecto, no papel. Sólo aplicar al tramo original de llamas.
     if row<2 and nucleo(src,px,py,col*SRC_W,row*SRC_H,c):recorte=Color(c.r,c.g,c.b,maxf(recorte.a,.90))
     celda.set_pixel(x,y,recorte)
   if celda.get_used_rect().size.x<10:push_error("Celda ritual vacía");quit(2);return
   var p=Vector2i(col*C,row*C)
   atlas.blit_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),p)
   preview.blend_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),p)
 preview.save_png("/tmp/arcade-area-ritual-qa.png")
 var err=atlas.save_png(ROOT+"area_ritual.png")
 print("ÁREA RITUAL · 24 celdas transparentes, ",atlas.get_size()," · ",atlas.get_data_size()," bytes RGBA")
 quit(err)
