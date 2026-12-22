extends SceneTree
# Comprueba los materiales de todas las instancias y captura antes/después.
var fallos:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:fallos+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 for i in 8:await process_frame
 var materiales={}
 var overrides=[]
 var arboles=0
 var contenedores=0
 var hojas=0
 for n in get_nodes_in_group("modelo_3d_sustituto"):
  if not g.is_ancestor_of(n):continue
  if n.familia==4:contenedores+=1
  else:arboles+=1
  for mesh in n.modelo.find_children("*","MeshInstance3D",true,false):
   for j in mesh.mesh.get_surface_count():
    var old=mesh.mesh.surface_get_material(j) as StandardMaterial3D
    var m=mesh.get_surface_override_material(j) as ShaderMaterial
    check(m!=null,"Iluminación "+str(n.name)+" "+str(j))
    if m==null:continue
    check(m.get_shader_parameter("atlas")==old.albedo_texture,"Textura original")
    check(m.get_shader_parameter("heat")==g.city.heat,"Usa el mapa de luz existente")
    if old.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
     hojas+=1
     check(m.shader.resource_path.ends_with("luz_atrezzo_follaje.gdshader") and is_equal_approx(m.get_shader_parameter("recorte"),old.alpha_scissor_threshold),"Recorte original en follaje")
    else:check(m.shader.resource_path.ends_with("luz_atrezzo_solido.gdshader"),"Superficie opaca")
    materiales[m]=true
    overrides.append([mesh,j,m])
 check(arboles==47 and contenedores==4,"51 modelos existentes")
 check(hojas==47,"47 copas recortadas")
 check(materiales.size()<20,"Materiales compartidos")
 print("LUZ ATREZZO · ",arboles," árboles · ",contenedores," contenedores · ",hojas," copas · ",materiales.size()," materiales · ",fallos," fallos")
 if DisplayServer.get_name()=="headless":quit(fallos);return
 var vistas=[["arbol",Vector3(-1.3,0,-85.43),Vector3(-8.65,2.1,-87.28)],["contenedor",Vector3(4.52,0,-4.61),Vector3(4.2,.7,.39)],["arbol2",Vector3(-37.,0,80.),Vector3(-48.,2.2,83.)]]
 for row in vistas:
  g.pos=row[1];g.pos.y=g.district.surface(g.pos.x,g.pos.z,0.)
  var d:Vector3=row[2]-g.pos-Vector3.UP*1.65
  g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=g.pos.y+1.65;g.camera.fov=77.
  for enabled in [false,true]:
   for slot in overrides:slot[0].set_surface_override_material(slot[1],slot[2] if enabled else null)
   for i in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/mountains-luz-"+row[0]+("-on" if enabled else "-off")+".png")
 quit(fallos)
