extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func foto(tag:String):
 if DisplayServer.get_name()=="headless":return
 for i in 5:await RenderingServer.frame_post_draw
 check(root.get_texture().get_image().save_png("/tmp/mountains-caballo-"+tag+".png")==OK,"Captura "+tag)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.begin();g.muted=true;g.automatic=true
 var caballos=get_nodes_in_group("caballo_3d")
 if g.arcade_mode:
  check(caballos.is_empty(),"Arcade retira caballos decorativos")
  print("CABALLOS · Para auditar las ocho mallas de Historia, ejecutar -- --centro --visita")
  g.queue_free();await process_frame;quit(errores);return
 check(caballos.size()==8,"Ocho caballos sustituidos en Historia")
 var marrones=0;var tordos=0
 for c in caballos:
  check(c is MeshInstance3D and c.mesh!=null and c.find_children("*","Sprite3D",true,false).all(func(n):return n.name=="SombraContacto"),"Malla real: "+str(c.name))
  var box=c.mesh.get_aabb()
  check(box.size.x>2.7 and box.size.x<3.4 and box.size.y>.65 and box.position.y>=-.008,"Escala y apoyo correctos")
  var cruces=0
  var vs=c.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  for i in range(0,vs.size(),3):
   var v:Vector3=vs[i]
   if g.district.blocked(c.to_global(v),.07):cruces+=1
  check(cruces==0,"Volumen fuera de obstáculos: "+str(c.name))
  if str(c.name).begins_with("CaballoCastano"):marrones+=1
  else:tordos+=1
 check(marrones==4 and tordos==4,"Dos pelajes, cuatro instancias de cada uno")
 if DisplayServer.get_name()!="headless":
  g.hud.hide()
  var fx=g.get_node("Atmosfera")
  for n in ["CaballoTordo3","CaballoCastano4","CaballoTordo4"]:
   var c=g.get_node(n)
   var at=c.global_position
   var ojo=at+Vector3(1.0,1.35,2.8)
   for ang in [1.1,-1.1,2.2,-2.2,0.,3.14]:
    var candidato=at+Vector3(cos(ang),0.,sin(ang))*2.8+Vector3.UP*1.35
    if not g.district.blocked(candidato,.24) and g.district.visible(candidato,at+Vector3.UP*.38):ojo=candidato;break
   g.pos=ojo-Vector3.UP*1.35
   g.camera.position=ojo
   g.camera.look_at(at+Vector3.UP*.35)
   fx._process(.016)
   await foto(n)
  # Vista de estudio de los mismos recursos importados; sin tocar el mapa.
  g.queue_free();await process_frame
  var studio=Node3D.new();root.add_child(studio)
  var env=WorldEnvironment.new();env.environment=Environment.new()
  env.environment.background_mode=Environment.BG_COLOR
  env.environment.background_color=Color("#282b30")
  env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
  env.environment.ambient_light_color=Color("#c8d0d5");env.environment.ambient_light_energy=.25
  studio.add_child(env)
  var suelo=MeshInstance3D.new();var box=BoxMesh.new();box.size=Vector3(9.,.1,8.);suelo.mesh=box;suelo.position.y=-.052
  var mat=StandardMaterial3D.new();mat.albedo_color=Color("#393735");mat.roughness=.92;suelo.material_override=mat;studio.add_child(suelo)
  for n in ["CaballoCastano","CaballoTordo"]:
   var c=load("res://noche/atrezzo/Restos/"+n+".tscn").instantiate()
   studio.add_child(c);c.position=Vector3(0.,0.,-1.35 if n=="CaballoCastano" else 1.30)
   c.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
   var negro=Image.create_empty(2,2,false,Image.FORMAT_RGBA8);negro.fill(Color.BLACK)
   c.material_override=c.material_override.duplicate();c.material_override.set_shader_parameter("heat",ImageTexture.create_from_image(negro))
  for pos in [Vector3(-3.2,4.0,3.8),Vector3(3.2,3.6,-2.8)]:
   var luz=OmniLight3D.new();luz.position=pos;luz.light_color=Color("#ffddba") if pos.x<0 else Color("#c8dcff");luz.light_energy=1.65;luz.omni_range=10.;luz.shadow_enabled=true;studio.add_child(luz)
  var cam=Camera3D.new();studio.add_child(cam);cam.current=true
  cam.position=Vector3(-2.2,3.8,4.0);cam.look_at(Vector3(0,.35,0));cam.fov=49.
  await foto("estudio")
  studio.queue_free()
 else:g.queue_free()
 print("CABALLOS · ",errores," fallos")
 await process_frame;quit(errores)
