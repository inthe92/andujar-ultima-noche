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
 check(poses.size()==11,"La escena original conserva 11 bancos urbanos para Historia")
 for item in poses:
  check(not is_instance_valid(item),"Banco urbano retirado antes de navegar")
 for c in shapes:
  check(not is_instance_valid(c),"Sin collider de banco residual")
 for row in caballos:
  check(not is_instance_valid(row.n) and not g.has_node(row.ruta),"Caballo retirado antes del índice: "+str(row.ruta))
  check(not g.district.blocked(row.p,.12),"Huella sin bloqueo invisible: "+str(row.ruta))
 check(get_nodes_in_group("banco_3d").is_empty() and get_nodes_in_group("caballo_3d").is_empty(),"Sin bancos urbanos ni caballos de ambiente")
 var info=g.get_meta("arcade_decor_2d",{})
 check(info.get("cantidad")==0 and info.get("tris_despues")==0,"Se evita la carga del atlas de bancos")
 var limpieza=g.get_meta("arcade_limpieza",{})
 check(not g.has_node("Residuos") and not g.has_node("Centro/PlazaEspana/RestosPlaza") and g.district.papeles_viento==0,"Suelo sin botellas, latas ni papeles")
 check(int(limpieza.get("CaballoCastano",0))+int(limpieza.get("CaballoTordo",0))==8,"La retirada registra 8 caballos y no toca enemigos")
 check(g.get_meta("arcade_farolas_2d",{}).get("cantidad")==38,"Las 38 farolas 2D se conservan")
 var ritos=g.get_meta("arcade_ritos_ciudad",{})
 check(ritos.get("zonas",[]).size()==10 and ritos.get("total",0)>=20,"Marcas rituales discretas cubren las diez zonas de la ciudad")
 var lote=g.city.get_node_or_null("CiudadMalditaArcade")
 check(lote!=null and lote is MultiMeshInstance3D and lote.get_child_count()==0 and lote.multimesh.instance_count==ritos.get("total",0),"Un solo lote visual sin colisiones ni procesos por señal")
 check(g.sim.arcade.demonios.ESPECIES.has("caballo") and g.sim.arcade.demonios.ESPECIES.caballo.nombre=="CORCEL DEL INFIERNO","El Corcel enemigo sigue en el elenco")
 g.queue_free();await process_frame
 print("DECOR QA · ",errores," fallos")
 quit(errores)
