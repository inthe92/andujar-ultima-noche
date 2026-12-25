extends SceneTree
# Fusil en ráfaga con el botón mantenido, y relevo al quedarse sin balas.
const Arms=preload("res://noche/armas.gd")
const DT=1./60.
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func dedo(g,pulsa:bool,i:=3):
 var t=InputEventScreenTouch.new();t.index=i;t.pressed=pulsa;t.position=g.pad_input.centers.fire;g._input(t)
func raton(g,pulsa:bool):
 var m=InputEventMouseButton.new();m.button_index=MOUSE_BUTTON_LEFT;m.pressed=pulsa;m.position=Vector2(400,200);g._input(m)
func pasos(g,n:int)->int:
 var p=g.sim.players[1];var antes:int=p.shots
 for i in n:p.hp=100;p.safe=99.;g.sim.enemies.clear();g.sim.arcade.botin.cajas.clear();g._physics_process(DT)
 return p.shots-antes
func run():
 var g=load("res://noche/centro.tscn").instantiate();root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.menu_arcade.persistir=false;g.pad_input.arcade=true
 for tactil in [false,true]:
  var como="dedo" if tactil else "ratón"
  g.state="title";g.iniciar_arcade(false);g.touch=tactil;g.pad_input.layout(g.hud.size)
  var p=g.sim.players[1];var pulsar=(func(si):dedo(g,si)) if tactil else (func(si):raton(g,si))
  p.owned|=(1<<Arms.RIFLE)|(1<<Arms.SHOTGUN);p.rifle=30;p.reserve=30;p.ammo=0;p.tube=0
  g.reflect();g.next_gun=Arms.RIFLE;pasos(g,30)
  pulsar.call(true)
  var n=pasos(g,60);check(n>=8,"Mantener con %s: %d balas en un segundo"%[como,n])
  # Remate en mitad de la ráfaga, sin soltar.
  p.arcade_remate_seq=1;p.arcade_remate_fx=.5
  check(g.remate_congelado() and pasos(g,10)==0,"El remate para el arma")
  p.arcade_remate_fx=0.;n=pasos(g,60)
  check(n>=6,"Tras el remate la ráfaga sigue sin volver a pulsar: %d"%n)
  # Soltar durante el remate: al volver no dispara sola.
  p.rifle=30;p.stage_r=0;p.arcade_remate_fx=.5;pasos(g,3);pulsar.call(false);p.arcade_remate_fx=0.;pasos(g,12)
  check(pasos(g,40)==0,"Soltar durante el remate deja de disparar")
  # Se gasta todo: recarga con lo que queda y luego cambia sola.
  p.rifle=2;p.reserve=3;p.stage_r=0;pulsar.call(true);pasos(g,150)
  check(p.rifle+p.reserve==0 and p.gun==Arms.SIDEARM and g.next_gun==Arms.SIDEARM,"Sin balas ni cartuchos, pasa a la pistola")
  check(pasos(g,30)==0,"La pistola no se vuelve automática por venir del fusil")
  pulsar.call(false);pasos(g,5)
  p.gun=Arms.RIFLE;g.next_gun=Arms.RIFLE;p.ammo=5;p.tube=5;pasos(g,20)
  check(p.gun==Arms.SHOTGUN and str(p.msg).ends_with("ESCOPETA"),"Con cartuchos, pasa a la escopeta y lo dice")
  p.gun=Arms.SIDEARM;g.next_gun=Arms.SIDEARM;pasos(g,20);g.select_weapon(Arms.RIFLE)
  check(g.next_gun==Arms.SIDEARM,"No deja sacar un arma vacía")
  g.swap(1);g.swap(1);check(g.next_gun==Arms.SIDEARM,"El botón de cambiar se salta la vacía")
  p.reserve=30;g.select_weapon(Arms.RIFLE);pasos(g,150)
  check(p.gun==Arms.RIFLE and p.rifle==30,"Con munición nueva vuelve a servir")
  g.clear_input()
 var p2=g.sim.players[1]
 for gun in Arms.RELEVO:
  p2.owned=1|(1<<gun);p2.rifle=0;p2.reserve=0;p2.ammo=0;p2.arcade_cargas.fill(0);p2.arcade_reserva.fill(0)
  check(Arms.seca(p2,gun) and Arms.relevo(p2)==Arms.SIDEARM,Arms.ARCADE_NAMES[gun]+" vacía da paso a la pistola")
 check(not Arms.seca(p2,Arms.BRUSH) and not Arms.seca(p2,Arms.DESBROZADORA),"Motosierra y desbrozadora nunca se secan")
 print("ARCADE RAFAGA · ",errores," fallos")
 g.free();quit(errores)
