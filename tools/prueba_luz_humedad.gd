extends SceneTree
# Godot --headless --path . --script res://tools/prueba_luz_humedad.gd -- --centro --visita
var fallos:=0

func _initialize():run.call_deferred()

func comprobar(condicion:bool,detalle:String):
 if not condicion:
  fallos+=1
  push_error(detalle)

func activos(controller)->int:
 return controller.focos.filter(func(n):return n.visible).size()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 await process_frame
 await process_frame
 var fx=g.get_node("Atmosfera")
 var pool=fx.proximas
 comprobar(is_instance_valid(pool),"El gestor de luces no arrancó")
 if not is_instance_valid(pool):quit(1);return
 comprobar(pool.focos.size()==2,"Dos focos reutilizables")
 comprobar(pool.materiales.size()==4,"Asfalto, mármol, baldosa y adoquín")
 comprobar(pool.fuentes.filter(func(p):return p.is_in_group("farola_ollerias")).size()==31 and pool.fuentes.filter(func(p):return p.is_in_group("farol_soportal")).size()==5,"31 postes y cinco faroles de soportal registrados")
 var poste=pool.fuentes[0]
 var puntos=g.district.reachable.filter(func(p):return p.distance_to(poste.global_position)>4. and p.distance_to(poste.global_position)<8. and g.district.visible(p+Vector3.UP*1.6,poste.luz.global_position))
 if puntos.is_empty():puntos=g.district.reachable
 g.pos=puntos[0]
 var dir=poste.global_position-g.pos
 g.yaw=atan2(dir.x,-dir.z)
 g.pitch=-.10
 g.update_view()
 root.positional_shadow_atlas_size=1024
 pool.espera=0.
 pool.actualizar(.35,g.city.cam)
 comprobar(activos(pool)==1,"Solo un foco en calidad media")
 comprobar(pool.focos.filter(func(n):return n.visible and n.shadow_enabled).size()==1,"Sombra real en calidad media")
 comprobar(not pool.activadas.is_empty(),"Casters próximos asignados")
 for mat in pool.materiales:
  comprobar(mat.get_shader_parameter("humedad")>.5,"Humedad en material")
  var a:Vector4=mat.get_shader_parameter("foco_0")
  var b:Vector4=mat.get_shader_parameter("foco_1")
  comprobar(maxf(a.w,b.w)>.0,"Uniformes de foco activos")
 print("Focos medios: ",activos(pool)," · mallas de sombra: ",pool.activadas.size())
 var apagada=pool.asignadas.filter(func(n):return is_instance_valid(n))[0]
 var color:Color=apagada.modulate
 apagada.modulate=Color(.025,.025,.025)
 pool.espera=0.
 pool.actualizar(.35,g.city.cam)
 comprobar(not pool.asignadas.has(apagada),"El apagón retira la luz activa")
 comprobar(is_zero_approx(pool.potencia(apagada)),"El apagón apaga el reflejo correspondiente")
 apagada.modulate=color
 root.positional_shadow_atlas_size=2048
 pool.espera=0.
 pool.actualizar(.35,g.city.cam)
 comprobar(activos(pool)<=2,"Máximo dos focos en calidad alta")
 root.positional_shadow_atlas_size=512
 pool.espera=0.
 pool.actualizar(.35,g.city.cam)
 comprobar(activos(pool)<=1 and pool.focos.all(func(n):return not n.shadow_enabled),"Ahorro sin sombras reales")
 comprobar(pool.activadas.is_empty(),"Restauración de cast_shadow en ahorro")
 fx.luces_reales=false
 fx.humedad_pavimento=0.
 pool.espera=0.
 pool.actualizar(.4,g.city.cam)
 comprobar(activos(pool)==0,"Interruptor de focos")
 comprobar(pool.materiales.all(func(m):return is_zero_approx(m.get_shader_parameter("humedad"))),"Interruptor de humedad")
 fx.luces_reales=true
 fx.humedad_pavimento=.78
 root.positional_shadow_atlas_size=1024
 pool.espera=0.
 pool.actualizar(.35,g.city.cam)
 print("ILUMINACIÓN Y HUMEDAD · ",fallos," fallos · ",pool.materiales.size()," materiales")
 if DisplayServer.get_name()!="headless":
  # Comparación de la misma cámara en dos calles.
  for row in [["ollerias",538,606,2.38,-.16],["sur",534,610,-.76,-.13],["constitucion",512,531,-2.49,-.13],["postes",0,0,g.yaw,-.18]]:
   if row[0]!="postes":g.pos=g.district.place([row[1],row[2]])
   else:g.pos=puntos[0]
   g.yaw=row[3]
   g.pitch=row[4]
   g.update_view()
   g.hud.queue_redraw()
   for opcion in [false,true]:
    fx.luces_reales=opcion
    fx.humedad_pavimento=.78 if opcion else 0.
    pool.espera=0.
    pool.actualizar(.5,g.city.cam)
    for _i in range(6):await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("/tmp/mountains-luz-"+row[0]+("-nueva" if opcion else "-base")+".png")
  if "--verificar-sombra" in OS.get_cmdline_user_args():
   # Sonda temporal: no se escribe al mapa. Una caja opaca entre la farola y
   # el pavimento demuestra que la luz es capaz de proyectar una sombra real.
   # Elegir un punto libre cuya farola más cercana esté entre 5 y 8 m.
   var encontrado=false
   for candidate in g.district.reachable:
    var cercana:Node3D=null
    var best:=INF
    for f in pool.fuentes:
     var d:float=f.global_position.distance_to(candidate)
     if d<best:best=d;cercana=f
    if best<5.5 or best>8. or not g.district.visible(candidate+Vector3.UP*1.3,cercana.luz.global_position.move_toward(candidate+Vector3.UP*1.3,.3)):continue
    g.pos=candidate
    encontrado=true
    break
   comprobar(encontrado,"Posición de sonda")
   pool.asignadas.assign([null,null])
   pool.espera=0.
   g.update_view()
   pool.actualizar(.5,g.city.cam)
   var luz=pool.focos.filter(func(n):return n.visible)[0]
   var foco:Vector3=luz.global_position
   var eje:Vector3=(g.pos-foco).slide(Vector3.UP).normalized()
   var p:Vector3=Vector3(foco.x,0.,foco.z)+eje*2.7
   var mirar:Vector3=p-g.pos
   g.yaw=atan2(mirar.x,-mirar.z)
   g.pitch=-.22
   g.update_view()
   print("Sonda cámara ",g.pos," luz ",foco," caja ",p)
   var sonda=MeshInstance3D.new()
   sonda.mesh=BoxMesh.new()
   sonda.mesh.size=Vector3(.6,1.4,.6)
   sonda.position=p+Vector3.UP*.7
   g.add_child(sonda)
   sonda.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
   for sombra in [false,true]:
    fx.sombras_cercanas=sombra
    pool.espera=0.
    pool.actualizar(.5,g.city.cam)
    for _i in range(8):await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("/tmp/mountains-luz-sonda-"+("con" if sombra else "sin")+".png")
 g.queue_free()
 await process_frame
 quit(fallos)
