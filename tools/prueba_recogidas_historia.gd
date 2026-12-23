extends SceneTree
# Guardado en carpeta temporal, nunca en partidas reales del usuario.
var fallos=0
var carpeta=""
var g
var archivo
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  fallos+=1
  push_error(msg)
func key(code):
 var ev=InputEventKey.new()
 ev.keycode=code;ev.pressed=true
 g._input(ev)
func cajas():
 return g.cajas.boxes.filter(func(b):return b.get_meta("entrega_ines",false))
func refrescar():
 g.reflect()
 g.cajas.update(g,.016)
func guardar_y_cargar():
 check(archivo.registrar(g.sim,true,true),"Guardar en copia temporal")
 g.prepare()
 g.begin()
 var fichas=archivo.leer(g.sim)
 check(fichas.size()==1,"Partida temporal legible")
 if fichas.size()!=1:return
 archivo.restaurar(g,fichas[0])
 refrescar()
func recoger(b):
 g.sim.players[1].p=b.position
 refrescar()
 check(g.cajas.near>=0 and g.cajas.boxes[g.cajas.near]==b,"Recogida disponible "+str(b.name))
 key(KEY_E)
 check(g.cajas.showing==b.get_meta("kind"),"Interacción "+str(b.name))
 g.cajas.age=.6
 key(KEY_ENTER)
func run():
 g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 if not g.story_view:check(false,"Ejecutar -- --centro --solo --historia");quit(1);return
 g.begin()
 g.muted=true
 carpeta=OS.get_temp_dir().path_join("mountains-recogidas-"+str(Time.get_ticks_usec()))
 DirAccess.make_dir_recursive_absolute(carpeta)
 archivo=preload("res://noche/portada/archivo.gd").new()
 archivo.carpeta=carpeta+"/"
 var p=g.sim.players[1]
 var m=g.sim.rescue
 m.change(m.VOCES)
 p.owned=1;p.mag=7;p.balas=0;p.ammo=0
 p.p=m.targets[m.VOCES]
 m.use(g.sim);m.use(g.sim)
 guardar_y_cargar()
 p=g.sim.players[1]
 check(p.owned==1 and p.balas==0 and p.ammo==0,"Cargar tras testimonio no regala equipo")
 var entrega=cajas()
 check(entrega.size()==3 and entrega.all(func(b):return b.visible),"Tres recogidas pendientes al cargar")
 var arma=entrega.filter(func(b):return b.get_meta("kind")==5)[0]
 recoger(arma)
 var bits=g.sim.rescue.tomados
 check(p.owned==3 and p.ammo==4,"Escopeta recogida una vez")
 guardar_y_cargar()
 p=g.sim.players[1]
 check(p.owned==3 and p.ammo==4 and g.sim.rescue.tomados==bits,"Guardar tras escopeta conserva propiedad y marca")
 check(not arma.visible and entrega.filter(func(b):return b.visible).size()==2,"Sólo quedan las dos cajas pendientes")
 p.p=arma.position
 refrescar()
 if g.cajas.near<0:key(KEY_E)
 check(p.ammo==4 and p.owned==3,"No duplicar escopeta tras cargar")
 for b in entrega:
  if b.visible:recoger(b)
 check(p.balas==15 and p.ammo==10 and p.tube==4,"Recogidas completas")
 bits=g.sim.rescue.tomados
 guardar_y_cargar()
 p=g.sim.players[1]
 check(p.owned==3 and p.balas==15 and p.ammo==10 and p.tube==4 and g.sim.rescue.tomados==bits,"Restauración final exacta")
 check(entrega.all(func(b):return not b.visible),"Nada reaparece")
 for b in entrega:
  p.p=b.position
  refrescar()
  if g.cajas.near<0:key(KEY_E)
 check(p.balas==15 and p.ammo==10,"No hay duplicación de cajas")
 var dir=DirAccess.open(carpeta)
 for f in DirAccess.get_files_at(carpeta):dir.remove(f)
 DirAccess.remove_absolute(carpeta)
 print("RECOGIDAS HISTORIA · ",fallos," fallos · guardados temporales eliminados")
 quit(int(fallos>0))
