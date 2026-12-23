extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:errores+=1;push_error(msg)
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true;g.automatic=true
 g.begin()
 var s=g.sim;var m=s.rescue;var p=s.players[1]
 p.p=m.targets[0];m.advance(s,.1)
 p.p=m.pistola;m.use(s)
 var e=s.enemies[0];s.monsters(1.0)
 var archivo=preload("res://noche/portada/archivo.gd").new()
 archivo.carpeta="user://prueba_cadaver_%s/"%Time.get_ticks_usec()
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(archivo.carpeta))
 check(archivo.registrar(s,true),"Guardar durante la incorporación")
 var fichas=archivo.leer(s)
 check(fichas.size()==1,"Leer nuevo formato de guardado")
 if not fichas.is_empty():
  var guardado=e.mordisco.tiempo
  g.story_view.limpiar_agentes();s.enemies.clear()
  archivo.restaurar(g,fichas[0])
  check(s.enemies.size()==1 and s.enemies[0].puesto==m.PUESTO_CADAVER,"Recuperar el mismo infectado, no duplicarlo")
  if not s.enemies.is_empty():
   var a=s.enemies[0].mordisco
   check(a.estado==a.LEVANTAR and is_equal_approx(a.tiempo,guardado),"Restaurar fase exacta al levantarse")
   g.story_view.advance(g,.016)
   check(not g.story_view.hallazgo.get_node("AgenteCaido").visible,"Cadáver visual no duplicado al cargar")
   var vivo=s.enemies[0]
   p=s.players[1]
   p.cool=0.;p.gun=0
   var blanco:Vector3=vivo.p-vivo.mordisco.rumbo*lerpf(.39,0.,smoothstep(.14,.91,a.fraccion()))
   var h=blanco-p.p;h.y=0.
   var frente=h.normalized()
   p.dir=Vector2(atan2(frente.x,-frente.z),atan2(.70-1.48,h.length()))
   var vida=vivo.life
   s.shoot(p,frente,frente.cross(Vector3.UP))
   check(vivo.life<vida and p.mag==6,"Se puede disparar al infectado mientras se incorpora")

 var dir=DirAccess.open(archivo.carpeta)
 for file in dir.get_files():dir.remove(file)
 DirAccess.remove_absolute(ProjectSettings.globalize_path(archivo.carpeta))
 print("GUARDADO CADÁVER · ",errores," fallos")
 g.queue_free();await process_frame
 quit(errores)
