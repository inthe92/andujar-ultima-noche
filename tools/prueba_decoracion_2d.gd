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
 var caballos=[]
 for item in g.find_children("*","MeshInstance3D",true,false):
  if item.is_in_group("caballo_3d"):
   # Los ocho caballos son decorativos: no tienen shape propio.
   caballos.append({"n":item,"ruta":g.get_path_to(item),"p":item.position})
   check(item.find_children("*","CollisionShape3D",true,false).is_empty(),"Caballo original sin collider: "+str(item.name))
  elif item.is_in_group("banco_3d"):
   poses[item]=item.transform
   var c=item.get_node("Base/Limite")
   shapes[c]={"shape":c.shape,"local":c.transform}
 check(caballos.size()==8,"La escena original conserva ocho caballos para Historia")
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var bancos=0;var recursos={}
 for item in poses:
  if not is_instance_valid(item):errores+=1;continue
  var plano=item.get_node_or_null("Decoracion2DArcade") as MeshInstance3D
  check(plano!=null and plano.mesh is QuadMesh and item.mesh==null and item.visible,"Plano sin geometría antigua: "+str(item.name))
  if plano:recursos[plano.mesh.get_instance_id()]=true
  check(item.transform.basis.is_equal_approx(poses[item].basis) and Vector2(item.position.x,item.position.z).is_equal_approx(Vector2(poses[item].origin.x,poses[item].origin.z)),"Posición y escala conservadas: "+str(item.name))
  bancos+=1
  var c=item.get_node("Base/Limite")
  check(c.shape==shapes[c].shape and c.transform.is_equal_approx(shapes[c].local) and not c.disabled and c.is_visible_in_tree() and c.is_in_group("obstaculo_centro"),"Collider original activo: "+str(item.name))
  check(g.district.blocked(c.global_position,.05),"Índice de colisión acepta banco: "+str(item.name))
 for row in caballos:
  check(not is_instance_valid(row.n) and not g.has_node(row.ruta),"Caballo retirado antes del índice: "+str(row.ruta))
  check(not g.district.blocked(row.p,.12),"Huella sin bloqueo invisible: "+str(row.ruta))
 check(bancos==11 and get_nodes_in_group("caballo_3d").is_empty() and recursos.size()==1,"11 bancos, 0 caballos, un atlas compartido")
 var info=g.get_meta("arcade_decor_2d",{})
 check(info.get("cantidad")==11 and info.get("tris_antes")==21296 and info.get("tris_despues")==22,"21.296 → 22 triángulos de bancos")
 var limpieza=g.get_meta("arcade_limpieza",{})
 check(int(limpieza.get("CaballoCastano",0))+int(limpieza.get("CaballoTordo",0))==8,"La retirada registra 8 caballos y no toca enemigos")
 check(g.get_meta("arcade_farolas_2d",{}).get("cantidad")==38,"Las 38 farolas 2D se conservan")
 check(g.sim.arcade.demonios.ESPECIES.has("caballo") and g.sim.arcade.demonios.ESPECIES.caballo.nombre=="CORCEL DEL INFIERNO","El Corcel enemigo sigue en el elenco")
 g.queue_free();await process_frame
 print("DECOR QA · ",errores," fallos")
 quit(errores)
