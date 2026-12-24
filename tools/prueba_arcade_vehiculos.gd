extends SceneTree
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1

# Se mueve el jugador real con las mismas entradas y pasos de tiempo que F5.
# Al llegar sobre la plataforma se suelta la dirección para comprobar
# frenado aéreo y aterrizaje con el control normal.
func saltar(sim,p,objetivo:Vector3)->Dictionary:
 var dir=(objetivo-p.p);dir.y=0.;dir=dir.normalized()
 var yaw=atan2(dir.x,-dir.z)
 p.dir=Vector2(yaw,0.);p.v=dir*2.75;p.vy=0.;p.impulso_cool=99.;p.impulso_aire=false
 var inicio=p.p
 var altura=0.;var bloques=0;var entro=false
 var inp={"axes":Vector2(0,-1),"dir":p.dir,"fire":false,"jump":true,"fast":false,"gun":0,"reload":false}
 for i in 100:
  if i>0:inp.jump=false
  p.safe=99.
  if entro or Vector2(p.p.x-objetivo.x,p.p.z-objetivo.z).length()<.62:
   entro=true;inp.axes=Vector2.ZERO
  sim.step({1:inp},1./60.)
  altura=maxf(altura,p.p.y-inicio.y)
  if sim.level.blocked(p.p,.28):bloques+=1
  if i>6 and p.vy==0.:break
 return {"ok":absf(p.p.y-objetivo.y)<.13 and bloques==0 and inicio.y+.35<p.p.y and p.p.distance_to(objetivo)<2.1,"altura":altura,"final":p.p,"bloques":bloques}

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var level=sim.level;var p=sim.players[1]
 d.zonas.zona=4;d.zonas.aplicar(d)
 var plataformas:Array=level.plataformas_vehiculos
 check(plataformas.size()==26 and g.get_meta("arcade_vehiculos_reordenados")=={"retirados":10,"movidos":1},"26 plataformas conservadas, diez obstáculos redundantes retirados y uno recolocado")
 var tipos={};var verificadas=0;var ejemplo={}
 for row in plataformas:
  var veh:Node3D=row.vehiculo
  var capo:Vector3=veh.to_global(row.capo)
  var techo:Vector3=veh.to_global(row.techo)
  if absf(level.surface(capo.x,capo.z,capo.y+.05)-capo.y)>.13:continue
  if absf(level.surface(techo.x,techo.z,techo.y+.05)-techo.y)>.13:continue
  if level.blocked(techo+Vector3.UP*.03,.28):continue
  verificadas+=1
  if tipos.has(row.tipo):continue
  # Busca un costado libre junto al capó, sin mover el vehículo original.
  var lateral=veh.global_transform.basis.z.normalized()
  var ancho:float=veh.get_node("Barrera/Limite").shape.size.z*.5
  for signo in [-1.,1.]:
   var inicio=capo+lateral*(ancho+.58)*signo
   inicio.y=level.surface(inicio.x,inicio.z,0.)
   if level.blocked(inicio,.38):continue
   if not level.blocked(Vector3(capo.x,inicio.y,capo.z),.28):continue
   p.p=inicio;p.v=Vector3.ZERO;p.vy=0.;p.safe=99.;sim.enemies.clear()
   var paso=saltar(sim,p,capo)
   if not paso.ok:print("Intento ",row.tipo," capó ",paso);continue
   var segundo=saltar(sim,p,techo)
   if not segundo.ok:print("Intento ",row.tipo," techo ",segundo);continue
   tipos[row.tipo]=true
   print("OK ",row.tipo," capó ",paso.final," techo ",segundo.final)
   if ejemplo.is_empty():ejemplo={"p":p.p,"yaw":p.dir.x}
   # Al bajarse recupera la altura normal bajo gravedad.
   var arriba:Vector3=p.p
   var aterrizo=false
   for salir in [lateral*signo,-lateral*signo,veh.global_transform.basis.x.normalized(),-veh.global_transform.basis.x.normalized()]:
    p.p=arriba;p.vy=0.
    var yaw=atan2(salir.x,-salir.z)
    p.v=salir*4.8;p.dir=Vector2(yaw,0.)
    var inp={"axes":Vector2(0,-1),"dir":p.dir,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
    for tick in 90:
     p.safe=99.;sim.step({1:inp},1./60.)
     if p.p.y<.2 and p.vy==0.:break
    if p.p.y<.2 and p.vy==0. and not level.blocked(p.p,.28):aterrizo=true;break
   check(aterrizo,"Baja del "+row.tipo+" y aterriza sin atravesarlo")
   break
 check(verificadas>=24,"Capó y techo coinciden con superficies de %d vehículos"%verificadas)
 check(tipos.size()==5,"Subida real en dos saltos a los cinco tipos: "+str(tipos.keys()))
 if DisplayServer.get_name()!="headless" and not ejemplo.is_empty():
  p.p=ejemplo.p;g.reflect();g.yaw=ejemplo.yaw;g.pitch=-.25;g.update_view();g.arcade_hud.mostrar_fps=false;g.hud.queue_redraw()
  for frame in 15:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-vehiculo-plataforma.png")
 g.queue_free();await process_frame;print("ARCADE VEHÍCULOS · ",errores," fallos");quit(errores)
