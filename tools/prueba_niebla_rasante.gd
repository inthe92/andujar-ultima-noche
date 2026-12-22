extends SceneTree
# Godot --headless --path . --script res://tools/prueba_niebla_rasante.gd -- --centro --visita
var fallos:=0
func _initialize():run.call_deferred()
func comprobar(ok:bool,detalle:String):
 if not ok:
  fallos+=1
  push_error(detalle)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.automatic=true;g.muted=true;g.state="play"
 g.hud.hide()
 await process_frame
 await process_frame
 var fx=g.get_node("Atmosfera")
 var r=fx.rasante
 comprobar(is_instance_valid(r),"Niebla rasante inicializada")
 if not is_instance_valid(r):quit(1);return
 comprobar(r.visible and r.mesh is QuadMesh,"Una única superficie")
 comprobar(r.get_parent()==g.city.cam,"Ligada a la cámara sin modificar la cámara")
 comprobar(r.material.get_shader_parameter("calor")==g.city.heat,"Textura de luz compartida")
 comprobar(fx.altura_rasante<1.4 and fx.altura_rasante>0.3,"Altura inferior a los ojos")
 comprobar(fx.environment.fog_depth_begin==5. and fx.environment.fog_depth_end==48.,"Niebla de distancia intacta")
 for row in [[512,4],[1024,6],[2048,8]]:
  root.positional_shadow_atlas_size=row[0]
  r.actualizar()
  comprobar(r.material.get_shader_parameter("pasos")==row[1],"Muestras según perfil")
 fx.niebla_rasante=false;r.actualizar();comprobar(not r.visible,"Desactivable")
 fx.niebla_rasante=true;r.actualizar();comprobar(r.visible,"Reactivable")
 root.positional_shadow_atlas_size=1024
 r.actualizar()
 print("NIEBLA RASANTE · ",fallos," fallos · altura ",fx.altura_rasante," · densidad ",fx.densidad_rasante)
 if DisplayServer.get_name()!="headless":
  for row in [["ollerias",534,610,-.76,-.10],["plaza",512,531,-2.49,-.10],["valenciana",562,510,-2.6,-.035],["jardines",513,476,-2.53,-.075],["ambulancias",538,606,2.38,-.16]]:
   g.pos=g.district.place([row[1],row[2]])
   g.yaw=row[3];g.pitch=row[4];g.update_view()
   for opcion in [false,true]:
    fx.niebla_rasante=opcion
    r.actualizar()
    for i in range(10):await RenderingServer.frame_post_draw
    root.get_texture().get_image().save_png("/tmp/mountains-niebla-"+row[0]+("-con" if opcion else "-sin")+".png")
  if "--medir" in OS.get_cmdline_user_args():
   Engine.max_fps=0
   DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
   var comparacion:Dictionary={false:[],true:[]}
   for row in [["Ollerias",534,610,-.76,-.10],["Plaza",512,531,-2.49,-.10]]:
    g.pos=g.district.place([row[1],row[2]])
    g.yaw=row[3];g.pitch=row[4];g.update_view()
    for opcion in [false,true,true,false]:
     fx.niebla_rasante=opcion;r.actualizar()
     for _i in range(20):await RenderingServer.frame_post_draw
     var ultimo=Time.get_ticks_usec()
     for _i in range(50):
      await RenderingServer.frame_post_draw
      var ahora=Time.get_ticks_usec()
      comparacion[opcion].append((ahora-ultimo)/1000.)
      ultimo=ahora
   for opcion in [false,true]:
    var tiempos=comparacion[opcion];tiempos.sort()
    print("BRUMA ",opcion," mediana ms ",tiempos[tiempos.size()/2]," p95 ",tiempos[int(tiempos.size()*.95)])
 g.queue_free()
 await process_frame
 quit(fallos)
