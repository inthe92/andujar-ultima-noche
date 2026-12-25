extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,msg:String):
 print("OK " if ok else "FALLO ",msg)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var l=sim.level;var p=sim.players[1]
 check(p.p.is_equal_approx(d.natal) and p.gun==Arms.SIDEARM and l.district(p.p)=="PLAZA DE ESPAÑA","Inicio en la Plaza de España, con pistola")
 check(not l.blocked(p.p,8.),"Espacio libre alrededor del inicio")
 var salidas=0
 for i in 12:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,TAU*float(i)/12.)
  var a=p.p;var ok=true
  for k in 5:
   var siguiente=a+dir
   if l.blocked(siguiente,.65) or l.slide(a,dir).distance_to(siguiente)>.4:ok=false;break
   a=siguiente
  if ok:salidas+=1
 check(salidas>=10,"Libertad de movimiento inicial: "+str(salidas)+"/12 direcciones")
 var shotgun=d.pickups.objetos.filter(func(q):return q.gun==Arms.SHOTGUN)[0].p
 check(l.visible(p.p+Vector3.UP*1.48,shotgun+Vector3.UP*.65),"Primera escopeta visible desde el inicio")
 var ruta=l.nodes.get_point_path(l.nodes.get_closest_point(p.p),l.nodes.get_closest_point(shotgun))
 var dist=0.
 for i in range(1,ruta.size()):dist+=ruta[i].distance_to(ruta[i-1])
 check(ruta.size()>1 and dist>=6. and dist<35.,"Primera recogida alcanzable a "+str(snappedf(dist,.1))+" m de recorrido")
 var frente=Vector3(sin(g.yaw),0,-cos(g.yaw))
 check(frente.dot((shotgun-p.p).normalized())>.98,"La cámara empieza mirando hacia la primera recogida")
 var meta=g.get_meta("arcade_vehiculos_reordenados")
 check(meta.retirados==10 and meta.movidos==1 and l.plataformas_vehiculos.size()==26,"Limpieza exclusivamente Arcade y 26 plataformas")
 var tipos={}
 for fila in l.plataformas_vehiculos:tipos[fila.tipo]=true
 check(tipos.size()==5,"Cinco tipos de vehículos conservados")
 # Las piras ocupan unas sesenta casillas; que no aíslen nada lo vigila prueba_arcade_decorado.
 check(d.puntos.size()>=1970 and sim.impulsos.pads.size()==5,"Red conectada mejorada y cinco impulsos: %d puntos, %d"%[d.puntos.size(),sim.impulsos.pads.size()])
 var orden=sim.impulsos.pads
 for i in orden.size():
  var pad=orden[i]
  check(pad.salidas>=4 and sim.impulsos.abanico(pad.p).size()>=4,"Propulsor "+str(i+1)+" con cuatro o más direcciones jugables")
  check(sim.impulsos.distancia_recogida(pad.p,d.pickups.objetos)>=3.3,"Propulsor no interfiere con la recogida")
  for j in range(i+1,orden.size()):
   check(pad.p.distance_to(orden[j].p)>=19.,"Separación entre propulsores")

 g.queue_free();await process_frame
 print("ARCADE ARENA INICIO · ",errores," fallos");quit(errores)
