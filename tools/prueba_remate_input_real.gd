extends SceneTree
# Ejercicio de remate en la escena real y con entrada normal Q/B. No pausa
# manual de la escena, ni manipula el temporizador durante la toma.
var errores=0
var fotos={}
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func tecla(k:int,presionada:bool,echo=false):
 var e=InputEventKey.new();e.keycode=k;e.physical_keycode=k;e.pressed=presionada;e.echo=echo
 Input.parse_input_event(e);Input.flush_buffered_events()
func boton(k:int,presionada:bool):
 var e=InputEventJoypadButton.new();e.device=0;e.button_index=k;e.pressed=presionada;e.pressure=1. if presionada else 0.
 Input.parse_input_event(e);Input.flush_buffered_events()
func foto(g,n:String):
 if DisplayServer.get_name()=="headless" or "--sin-capturas" in OS.get_cmdline_user_args():return
 var im=g.get_viewport().get_texture().get_image()
 if im and not im.is_empty():fotos[n]=im
func crear(sim,d,pos:Vector3,alias:String,hp:float):
 sim.add_enemy(pos,d.demonios.ESPECIES[alias].k)
 var e=sim.enemies.back()
 d.demonios.configurar(e,alias,1);e.life=hp;e.delay=20.;e.brutal_velocidad=0.;e.awake=true
 return e
func esperar_activo(g,limite=.8)->bool:
 var t=Time.get_ticks_msec()
 while not g.remate_tercera_activo() and Time.get_ticks_msec()-t<int(limite*1000):await process_frame
 return g.remate_tercera_activo()
