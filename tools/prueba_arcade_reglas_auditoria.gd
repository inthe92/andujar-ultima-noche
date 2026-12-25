extends SceneTree
# Fallos de reglas hallados en la auditoría del 25 de diciembre.
const Arms=preload("res://noche/armas.gd")
const Punto=preload("res://noche/arcade/checkpoint.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func enemigo(sim,at:Vector3,alias:String,ola:=10):
 sim.add_enemy(at,sim.arcade.demonios.ESPECIES[alias].k)
 var e=sim.enemies.back();sim.arcade.demonios.configurar(e,alias,ola);return e
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1];var b=d.botin
 sim.enemies.clear();sim.bolts.clear()
 # Petardos: uno cada cuatro cajas de la horda, hasta cinco.
 b.cajas.clear();p.owned=Arms.ARCADE_MASCARA;p.hp=100;p.arcade_granadas=0
 var ganados=[]
 for i in 24:
  p.ammo=0;p.tube=0
  b.caja(p.p,0);b.cajas.back().gun=Arms.SHOTGUN;b.cajas.back().amount=8;b.cajas.back().botin_adaptativo=true
  b.actualizar(sim,p,.2);ganados.append(p.arcade_granadas)
 check(ganados[2]==0 and ganados[3]==1 and ganados[7]==2 and ganados[23]==5,"Cuatro cajas dan un petardo, con tope de cinco")
 p.arcade_granadas=0;b.para_petardo=0;p.ammo=96;p.tube=8;p.gun=Arms.SHOTGUN
 for i in 12:
  b.caja(p.p,0);b.cajas.back().gun=Arms.SHOTGUN;b.cajas.back().amount=8;p.ammo=40;b.actualizar(sim,p,.2)
 check(p.arcade_granadas==0,"Recoger la munición que tira el propio jugador no da petardos")
 # Caos: la racha larga lo sigue activando.
 d.combo=0;d.caos_activaciones=0;d.mejor_combo=0
 for i in 240:d.caos_tiempo=0.;d.baja(p,{"k":0,"p":p.p})
 check(d.caos_activaciones==30 and d.combo==240 and d.mejor_combo==240,"240 bajas seguidas activan el Caos 30 veces (%d)"%d.caos_activaciones)
 check("GRATIS" in d.aviso_caos(Arms.RIFLE) and not "GRATIS" in d.aviso_caos(Arms.SHOTGUN) and "RÁPIDOS" in d.aviso_caos(Arms.BRUSH),"El aviso de Caos coincide con lo que recibe cada arma")
 # Acierto: sólo lo marca el golpe del jugador.
 var e=enemigo(sim,p.p+Vector3(3,0,0),"cofrade");p.hit=0.;var seq=int(p.get("arcade_confirm_seq",0));var bajas=p.kills
 d.resaca.dano(sim,d,p,e,1.,-1,false,true)
 check(p.hit==0. and int(p.get("arcade_confirm_seq",0))==seq and e.golpes==1,"El golpe entre demonios no marca acierto")
 d.resaca.dano(sim,d,p,e,1.)
 check(p.hit>0. and int(p.arcade_confirm_seq)==seq+1,"El golpe del jugador sí lo marca")
 d.resaca.dano(sim,d,p,e,9999.,-1,false,true)
 check(e.life<=0. and p.kills==bajas+1,"La baja entre demonios se sigue contando")
 # Barriles en fila: cada uno prende al siguiente y el cohete también vale.
 var a=d.acciones;var dir=Vector3.ZERO
 for i in 48:
  var v=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/48.)
  if range(5).all(func(j):return not sim.level.blocked(d.natal+v*4.*j,.3)) and sim.level.visible(d.natal+Vector3.UP*.5,d.natal+v*16.+Vector3.UP*.5):dir=v;break
 check(dir!=Vector3.ZERO,"Hay una calle recta para la fila de barriles")
 sim.enemies.clear();a.barriles.clear()
 for j in 4:a.barriles.append({"p":d.natal+dir*4.*(j+1),"vivo":true})
 a.barriles[3].p+=dir*8.
 d.cohetes.resolver(sim,d,p,d.natal+dir*2.)
 check(a.barriles.map(func(q):return q.vivo)==[false,false,false,true],"El cohete prende el primero, la cadena llega al tercero y el aislado aguanta")
 # Continuar: las especies de oleadas superadas no vuelven a desfilar.
 var ruta="user://prueba-reglas-auditoria.dat"
 for resto in [ruta,ruta+".tmp"]:
  if FileAccess.file_exists(resto):DirAccess.remove_absolute(resto)
 sim.enemies.clear();sim.drops.clear();p.hp=80;p.ammo=40;p.tube=8;p.gun=Arms.SHOTGUN;p.arcade_berserk=0.;p.arcade_arma_preberserk=-1
 d.ronda=12;d.superadas=12;d.pendientes=0;d.jefe_derrotado=true;d.combo_tiempo=3.;d.caos_tiempo=0.;b.cajas.clear()
 var punto=Punto.new(ruta);var racha=d.combo
 check(punto.guardar(sim) and Punto.new(ruta).disponible(),"Un punto con racha de tres cifras se guarda y se vuelve a leer")
 d.demonios.cargar();d.combo=0
 check(racha>99 and punto.restaurar(sim) and d.combo==racha,"La racha se restaura")
 var orden=[]
 for i in 40:orden.append(d.demonios.elegir(13,70-i,d.rng,false,0))
 var estreno={}
 for i in 14:estreno[orden[i]]=true
 check(estreno.size()<13,"Tras continuar en la ola 13 no desfilan todas las especies (%d distintas en 14)"%estreno.size())
 d.demonios.cargar();d.demonios.dar_por_vistas(8)
 orden=[]
 for i in 3:orden.append(d.demonios.elegir(9,70-i,d.rng,false,2))
 check("demonio_alada" in orden and "mayordomo_caos" in orden,"La especie nueva de la siguiente ola sí se presenta")
 punto.borrar()
 print("ARCADE REGLAS AUDITORIA · ",errores," fallos")
 g.queue_free();await process_frame;quit(errores)
