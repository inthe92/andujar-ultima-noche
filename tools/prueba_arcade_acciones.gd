extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin();Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
 var sim=g.sim;var d=sim.arcade;var a=d.acciones;var p=sim.players[1]
 d.zonas.zona=4;d.zonas.aplicar(d)
 var q=d.puntos.reduce(func(x,v):return v if v.distance_squared_to(Vector3(-32,0,72))<x.distance_squared_to(Vector3(-32,0,72)) else x,d.natal)
 p.p=q
 var front=Vector3.BACK;var right=Vector3.LEFT
 p.dir=Vector2(PI,0.)
 var inp={"axes":Vector2.ZERO,"dir":p.dir,"fire":false,"jump":false,"fast":false,"gun":0,"reload":false}
 # Explicit real input routed from the game.
 var ev=InputEventKey.new();ev.keycode=KEY_Q;ev.pressed=true;g._input(ev)
 check(g.acciones_pulsadas.get("kick",false),"Q solicita patada desde la entrada real")
 g.acciones_pulsadas.clear()
 sim.enemies.clear();sim.add_enemy(p.p+front*1.35,0)
 var e=sim.enemies.back();e.life=22.;p.hp=70
 a.entrada(sim,d,p,{"kick":true},.05,true,front,right)
 check(e.life<=0 and p.hp==78 and a.remates==1,"Remate cercano real, cura y recompensa")
 sim.enemies.clear();p.arcade_kick=0.;p.arcade_kick_fx=0.
 a.entrada(sim,d,p,{"crouch":true},.2,true,front,right)
 check(p.arcade_eye<1.0 and p.arcade_marcha<1.,"Agacharse baja cámara y marcha")
 a.entrada(sim,d,p,{"ads":true},.2,true,front,right)
 check(p.arcade_ads and p.arcade_eye>1.3,"Apuntado activo y cámara vuelve a altura normal")
 a.entrada(sim,d,p,{"roll":-1},.05,true,front,right)
 check(p.arcade_roll>0. and p.v.dot(right)<0. and p.arcade_roll_cd>0.,"Esquiva lateral y enfriamiento")
 p.arcade_roll=0.;p.arcade_roll_cd=0.
 p.gun=0;p.mag=4;p.cool=0.;p.stage_r=0
 a.entrada(sim,d,p,{"dual":true},.05,true,front,right)
 check(g.vista_brutal.alias_para(p,0)=="pistola","Sin variantes duales con arte ajeno")
 check(Arms.consume(p) and p.mag==3,"Pistola consume una unidad del cargador")
 p.cool=0.;p.mag=0;p.stage_r=0
 a.entrada(sim,d,p,{"light":true},.05,true,front,right);a.render(p)
 check(a.linterna.visible and not a.linterna.shadow_enabled,"Linterna sin sombras, conmutación real")
 a.entrada(sim,d,p,{"light":true},.05,true,front,right);a.render(p)
 check(not a.linterna.visible,"Linterna vuelve a apagarse")
 # Granadas y detonaciones, con el presupuesto de FX de Survivors.
 a.entrada(sim,d,p,{"grenade":true},.05,true,front,right)
 check(p.arcade_granadas==2 and a.granadas.size()==1,"Petardo consume unidad y aparece proyectil")
 a.granadas[0].t=.01
 var at:Vector3=a.granadas[0].p
 sim.enemies.clear();sim.add_enemy(Vector3(at.x,p.p.y,at.z),0);e=sim.enemies.back();e.life=30.
 a.actualizar(sim,d,p,.06)
 check(a.granadas.is_empty() and e.life<=0,"Explosión real aplica daño a enemigos")
 sim.enemies.clear();sim.add_enemy(p.p+front*1.1,0);e=sim.enemies.back();e.life=20.
 a.entrada(sim,d,p,{"shield":true},.05,true,front,right)
 check(p.arcade_escudo==e.id and e.arcade_held,"Escudo humano de un infectado debilitado")
 p.safe=0.;p.hurt=0.;p.armour=0;p.hp=100
 sim.wound(p,20,front)
 check(p.hp==100 and p.arcade_escudo_hp==18,"Escudo absorbe daño antes que el jugador")
 sim.wound(p,30,front)
 check(p.arcade_escudo<0 and e.life<=0 and p.hp<100,"Escudo se rompe y termina la retención")
 sim.enemies.clear()
 check(a.barriles.size()>=4 and a.barriles.size()<=a.MAX_BARRILES,"Barriles colocados en la ciudad navegable")
 var Acc=a.get_script()
 var limpios=func():return a.barriles.all(func(b):return d.pickups.objetos.all(func(o):return o.p.distance_to(b.p)>=Acc.HUECO_BARRIL) and sim.impulsos.pads.all(func(o):return o.p.distance_to(b.p)>=2.))
 check(a.barriles.size()==8 and limpios.call(),"Ningún barril pisa un arma, un objeto ni una plataforma")
 check(a.barriles.filter(func(b):return b.p.distance_to(d.natal)<22.).size()>=5,"Cinco barriles rodean la salida")
 var juntos=true;var cuantos=99;var a_la_vista=false;var sitio_previo=p.p
 for destino in [Vector3(8,0,-72),Vector3(36,0,-30),Vector3(0,0,16),Vector3(26,0,70)]:
  p.p=sim.level.nodes.get_point_position(sim.level.nodes.get_closest_point(destino));p.dir=Vector2.ZERO
  var antes=a.barriles.map(func(b):return b.p)
  a.acercar_barriles(sim,d,p);juntos=juntos and limpios.call()
  cuantos=mini(cuantos,a.barriles.filter(func(b):return b.p.distance_to(p.p)<34.).size())
  for i in 8:
   var v:Vector3=a.barriles[i].p-p.p
   if a.barriles[i].p!=antes[i] and v.z<0. and sim.level.visible(p.p+Vector3.UP*1.4,a.barriles[i].p+Vector3.UP*.7):a_la_vista=true
 check(juntos and not a_la_vista and cuantos>=4,"Los enteros te siguen por la ciudad, sin aparecer a la vista (%d cerca)"%cuantos)
 a.barriles[2].vivo=false;var gastado=a.barriles[2].p;p.p=d.natal;a.acercar_barriles(sim,d,p)
 check(not a.barriles[2].vivo and a.barriles[2].p==gastado,"El que explotó no vuelve")
 a.barriles[2].vivo=true;p.p=sitio_previo
 var barril=a.barriles[0]
 var al=barril.p+Vector3.UP*.55
 var origen=al-Vector3.BACK*2.
 p.dir=Vector2(PI,0.)
 check(a.disparar_barril(sim,d,p,origen,Vector3.BACK,[]) and not barril.vivo,"Disparo destruye barril y activa explosión")
 a.premios.clear();a.baja(d,p,{"elite_arcade":true,"p":p.p});a.premios[0].k=2
 a.actualizar(sim,d,p,.11)
 check(p.arcade_invul>0. and a.premios.is_empty(),"Potenciador real, invulnerabilidad temporal")
 p.arcade_invul=0.
 # Infighting: proyectil de demonio toca al romero, que recuerda al agresor.
 sim.enemies.clear();sim.add_enemy(p.p+front*4.,0);var victima=sim.enemies.back()
 sim.add_enemy(p.p+front*2.,0);var atacante=sim.enemies.back()
 var centro:Vector3=victima.p+Vector3.UP*.9
 var hp= victima.life
 sim.bolts.clear();sim.bolts.append({"kind":4,"p":centro-front,"v":front*20.,"g":0.,"life":1.,"dmg":12,"owner":atacante.id,"familia":"imp"})
 sim.step_bolts(.1)
 check(victima.life<hp and victima.arcade_rival==atacante.id and a.infighting>0,"Fuego cruzado real provoca rivalidad")
 # Botín manual, sin generar munición extra.
 d.pickups.ganar_arma(p,Arms.RIFLE);p.gun=Arms.RIFLE;p.rifle=9;p.reserve=30
 a.descargar(p)
 check(p.rifle==0 and p.reserve==39,"Descargar arma conserva unidades")
 var anterior=p.reserve
 d.botin.soltar(p,front,sim.level)
 var item=d.botin.cajas.back()
 check(item.has("gun") and p.reserve==anterior-item.amount,"Soltar reserva crea caja correspondiente")
 check(d.botin.recoger(p,item) and p.reserve==anterior,"Recoger la caja recupera únicamente la cantidad soltada")
 if DisplayServer.get_name()!="headless":
  g.prepare();sim=g.sim;d=sim.arcade;a=d.acciones;p=sim.players[1]
  p.arcade_kick_fx=.18;p.hp=84;d.ronda=2;d.pendientes=20
  g.arcade_hud.mostrar_fps=false
  g.reflect();g.yaw=2.46;g.pitch=0.;g.update_view();g.hud.queue_redraw()
  for i in 20:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-brutal-patada.png")
 g.queue_free();await process_frame
 print("ARCADE ACCIONES · ",errores," fallos");quit(errores)
