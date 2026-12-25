extends SceneTree
# --headless --path . --script res://tools/prueba_arbolado_y_contenedores_3d.gd -- --centro --visita
var fallos:=0
func comprobar(ok:bool,detalle:String):
 if not ok:fallos+=1;push_error(detalle)
func _initialize():run.call_deferred()
func capturar(g,at:Vector3,nombre:String,deseada:float):
 var level=g.district
 var foco=at+Vector3.UP*(3.25 if "contenedores" not in nombre else 1.5)
 var puntos=[]
 for radio in [deseada,deseada+2.,deseada-2.]:
  for i in range(32):
   var ang=float(i)*TAU/32.
   var q=at+Vector3(cos(ang)*radio,0,sin(ang)*radio)
   q.y=0.
   if not level.blocked(q,.48) and level.visible(q+Vector3.UP*1.48,foco):puntos.append(q)
 if puntos.is_empty():
  push_warning("No hay punto de vista despejado para "+nombre);return
 var p=puntos[0]
 var best=INF
 for q in puntos:
  var score=absf(q.distance_to(at)-deseada)+0.4*absf(q.x-at.x)
  if score<best:best=score;p=q
 g.pos=p
 var dir=foco-(p+Vector3.UP*1.48)
 g.yaw=atan2(dir.x,-dir.z)
 g.pitch=atan2(dir.y,Vector2(dir.x,dir.z).length())
 g.update_view()
 for i in range(12):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("/tmp/mountains-nuevo-"+nombre+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.automatic=true;g.muted=true;g.state="play"
 var arboles=[];var contenedores=[];var almeces=[];var jacarandas=[]
 for n in get_nodes_in_group("modelo_3d_sustituto"):
  if not g.is_ancestor_of(n):continue
  var model=n.get_node_or_null("Modelo3D")
  comprobar(model!=null,"Falta malla "+str(n.name))
  comprobar(n.material_override is ShaderMaterial and "discard" in n.material_override.shader.code,"Anclaje 2D no invisible "+str(n.name))
  comprobar(n.layers==0,"El anclaje invisible se envía a dibujar "+str(n.name))
  if model:
   var mesh=model.find_children("*","MeshInstance3D",true,false)
   if model is MeshInstance3D:mesh.push_front(model)
   comprobar(mesh.size()>0,"Modelo vacío "+str(n.name))
   comprobar(is_equal_approx(n.bounds.size.y*model.scale.y,n.medida_original().y),"Tamaño original no conservado "+str(n.name))
  if n.familia==4:
   contenedores.append(n)
   comprobar(n.has_node("Barrera3D/Limite") and n.get_node("Barrera3D/Limite").is_in_group("obstaculo_centro"),"Sin colisión "+str(n.name))
  else:
   arboles.append(n)
   if n.familia==5:almeces.append(n)
   if n.familia==6:jacarandas.append(n)
 comprobar(arboles.size()==67,"67 árboles convertidos")
 comprobar(almeces.size()==14,"14 almeces, incluidos dos bajo raíz")
 comprobar(jacarandas.size()==6,"6 jacarandas convertidas")
 for item in g.find_children("*","Sprite3D",true,false):
  if item.scene_file_path.get_file() in ["Almez.tscn","Jacaranda.tscn","Platano.tscn","NaranjoAlto.tscn","NaranjoAncho.tscn","NaranjoViejo.tscn"]:
   comprobar(item.is_in_group("modelo_3d_sustituto"),"Árbol con plano visible "+str(item.name))
 for arbol in almeces+jacarandas:
  var modelo=arbol.get_node_or_null("Modelo3D") as MeshInstance3D
  comprobar(modelo!=null and modelo.mesh.get_surface_count()==2,"Dos superficies reales "+str(arbol.name))
  if modelo and modelo.mesh.get_surface_count()==2:
   var m= modelo.mesh.surface_get_material(1) as StandardMaterial3D
   comprobar(m!=null and m.transparency==BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR,"Follaje recortado "+str(arbol.name))
   comprobar(modelo.mesh.surface_get_array_len(0)>100,"Tronco ramificado "+str(arbol.name))
 comprobar(contenedores.size()==4,"4 contenedores convertidos")
 print("MODELOS 3D · árboles ",arboles.size()," · contenedores ",contenedores.size()," · fallos ",fallos)
 if fallos or DisplayServer.get_name()=="headless":quit(1 if fallos else 0);return
 await capturar(g,almeces[0].global_position,"almez-arcade",10.5)
 await capturar(g,jacarandas[0].global_position,"jacaranda-arcade",10.5)
 await capturar(g,arboles[0].global_position,"arboles-arcade",8.5)
 await capturar(g,contenedores[1].global_position,"contenedores-arcade",7.)
 quit()
