extends SceneTree
# --headless --path . --script res://tools/prueba_arbolado_y_contenedores_3d.gd -- --centro --visita
var fallos:=0
func comprobar(ok:bool,detalle:String):
 if not ok:fallos+=1;push_error(detalle)
func _initialize():run.call_deferred()
func capturar(g,at:Vector3,nombre:String,deseada:float):
 var level=g.district
 var puntos=level.reachable.filter(func(p):return p.distance_to(at)>deseada-2.0 and p.distance_to(at)<deseada+4.0 and level.visible(p+Vector3.UP*1.6,at+Vector3.UP*1.0))
 if puntos.is_empty():
  push_warning("No hay punto de vista despejado para "+nombre);return
 var p=puntos[0]
 var best=INF
 for q in puntos:
  var score=absf(q.distance_to(at)-deseada)+0.4*absf(q.x-at.x)
  if score<best:best=score;p=q
 g.pos=p
 var dir=at-p
 g.yaw=atan2(dir.x,-dir.z)
 g.pitch=0.07 if nombre=="arboles" else -0.02
 g.update_view()
 for i in range(12):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/mountains-nuevo-"+nombre+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play"
 var arboles=[];var contenedores=[]
 for n in get_nodes_in_group("modelo_3d_sustituto"):
  if not g.is_ancestor_of(n):continue
  var model=n.get_node_or_null("Modelo3D")
  comprobar(model!=null,"Falta malla "+str(n.name))
  comprobar(n.material_override is ShaderMaterial and "discard" in n.material_override.shader.code,"Anclaje 2D no invisible "+str(n.name))
  if model:
   var mesh=model.find_children("*","MeshInstance3D",true,false)
   if model is MeshInstance3D:mesh.push_front(model)
   comprobar(mesh.size()>0,"Modelo vacío "+str(n.name))
   comprobar(is_equal_approx(n.bounds.size.y*model.scale.y,n.medida_original().y),"Tamaño original no conservado "+str(n.name))
  if n.familia==4:
   contenedores.append(n)
   comprobar(n.has_node("Barrera3D/Limite") and n.get_node("Barrera3D/Limite").is_in_group("obstaculo_centro"),"Sin colisión "+str(n.name))
  else:arboles.append(n)
 comprobar(arboles.size()==47,"47 naranjos y plátanos convertidos")
 comprobar(contenedores.size()==4,"4 contenedores convertidos")
 print("MODELOS 3D · árboles ",arboles.size()," · contenedores ",contenedores.size()," · fallos ",fallos)
 if fallos or DisplayServer.get_name()=="headless":quit(1 if fallos else 0);return
 await capturar(g,arboles[0].global_position,"arboles",8.5)
 await capturar(g,contenedores[1].global_position,"contenedores",7.)
 quit()
