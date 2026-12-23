extends SceneTree
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true
 g.begin()
 await process_frame
 var sim=g.sim
 # Prueba de plataformas de toda la ciudad tras comprar los accesos.
 sim.arcade.zonas.zona=4
 sim.arcade.zonas.aplicar(sim.arcade)
 var saltos=sim.impulsos
 check(saltos!=null and saltos.pads.size()>=4,"Plataformas en Arcade")
 if saltos==null:quit(1);return
 check(saltos.pads.all(func(row):return row.p.distance_to(sim.arcade.natal)>=4.),"Ninguna plataforma activa al nacer")
 saltos.montar(g.city)
 var p=sim.players[1]
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":4,"reload":false}
 for row in saltos.pads:
  p.p=row.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  var inicio=p.p
  var max_y=0.;var tocado=false;var bloqueado=false;var vuelo=0
  for i in 150:
   p.safe=20.
   sim.step({1:inp},1./60.)
   max_y=maxf(max_y,p.p.y-inicio.y)
   bloqueado=bloqueado or sim.level.blocked(p.p,.28)
   if p.p.y>inicio.y+.3:tocado=true
   if tocado and p.vy==0.:
    vuelo=i+1;break
  var dist=Vector2(p.p.x-inicio.x,p.p.z-inicio.z).length()
  check(tocado and max_y>3.1 and dist>8. and vuelo>50 and vuelo<90 and not bloqueado,"Vuelo %s -> %s, altura %.2f m, distancia %.2f m, %d ticks"%[inicio,p.p,max_y,dist,vuelo])
  p.p=inicio;p.v=Vector3.ZERO;p.vy=0.
  sim.step({1:inp},1./60.)
  check(p.vy==0.,"Cooldown impide rebotar de inmediato")
 if not saltos.pads.is_empty():
  var row=saltos.pads[0]
  p.p=row.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  var inicio=p.p
  sim.step({1:inp},1./60.)
  var steer=inp.duplicate()
  steer.axes=Vector2(1.,0.)
  steer.dir=Vector2(atan2(row.dir.x,-row.dir.z),0.)
  for i in 100:
   p.safe=20.
   sim.step({1:steer},1./60.)
   if p.vy==0.:break
  check(absf((p.p-inicio).dot(row.dir.cross(Vector3.UP)))>.4 and not sim.level.blocked(p.p,.28),"Dirección ajustable durante el vuelo")
 # Captura real opcional, solo si hay renderizador.
 if DisplayServer.get_name()!="headless" and not saltos.pads.is_empty():
  var row=saltos.pads[0]
  g.hud.hide()
  g.pos=row.p-row.dir*3.1
  g.yaw=atan2(row.dir.x,-row.dir.z)
  g.pitch=-.35
  g.update_view()
  for i in 18:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-impulso.png")
 print("IMPULSOS · ",errores," fallos")
 quit(errores)
