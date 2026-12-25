extends SceneTree
const Arte=preload("res://noche/arcade/recursos_propios/atlas_sprite.gd")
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
 check(pick.objetos.size()==38 and pick.objetos.filter(func(q):return q.gun>=0).size()==7,"7 armas, 26 suministros fijos y 5 secretos")
 var giro=Arte.textura(pick.TEX)
 check(giro!=null and giro.get_size()==Vector2(2048,1536),"Atlas de seis armas × ocho vistas de 256px")
 if giro==null or pick.armas==null:quit(1);return
 var imagen=giro.get_image()
 var esperado=[Arms.DOBLE,Arms.SHOTGUN,Arms.RIFLE,Arms.BRUSH,Arms.DESBROZADORA,Arms.LANZACOHETES]
 for fila in esperado.size():
  var gun=esperado[fila]
  var celdas=[];var hashes=[]
  for fase in 8:
   var tiempo=(fase+.5)*pick.GIRO_PERIODO/8.-fila*.13
   var celda=pick.celda_arma(gun,tiempo)
   celdas.append(celda)
   if imagen:
    var region=imagen.get_region(Rect2i(fase*256,fila*256,256,256))
    hashes.append(hash(region.get_data()))
  check(celdas==range(fila*8,fila*8+8) and hashes.size()==8 and Array(hashes).all(func(h):return hashes.count(h)==1),"Ocho vistas distintas de "+Arms.ARCADE_NAMES[gun])
  var obj=pick.objetos.filter(func(q):return q.gun==gun)[0]
  check(is_equal_approx(pick.ancla_arma(obj.p,gun).y-pick.tam_arma(gun)*(240.-128.)/256.,obj.p.y+.025),"Base del sprite próxima al suelo: "+Arms.ARCADE_NAMES[gun])
 pick.render()
 check(pick.senales.multimesh.visible_instance_count==7 and pick.encendidas==1 and pick.proxima(p).get("gun",-1)==Arms.SHOTGUN,"Al empezar sólo está abierta la escopeta, y la guía lleva a ella")
 d.superadas=9;pick.superadas=9;pick.render()
 check(pick.armas!=null and pick.armas.multimesh.visible_instance_count==6 and is_instance_valid(pick.ballesta) and pick.ballesta.visible,"Las seis armas giratorias comparten lote, ballesta con sprite original")
 check(is_instance_valid(pick.senales) and pick.senales.multimesh.instance_count==7 and pick.senales.multimesh.visible_instance_count==7,"Siete armas con señal; no marca suministros ni secretos")
 var malla=pick.senales.multimesh.mesh
 check(malla.get_surface_count()==2 and malla.get_aabb().size.y>2.5,"Pentagrama en suelo y columna vertical en dos superficies compartidas")
 check(malla.surface_get_material(0).albedo_texture==Arte.textura(pick.TEX_SELLO),"El pentagrama usa la cuarta pose del atlas ritual original")
 check(malla.surface_get_material(0).no_depth_test==false and malla.surface_get_material(1).no_depth_test==false and pick.senales.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"Señales ocultas tras muros; sin luces ni sombras adicionales")
 if DisplayServer.get_name()!="headless":
  for i in 7:
   check(pick.senales.multimesh.get_instance_transform(i).origin.is_equal_approx(pick.objetos[i].p+Vector3.UP*.035) and pick.encendidas==7,"Señal encendida y centrada en recogida")
  var en_lote=pick.objetos.filter(func(q):return q.gun>=0 and q.gun!=Arms.BALLESTA)
  for i in 6:
   var obj=en_lote[i]
   var cell=roundi(pick.armas.multimesh.get_instance_custom_data(i).r*255.)
   check(cell==pick.celda_arma(obj.gun,pick.tiempo) and pick.armas.multimesh.get_instance_transform(i).origin.is_equal_approx(pick.ancla_arma(obj.p,obj.gun)),"Instancia real del atlas y ancla correcta")
 var inicial=p.p
 var validos=true
 for q in pick.objetos:
  validos=validos and not sim.level.blocked(q.p,.48) and d.puntos.has(q.p)
  print("PICKUP ", q.gun," ",q.k," ",q.p)
 check(validos,"Todos los objetos sobre puntos navegables y no bloqueados")
 check(pick.objetos.all(func(q):return (q.gun in Arms.ARCADE_ACTIVAS if q.gun>=0 else (q.k in [0,1,2,3,4,7] or q.has("secreto")))),"Sólo armas propias y munición compatible en la ciudad")
 var a=pick.objetos.filter(func(q):return q.gun==Arms.SHOTGUN)[0]
 check(a.p.distance_to(inicial)>3. and a.p.distance_to(inicial)<32.,"Escopeta accesible cerca del inicio")
 if DisplayServer.get_name()!="headless":
  var candidatos=d.puntos.filter(func(q):return q.distance_to(a.p)>3. and q.distance_to(a.p)<6. and sim.level.visible(q+Vector3.UP*1.48,a.p+Vector3.UP*.45))
  if not candidatos.is_empty():
   p.p=candidatos[0]
   var delta=a.p-p.p
   g.yaw=atan2(delta.x,-delta.z)+.30;g.pitch=atan2(.30-1.48,Vector2(delta.x,delta.z).length())
   var reloj_original=pick.tiempo
   pick.tiempo=(2.5)*pick.GIRO_PERIODO/8.-.13 # perfil lateral de escopeta
   g.arcade_hud.mostrar_fps=false
   g.reflect();g.update_view();pick.render();g.hud.queue_redraw()
   for i in 12:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/arcade-escopeta-giro-suelo.png")
   pick.tiempo=reloj_original
   p.p=inicial

 p.p=a.p+Vector3.UP*2.;pick.actualizar(sim,p,d.botin,.2)
 check(p.owned==1,"No recoge a través de desnivel de más de dos metros")
 p.p=a.p;pick.actualizar(sim,p,d.botin,.2);g.reflect()
 check(p.owned==3 and p.tube==Arms.TUBE and g.next_gun==Arms.SHOTGUN and a.t<0.,"Paso recoge escopeta, munición inicial y autoequipa")
 pick.render()
 check(pick.senales.multimesh.visible_instance_count==6,"Señal desaparece al recoger el arma")
 var recogidas=p.collect
 pick.actualizar(sim,p,d.botin,100.)
 check(p.collect==recogidas and a.t<0.,"Armas únicas, nunca se regeneran")
 for q in pick.objetos:
  if q.gun<0 or q==a:continue
  p.p=q.p;pick.actualizar(sim,p,d.botin,.2)
 check(p.owned==Arms.ARCADE_MASCARA,"Encuentra las siete armas pasando físicamente por cada sitio")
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
 check(p.armour==70,"Chaleco de blindaje restaura 25")
 pick.render()
 check(pick.armas.multimesh.instance_count==6 and pick.suministros.multimesh.instance_count==31,"Lotes de sprites acotados, sin entidades físicas adicionales")
 check(pick.senales.multimesh.visible_instance_count==0,"Ninguna señal permanece después de recoger todas las armas")
 var secretos=pick.objetos.filter(func(q):return q.has("secreto"))
 check(secretos.size()==5 and secretos.all(func(q):return q.espera==0. and q.p.distance_to(inicial)>15.),"Cinco secretos únicos, lejos del inicio")
 if DisplayServer.get_name()!="headless":
  # Encuadre real desde un punto navegable, sin alterar la posición del secreto.
  for q in secretos:
   var cerca=d.puntos.filter(func(v):return v.distance_to(q.p)>2.8 and v.distance_to(q.p)<5. and sim.level.visible(v+Vector3.UP*1.48,q.p+Vector3.UP*.45))
   if cerca.is_empty():continue
   p.p=cerca[0]
   var delta=q.p-p.p
   g.yaw=atan2(delta.x,-delta.z)+.26;g.pitch=atan2(.45-1.48,Vector2(delta.x,delta.z).length())
   var reloj_original=pick.tiempo
   pick.tiempo=(2.5)*pick.GIRO_PERIODO/8.-.13 # perfil lateral de escopeta
   g.arcade_hud.mostrar_fps=false
   g.reflect();g.update_view();pick.render();g.hud.queue_redraw()
   for n in 10:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("/tmp/arcade-secreto-%s.png"%q.secreto)
 var poderes=true
 for q in secretos:
  p.p=q.p;p.hp=51;p.armour=0;p.arcade_berserk=0.;p.arcade_invul=0.;d.caos_tiempo=0.
  var recogidas_antes=p.collect
  pick.actualizar(sim,p,d.botin,.2)
  poderes=poderes and q.t<0. and p.collect==recogidas_antes+1 and d.anuncio.begins_with("¡SECRETO")
  match q.secreto:
   0:poderes=poderes and p.arcade_berserk==15. and p.hp==76
   1:poderes=poderes and p.hp==100 and p.armour==45
   2:poderes=poderes and p.arcade_invul==10.
   3:poderes=poderes and d.caos_tiempo==15.
   4:poderes=poderes and p.armour==100
  pick.actualizar(sim,p,d.botin,100.)
  poderes=poderes and q.t<0. and p.collect==recogidas_antes+1
 check(poderes,"Todos los secretos se recogen una vez y conceden sus poderes")
 var arsenal=p.owned;var reserva=p.reserve
 check(g.entrar_iglesia_arcade(),"Transición de entrada real a iglesia")
 check(p.owned==arsenal and p.reserve==reserva,"Conserva equipo y reservas en la iglesia")
 check(pick.objetos.size()==9 and pick.objetos.all(func(q):return q.p.x>480 and q.gun<0 and q.k in [0,1,2,3,7]),"Sólo suministros del interior; no quedan objetos de ciudad")
 check(pick.objetos.all(func(q):return not sim.level.blocked(q.p,.48) and d.puntos.has(q.p)),"Cajas iglesia alcanzables")
 pick.render();check(pick.senales.multimesh.visible_instance_count==0,"No deja marcadores de armas al entrar en la iglesia")
 g.prepare();sim=g.sim;d=sim.arcade;p=sim.players[1]
 check(p.owned==1 and d.pickups.objetos.size()==38 and d.pickups.objetos.all(func(q):return q.t==0.),"Nueva partida restaura todos los pickups y pistola inicial")
 d.pickups.render();check(d.pickups.senales.multimesh.visible_instance_count==7 and d.pickups.encendidas==1,"Nueva partida vuelve a sellar todas menos la escopeta")
 print("ARCADE PICKUPS · ",errores," fallos");g.queue_free();await process_frame;quit(errores)
