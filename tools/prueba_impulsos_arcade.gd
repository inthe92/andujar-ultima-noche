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
  var inicio:Vector3=row.p
  # Cada dirección se determina en el instante de activación, incluso
  # cuando la velocidad previa apunta hacia el lado contrario.
  for yaw in [0.,PI*.5,PI]:
   for axes in [Vector2(0,-1),Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(.6,-.6)]:
    p.p=inicio;p.v=Vector3(0,0,2);p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
    var movimiento=inp.duplicate();movimiento.axes=axes;movimiento.dir=Vector2(yaw,0)
    var esperado=Vector3(axes.x,0,axes.y).rotated(Vector3.UP,-yaw).normalized()
    sim.step({1:movimiento},1./60.)
    check(p.v.normalized().dot(esperado)>.999 and p.vy>12., "Dirección %s, yaw %.2f en %s"%[axes,yaw,inicio])
  p.p=inicio;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  sim.step({1:inp},1./60.)
  check(p.v.length()<.001 and p.vy>12.,"En reposo: salto vertical")
  p.p=inicio;p.v=Vector3.LEFT*3.;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  sim.step({1:inp},1./60.)
  check(p.v.normalized().dot(Vector3.LEFT)>.999,"Sin entrada se conserva la inercia")
  # Se elige una trayectoria despejada solo para medir el vuelo completo.
  var dir=Vector3.ZERO
  for a in range(12):
   var angle=TAU*float(a)/12.
   var candidate=Vector3(cos(angle),0,sin(angle))
   if saltos.seguro(inicio,candidate):dir=candidate;break
  check(dir!=Vector3.ZERO,"Hay trayectoria despejada")
  var movimiento=inp.duplicate();movimiento.axes=Vector2(dir.x,dir.z)
  p.p=inicio;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  var max_y=0.;var tocado=false;var bloqueado=false;var vuelo=0
  for i in 150:
   p.safe=20.
   sim.step({1:movimiento if i==0 else inp},1./60.)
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
  sim.step({1:inp},1./60.)
  var steer=inp.duplicate();steer.axes=Vector2(1.,0.)
  for i in 15:
   p.safe=20.
   sim.step({1:steer},1./60.)
  check(p.v.x>.3,"Dirección ajustable durante el vuelo")
  # Un acceso cerrado bloquea incluso el salto dirigido hacia él.
  var perfil_anterior=sim.level.arcade_limite_perfil
  var limite_anterior=sim.level.arcade_limite_z
  sim.level.arcade_limite_perfil=PackedVector2Array()
  sim.level.arcade_limite_z=row.p.z+2.
  p.p=row.p;p.v=Vector3.ZERO;p.vy=0.;p.impulso_cool=0.;p.impulso_aire=false
  var hacia_barrera=inp.duplicate();hacia_barrera.axes=Vector2(0,1)
  var cruzado=false;var salto=false
  for i in 90:
   p.safe=20.
   sim.step({1:hacia_barrera},1./60.)
   salto=salto or p.vy>10.
   cruzado=cruzado or p.p.z>sim.level.arcade_limite_z-.33
  check(salto and not cruzado,"Impulso hacia un acceso cerrado no atraviesa la barrera")
  sim.level.arcade_limite_perfil=perfil_anterior
  sim.level.arcade_limite_z=limite_anterior

 # Captura real opcional, solo si hay renderizador.
 if DisplayServer.get_name()!="headless" and not saltos.pads.is_empty():
  var row=saltos.pads[0]
  g.hud.hide()
  g.pos=row.p-Vector3.FORWARD*3.1
  g.yaw=0.
  g.pitch=-.35
  g.update_view()
  for i in 18:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-impulso.png")
 print("IMPULSOS · ",errores," fallos")
 quit(errores)
