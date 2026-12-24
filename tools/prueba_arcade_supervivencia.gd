extends SceneTree
const Arms=preload("res://noche/armas.gd")
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 p.hp=35;p.armour=0;p.safe=0.;p.hurt=0.;d.ronda=2
 d.empezar(p)
 check(p.hp==35 and p.armour==0,"No cura automáticamente al avanzar")
 for i in 16:
  p.kills+=1;d.baja(p,{"k":0,"p":p.p})
 check(p.hp==35 and p.armour==0,"Rachas no dan salud ni blindaje gratis")
 var e={"k":0,"p":p.p,"arcade_baja_arma":Arms.BRUSH}
 d.baja(p,e)
 check(p.hp==35 and d.botin.cajas.size()==1 and d.botin.cajas[0].k==Arte.BOTIQUIN,"Motosierra produce salud física, no instantánea")
 d.botin.actualizar(sim,p,.11)
 check(p.hp==47 and d.botin.cajas.is_empty(),"Botiquín real recupera 12 puntos")
 d.pickups.ganar_arma(p,Arms.SHOTGUN);p.ammo=0;p.tube=0
 d.botin.cajas.clear();d.botin.rng.seed=1234
 d.botin.desbrozadas=3
 d.baja(p,{"k":0,"p":p.p,"arcade_baja_arma":Arms.DESBROZADORA})
 check(d.botin.cajas.size()==1 and d.botin.cajas[0].gun==Arms.SHOTGUN,"Cuarta baja de desbrozadora entrega munición necesaria")
 d.botin.cajas.clear();p.hp=99;p.ammo=48
 d.baja(p,e)
 check(d.botin.cajas.is_empty(),"No da botín superfluo con vida y munición abundantes")
 p.hp=100;p.armour=0;p.safe=0.;p.hurt=0.;p.arcade_invul=0.;d.ronda=15
 for i in 10:
  p.hurt=0.;sim.wound(p,12,Vector3.FORWARD)
 check(p.hp==0,"Jugar sin evitar ataques puede acabar en muerte")
 g.queue_free();await process_frame
 print("ARCADE SUPERVIVENCIA · ",errores," fallos");quit(errores)
