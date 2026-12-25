extends SceneTree
# Disparar frena a un demonio, no lo anula; el final de partida no se queda seco.
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
# Ataques en un minuto con el demonio pegado al jugador y un impacto cada cierto tiempo.
func ataques(sim,alias:String,cada:float,jefe=false)->int:
 var p=sim.players[1];var dem=sim.arcade.demonios
 var lado=Vector3(1.6,0,0)
 for i in 16:
  var v=Vector3(1.6,0,0).rotated(Vector3.UP,i*TAU/16.)
  if sim.level.visible(p.p+Vector3.UP*1.08,p.p+v+Vector3.UP*1.12) and not sim.level.blocked(p.p+v,.6):lado=v;break
 sim.enemies.clear();sim.add_enemy(p.p+lado,dem.ESPECIES[alias].k)
 var e=sim.enemies.back();dem.configurar(e,alias,10);e.jefe_arcade=jefe;e.delay=0.
 var n=0;var antes=0.;var t=0.
 for i in 3600:
  e.life=500.;p.hp=100;p.safe=1.;sim.bolts.clear();e.p=p.p+lado
  t+=1./60.
  if cada>0. and t>=cada:t-=cada;e.flash=.12
  sim.monsters(1./60.)
  if e.release>0. and antes<=0.:n+=1
  antes=e.release
 return n
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 for alias in ["cofrade","nazareno_fuego"]:
  var libre=ataques(sim,alias,0.)
  for cada in [Arms.ARCADE_CAD[Arms.RIFLE],Arms.ARCADE_CAD[Arms.SHOTGUN]]:
   var n=ataques(sim,alias,cada)
   check(n>=3 and n<=libre*.8,"%s: %d ataques por minuto con un impacto cada %.2f s, %d sin fuego"%[alias,n,cada,libre])
 check(ataques(sim,"cofrade",.105,true)>=ataques(sim,"cofrade",0.)-2,"Los jefes siguen sin frenarse")
 var b=d.botin
 b.ronda=12;var base=b.abundancia();b.ronda=20;var final=b.abundancia();b.ronda=80
 check(base==1. and final>1.8 and final<2.1 and b.abundancia()==final,"El suministro crece de la ola 13 a la 20 y se detiene")
 check(is_equal_approx(d.demonios.frecuencia_especial(14),.28) and is_equal_approx(d.demonios.frecuencia_especial(20),.46) and is_equal_approx(d.demonios.frecuencia_especial(60),.46),"Más especies especiales desde la ola 15, con tope")
 d.ronda=16;d.empezar(p);check(b.ronda==17,"El botín conoce la ola en curso")
 print("ARCADE EQUILIBRIO · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
