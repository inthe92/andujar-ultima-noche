extends SceneTree
# Godot --headless --path . --script res://tools/prueba_faros_vehiculos.gd -- --centro --visita
var fallos:=0
func _initialize():run.call_deferred()
func comprobar(ok:bool,detalle:String):
 if not ok:
  fallos+=1
  push_error(detalle)

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.state="play"
 g.hud.hide()
 await process_frame
 var fx=g.get_node("Atmosfera")
 var coches=get_nodes_in_group("vehiculo_centro").filter(func(n):return g.is_ancestor_of(n))
 var tipos:Dictionary={}
 for coche in coches:
  var modelo=coche.get_node_or_null("Modelo")
  var faros=coche.get_node_or_null("Modelo/Faros")
  comprobar(is_instance_valid(faros),"Sin anclajes en "+str(coche.name))
  if not faros:continue
  comprobar(faros.get_child_count()==4,"Deben existir 4 anclajes "+str(coche.name))
  var tipo:=str(coche.scene_file_path).get_file().get_basename()
  tipos[tipo]=true
  var ambulancia=tipo.begins_with("Ambulancia")
  var averiados=0
  for faro in faros.get_children():
   var frontal:bool=faro.get_meta("frontal")
   var direccion:Vector3=faro.global_basis.z.normalized()
   var eje:Vector3=modelo.global_basis.x.normalized()*(1. if ambulancia else -1.)*(1. if frontal else -1.)
   comprobar(direccion.dot(eje)>.999,"Orientación real del faro de "+tipo)
   comprobar(faro.position.y>.60 and faro.position.y<1.10,"Altura ajustada del faro "+tipo)
   comprobar(absf(faro.position.z)>.4,"Separación respecto al centro "+tipo)
   if faro.get_meta("potencia")<=0.:averiados+=1
  comprobar(averiados==(1 if tipo=="AmbulanciaSiniestrada" else 0),"Bombilla rota de "+tipo)
 comprobar(tipos.size()==5,"Cinco modelos de coche")
 # Evaluar emisión sin el resto de fuentes desde ambos extremos de una furgoneta.
 var modelo_prueba
 for coche in coches:
  if not coche.scene_file_path.ends_with("Furgoneta.tscn"):continue
  var faros=coche.get_node("Modelo/Faros")
  var buena=true
  for frontal in [true,false]:
   var grupo=faros.get_children().filter(func(x):return x.get_meta("frontal")==frontal)
   var centro:Vector3=(grupo[0].global_position+grupo[1].global_position)*.5
   var eje:Vector3=grupo[0].global_basis.z.normalized()
   var ojo=centro+eje*4.+Vector3.UP*.65
   for m in grupo:
    if not g.district.visible(ojo,m.global_position.move_toward(ojo,.07),coche.get_node("Barrera/Limite")):buena=false
  if buena:modelo_prueba=coche;break
 comprobar(is_instance_valid(modelo_prueba),"Furgoneta con dos extremos despejados")
 if is_instance_valid(modelo_prueba):
  var faros=modelo_prueba.get_node("Modelo/Faros")
  for frontal in [true,false]:
   var grupo=faros.get_children().filter(func(x):return x.get_meta("frontal")==frontal)
   var centro:Vector3=(grupo[0].global_position+grupo[1].global_position)*.5
   var eje:Vector3=grupo[0].global_basis.z.normalized()
   var ojo=centro+eje*4.+Vector3.UP*.65
   g.city.cam.look_at_from_position(ojo,centro)
   fx.used=0
   fx.urbano(modelo_prueba,g.city.cam,ojo,43.)
   comprobar(fx.used==4,"Núcleo y halo únicamente en los faros visibles")
   if fx.used==4 and DisplayServer.get_name()!="headless":
    for i in range(2):
     comprobar(fx.batch.get_instance_transform(i*2).origin.distance_to(grupo[i].global_position)<.001,"Halo coincide con el marcador")
 print("FAROS · ",coches.size()," vehículos · ",tipos.size()," modelos · ",fallos," fallos")
 if DisplayServer.get_name()!="headless":
  for row in [["ollerias",538,606,2.38,-.16],["sur",534,610,-.76,-.13],["plaza",512,531,-2.49,-.13]]:
   g.pos=g.district.place([row[1],row[2]])
   g.yaw=row[3]
   g.pitch=row[4]
   g.update_view()
   for _i in range(8):await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/mountains-faros-"+row[0]+".png")
 g.queue_free()
 await process_frame
 quit(fallos)