func estado(sim,d,p,e)->Dictionary:
 return {"p":p.p,"v":p.v,"hp":p.hp,"armour":p.armour,"cool":p.cool,"kick":p.arcade_kick,"invul":p.arcade_invul,"safe":p.safe,"shots":p.shots,"timer":sim.timer,"tick":sim.tick,"enemigo":e.p,"vida":e.life,"retraso":e.delay,"bolts":sim.bolts.duplicate(true),"ronda":d.ronda,"pendientes":d.pendientes,"pausa":d.pausa,"siguiente":d.siguiente,"score":d.puntuacion,"granadas":d.acciones.granadas.duplicate(true),"cajas":d.botin.cajas.duplicate(true)}
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);current_scene=g;g.muted=true
 await process_frame;g.begin()
 g.touch=false;g.automatic=false;g.state="play"
 var sim=g.sim;var d=sim.arcade;var p=sim.players[1]
 # Reservas lejos y retardo amplio: el test sólo escoge una situación de juego,
 # no altera los procesos del mapa ni congela manualmente la escena.
 d.pendientes=5;d.siguiente=100.;d.pausa=100.
 sim.enemies.clear()
 var at=Vector3.INF;var target=Vector3.INF
 for row in g.district.bot_points:
  var q=row+Vector3.FORWARD*1.65
  q.y=g.district.surface(q.x,q.z,row.y)
  if g.district.blocked(row,.35) or g.district.blocked(q,.48):continue
  if not g.district.visible(row+Vector3.UP*1.48,q+Vector3.UP*.7):continue
  if g.remate_tercera.encuadre(g.district,row,q,row+Vector3.UP*1.48).is_empty():continue
  at=row;target=q;break
 check(at.is_finite(),"Plano lateral despejado en el mapa real")
 if not at.is_finite():quit(1);return
 p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO;p.hp=65.;p.armour=20.;p.safe=0.;p.arcade_invul=0.
 g.yaw=0.;g.pitch=0.;g.reflect();g.update_view()
 var victima=crear(sim,d,target,"romero",14.)
 var otro=crear(sim,d,at+Vector3.RIGHT*5.,"romera",80.)
 # Un proyectil de verdad y una granada de prueba en vuelo lejos del jugador.
 sim.bolts.append({"kind":4,"p":at+Vector3.RIGHT*10.+Vector3.UP*2.,"v":Vector3.FORWARD*3.,"g":0.,"life":8.,"dmg":8,"owner":otro.id,"familia":"imp"})
 d.acciones.granadas.append({"p":at+Vector3.RIGHT*8.+Vector3.UP*2.,"v":Vector3.BACK,"t":8.})
 p.cool=.6
 for i in 3:await process_frame
 var indic=g.arcade_hud.indicador_remate.candidatos(g,d)
 check(indic.objetivo!=null and indic.objetivo.id==victima.id,"Indicador Q coincide con objetivo real")
 check(indic.marcas.any(func(m):return m.e.id==victima.id),"Marca sobre enemigo propio debilitado")
 foto(g,"indicador_Q")
 g.arcade_ultimo_mando=false
 tecla(KEY_W,true)
 tecla(KEY_Q,true)
 check(await esperar_activo(g),"Q real inicia toma incluso con W sostenida")
 if not g.remate_tercera_activo():tecla(KEY_W,false);tecla(KEY_Q,false);quit(1);return
 var inicio=Time.get_ticks_msec()
 var duracion=d.acciones.DURACION_REMATE
 var inicial=estado(sim,d,p,otro)
 var consistente=true;var cuadros=0;var frames_vistos={};var tomas=[.18,.43,.80]
 var idx=0;var eco=false
 while g.remate_tercera_activo():
  var progreso=1.-float(p.arcade_remate_fx)/duracion
  consistente=consistente and estado(sim,d,p,otro)==inicial
  cuadros+=1;frames_vistos[g.remate_tercera.fotograma]=true
  if not eco and progreso>.15:tecla(KEY_Q,true,true);eco=true
  if idx<tomas.size() and progreso>=tomas[idx]:
   foto(g,"secuencia_"+str(idx));idx+=1
  if Time.get_ticks_msec()-inicio>5000:break
  await process_frame
 var ms=Time.get_ticks_msec()-inicio
 tecla(KEY_W,false);tecla(KEY_Q,false)
 check(consistente,"Mundo congelado exactamente: jugador, vida, velocity, enfriamientos, enemigo, bolts, granada, timer, tick, oleada, puntuación y botín")
 check(cuadros>=8 and frames_vistos.size()>=4 and ms>=duracion*830. and ms<4500,"Toma íntegra a tiempo real: %d ms · %d frames · %d poses"%[ms,cuadros,frames_vistos.size()])
 check(not g.remate_tercera_activo() and p.arcade_remate_fx<=0.,"Final devuelve cámara y controles solas")
 # El mundo avanza nuevamente después de la toma.
 var tick=sim.tick
 for i in 8:await physics_frame
 check(sim.tick>tick,"Simulación vuelve a avanzar")
 # Recuperar sitio para la siguiente prueba; no es parte de la función remate.
 sim.enemies.clear();p.p=at;p.v=Vector3.ZERO;p.dir=Vector2.ZERO;p.arcade_kick=0.;p.arcade_remate_fx=0.
 g.yaw=0.;g.pitch=0.;g.reflect();g.update_view()
 victima=crear(sim,d,target,"romero",14.)
 boton(JOY_BUTTON_B,true);boton(JOY_BUTTON_B,false)
 check(await esperar_activo(g),"B real inicia remate")
 var seq=int(p.arcade_remate_seq);var pts=d.puntuacion
 boton(JOY_BUTTON_B,true);boton(JOY_BUTTON_B,false)
 for i in 2:await process_frame
 check(not g.remate_tercera_activo() and p.arcade_remate_fx==0. and int(p.arcade_remate_seq)==seq and d.puntuacion==pts,"Segunda pulsación B cancela sin otra baja")
 # Verificación del indicador: el jefe final aturdido ofrece Q/B.
 sim.enemies.clear();p.p=at;p.v=Vector3.ZERO;p.arcade_kick=0.;p.arcade_remate_fx=0.
 var jefe=crear(sim,d,target,"cofrade",20.)
 jefe.jefe_arcade=true;jefe.jefe_nombre="JEFE DE PRUEBA";jefe.jefe_vida=1000.;jefe.jefe_fase=3;jefe.jefe_stun=3.;jefe.jefe_stun_total=5.
 g.yaw=0.;g.reflect();g.update_view()
 indic=g.arcade_hud.indicador_remate.candidatos(g,d)
 check(indic.objetivo!=null and indic.objetivo.id==jefe.id,"Jefe en derribo final ofrece ejecución Q/B")
 # Guardar fuera del reloj de la animación.
 for n in fotos:fotos[n].save_png("user://"+n+".png")
 print("REMATE ENTRADA REAL · ",errores," fallos · ",OS.get_user_data_dir())
 g.queue_free();await process_frame;quit(errores)
