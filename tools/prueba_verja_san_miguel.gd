extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play";g.hud.hide()
 var level=g.district
 var folder=g.get_node("Centro/VerjaSanMiguel")
 var pilares=0
 var tris=0
 var mat:ShaderMaterial
 for item in folder.get_children():
  check(item is MeshInstance3D and item.is_in_group("verja_san_miguel_3d"),"Murete real "+str(item.name))
  if not item is MeshInstance3D:continue
  var variant=item.scene_file_path
  if variant.contains("DosPilares"):pilares+=2
  elif variant.contains("Izquierda") or variant.contains("Derecha"):pilares+=1
  tris+=item.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()/3
  check(item.mesh.get_aabb().size.z>.34 and item.mesh.get_aabb().size.y>1.,"Espesor piedra y barrotes")
  check(item.has_node("Barrera/Limite") and level.blocked(item.global_position,.18),"Colisión en tramo "+item.name)
  if mat==null:mat=item.material_override
  check(item.material_override==mat,"Material único y compartido")
 check(folder.get_child_count()==40 and pilares==27,"40 tramos y 27 pilares")
 check(mat.get_shader_parameter("heat")!=null,"Iluminación del mapa")
 for pair in [["Forja07","Forja08"],["Forja11","Forja12"],["Forja22","Forja23"],["Forja26","Forja27"],["Forja30","Forja31"],["Forja33","Forja34"]]:
  var a=folder.get_node(pair[0]);var b=folder.get_node(pair[1])
  var mid=(a.global_position+b.global_position)*.5
  check(not level.blocked(mid,.25),"Entrada existente libre "+str(pair))
 print("VERJA SAN MIGUEL · ",folder.get_child_count()," tramos · ",pilares," pilares · ",tris," triángulos · ",errores," fallos")
 if DisplayServer.get_name()=="headless" or errores>0:quit(errores);return
 var views=[
  ["curva",Vector3(-23,0,72),Vector3(-17,0.65,75)],
  ["detalle",Vector3(-15,0,67.1),Vector3(-13.1,.56,70.5)],
  ["entrada",Vector3(-3.3,0,68.3),Vector3(1.7,.86,75.8)],
  ["trasera",Vector3(-11,0,92),Vector3(-16.5,.65,87.6)]]
 for row in views:
  var eye:Vector3=row[1];var target:Vector3=row[2]
  g.pos=eye;g.pos.y=level.surface(eye.x,eye.z,0.)
  var d=target-g.pos-Vector3.UP*1.58
  g.yaw=atan2(d.x,-d.z);g.pitch=atan2(d.y,Vector2(d.x,d.z).length())
  g.update_view();g.camera.position.y=g.pos.y+1.58;g.camera.fov=65.
  for j in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/mountains-verja-"+row[0]+".png")
  if row[0]=="detalle":
   var fx=g.get_node("Atmosfera");fx.niebla_rasante=false;fx.rasante.actualizar()
   for j in 8:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/mountains-verja-inspeccion.png")
   fx.niebla_rasante=true;fx.rasante.actualizar()
 quit(errores)
