extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.hud.hide()
 g.begin()
 var level=g.district
 var acera=level.aceras
 var datos=acera.estadisticas
 check(datos.rampas==6,"Tres pasos, seis rebajes")
 check(level.detalles_pavimento.pasos_peatonales==3,"Pintura y rebajes alineados")
 var player=g.sim.players[1]
 g.sim.tour=true
 for paso in acera.cruces:
  var centro:Vector3=paso.p
  var n:Vector3=paso.n
  var u:Vector3=paso.u
  check(absf(acera.altura(centro)-acera.CALZADA)<.001,"Asfalto hundido "+paso.nombre)
  for lado in [-1.,1.]:
   var anterior=acera.CALZADA
   for i in 12:
    var q=centro+n*lado*(acera.R+float(i)*.08)
    var y=acera.altura(q)
    check(y>=anterior-.004 and y-anterior<.025,"Pendiente continua "+paso.nombre+str(i))
    anterior=y
   var normal=centro+u*2.1+n*lado*(acera.R+.18)
   check(acera.altura(normal)>acera.CALZADA+.09,"Bordillo alto fuera del rebaje "+paso.nombre)
  # Cruzar a pie, usando la simulación del juego en vez de teletransportar.
  var start=centro-n*3.35;var end=centro+n*3.35
  start.y=level.surface(start.x,start.z,0.)
  player.p=start;player.v=Vector3.ZERO;player.vy=0.;player.elevated=false
  var max_salto=0.
  var y0=start.y
  var alcanzado=false
  for i in range(360):
   var d=end-player.p
   if Vector2(d.x,d.z).length()<.13:alcanzado=true;break
   var cmd={"dir":Vector2(atan2(d.x,-d.z),0.),"axes":Vector2.UP,"jump":false,"fast":false,"fire":false,"reload":false,"gun":0}
   g.sim.step({1:cmd},1./60.)
   max_salto=maxf(max_salto,absf(player.p.y-y0));y0=player.p.y
  print("CRUCE ",paso.nombre," alcanzado ",alcanzado," · desnivel máximo por paso ",max_salto," · fin ",player.p)
  check(alcanzado and max_salto<.06,"Jugador atraviesa la rampa sin salto "+paso.nombre)
 print("ACERAS · ",datos," · ",errores," fallos")
 if DisplayServer.get_name()=="headless":quit(errores);return
 var i=0
 for paso in acera.cruces:
  var p:Vector3=paso.p;var u:Vector3=paso.u;var n:Vector3=paso.n
  for view in [[p-u*4.3+n*.76,p+n*1.6+u*.3+Vector3.UP*.15,1.35],[p+n*1.20+u*2.5,p+n*2.80+Vector3.UP*.16,1.05]]:
   var eye:Vector3=view[0]
   if level.blocked(eye,.25):eye=p-u*3.2
   g.pos=eye;g.pos.y=level.surface(eye.x,eye.z,0.)
   var d:Vector3=view[1]-g.pos-Vector3.UP*view[2]
   g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
   g.update_view();g.camera.position.y=g.pos.y+float(view[2]);g.camera.fov=83.
   for j in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/mountains-aceras-"+str(i)+".png");i+=1
 quit(errores)
