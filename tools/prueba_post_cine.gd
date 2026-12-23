extends SceneTree
# Ejecución de cámara fija para comparar el postprocesado sin cambiar la
# exposición, la ubicación, la niebla o la simulación del mapa.
var fallos:=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:fallos+=1
func foto(tag:String):
 if DisplayServer.get_name()=="headless":return
 for i in 5:await RenderingServer.frame_post_draw
 var f="/tmp/mountains-post-"+tag+".png"
 check(root.get_texture().get_image().save_png(f)==OK,"Captura "+tag)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.begin();g.muted=true;g.automatic=true
 var fx=g.get_node("Atmosfera")
 await process_frame;await process_frame
 check(fx.post_rect!=null and fx.post_rect.mouse_filter==Control.MOUSE_FILTER_IGNORE,"Postprocesado no intercepta controles")
 check(fx.post_rect.get_parent().layer==0 and g.hud.get_parent().layer==1,"HUD fuera del filtro")
 fx.aplicar_postprocesado(0)
 check(not fx.post_rect.visible and not fx.environment.ssao_enabled,"Desactivable")
 fx.aplicar_postprocesado(1,true)
 check(fx.post_rect.visible and not fx.environment.ssao_enabled,"Modo ahorro sin SSAO")
 fx.aplicar_postprocesado(2)
 check(fx.post_material.get_shader_parameter("dither_ps1")>.5,"PS1 opcional")
 fx.aplicar_postprocesado(1)
 check(is_zero_approx(fx.post_material.get_shader_parameter("dither_ps1")),"Cine sin cuantización")
 if RenderingServer.get_current_rendering_method()=="forward_plus":check(fx.environment.ssao_enabled,"Oclusión ambiental nativa en Forward+")
 if DisplayServer.get_name()!="headless":
  g.hud.hide()
  for row in [["ollerias",538,606,2.38,.05],["plaza",512,531,-2.49,.08],["correos",497,513,-2.56,.19],["miguel",471,454,1.63,.40]]:
   g.pos=g.district.place([row[1],row[2]])
   g.yaw=row[3];g.pitch=row[4];g.update_view()
   fx._process(.016)
   fx.set_process(false)
   fx.aplicar_postprocesado(0);await foto(row[0]+"-antes")
   fx.aplicar_postprocesado(1);await foto(row[0]+"-cine")
   if row[0]=="ollerias":fx.aplicar_postprocesado(2);await foto(row[0]+"-ps1")
  fx.aplicar_postprocesado(1)
 print("POST CINE · ",fallos," fallos")
 g.queue_free();await process_frame;quit(fallos)
