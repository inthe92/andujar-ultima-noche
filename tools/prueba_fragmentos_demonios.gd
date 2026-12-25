extends SceneTree
const Impactos=preload("res://noche/impactos.gd")
var errores:=0
func _initialize():
 if DisplayServer.get_name()!="headless":root.set_flag(Window.FLAG_NO_FOCUS,true)
 run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func figura(game,alias:String,at:Vector3):
 var sim=game.sim;var d=sim.arcade
 sim.enemies.clear();sim.add_enemy(at,d.demonios.ESPECIES[alias].k)
 var e=sim.enemies.back();d.demonios.configurar(e,alias,1);e.life=14.
 return e
func foto(g,nombre:String):
 if DisplayServer.get_name()=="headless" or "--captura-sangre" not in OS.get_cmdline_user_args():return
 RenderingServer.force_draw()
 for i in 5:await process_frame
 var im=g.get_viewport().get_texture().get_image()
 if im and not im.is_empty():im.save_png("/tmp/arcade-sangre-"+nombre+".png")
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.set_process(false);g.set_physics_process(false);g.set_process_input(false);g.muted=true
 await process_frame;g.begin()
 var car=g.carnage
 check(car.arcade_ligero and car.fragmentos!=null and car.fragmentos.get_size()==Vector2(768,576),"Un atlas propio con presupuesto de 1.69MiB RGBA")
 var atlas=car.fragmentos.get_image()
 if atlas:
  check(atlas.get_region(Rect2i(0,0,192,192)).get_used_rect().size==Vector2i.ZERO and atlas.get_region(Rect2i(0,384,192,192)).get_used_rect().size.x>100,"Cabeza omitida, salpicadura roja real recuperada")
 var p:Vector3=g.pos+Vector3(1.,0.,1.)
 var e={"id":70001,"k":0,"p":p,"brutal":"cofrade_maza","brutal_altura":2.84,"life":100.,"flash":.12,"death":0,"golpes":1}
 car.impact(g,e,p)
 var gotas:int=car.sangre.gotas.size()
 check(gotas>0 and car.sangre.cola.size()==1,"Un golpe salpica y busca una pared")
 car.impact(g,e,p)
 check(car.sangre.gotas.size()==gotas and car.sangre.cola.size()==1,"Mismo impacto no duplica el efecto")
 e.life=0.;e.death=2;e.arcade_muerte_registrada=true
 car.impact(g,e,p)
 var n=car.pieces.size()
 check(n>1 and car.remains.is_empty() and car.pieces.all(func(b):return b.fx_arcade and b.celda!=0),"Derrota añade sangre/fragmentos/brasas sin restos permanentes")
 check(car.sangre.manchas.any(func(m):return m.suelo and m.celda in car.sangre.CHARCO) and car.sangre.gotas.size()>gotas,"La baja deja un charco y más gotas")
 car.impact(g,e,p)
 check(car.pieces.size()==n,"Misma derrota sólo una vez")
 # Evento de remate real en una posición alcanzable del mapa.
 car.reset()
 # Efecto ordinario de una baja previa: debe permanecer congelado.
 var previo_fx=car.fragmento(car.SANGRE,p,Vector3.ZERO,p.y,.4,1.2,true,1)
 var vida_previa=previo_fx.life
 var sim=g.sim;var d=sim.arcade;var player=sim.players[1]
 var at=Vector3.INF;var target=Vector3.INF
 for row in g.district.bot_points:
  var q=row+Vector3.FORWARD*1.25;q.y=g.district.surface(q.x,q.z,row.y)
  if g.district.blocked(row,.35) or g.district.blocked(q,.48) or not g.district.visible(row+Vector3.UP*1.48,q+Vector3.UP*.7):continue
  if g.remate_tercera.encuadre(g.district,row,q,row+Vector3.UP*1.48).is_empty():continue
  at=row;target=q;break
 check(at.is_finite(),"Posición de remate real visible en la ciudad")
 if not at.is_finite():quit(1);return
 player.p=at;player.dir=Vector2.ZERO;player.v=Vector3.ZERO;player.hp=70.;player.arcade_kick=0.;g.yaw=0.;g.pitch=0.;g.touch=false;g.reflect();g.update_view()
 var victima=figura(g,"romero",target)
 d.acciones.patada(sim,d,player,Vector3.FORWARD)
 check(victima.life<=0. and player.arcade_remate_evento.id==victima.id,"Patada real emite evento confirmado, no cambia reglas")
 car.impact(g,victima,target)
 vida_previa=previo_fx.life
 check(car.remates_pendientes.size()==1 and car.remates_fx==0,"Salpicadura grande espera gesto del remate")
 for i in 7:car.avanzar_remate(.1,g)
 check(is_equal_approx(previo_fx.life,vida_previa),"Durante el remate sólo avanza su FX; el resto queda congelado")
 check(car.remates_fx==1 and car.remates_pendientes.is_empty() and car.sangre.puestas>=5 and car.pieces.any(func(b):return b.life>0. and b.prioridad==3),"Remate salpica a lo grande y deja charcos y restos propios")
 player.arcade_remate_fx=.38;g.reflect();g.update_view()
 await foto(g,"remate")
 var preferentes=car.pieces.filter(func(b):return b.life>0. and b.prioridad==3).size()
 for i in 200:
  var x={"id":71000+i,"k":0,"life":100.,"death":0,"flash":.1,"golpes":1,"brutal":"cofrade_maza"}
  car.impact(g,x,p)
 check(car.pieces.filter(func(b):return b.life>0. and b.prioridad==3).size()==preferentes,"200 impactos comunes no expulsan el remate visual")
 car.advance(.1,g)
 check(car.remates_fx==1,"El mismo seq nunca duplica remate")
 # Nuevo evento confirmado: la baja puede salir de enemies antes de render.
 player.arcade_kick=0.;player.arcade_remate_fx=0.;victima=figura(g,"romero",target)
 d.acciones.patada(sim,d,player,Vector3.FORWARD);sim.enemies.clear()
 for i in 7:car.avanzar_remate(.1,g)
 check(car.remates_fx==2,"Remate visual incluso si la víctima ya salió del simulador")
 for i in 200:
  var x={"id":72000+i,"k":0,"life":0.,"death":2,"flash":.1,"brutal":"cofrade_maza"}
  car.impact(g,x,p)
 check(car.pieces.size()==48 and car.remains.is_empty(),"200 bajas: respeta 48 partículas en escritorio")
 car.movil_ligero=true
 for i in 200:
  var x={"id":73000+i,"k":0,"life":0.,"death":2,"flash":.1,"brutal":"nazareno_fuego"}
  car.impact(g,x,p)
 check(car.pieces.size()==24 and car.remains.is_empty(),"200 bajas: recorta pool a 24 en móvil")
 for i in 35:car.advance(.1,g)
 check(car.pieces.all(func(b):return not b.node.visible and b.life<=0.),"Todos los nuevos fragmentos y marcas desaparecen antes de 3.5 s; ceniza ajena intacta")
 car.reset()
 check(car.seen.is_empty() and car.pieces.size()==24 and car.remates_pendientes.is_empty() and car.remate_seq_visto==0,"Reinicio reutiliza pool sin rastros anteriores")
 # El componente de Historia conserva su textura procedural y no carga atlas.
 var historia=Impactos.new();root.add_child(historia)
 check(historia.fragmentos==null and historia.drops.size()==4 and historia.pool!=null,"Historia conserva el efecto anterior y no carga el atlas Arcade")
 historia.queue_free();g.queue_free();await process_frame
 print("ARCADE FRAGMENTOS · ",errores," fallos");quit(errores)
