extends SceneTree
var errores=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func libre(g:Node3D,p:Vector3)->bool:
 var shape=CapsuleShape3D.new();shape.radius=.29;shape.height=1.65
 var q=PhysicsShapeQueryParameters3D.new();q.shape=shape;q.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.85);q.exclude=[g.player.get_rid()]
 return g.get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()
func run():
 var city=load("res://noche/centro.tscn").instantiate()
 root.add_child(city)
 city.set_process(false);city.set_physics_process(false);city.automatic=true
 city.state="play";city.tour=true;city.pos=city.entrada_san_miguel()
 var before:Vector3=city.pos
 check(not city.district.blocked(before,.30),"Entrada accesible desde la plaza")
 check(city.abrir_san_miguel(),"Entrada a la iglesia desde modo visita")
 check(city.process_mode==Node.PROCESS_MODE_DISABLED,"Simulacion exterior suspendida")
 var overlay=city.san_miguel_overlay
 var vp:SubViewport=overlay.get_node("Interior/MundoIglesia")
 var g=vp.get_node("SanMiguel")
 g.activa=false;g.set_physics_process(false)
 if g.aviso:g.aviso.hide()
 for i in 4:await physics_frame
 # Eje principal y pasos a las capillas, sin colisiones fantasma.
 for i in 64:
  var z=17.-i*.5
  check(libre(g,Vector3(0,0,z)),"Paso nave central z="+str(z))
 for i in 62:
  var z=17.-i*.5
  check(libre(g,Vector3(-7.3,0,z)),"Paso nave lateral")
 for j in [Vector2(-16.2,-16.3),Vector2(-7.3,-15.0),Vector2(6.1,-15.0),Vector2(12.80,-16.0)]:
  for i in 14:
   var x=lerpf(-9.0,j.y,float(i)/13.)
   check(libre(g,Vector3(x,0,j.x)),"Paso capilla lateral")
 for i in 33:
  var z=-18.7-i*.59
  check(libre(g,Vector3(7.10,0,z)),"Paso sacristía")
 check(not libre(g,Vector3(-2.70,0,15.75)),"Banco sólido")
 check(g.get_node("PilaresCompuestos/Colisiones").get_child_count()==20,"Diez pilares con dos colisiones")
 check(g.has_node("PresbiterioYRetablo") and g.has_node("Sacristia") and g.has_node("CapillaBautismal"),"Planta con anexos")
 var llamas:MeshInstance3D=g.get_node("VelasDelPasillo/Llamas42")
 check(llamas.mesh.get_aabb().size.z>32.0,"Llamas reales en las dos filas, no en el origen")
 check(llamas.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()==42*3*8*6,"42 llamas de geometría real agrupadas")
 check(g.velas_luz.size()==12,"Doce luces nativas económicas para las velas")
 check(g.get_node("IluminacionDePilares").get_children().filter(func(n):return n is SpotLight3D).size()==8,"Ocho baños cálidos de piedra")
 print("SAN MIGUEL · nave principal, laterales, capillas, sacristía y vuelta a la plaza · ",errores," fallos")
 if DisplayServer.get_name()!="headless":
  g.cam.global_position=Vector3(0,1.65,13.3);g.cam.look_at(Vector3(0,4.0,-20.3))
  for i in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/sanmiguel-entrada-real.png")
  g.cam.global_position=Vector3(0,1.65,-9.);g.cam.look_at(Vector3(0,4.0,-21.5))
  for i in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/sanmiguel-retablo-real.png")
 g.cerrar()
 await process_frame
 await process_frame
 check(city.pos.is_equal_approx(before),"Retorno exacto a la posición exterior")
 check(city.san_miguel_overlay==null,"Interior cerrado sin cambiar escena principal")
 await process_frame
 quit(errores)
