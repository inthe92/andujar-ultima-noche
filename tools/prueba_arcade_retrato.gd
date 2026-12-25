extends SceneTree
const Hud=preload("res://noche/arcade/hud_metal.gd")
var errores=0
func check(ok:bool,detalle:String):
 print("OK " if ok else "FALLO ",detalle)
 if not ok:errores+=1
func _initialize():
 var hud=Hud.new()
 check(hud.ROSTROS.get_size()==Vector2(1024,768),"Doce expresiones de 256×256")
 var im=hud.ROSTROS.get_image()
 for i in 12:check(im.get_pixelv(Vector2i((i%4)*256,(i/4)*256)+Vector2i(128,128)).a>.9,"Cara "+str(i))
 # Las esquinas del marco nunca se solapan y el texto cabe en su hueco.
 for lado in [Vector2(60,40),Vector2(120,34),Vector2(300,44),Vector2(570,62)]:
  var r=Rect2(Vector2.ZERO,lado);var d=hud.hueco(r)
  check(hud.borde(r)*2.<=lado.y and r.encloses(d) and d.size.y>=lado.y*.45,"Marco y hueco "+str(lado))
 check(hud.miles(0)=="0" and hud.miles(999)=="999" and hud.miles(16234)=="16.234" and hud.miles(1234567)=="1.234.567","Separador de miles")
 for i in [[100,false,false,false,false,0,0],[100,false,false,false,false,1,1],[100,false,false,false,false,2,2],[100,false,false,true,false,0,3],[80,false,false,false,false,0,4],[60,false,false,false,false,0,5],[40,false,false,false,false,0,6],[20,false,false,false,false,0,7],[90,true,false,false,false,0,8],[100,false,true,false,false,0,9],[100,false,false,false,true,0,10],[0,false,true,true,true,0,11]]:
  check(hud.elegir_cara(i[0],i[1],i[2],i[3],i[4],i[5])==i[6],"Estado del retrato "+str(i[6]))
 var g={"hp":100,"killed":0,"yaw":0.,"clock":1.,"weapon":{"shot":0.},"sim":{"arcade":{"caos_tiempo":0.}}}
 check(hud.indice_cara(g)==0,"Inicio neutro")
 g.hp=92;g.clock=2.
 check(hud.indice_cara(g)==8,"Daño activa dolor sin cambiar vida")
 g.clock=2.6
 check(hud.indice_cara(g)==0,"Dolor caduca")
 g.killed=1;g.clock=3.
 check(hud.indice_cara(g)==3,"Baja activa sonrisa")
 g.clock=4.;g.yaw=.1
 check(hud.indice_cara(g)==2,"Giro cambia mirada")
 g.weapon.arcade_invul=2.;g.clock=5.
 check(hud.indice_cara(g)==9,"Potenciador activa rostro sobrenatural")
 hud.reiniciar_cara();g.weapon.arcade_invul=0.;g.clock=0.
 check(hud.indice_cara(g)==0,"Reinicio limpia estados")
 print("ARCADE RETRATO · ",errores," fallos")
 quit(errores)
