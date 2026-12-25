extends SceneTree
# La selección de puntos de aparición reutiliza cálculos. Debe elegir lo mismo
# que la búsqueda completa con el mismo azar, y no repetir trabajo por enemigo.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1

# Referencia sin memoria ni salida anticipada.
func completa(d,sim,p,radio:float,jefe:bool,reubicar:bool,excluir:int)->Vector3:
 d.preparar_vecindad(sim,p)
 var sectores=[0,0,0,0,0,0,0,0];var ocupados=[]
 for e in sim.enemies:
  if e.life>0 and e.id!=excluir:sectores[d.sector_aparicion(e.p,p.p)]+=1;ocupados.append(e.p)
 var frente=Vector3(sin(p.dir.x),0,-cos(p.dir.x))
 for rango in [Vector3(7. if jefe else d.DIST_MIN,d.DIST_MAX,25.),Vector3(4.5,d.DIST_FLEX,d.RUTA_MAX)]:
  var candidatos=[]
  for item in d.vecinos_aparicion:
   var q:Vector3=item.p;var delta=q-p.p;delta.y=0.
   var dist=delta.length()
   if dist<rango.x or dist>rango.y or item.ruta>rango.z or sim.level.blocked(q,radio):continue
   if ocupados.any(func(at):return at.distance_squared_to(q)<2.25):continue
   var detras=frente.dot(delta.normalized())<-.25
   var score=35.-absf(dist-(12. if jefe else 10.5))*1.6-maxf(0.,float(item.ruta)-dist)*.45-1.4*sectores[d.sector_aparicion(q,p.p)]
   if detras:score+=3.
   if not reubicar:score+=d.rng.randf()*3.
   candidatos.append({"p":q,"score":score,"detras":detras})
  candidatos.sort_custom(func(a,b):return a.score>b.score)
  var reserva=Vector3.INF;var mejor=-INF
  for i in mini(32,candidatos.size()):
   var c=candidatos[i];var visible=sim.level.visible(p.p+Vector3.UP*1.35,c.p+Vector3.UP*.9)
   if reubicar and visible and not c.detras:continue
   var s=float(c.score)+(5. if not visible else 0.)
   if s>mejor:mejor=s;reserva=c.p
  if reserva!=Vector3.INF:return reserva
 return Vector3.INF

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var azar=RandomNumberGenerator.new();azar.seed=92
 var iguales=0;var total=0;var hallados=0;var us_antes=0;var us_ahora=0
 for vuelta in 40:
  p.p=d.puntos[azar.randi_range(0,d.puntos.size()-1)];p.dir.x=azar.randf()*TAU
  sim.enemies.clear()
  # Un grupo de cinco en el mismo tic, como en una oleada.
  for i in 5:
   var jefe=i==4;var reubicar=vuelta%4==3;var radio=.74 if jefe else .54
   d.preparar_vecindad(sim,p)
   var semilla=azar.randi();d.rng.seed=semilla
   var t=Time.get_ticks_usec();var esperado=completa(d,sim,p,radio,jefe,reubicar,-1);us_antes+=Time.get_ticks_usec()-t
   var estado=d.rng.state;d.rng.seed=semilla
   t=Time.get_ticks_usec();var real=d.seleccionar_cercano(sim,p,radio,jefe,reubicar);us_ahora+=Time.get_ticks_usec()-t
   total+=1
   if real==esperado and d.rng.state==estado:iguales+=1
   if real!=Vector3.INF:hallados+=1;sim.add_enemy(real,0)
 check(iguales==total,"Mismo punto y mismo azar que la búsqueda completa: %d de %d"%[iguales,total])
 check(hallados>total*.9,"Las comparaciones encuentran sitio: %d de %d"%[hallados,total])
 print("SELECCIÓN · completa ",us_antes/total," us · actual ",us_ahora/total," us por aparición")
 g.queue_free();await process_frame
 print("ARCADE SELECCION RAPIDA · ",errores," fallos");quit(errores)
