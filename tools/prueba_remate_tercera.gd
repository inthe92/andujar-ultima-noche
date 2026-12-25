extends SceneTree
# Ejercita la entrada de patada real y las protecciones desde centro.tscn.
# Opcional --captura-remate tras --arcade para guardar tres capturas.
var errores:=0
var captura=false
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func crear(sim,d,at:Vector3,alias:String,vida=14.):
 sim.enemies.clear()
 sim.add_enemy(at,d.demonios.ESPECIES[alias].k)
 var e=sim.enemies.back()
 d.demonios.configurar(e,alias,1);e.life=vida
 return e
func remate(g,p,d,at,alias):
 p.arcade_kick=0.;p.arcade_kick_fx=0.;p.arcade_remate_fx=0.
 var e=crear(g.sim,d,at,alias)
 d.acciones.patada(g.sim,d,p,Vector3.FORWARD)
 g.reflect();g.update_view()
 return e
func guardar(g,nombre:String):
 if not captura:return
 RenderingServer.force_draw()
 for i in 8:await process_frame
 var im=g.get_viewport().get_texture().get_image()
 if im and not im.is_empty():
  im.save_png("user://"+nombre+".png")
func run():
 captura="--captura-remate" in OS.get_cmdline_user_args() and DisplayServer.get_name()!="headless"
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame
 g.begin()
 g.touch=false;g.automatic=false;g.state="play"
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 var at=Vector3.INF;var target=Vector3.INF
 for row in g.district.bot_points:
  var q=row+Vector3.FORWARD*1.25
  q.y=g.district.surface(q.x,q.z,row.y)
  if g.district.blocked(row,.35) or g.district.blocked(q,.48):continue
  if not g.district.visible(row+Vector3.UP*1.48,q+Vector3.UP*.7):continue
  if g.remate_tercera.encuadre(g.district,row,q,row+Vector3.UP*1.48).is_empty():continue
  at=row;target=q;break
 check(at.is_finite(),"Plano lateral despejado en el mapa real")
 if not at.is_finite():quit(1);return
 p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO
 p.hp=70;p.arcade_invul=0.;p.safe=0.
 g.yaw=0.;g.pitch=0.;g.reflect();g.update_view()
 var vista_base=g.camera.global_position
 var puntos=d.puntuacion
 var e=remate(g,p,d,target,"romero")
 check(e.life<=0 and p.hp==78 and d.puntuacion>=puntos+150 and is_equal_approx(p.arcade_remate_fx,d.acciones.DURACION_REMATE),"Patada remata, recompensa y activa FX sin invulnerabilidad")
 check(g.remate_tercera.activo() and g.remate_tercera.heroe.visible and g.camera.global_position.distance_to(vista_base)>1.5,"Tercera persona muestra protagonista original")
 check(p.arcade_invul==0. and p.safe==0.,"No inmunidad añadida")
 var propias=d.demonios.muertes.filter(func(v):return v!=null and v.e.id==e.id and v.e.brutal=="romero")
 check(not propias.is_empty(),"Víctima conserva demonio propio, no se sustituye por genérico")
 for i in [0,1,2]:
  p.arcade_remate_fx=[.82,.56,.19][i]*d.acciones.DURACION_REMATE
  d.demonios.avanzar_muertes(.16,g.camera.global_position,g.clock,sim.level)
  g.update_view()
  check(g.remate_tercera.activo() and g.remate_tercera.heroe.texture!=null,"Fotograma real de remate "+str(i))
  await guardar(g,"remate_"+str(i))
 p.arcade_remate_fx=0.;g.update_view()
 check(not g.remate_tercera.activo() and not g.remate_tercera.heroe.visible and g.camera.global_position.distance_to(vista_base)<.1,"Retorno instantáneo a primera persona al acabar")
 e=remate(g,p,d,target,"romero")
 check(g.remate_tercera.activo(),"Segundo remate disponible")
 g.stop("pause")
 check(not g.remate_tercera.activo() and g.camera.global_position.distance_to(vista_base)<.1,"Pausa restaura cámara")
 g.state="play";g.update_view()
 check(not g.remate_tercera.activo(),"No se reanuda el remate visual cancelado")
 e=remate(g,p,d,target,"romero")
 p.hp=0;g.reflect();g.update_view()
 check(not g.remate_tercera.activo(),"Muerte restaura cámara")
 p.hp=70;g.state="play";g.reflect()
 g.touch=true
 e=remate(g,p,d,target,"romero")
 check(e.life<=0 and p.arcade_remate_fx>0. and not g.remate_tercera.activo(),"Móvil conserva FX FPP, sin cámara externa")
 g.touch=false
 e=remate(g,p,d,target,"caballo")
 check(e.life<=0 and not g.remate_tercera.activo(),"Víctima no humanoide conserva FPP y modelo propio")
 # Un jefe en fase final sí cae con la ejecución Q/B, sin herramienta.
 # No usa el encuadre lateral reservado al humanoide ordinario.
 e=crear(sim,d,target,"cofrade",20.)
 e.jefe_arcade=true;e.jefe_vida=1000.;e.jefe_fase=3;e.jefe_stun=3.;e.jefe_stun_total=5.
 p.arcade_kick=0.;p.arcade_remate_fx=0.;p.hp=70
 var seq=p.arcade_remate_seq;var antes=d.puntuacion
 d.acciones.patada(sim,d,p,Vector3.FORWARD)
 check(e.life<=0 and p.arcade_remate_seq==seq+1 and p.hp==78 and d.puntuacion>antes,"Ejecución final concede una única recompensa al jefe")
 e=remate(g,p,d,target,"romero")
 check(g.remate_tercera.activo(),"Remate tras evento de jefe válido")
 g.start_over()
 check(not g.remate_tercera.activo() and not g.remate_tercera.heroe.visible,"Reinicio limpia cámara y protagonista")
 print("REMATE TERCERA · ",errores," fallos · ",OS.get_user_data_dir())
 g.queue_free();await process_frame
 quit(errores)
