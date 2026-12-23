extends SceneTree
const Arms=preload("res://noche/armas.gd")
var errores=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var pick=d.pickups;var p=sim.players[1]
 check(p.owned==1 and p.mag==Arms.PISTOL,"Pistola inicial")
 check(pick.objetos.size()==28 and pick.objetos.filter(func(q):return q.gun>=0).size()==4,"4 armas por encontrar y 24 suministros fijos")
 var inicial=p.p
 var validos=true
 for q in pick.objetos:
  validos=validos and not sim.level.blocked(q.p,.48) and d.puntos.has(q.p)
  print("PICKUP ", q.gun," ",q.k," ",q.p)
 check(validos,"Todos los objetos sobre puntos navegables y no bloqueados")
 check(pick.objetos.all(func(q):return (q.gun in Arms.ARCADE_ACTIVAS if q.gun>=0 else q.k in [0,1,3,7])),"Sólo armas propias y munición compatible en la ciudad")
 var a=pick.objetos[0]
 check(a.p.distance_to(inicial)>3. and a.p.distance_to(inicial)<24.,"Escopeta accesible cerca del inicio")
 if DisplayServer.get_name()!="headless":
  var candidatos=d.puntos.filter(func(q):return q.distance_to(a.p)>3. and q.distance_to(a.p)<6. and sim.level.visible(q+Vector3.UP*1.48,a.p+Vector3.UP*.45))
  if not candidatos.is_empty():
   p.p=candidatos[0]
   var delta=a.p-p.p
   g.yaw=atan2(delta.x,-delta.z);g.pitch=atan2(.45-1.48,Vector2(delta.x,delta.z).length())
   g.reflect();g.update_view();pick.render();g.hud.queue_redraw()
   for i in 12:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/arcade-escopeta-pickup.png")
   p.p=inicial

 p.p=a.p+Vector3.UP*2.;pick.actualizar(sim,p,d.botin,.2)
 check(p.owned==1,"No recoge a través de desnivel de más de dos metros")
 p.p=a.p;pick.actualizar(sim,p,d.botin,.2);g.reflect()
 check(p.owned==3 and p.tube==Arms.TUBE and g.next_gun==Arms.SHOTGUN and a.t<0.,"Paso recoge escopeta, munición inicial y autoequipa")
 var recogidas=p.collect
 pick.actualizar(sim,p,d.botin,100.)
 check(p.collect==recogidas and a.t<0.,"Armas únicas, nunca se regeneran")
 for q in pick.objetos:
  if q.gun<2:continue
  p.p=q.p;pick.actualizar(sim,p,d.botin,.2)
 check(p.owned==Arms.ARCADE_MASCARA,"Encuentra las cuatro armas pasando físicamente por cada sitio")
 var caja=pick.objetos.filter(func(q):return q.k==0)[0]
 p.p=caja.p;p.ammo=0;p.tube=0
 pick.actualizar(sim,p,d.botin,.2)
 check(p.ammo>0 and caja.t>0.,"Caja fija recogida y entra en reposición")
 var cantidad=p.ammo
 pick.actualizar(sim,p,d.botin,.2)
 check(p.ammo==cantidad,"No se recoge dos veces consecutivas")
 pick.actualizar(sim,p,d.botin,caja.espera+1.)
 pick.actualizar(sim,p,d.botin,.2)
 check(p.ammo>cantidad,"Reposición con espera real")
 var med=pick.objetos.filter(func(q):return q.k==3)[0]
 p.hp=51;p.p=med.p;pick.actualizar(sim,p,d.botin,.2)
 check(p.hp==76,"Botiquín restaura 25 sin exceder cien")
 var armor=pick.objetos.filter(func(q):return q.k==7)[0]
 p.armour=45;p.p=armor.p;pick.actualizar(sim,p,d.botin,.2)
 check(p.armour==70,"Medalla de blindaje restaura 25")
 pick.render()
 check(pick.armas.multimesh.instance_count==4 and pick.suministros.multimesh.instance_count==24,"Dos lotes acotados, sin entidades físicas adicionales")
 var arsenal=p.owned;var reserva=p.reserve
 check(g.entrar_iglesia_arcade(),"Transición de entrada real a iglesia")
 check(p.owned==arsenal and p.reserve==reserva,"Conserva equipo y reservas en la iglesia")
 check(pick.objetos.size()==8 and pick.objetos.all(func(q):return q.p.x>480 and q.gun<0 and q.k in [0,1,3,7]),"Sólo suministros del interior; no quedan objetos de ciudad")
 check(pick.objetos.all(func(q):return not sim.level.blocked(q.p,.48) and d.puntos.has(q.p)),"Cajas iglesia alcanzables")
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(p.owned==1 and d.pickups.objetos.size()==28 and d.pickups.objetos.all(func(q):return q.t==0.),"Nueva partida restaura todos los pickups y pistola inicial")
 print("ARCADE PICKUPS · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
