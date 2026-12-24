extends SceneTree
# Hoja propia 4×3 de 2304×1728. Únicamente piezas fantásticas y efectos;
# no se incorpora la cabeza separada ni la salpicadura roja de las celdas 0/8.
const ROOT="res://noche/arcade/recursos_propios/"
const C=192
const SRC=576
const COLS=4
const ROWS=3
const LIMPIAS=[1,2,3,4,5,6,7,9,10,11]
func quitar_blanco(c:Color,fx:bool)->Color:
 var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b));var chroma=mx-mn
 var hot=smoothstep(.04,.18,c.r-c.b)*smoothstep(.76,.97,c.r)*smoothstep(.47,.67,c.g)
 var a=clampf(maxf(maxf((1.-mn)*(1.02 if fx else 1.65),chroma*1.36),hot*.85),0.,1.)
 if a<.055:return Color.TRANSPARENT
 a*=smoothstep(.055,.18,a)
 if a<.012:return Color.TRANSPARENT
 var matte=maxf(a,1.-mn)
 var col=Color(clampf((c.r-1.+matte)/matte,0.,1.),clampf((c.g-1.+matte)/matte,0.,1.),clampf((c.b-1.+matte)/matte,0.,1.),a)
 var neutro=(1.-smoothstep(.045,.15,chroma))*smoothstep(.35,.72,mn)
 if neutro>0. and hot<.1:col=col.lerp(Color(.42,.39,.37,a*.9),neutro)
 if hot>0.:
  col=col.lerp(Color(c.r,c.g,maxf(.08,c.b*.73),a),hot*.85);col.a=a
 return col
func nucleo(img:Image,x:int,y:int,left:int,top:int,c:Color)->bool:
 if minf(c.r,minf(c.g,c.b))<.88:return false
 var lados=0
 for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
  for dist in [3,6,9,12,16,24]:
   var p=Vector2i(x,y)+dir*dist
   if p.x<left or p.x>=left+SRC or p.y<top or p.y>=top+SRC:continue
   var q=img.get_pixelv(p)
   if q.r-q.b>.16 and q.r>.65:lados+=1;break
 return lados>=3
func _initialize():
 var fuente=Image.load_from_file(ROOT+"fuentes/fragmentos-demonios.jpg")
 if fuente==null or fuente.get_size()!=Vector2i(SRC*COLS,SRC*ROWS):quit(1);return
 var atlas=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8)
 var qa=Image.create_empty(C*COLS,C*ROWS,false,Image.FORMAT_RGBA8);qa.fill(Color("#29252c"))
 for id in LIMPIAS:
  var left=(id%COLS)*SRC;var top=floori(float(id)/COLS)*SRC
  var celda=Image.create_empty(C,C,false,Image.FORMAT_RGBA8)
  for y in range(2,C-2):
   for x in range(2,C-2):
    var sx=left+roundi((float(x)+.5)*SRC/C);var sy=top+roundi((float(y)+.5)*SRC/C)
    var c=fuente.get_pixel(sx,sy);var recorte=quitar_blanco(c,id>=9)
    if id==10 and Vector2(x-C*.5,y-C*.5).length()<23. and nucleo(fuente,sx,sy,left,top,c):recorte=Color(c.r,c.g,c.b,maxf(recorte.a,.90))
    celda.set_pixel(x,y,recorte)
  if celda.get_used_rect().size.x<10:push_error("Celda fantasía vacía");quit(2);return
  var at=Vector2i(id%COLS*C,floori(float(id)/COLS)*C)
  atlas.blit_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),at)
  qa.blend_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),at)
 qa.save_png("/tmp/arcade-fragmentos-demonios-qa.png")
 var err=atlas.save_png(ROOT+"fragmentos_demonios.png")
 print("FRAGMENTOS FANTÁSTICOS · ",LIMPIAS.size()," celdas de ",C," · ",atlas.get_data_size()," bytes RGBA")
 quit(err)
