extends SceneTree
# Los voladores caen al morir y lo que sueltan llega al suelo, también con el
# dibujo a medio paso de simulación (pantallas que no van a 60).
const Suave=preload("res://noche/arcade/suavizado.gd")
const Caida=preload("res://noche/arcade/caida.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var dem=d.demonios;var p=sim.players[1];var l=sim.level
 p.safe=999.;d.pausa=500.;d.ronda=0;sim.enemies.clear()
 var libre:Vector3=d.puntos.filter(func(q):return q.distance_to(p.p)>6. and q.distance_to(p.p)<25. and not l.blocked(q,1.2))[0]
 var voladores=dem.ESPECIES.keys().filter(func(a):return dem.ESPECIES[a].get("flota",0.)>0.)
 check(voladores.size()>=6,"Hay voladores que probar: %d"%voladores.size())
 for alias in voladores:
  sim.add_enemy(libre,dem.ESPECIES[alias].k);var e=sim.enemies.back();dem.configurar(e,alias,8)
  var flota:float=dem.ESPECIES[alias].flota
  e.p.y=l.surface(libre.x,libre.z,0.)+flota;e.previa=e.p;e.life=0
  dem.registrar_muerte(e);sim.enemies.erase(e)
  var m=dem.muertes.filter(func(x):return x!=null and x.e.id==e.id)[0]
  Suave.tramo=.3;var baja=true;var antes=INF
  for n in 40:
   dem.avanzar_muertes(.05,p.p,0.,l);var y:float=Suave.punto(m.e).y
   baja=baja and y<=antes+.001;antes=y
   if n==11:check(absf(y-m.destino.y)<.02,"%s está en el suelo antes de 0,6 s (%.2f m)"%[alias,y-m.destino.y])
  check(baja and absf(antes-m.destino.y)<.02,alias+" cae sin rebotar y ahí se queda")
  Suave.tramo=1.;dem.muertes.fill(null)
 # Botín y premios desde el aire.
 p.p=libre+Vector3(6,0,0)
 for i in 2:
  var alto=libre+Vector3.UP*1.8
  if i==0:d.botin.caja(alto,0)
  else:d.acciones.soltar_premio(alto,2)
  var o=d.botin.cajas.back() if i==0 else d.acciones.premios.back()
  d.botin.actualizar(sim,p,.016);d.acciones.actualizar(sim,d,p,.016)
  check(absf(o.p.y-l.surface(libre.x,libre.z,0.))<.02 and o.cae>1.5,"Se suelta arriba y empieza a caer: %d"%i)
  for n in 120:d.botin.actualizar(sim,p,.016);d.acciones.actualizar(sim,d,p,.016)
  check(not o.has("cae"),"Termina quieto en el suelo: %d"%i)
 # Encima de coches y mobiliario: a un lado, libre y a ras de calle.
 var probados=0;var mal=0
 for lista in l.cells.values():
  for linea in lista:
   if linea[4]==null or linea[3]<.7 or linea[3]>2.8 or probados>=60:continue
   var c:Vector2=linea[0];var at=Vector3(c.x,linea[3]+.9,c.y)
   if l.surface(at.x,at.z,at.y)<.6 or l.surface(at.x,at.z,at.y)>3.:continue
   probados+=1;var q=Caida.sitio(l,at)
   if q.y>.5 or l.blocked(q,.2):mal+=1
 print("  mobiliario probado ",probados,", sin hueco al lado ",mal)
 check(probados>0 and mal<=probados/5,"Sobre un coche o un banco cae al lado")
 g.queue_free();await process_frame
 print("ARCADE CAIDA · ",errores," fallos");quit(errores)
