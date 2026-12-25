extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var b=d.botin;var p=sim.players[1]
 check(p.owned==1 and p.ammo==0 and p.reserve==0 and p.arcade_cargas.max()==0,"Solo pistola y ninguna munición inicial ajena")
 var cerca=d.puntos.filter(func(q):return q.distance_to(p.p)<14. and q.distance_to(p.p)>3. and sim.level.visible(p.p+Vector3.UP*1.48,q+Vector3.UP*1.1))
 sim.add_enemy(cerca[0],0);var e=sim.enemies.back();e.life=100.
 var delta:Vector3=e.p-p.p
 p.dir=Vector2(atan2(delta.x,-delta.z),atan2(1.1-1.48,Vector2(delta.x,delta.z).length()))
 var front=Vector3(sin(p.dir.x),0,-cos(p.dir.x));var right=Vector3(cos(p.dir.x),0,sin(p.dir.x))
 p.cool=0.;p.stage_r=0
 sim.shoot(p,front,right)
 check(is_equal_approx(e.life,88.),"Pistola base: 12 puntos de daño de torso")
 p.cool=0.;p.mag=0
 for i in 120:Arms.step(p,1./60.,0,false,true)
 check(p.mag==Arms.PISTOL,"Pistola se recarga sin reserva")
 p.arcade_dano=2.5;p.cool=0.;p.stage_r=0
 sim.shoot(p,front,right)
 check(is_equal_approx(e.life,58.),"Mejora de daño de pistola aplicable")
 var cart=p.ammo;var bal=p.reserve
 var premio={"k":0,"p":cerca[0],"municion_arcade":true}
 d.baja(p,premio)
 check(b.cajas.is_empty(),"Pistola infinita: ningún suministro ajeno")
 d.empezar(p)
 check(p.ammo==cart and p.reserve==bal,"Oleada no concede munición automática")
 var especial={"life":100.,"flash":0.}
 for i in 7:b.marcar(especial)
 check(especial.get("municion_arcade",false),"Variante de suministro determinista entre enemigos normales")
 var jefe={"jefe_arcade":true}
 b.marcar(jefe)
 check(not jefe.has("municion_arcade"),"Jefes no reciben marcador de suministro")
 d.pickups.ganar_arma(p,Arms.SHOTGUN)
 p.ammo=0;p.tube=0
 b.baja(p,premio)
 check(b.cajas.size()==1 and b.cajas[0].gun==Arms.SHOTGUN and p.ammo==0,"Destino físico adaptativo, no repone automáticamente")
 b.cajas[0].p=p.p;b.actualizar(sim,p,.11)
 check(p.ammo==8 and p.arcade_reserva[Arms.DOBLE]==0 and b.cajas.is_empty(),"Cartuchos sólo para escopeta poseída")
 p.ammo=48
 b.baja(p,premio)
 check(b.cajas.is_empty(),"No suelta munición para arma abastecida")
 r_dummy(d,p)
 p.ammo=48;p.rifle=30;p.reserve=70;p.arcade_cargas[Arms.DOBLE]=2;p.arcade_reserva[Arms.DOBLE]=10
 p.arcade_cargas[Arms.LANZACOHETES]=0;p.arcade_reserva[Arms.LANZACOHETES]=0
 for i in 8:b.baja(p,premio)
 check(b.cajas.size()==2 and b.cajas.all(func(c):return c.gun==Arms.LANZACOHETES and c.amount==1),"Cohetes escasos y pendientes computados, sin acumulación redundante")
 check(b.FRECUENCIAS[Arms.SHOTGUN]>b.FRECUENCIAS[Arms.DOBLE] and b.FRECUENCIAS[Arms.DOBLE]>b.FRECUENCIAS[Arms.LANZACOHETES],"Frecuencia de botín decreciente según potencia")
 b.cajas.clear();b.caja(p.p,2);b.actualizar(sim,p,.11)
 check(p.arcade_reserva[Arms.LANZACOHETES]==1 and p.arcade_reserva[Arms.PLASMA]==0,"Caja de mapa repone un cohete, nunca células")
 p.gun=Arms.DOBLE;p.arcade_cargas[Arms.DOBLE]=0;p.arcade_reserva[Arms.DOBLE]=0
 check(not Arms.can_load(p),"Doble escopeta sin reserva no recarga")
 b.caja(p.p,0);b.actualizar(sim,p,.11)
 check(p.arcade_reserva[Arms.DOBLE]==4,"Cartuchos de mapa reponen doble escopeta")
 p.cool=0.;p.stage_r=0
 for i in 120:Arms.step(p,1./60.,Arms.DOBLE,false,true)
 check(p.arcade_cargas[Arms.DOBLE]==2 and p.arcade_reserva[Arms.DOBLE]==2,"Recarga de doble consume reserva real")
 for i in 100:b.caja(cerca[i%cerca.size()],i%2)
 check(b.cajas.size()==36,"Botín acotado a 36 cajas")
 b.render()
 check(b.cuerpo.multimesh.visible_instance_count==36 and (b.cuerpo.multimesh.use_custom_data or (is_instance_valid(b.cinta) and b.cinta.multimesh.visible_instance_count==36)),"Lotes ligeros de cajas, 36 instancias como máximo")
 if DisplayServer.get_name()!="headless":
  g.prepare();sim=g.sim;d=sim.arcade;b=d.botin;p=sim.players[1]
  p.hp=84;p.armour=45;d.ronda=1;d.pendientes=17;d.zonas.creditos=600
  p.p=d.puntos.reduce(func(a,v):return v if v.distance_squared_to(Vector3(-5,0,-82))<a.distance_squared_to(Vector3(-5,0,-82)) else a,d.natal)
  var q=d.puntos.filter(func(a):return a.distance_to(p.p)>2 and a.distance_to(p.p)<7 and sim.level.visible(p.p+Vector3.UP,a+Vector3.UP))
  var frente=Vector3(sin(2.46),0,-cos(2.46))
  q=q.filter(func(a):return (a-p.p).normalized().dot(frente)>.72)
  q.sort_custom(func(a,v):return a.distance_squared_to(p.p+frente*4.)<v.distance_squared_to(p.p+frente*4.))
  for i in mini(3,q.size()):b.caja(q[i],i%2)
  b.render();g.reflect()
  g.yaw=2.46;g.pitch=-.025
  g.arcade_hud.mostrar_fps=false
  g.update_view();g.hud.queue_redraw()
  # Aislar el encuadre de los movimientos del ratón del usuario.
  g.set_process_input(false)
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  g.set_process(true)
  for i in 24:await RenderingServer.frame_post_draw
  g.set_process(false)
  root.get_texture().get_image().save_png("/tmp/arcade-hud-romero.png")
 g.queue_free();await process_frame
 print("ARCADE MUNICION · ",errores," fallos");quit(errores)
func r_dummy(d,p):
 for k in Arms.ARCADE_ACTIVAS:d.pickups.ganar_arma(p,k)
