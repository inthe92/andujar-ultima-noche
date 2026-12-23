extends SceneTree
# Sólo comprobación de ilustración FPP ficticia, independiente del juego.
const Vista=preload("res://noche/arcade/vista_brutal.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var v=Vista.new()
 check(v.disponible(11) and v.grupos_propios.has("lanzacohetes"),"Slot visual 11 propio")
 if not v.disponible(11):quit(1);return
 var s=v.manifest.sets.lanzacohetes
 check(s.frames.size()==8 and s.states.fire.size()==3 and s.states.reload.size()==4,"Ocho fases reales de reposo/destello/humo/recarga")
 check(Arte.icono(Arte.COHETES).region==Rect2(384,0,192,192),"Celda 2 del atlas HD desde el original")
 for n in s.frames:
  var tex=v._textura("lanzacohetes",n);var f=s.frames[n]
  check(tex!=null and tex.get_width()==212 and tex.get_height()==312 and f.density==2,"Detalle desde hoja: "+n)
  var img=tex.get_image()
  for orientacion in [Vector2(960,540),Vector2(486,864)]:
   var w=orientacion.x;var h=orientacion.y
   var bottom=h-(110. if h>w else 70.)
   var scale=minf(minf(w,h)*.00365,w/320.)
   if h>w:scale*=.86
   var anchor=Vector2(w*.5-160.*scale-5.,bottom-168.*scale-minf(w,h)*.015)
   var clip=Rect2(0,0,w,bottom+1.)
   var pol=v.contorno_sierra(f,tex.get_size(),anchor,scale,clip,"lanzacohetes")
   check(pol.size()>=3 and pol.all(func(q):return clip.grow(.02).has_point(q.p) and q.uv.x>=-.001 and q.uv.x<=1.001 and q.uv.y>=-.001 and q.uv.y<=1.001),"Clip HUD/UV "+str(orientacion)+" "+n)
   var oculta=true
   for x in [3,4,5,6,7,img.get_width()-8,img.get_width()-7,img.get_width()-6,img.get_width()-5,img.get_width()-4]:
    for y in range(220,img.get_height()):
     var c=img.get_pixel(x,y)
     if c.a<.60 or c.r<c.b+.15 or c.r<c.g+.06:continue
     var at=v.aplicar_encuadre_lanzacohetes(Vector2(f.x+float(x)/2.,f.y+float(y)/2.),anchor,scale)
     if at.y<bottom+1.:oculta=false
   check(oculta,"Sin borde de antebrazo visible "+str(orientacion)+" "+n)
 print("ARCADE LANZACOHETES ARTE · ",errores," fallos");quit(errores)
