extends SceneTree
# --headless --path . --script res://tools/prueba_vehiculos_historia.gd -- --centro --solo --historia
var fallos=0
func comprobar(ok:bool,detalle:String):
 if not ok:
  fallos+=1
  push_error(detalle)
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.begin()
 var m=g.sim.rescue
 var v=g.story_view
 if not m or not v:quit(2);return
 var modelos=[]
 for coche in get_nodes_in_group("vehiculo_centro"):
  if not g.is_ancestor_of(coche):continue
  if not coche.name.begins_with("Ambulancia") and not coche.name.begins_with("CochePolicia"):continue
  var original=coche.get_node("Modelo")
  modelos.append([coche,original,coche.get_child_count()])
 comprobar(modelos.size()>0,"Vehículos del mapa")
 for etapa in [m.FIESTA,m.VOCES,m.RELOJ,m.COCHES,m.SUBIR,m.SALIR,m.FIESTA]:
  m.change(etapa)
  v.apply_step(g,m)
  v.reset_preview(g)
  for datos in modelos:
   var coche=datos[0]
   var original=datos[1]
   comprobar(original.visible,"Modelo original visible: "+str(coche.name)+" etapa "+str(etapa))
   comprobar(coche.get_child_count()==datos[2] and coche.get_child_count()==2,"Sin sustituto duplicado: "+str(coche.name))
   comprobar(v.pending.all(func(p):return not coche.is_ancestor_of(p[0])),"Sin sustitución pendiente: "+str(coche.name))
 print("VEHÍCULOS HISTORIA · ",modelos.size()," ambulancias y patrullas · fallos ",fallos)
 quit(0 if fallos==0 else 1)
