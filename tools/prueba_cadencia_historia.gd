extends SceneTree
# Ejercita la pistola ficticia de Historia en la escena real y compara
# tiempos de juego con Arcade y escopeta para evitar regresiones.
const A=preload("res://noche/armas.gd")
const DT=1./60.
var fallos=0
func _initialize():run.call_deferred()
func check(ok,msg):
 if not ok:
  fallos+=1
  push_error(msg)
func intervalos(p,gun,duracion,held=false):
 var instantes=[]
 for i in duracion:
  var down=held or i%2==0
  if A.step(p,DT,gun,down,false) and A.consume(p):instantes.append(i*DT)
 return instantes
func minimo(t):
 var d=INF
 for i in range(1,t.size()):d=minf(d,t[i]-t[i-1])
 return d
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false);g.set_physics_process(false)
 if not g.story_view:
  check(false,"Ejecutar -- --centro --solo --historia");quit(1);return
 g.begin()
 g.muted=true
 var p=g.sim.players[1]
 p.owned=3;p.mag=15;p.balas=30;p.ammo=24;p.tube=8
 p.cool=0.;p.stage_r=A.IDLE;p.gun=A.SIDEARM;p.was_down=false
 var held=p.duplicate(true)
 var t=intervalos(held,A.SIDEARM,120,true)
 check(t.size()==1,"Gatillo mantenido no dispara ráfaga")
 var rapida=p.duplicate(true)
 t=intervalos(rapida,A.SIDEARM,180)
 var d=minimo(t)
 check(t.size()>=5 and t.size()<=8 and d>=A.RATE_PISTOLA_HISTORIA-.0001,"Pulsaciones repetidas respetan 0,42 s")
 var arcade=p.duplicate(true)
 arcade.erase("balas")
 var t_arc=intervalos(arcade,A.SIDEARM,120,true)
 check(absf(minimo(t_arc)-A.RATE[A.SIDEARM])<=DT+.001 and t_arc.size()>t.size(),"Cadencia Arcade no modificada")
 var escopeta=p.duplicate(true)
 escopeta.gun=A.SHOTGUN
 var t_s=intervalos(escopeta,A.SHOTGUN,180,true)
 check(absf(minimo(t_s)-A.RATE[A.SHOTGUN])<=DT+.001,"Cadencia de escopeta intacta")
 var frame=p.duplicate(true)
 A.consume(frame)
 check(A.frame(frame,A.SIDEARM)==A.Frames.NAMES.find("PISTA") and is_equal_approx(frame.shot,.115),"Primer fotograma y duración de destello originales")
 for i in 16:A.step(frame,DT,A.SIDEARM,false,false)
 check(frame.cool>0. and frame.shot==0. and A.frame(frame,A.SIDEARM)==A.Frames.NAMES.find("PISTE"),"Pose asentada antes del siguiente tiro")
 # Entrada real de combate: pulsaciones rápidas en la simulación del Centro.
 g.sim.enemies.clear()
 var m=g.sim.rescue
 m.change(m.VOCES)
 var cmd={"axes":Vector2.ZERO,"dir":Vector2(g.yaw,0),"fire":false,"jump":false,"gun":A.SIDEARM,"fast":false,"reload":false}
 var tiempo=[]
 for i in 180:
  cmd.fire=i%2==0
  var previo=p.shots
  g.sim.step({1:cmd},DT)
  if p.shots>previo:tiempo.append(i*DT)
 check(tiempo.size()>=5 and minimo(tiempo)>=.42-.0001,"La simulación del Centro respeta el intervalo")
 print("CADENCIA HISTORIA · ",t.size()," pulsaciones aceptadas en 3 s · mínimo ",d," s · Arcade ",minimo(t_arc)," s · Escopeta ",minimo(t_s)," s · ",fallos," fallos")
 quit(int(fallos>0))
