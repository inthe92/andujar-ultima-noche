extends SceneTree
const Hud=preload("res://noche/arcade/hud_comic.gd")
var errores=0
func check(ok:bool,detalle:String):
 print("OK " if ok else "FALLO ",detalle)
 if not ok:errores+=1
func _initialize():
 var hud=Hud.new()
 check(hud.face.get_size()==Vector2(1600,1050),"Doce recortes originales de 400×350")
 check(hud.chapa.get_size()==Vector2(1536,864),"Chapa oxidada de la referencia nueva")
 for digito in ["0","1","2","3","4","5","6","7","8","9"]:
  check(hud.DIGITOS.has(digito) and hud.DIGITOS[digito].all(func(k):return k>=0 and k<=6),"Indicador digital "+digito)
 check(hud.rectangulos_segmentos(10.,20.,20.,32.).all(func(r):return r.size.x>0. and r.size.y>0. and r.position.x>=10. and r.end.x<=30. and r.position.y>=20. and r.end.y<=52.),"Segmentos contenidos sin deformación")
 var layout=hud.plantilla.get_image()
 check(layout.get_size()==Vector2i(2048,1152) and layout.get_pixel(1024,500).a<.01 and layout.get_pixel(120,995).a>.95,"Composición original transparente y paneles conservados")
 var im=hud.face.get_image()
 for i in 12:
  var o=Vector2i((i%4)*400,(i/4)*350)
  check(im.get_pixelv(o).a<.01 and im.get_pixelv(o+Vector2i(200,172)).a>.9,"Transparencia y cara "+str(i))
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
