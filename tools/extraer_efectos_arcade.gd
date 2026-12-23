extends SceneTree
# 28 celdas del original de 1536×864; copia 1:1, elimina sólo matte blanco.
const ROOT="res://noche/arcade/recursos_propios/"
const C=224
const COLS=7
const ROWS=4
func quitar_blanco(c:Color)->Color:
 var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
 var chroma=mx-mn
 var hot=smoothstep(.04,.18,c.r-c.b)*smoothstep(.76,.97,c.r)*smoothstep(.47,.67,c.g)
 var alpha=clampf(maxf(maxf((1.-mn)*.95,chroma*1.36),hot*.86),0.,1.)
 if alpha<.045:return Color.TRANSPARENT
 alpha*=smoothstep(.045,.15,alpha)
 if alpha<.012:return Color.TRANSPARENT
 var matte=maxf(alpha,1.-mn)
 var col=Color(clampf((c.r-1.+matte)/matte,0.,1.),clampf((c.g-1.+matte)/matte,0.,1.),clampf((c.b-1.+matte)/matte,0.,1.),alpha)
 if chroma<.11 and hot<.1:col=Color(.42,.39,.37,alpha*.80)
 elif hot>0.:
  col=col.lerp(Color(c.r,c.g,maxf(.10,c.b*.67),alpha),hot*.9)
  col.a=alpha
 return col
func nucleo(src:Image,x:int,y:int,left:int,right:int,top:int,bottom:int,c:Color)->bool:
 if minf(c.r,minf(c.g,c.b))<.88:return false
 var lados=0
 for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  for dist in [3,6,9,12]:
   var p=Vector2i(x,y)+dir*dist
   if p.x<left or p.x>=right or p.y<top or p.y>=bottom:continue
   var q=src.get_pixelv(p)
   if q.r-q.b>.16 and q.r>.65:lados+=1;break
 return lados>=3
func _initialize():
 var src=Image.load_from_file(ROOT+"fuentes/efectos-originales.jpg")
 if src==null or src.get_size()!=Vector2i(1536,864):quit(1);return
 var atlas=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8)
 var preview=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8)
 preview.fill(Color("#2e3442"))
 for row in ROWS:
  for col in COLS:
   var left=roundi(float(col)*1536./COLS);var right=roundi(float(col+1)*1536./COLS)
   var celda=Image.create_empty(C,C,false,Image.FORMAT_RGBA8)
   var off=floori(float(C-(right-left))/2.)
   for y in 216:
    for x in range(right-left):
     var sy=y+row*216
     var c=src.get_pixel(x+left,sy)
     var recorte=quitar_blanco(c)
     if row!=1 and nucleo(src,x+left,sy,left,right,row*216,(row+1)*216,c):
      recorte=Color(1.,.96,.79,maxf(recorte.a,.90))
     celda.set_pixel(x+off,y+4,recorte)
   if celda.get_used_rect().size.x<10:push_error("Celda vacía");quit(2);return
   var p=Vector2i(col*C,row*C)
   atlas.blit_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),p)
   preview.blend_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),p)
 preview.save_png("/tmp/arcade-efectos-originales-qa.png")
 var err=atlas.save_png(ROOT+"efectos_originales.png")
 print("EFECTOS ORIGINALES · ",COLS*ROWS," celdas de ",C," píxeles sin reescalado")
 quit(err)
