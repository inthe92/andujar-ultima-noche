extends SceneTree
# Original aportado por Sebastián. Celdas nativas sin reescalado.
const ROOT="res://noche/arcade/recursos_propios/"
const CENTROS=[154,405,651,899,1147,1395,1644,1894]
const CW=256
const CH=416
const Y0=388
func _initialize():run.call_deferred()
func quitar_blanco(c:Color)->Color:
 var mn=minf(c.r,minf(c.g,c.b));var mx=maxf(c.r,maxf(c.g,c.b))
 var chroma=mx-mn
 # Invertir el fondo blanco de la hoja JPEG; mantener colores cálidos y
 # humo gris semitransparente. Nada de recortar por brillo únicamente.
 var alta=smoothstep(.04,.18,c.r-c.b)*smoothstep(.76,.97,c.r)*smoothstep(.47,.67,c.g)
 var alpha=clampf(maxf(maxf((1.-mn)*.95,chroma*1.36),alta*.86),0.,1.)
 if alpha<.045:return Color.TRANSPARENT
 alpha*=smoothstep(.045,.15,alpha)
 if alpha<.012:return Color.TRANSPARENT
 var matte=maxf(alpha,1.-mn)
 var rgb=Color(clampf((c.r-1.+matte)/matte,0.,1.),clampf((c.g-1.+matte)/matte,0.,1.),clampf((c.b-1.+matte)/matte,0.,1.),alpha)
 # Los reflejos cálidos conservan su amarillo; el humo neutro no deja halo.
 if chroma<.08 and mx>.62 and alta<.1:rgb=Color(.20,.20,.21,alpha*.67)
 elif alta>.0:
  rgb=rgb.lerp(Color(c.r,c.g,maxf(.10,c.b*.67),alpha),alta*.9)
  rgb.a=alpha
 return rgb
func run():
 var src=Image.load_from_file(ROOT+"fuentes/pentagrama-spawn.jpg")
 if src==null or src.get_size()!=Vector2i(2048,1152):quit(1);return
 var atlas=Image.create(CW*4,CH*2,false,Image.FORMAT_RGBA8);atlas.fill(Color.TRANSPARENT)
 var preview=Image.create(CW*4,CH*2,false,Image.FORMAT_RGBA8);preview.fill(Color("#374353"))
 for i in 8:
  var left=0 if i==0 else roundi((CENTROS[i-1]+CENTROS[i])*.5)
  var right=2048 if i==7 else roundi((CENTROS[i]+CENTROS[i+1])*.5)
  var celda=Image.create(CW,CH,false,Image.FORMAT_RGBA8);celda.fill(Color.TRANSPARENT)
  for y in range(2,CH-2):
   for x in range(2,CW-2):
    var sx=CENTROS[i]+x-CW/2
    if sx<left or sx>=right:continue
    var original=src.get_pixel(sx,Y0+y)
    var co=quitar_blanco(original)
    # Núcleo blanco incandescente dentro del fuego de arranque, nunca el papel.
    if i<3 and Vector2(x-CW/2,y-(584-Y0)).length()<7. and original.r>.92 and original.g>.86:
     co=Color(1.,.92,.56,.92)
    celda.set_pixel(x,y,co)
  var at=Vector2i(i%4*CW,int(i/4)*CH)
  atlas.blit_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),at)
  preview.blend_rect(celda,Rect2i(Vector2i.ZERO,celda.get_size()),at)
 var err=atlas.save_png(ROOT+"pentagrama_spawn.png")
 preview.save_png("/tmp/pentagrama-spawn-qa.png")
 print("PENTAGRAMA · 8 vistas nativas 256×416")
 quit(err)
