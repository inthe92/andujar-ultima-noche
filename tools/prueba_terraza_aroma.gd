extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 for i in 6:await process_frame
 var mesas=get_nodes_in_group("mesa_redonda_3d").filter(func(n):return g.get_node("Centro").is_ancestor_of(n))
 var sillas=get_nodes_in_group("silla_monobloc_3d").filter(func(n):return g.get_node("Centro").is_ancestor_of(n))
 check(mesas.size()==59 and sillas.size()==61,"120 muebles genéricos 3D del mapa")
 for item in mesas+sillas:
  check(item is MeshInstance3D and item.mesh is ArrayMesh and item.get_aabb().size.z>.4,"Malla con volumen: "+str(item.name))
  check(not item is Sprite3D and item.material_override.get_shader_parameter("heat")==g.city.heat,"Modelo y rebote compartido")
 for silla in sillas:
  var cercana:MeshInstance3D=null
  var menor=INF
  for mesa in mesas:
   if mesa.get_parent()!=silla.get_parent():continue
   var d=mesa.global_position.distance_squared_to(silla.global_position)
   if d<menor:menor=d;cercana=mesa
  if cercana:
   var dir=(cercana.global_position-silla.global_position).slide(Vector3.UP).normalized()
   check(dir.dot(silla.global_basis.z.normalized())>.99,"Silla orientada hacia mesa")
 if g.story_view:
  check(g.story_view.signs.size()==1,"Solo queda la barraca de churros")
  check(g.story_view.signs.all(func(n):return not n.scene_file_path.ends_with("BarracaDulces.tscn")),"DULCES retirado en Historia")
  check(g.story_view.floating.filter(func(n):return n is MeshInstance3D).size()==3,"Sillas flotantes también 3D")
 var signo=g.city.find_child("RotuloDulceAroma",true,false)
 check(signo!=null,"Rótulo de la cafetería conservado")
 print("TERRAZA AROMA · ",mesas.size()," mesas, ",sillas.size()," sillas · ",errores," fallos")
 if DisplayServer.get_name()!="headless" and signo:
  var p:Vector3=signo.global_position;var normal:Vector3=signo.global_basis.z;var u:Vector3=signo.global_basis.x
  print("ROTULO ",p," NORMAL ",normal)
  for j in 2:
   g.city.cam.global_position=Vector3(p.x,1.66,p.z)+normal*(6.1 if j==0 else 4.)+u*(-.4 if j==0 else -2.)
   g.city.cam.look_at(Vector3(p.x,1.47,p.z)+u*(-.35 if j==0 else -1.5),Vector3.UP)
   for i in 8:await RenderingServer.frame_post_draw
   check(root.get_texture().get_image().save_png("/tmp/mountains-terraza-aroma/terraza-"+str(j)+".png")==OK,"Captura")
 g.queue_free()
 await process_frame
 quit(errores)
