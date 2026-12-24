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
 var farolas:Dictionary=g.get_meta("arcade_farolas_2d",{})
 check(farolas.get("cantidad",0)==38 and farolas.get("tris_antes",0)>2500000 and farolas.get("tris_despues",0)==76,"38 luminarias: sprites 2D en vez de geometría de alto coste")
 var farolas_ok=0
 for grupo in ["farola_ollerias","aplique_ollerias","farol_soportal"]:
  for item in get_nodes_in_group(grupo):
   if not g.is_ancestor_of(item) or not item.has_meta("arcade_farola_2d"):continue
   var m=item.get_node_or_null("Modelo/Mesh")
   var sprite=item.get_node_or_null("Modelo/Farola2DArcade")
   if m!=null and m.mesh==null and sprite is Sprite3D and sprite.texture!=null:farolas_ok+=1
 check(farolas_ok==38,"Sprites conservan nodos originales; mallas liberadas de la instancia")
 check(g.sombras_arcade!=null and g.sombras_arcade.multimesh.mesh.get_surface_count()==1,"Un lote de sombras para toda la horda")
 var visibles=0
 for i in g.sprites.size():
  g.sprites[i][1].visible=(i%3!=0)
  if g.sprites[i][1].visible:visibles+=1
 g.actualizar_sombras_arcade(g.sprites.size())
 check(g.sombras_arcade.multimesh.visible_instance_count==visibles,"Lote incluye exactamente las sombras activas")
 g.actualizar_sombras_arcade(0)
 check(g.sombras_arcade.multimesh.visible_instance_count==0,"Lote limpia sombras cuando no quedan enemigos")
 check(g.vista_armas.find_children("*","Light3D",true,false).is_empty(),"Las armas 2D no crean dos luces de respaldo al inicio")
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
