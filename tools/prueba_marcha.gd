extends SceneTree
const Walk=preload("res://noche/marcha.gd")
const Match=preload("res://noche/partida.gd")
const DT=1./60.
var failures=0

func check(ok,label):
 if not ok:
  push_error(label)
  failures+=1

func _initialize():
 run.call_deferred()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 var sim=Match.new(g.district)
 sim.online=true
 sim.tour=true
 var inputs={}
 for id in [1,2]:
  sim.spawn(id)
  sim.players[id].p=Vector3(-36,0,96)
  inputs[id]={"dir":Vector2(PI,0),"axes":Vector2.UP,"jump":false,"fast":id==2,"fire":false,"gun":0}
 for i in 60:
  sim.step(inputs,DT)
 var p=sim.players[1]
 var runner=sim.players[2]
 check(is_equal_approx(runner.v.z,Walk.RUN) and runner.p.z>p.p.z+1.,"El segundo jugador corre con Mayús")
 inputs[2].fast=false
 for i in 60:sim.step(inputs,DT)
 check(is_equal_approx(runner.v.z,Walk.FORWARD),"Soltar Mayús vuelve a la marcha")
 print("Avance en dos segundos ",p.p.z-96.," m")
 check(is_equal_approx(p.v.z,Walk.FORWARD) and p.p.z>102.3 and p.p.z<102.5,"Avance gradual")
 var start=p.p
 inputs[1].axes=Vector2.ZERO
 for i in 11:sim.step(inputs,DT)
 print("Frenada ",p.p.distance_to(start)," m")
 check(p.v.is_zero_approx() and p.p.distance_to(start)<.23,"Frenada")
 for row in [[Vector2.DOWN,Walk.BACK],[Vector2.LEFT,Walk.SIDE],[Vector2.UP*.5,Walk.FORWARD*.5]]:
  var v=Vector3.ZERO
  for i in 60:v=Walk.velocity(v,row[0],0.,true,DT)
  check(is_equal_approx(v.length(),row[1]),"Velocidad "+str(row))
 var v=Vector3.ZERO
 var offset=0.
 for i in 76:
  v=Walk.velocity(v,Vector2.RIGHT,0.,true,DT)
  offset+=v.x*DT
 check(offset>2.7,"Esquiva lateral del veneno")
 print("Esquiva ",offset," m")
 var limit=0.
 for i in 180:
  v=Walk.velocity(v,Vector2(1,-1),i*.02,i%42==0,DT)
  limit=maxf(limit,v.length())
 check(limit<=Walk.FORWARD+.001,"Aceleración aérea")
 for i in 90:
  v=Walk.velocity(v,Vector2(12,-12),0.,true,DT,true)
  check(v.length()<=Walk.RUN+.001,"Límite al correr en diagonal")
 for i in 15:v=Walk.velocity(v,Vector2.ZERO,0.,true,DT,true)
 check(v.is_zero_approx(),"Freno de carrera")
 print("Marcha · ",failures," fallos")
 g.queue_free()
 await process_frame
 await process_frame
 quit(failures)
