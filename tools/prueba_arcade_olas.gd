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
 check(d.ronda==1 and d.restantes(sim)==17 and d.vivos(sim)>=1 and d.vivos(sim)<=3,"Primera oleada de 17, aparición gradual")
 check(sim.enemies.all(func(e):return not sim.level.blocked(e.p,.12)), "Enemigos en espacio navegable")
 # El jugador puede recoger una escopeta en la calle, sin nivel ni menú.
 var escopeta=d.pickups.objetos[0]
 var regreso=p.p
 p.p=escopeta.p;d.pickups.actualizar(sim,p,d.botin,.2);p.p=regreso
 check(bool(p.owned&2),"Escopeta recogida del mapa")
 var peak=d.vivos(sim)
 for i in 11500:
  p.safe=20.
  inp.gun=1 if p.owned&2 else 0
  var best=INF
  var target=null
  for e in sim.enemies:
   if e.life<=0:continue
   var delta=e.p-p.p
   if delta.length()<best and sim.level.visible(p.p+Vector3.UP*1.48,e.p+Vector3.UP*1.1):
    best=delta.length();target=e
  if target!=null:
   var delta=target.p-p.p
   inp.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.12-1.48,Vector2(delta.x,delta.z).length()))
   inp.fire=true
  else:inp.fire=false
  sim.step({1:inp},1./60.)
  peak=maxi(peak,d.vivos(sim))
  if d.ronda>=3:break
 print("OLAS ",d.ronda," BAJAS ",p.kills," PUNTOS ",d.puntuacion," RACHAS ",d.mejor_combo," TIROS ",p.shots," ACTORES ",peak)
 check(d.ronda>=3 and p.kills>=35 and d.puntuacion>3500,"Dos oleadas superadas mediante disparos de la simulación")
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
 check(d.ronda==5 and d.pendientes==45,"Quinta oleada de locura reforzada")
 if g.vista_brutal and g.vista_brutal.cargar():
  check(g.vista_brutal.disponible(0) and g.vista_brutal.disponible(4),"Sprites locales de Brutal Doom funcionales")
 else:check(is_instance_valid(g.vista_armas),"Fallback original si no hay recursos locales")
 # Velocidad de rifle arcade, disparando mantenido.
 check(preload("res://noche/armas.gd").cadencia(p,4)<.12,"Arma automática arcade")
 g.queue_free()
 print("ARCADE · ",errores," fallos")
 await process_frame;quit(errores)
