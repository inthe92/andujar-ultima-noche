extends SceneTree
# Validación visual independiente de la mecánica del nuevo slot.
const Vista=preload("res://noche/arcade/vista_brutal.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var vista=Vista.new()
 check(vista.disponible(10) and vista.grupos_propios.has("desbrozadora"),"Alias 10 propio, conserva la motosierra separada")
 if not vista.disponible(10):quit(1);return
 var s=vista.manifest.sets.desbrozadora
 check(s.frames.size()==8 and s.states.fire.size()==6 and vista.grupos_propios.has("sierra"),"Ocho poses, seis de ataque y motosierra intacta")
 for n in s.frames:
  var tex=vista._textura("desbrozadora",n);var f=s.frames[n]
  check(tex!=null and tex.get_width()==231 and tex.get_height()==504 and f.density==3,"Píxeles de la fuente y escala lógica: "+n)
  var img=tex.get_image()
  for orientacion in [Vector2(960,540),Vector2(486,864)]:
   var w=orientacion.x;var h=orientacion.y
   var bottom=h-(110. if h>w else 70.)
   var scale=minf(minf(w,h)*.00365,w/320.)
   if h>w:scale*=.86
   var anchor=Vector2(w*.5-160.*scale-5.,bottom-168.*scale-minf(w,h)*.015)
   var clip=Rect2(0,0,w,bottom+1.)
   var pol=vista.contorno_sierra(f,tex.get_size(),anchor,scale,clip,"desbrozadora")
   check(pol.size()>=3 and pol.all(func(v):return clip.grow(.02).has_point(v.p) and v.uv.x>=-.001 and v.uv.x<=1.001 and v.uv.y>=-.001 and v.uv.y<=1.001),"Clip HUD/UV "+str(orientacion)+" "+n)
   var oculta=true
   # Bordes laterales de los antebrazos, no las chispas flotantes.
   for x in [0,1,2,3,img.get_width()-4,img.get_width()-3,img.get_width()-2,img.get_width()-1]:
    for y in range(300,img.get_height()):
     var c=img.get_pixel(x,y)
     if c.a<.60 or c.r<c.b+.055:continue
     var at=vista.aplicar_encuadre_desbrozadora(Vector2(f.x+float(x)/3.,f.y+float(y)/3.),anchor,scale)
     if at.y<bottom+1.:oculta=false
   check(oculta,"Sin borde del antebrazo visible "+str(orientacion)+" "+n)
 var poses={}
 var p={"arcade":true,"gun":10,"arcade_ritmo":1.,"arcade_dual":false}
 var total=.32+.025
 for i in 6:
  p.shot=total*(1.-(i+.5)/6.)
  poses[vista.fotograma(p,10,0.)]=true
 check(poses.size()==6,"Seis fases de ataque seleccionadas por el layer visual")
 print("ARCADE DESBROZADORA ARTE · ",errores," fallos");quit(errores)
