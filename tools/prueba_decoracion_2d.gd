extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 # Registrar la geometría y los colliders antes de que el juego arranque.
 var poses={}
 var shapes={}
 for item in g.find_children("*","MeshInstance3D",true,false):
  if item.is_in_group("banco_3d") or item.is_in_group("caballo_3d"):
   poses[item]=item.transform
   if item.is_in_group("banco_3d"):
    var c=item.get_node("Base/Limite")
    shapes[c]={"shape":c.shape,"local":c.transform}
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var bancos=0;var caballos=0;var recursos={}
 for item in poses:
  if not is_instance_valid(item):errores+=1;continue
  var plano=item.get_node_or_null("Decoracion2DArcade") as MeshInstance3D
  check(plano!=null and plano.mesh is QuadMesh and item.mesh==null and item.visible,"Plano sin geometría antigua: "+str(item.name))
  if plano:recursos[plano.mesh.get_instance_id()]=true
  # La partida puede elevar atrezzo a la acera, pero no cambia X/Z ni orientación.
  check(item.transform.basis.is_equal_approx(poses[item].basis) and Vector2(item.position.x,item.position.z).is_equal_approx(Vector2(poses[item].origin.x,poses[item].origin.z)),"Posición y escala conservadas: "+str(item.name))
  if item.is_in_group("banco_3d"):
   bancos+=1
   var c=item.get_node("Base/Limite")
   check(c.shape==shapes[c].shape and c.transform.is_equal_approx(shapes[c].local) and not c.disabled and c.is_visible_in_tree() and c.is_in_group("obstaculo_centro"),"Collider original activo: "+str(item.name))
   check(g.district.blocked(c.global_position,.05),"Índice de colisión acepta banco: "+str(item.name))
  else:caballos+=1
 check(bancos==11 and caballos==8 and recursos.size()==3,"11 bancos + 8 caballos; tres mallas/atlas compartidos")
 var info=g.get_meta("arcade_decor_2d",{})
 check(info.get("tris_antes")==50304 and info.get("tris_despues")==38,"50.304 → 38 triángulos")
 g.queue_free();await process_frame
 print("DECOR QA · ",errores," fallos")
 quit(errores)
