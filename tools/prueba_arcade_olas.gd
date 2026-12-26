extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false);g.muted=true
 g.begin()
 await process_frame
 var sim=g.sim
 var d=sim.arcade
 check(d!=null and not sim.empty_city and sim.rescue==null and g.story_view==null,"Arcade sin historia ni objetivos")
 if d==null:quit(1);return
 var p=sim.players[1]
 check(d.puntos.size()>60 and not sim.level.blocked(p.p,.34),"Red navegable y nacimiento libre")
 var env=g.get_node("Atmosfera")
 check(not env.environment.fog_enabled and not env.niebla_rasante,"Sin niebla de profundidad o rasante")
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
 for i in 240:
  p.safe=20.
  sim.step({1:inp},1./60.)
 check(d.ronda==1 and d.restantes(sim)==d.tamano(1) and d.vivos(sim)>=1 and d.vivos(sim)<=3,"Primera oleada de %d, aparición gradual"%d.tamano(1))
 check(sim.enemies.all(func(e):return not sim.level.blocked(e.p,.12)), "Enemigos en espacio navegable")
 # La primera oleada se gana con la pistola; después se recoge la escopeta.
 var escopeta=d.pickups.objetos.filter(func(q):return q.gun==preload("res://noche/armas.gd").SHOTGUN)[0]
 var regreso=p.p
 p.p=escopeta.p;d.pickups.actualizar(sim,p,d.botin,.2);p.p=regreso
 check(bool(p.owned&2),"Escopeta abierta desde la primera oleada")
 p.owned=1;p.gun=0;escopeta.t=0. # la primera oleada se mide con la pistola
 var peak=d.vivos(sim)
 for i in 24000:
  p.safe=20.
  if d.superadas>=1 and not p.owned&2:p.p=escopeta.p;d.pickups.actualizar(sim,p,d.botin,.2)
  inp.gun=1 if p.owned&2 else 0
  var best=INF
  var target=null
  for e in sim.enemies:
   if e.life<=0:continue
   var delta=e.p-p.p
   if delta.length()<best and sim.level.visible(p.p+Vector3.UP*1.48,e.p+Vector3.UP*1.1):
    best=delta.length();target=e
  if target==null or best>9.:
   var vivos=sim.enemies.filter(func(e):return e.life>0)
   if not vivos.is_empty():
    vivos.sort_custom(func(a,b):return a.p.distance_squared_to(p.p)<b.p.distance_squared_to(p.p))
    var candidato=vivos[0]
    var puntos=d.puntos.filter(func(q):return q.distance_to(candidato.p)>2. and q.distance_to(candidato.p)<8. and sim.level.visible(q+Vector3.UP*1.48,candidato.p+Vector3.UP*1.1))
    if not puntos.is_empty():
     p.p=puntos[0];target=candidato;best=p.p.distance_to(candidato.p)
  if p.ammo<8 and i%180==0:
   var municion=d.pickups.objetos.filter(func(x):return x.gun<0 and x.k==0 and x.t==0.)
   if not municion.is_empty():p.p=municion[0].p;d.pickups.actualizar(sim,p,d.botin,.2)
  if target!=null:
   inp.erase("kick")
   if target.get("jefe_fase",0)==3 and target.get("jefe_stun",0.)>0.:
    var cerca=d.puntos.filter(func(q):return q.distance_to(target.p)>.65 and q.distance_to(target.p)<2.35 and sim.level.visible(q+Vector3.UP*1.48,target.p+Vector3.UP*.7))
    if not cerca.is_empty():
     p.p=cerca[0];inp.kick=d.acciones.es_rematable(target)
   var delta=target.p-p.p
   inp.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.12-1.48,Vector2(delta.x,delta.z).length()))
   inp.fire=inp.gun==10 or i%2==0
  else:inp.fire=false
  sim.step({1:inp},1./60.)
  peak=maxi(peak,d.vivos(sim))
  if d.ronda>=3:break
 print("OLAS ",d.ronda," BAJAS ",p.kills," PUNTOS ",d.puntuacion," RACHAS ",d.mejor_combo," TIROS ",p.shots," ACTORES ",peak)
 check(d.ronda>=3 and p.kills>=d.tamano(1)+d.tamano(2)-2 and d.puntuacion>3500,"Dos oleadas superadas mediante disparos y remates de la simulación")
 check(bool(p.owned&2),"Escopeta recogida del mapa")
 check(peak<=d.MAX_VIVOS and d.mejor_combo>=1,"Actores acotados, rachas y puntuación")
 check(not sim.finished and sim.bells==0,"No acaba al activar campanas")
 check(p.reserve>=0 and p.ammo>=0,"Munición válida")
 d.combo=0;d.caos_tiempo=0.
 for i in 8:d.baja(p,{"k":0,"p":p.p})
 check(d.caos_activaciones>=1,"Racha de ocho activa caos")
 var a=preload("res://noche/armas.gd")
 p.arcade_caos=true;p.gun=4;p.rifle=30;p.cool=0.;p.stage_r=0
 var previo=p.rifle
 check(a.consume(p) and p.rifle==previo,"Caos mantiene cargador y dispara")
 d.ronda=4;d.empezar(p)
 check(d.ronda==5 and d.pendientes==d.tamano(5) and d.tamano(5)>d.tamano(4)*1.3,"Quinta oleada de locura reforzada")
 if g.vista_brutal and g.vista_brutal.cargar():
  check(g.vista_brutal.disponible(0) and g.vista_brutal.disponible(4),"Sprites locales de Brutal Doom funcionales")
 else:check(is_instance_valid(g.vista_armas),"Fallback original si no hay recursos locales")
 # Velocidad de rifle arcade, disparando mantenido.
 check(preload("res://noche/armas.gd").cadencia(p,4)<.12,"Arma automática arcade")
 g.queue_free()
 print("ARCADE · ",errores," fallos")
 await process_frame;quit(errores)
