extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var fx=g.get_node("Atmosfera")
 check(fx.arcade_ligero and not fx.halos and not fx.environment.glow_enabled and not fx.environment.fog_enabled and not fx.niebla_rasante,"Sin halos, bloom ni niebla")
 check(is_equal_approx(fx.environment.adjustment_brightness,.78) and is_equal_approx(fx.environment.ambient_light_energy,.24) and not fx.environment.ssao_enabled and fx.post_rect==null,"Noche menos luminosa con el ajuste integrado, sin post adicional")
 check(fx.proximas==null and not fx.is_processing(),"Sin focos, sombras dinámicas ni reconstrucción de iluminación en cada frame")
 var fuego=0
 for n in g.find_children("*","Sprite3D",true,false):
  if n.get_script() and "hoguera_volumen.gd" in n.get_script().resource_path:
   if n.fuego_arcade and not n.volumen.visible and not n.fuego.visible:fuego+=1
 check(fuego==45,"45 hogueras baratas, sin raymarch ni partículas volumétricas")
 var dry=0;var facade=0
 for m in g.city.material.values():
  if m is ShaderMaterial and m.shader.resource_path.ends_with("pavimento_seco.gdshader"):dry+=1
  if m is ShaderMaterial and m.shader.resource_path.ends_with("fachada.gdshader"):
   if float(m.get_shader_parameter("interiores"))==0. and float(m.get_shader_parameter("reflejo_cristales"))==0.:facade+=1
 check(dry>=3 and facade>=3,"Pavimentos secos y ventanas sin interiores/reflejos calculados")
 check(int(ProjectSettings.get_setting("application/run/max_fps",0))==0 and is_equal_approx(float(ProjectSettings.get_setting("rendering/scaling_3d/scale")),.75),"Sin límite de FPS, escala 3D 75%")
 var t=Time.get_ticks_usec()
 for i in 200:
  var e={"id":10000+i,"k":i%3,"life":0,"death":2 if i%4==0 else 0,"flash":.1,"cut":false}
  var pos=g.pos+Vector3((i%10)*.22,0,int(i/10)*.24)
  g.carnage.impact(g,e,pos)
 var ms=(Time.get_ticks_usec()-t)/1000.
 print("200 BAJAS · ",ms," ms, ",g.carnage.pieces.size()," partículas, ",g.carnage.remains.size()," restos, ",g.carnage.get_child_count()," nodos")
 check(g.carnage.pieces.size()<=48 and g.carnage.remains.size()<=36 and g.carnage.get_child_count()<=84,"Piscina acotada tras 200 bajas")
 g.queue_free();await process_frame
 print("ARCADE RENDIMIENTO · ",errores," fallos")
 quit(errores)
