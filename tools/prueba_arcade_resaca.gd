extends SceneTree
var errores:=0
func _initialize():run.call_deferred()
func check(ok:bool,desc:String):
 print("OK " if ok else "FALLO ",desc)
 if not ok:errores+=1
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g);g.set_process(false);g.set_physics_process(false);g.muted=true
 await process_frame;g.begin()
 var sim=g.sim;var d=sim.arcade;var r=d.resaca;var p=sim.players[1]
 check(r.nivel==1 and r.xp==0 and r.rangos.max()==0,"Build nueva y limpia")
 for i in 4:r.baja(p,{"k":0,"p":p.p})
 check(r.gemas.size()==4 and r.xp==0,"Experiencia aparece en suelo")
 r.actualizar(sim,d,p,.11)
 check(r.pendiente() and r.nivel==2 and r.ofertas.size()==3 and r.ofertas.any(func(id):return id>=3 and id<=7),"Recoge cristales y ofrece tres mejoras")
 var before=sim.tick
 var inp={"axes":Vector2.ZERO,"dir":Vector2.ZERO,"fire":false,"jump":false,"fast":false,"gun":4,"reload":false}
 sim.step({1:inp},1./60.)
 check(sim.tick==before,"La elección congela la simulación")
 if DisplayServer.get_name()!="headless":
  g.hud.queue_redraw()
  for frame in 12:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("/tmp/arcade-resaca-ofertas.png")
 var elegida=r.ofertas[0]
 var ev=InputEventKey.new();ev.keycode=KEY_1;ev.pressed=true
 g._input(ev)
 check(r.rangos[elegida]==1 and not r.pendiente(),"Selecciona mejora mediante entrada real")
 for i in 5:
  r.ofertas.assign([4,0,1]);r.elegir(0,p,d)
 for i in 3:
  r.ofertas.assign([0,1,2]);r.elegir(0,p,d)
 check(r.rangos[4]==5 and r.evolucionados.has(4),"Tambor + Café evoluciona al acumular rangos")
 # Enemigos reales en un espacio visible, no muñecos simulados aparte.
 sim.enemies.clear()
 var vecinos=d.puntos.filter(func(q):return q.distance_to(p.p)<7. and q.distance_to(p.p)>1. and sim.level.visible(p.p+Vector3.UP*.65,q+Vector3.UP*.9))
 for i in mini(5,vecinos.size()):
  sim.add_enemy(vecinos[i],0);sim.enemies.back().life=20.
 var kills=p.kills;var cr=d.zonas.creditos
 r.espera=[0.,0.,0.,0.]
 r.actualizar(sim,d,p,.12)
 check(p.kills>kills and r.bajas_poder>0 and d.zonas.creditos>cr,"Poder automático causa bajas, da créditos y puntos")
 check(r.efectos.size()>0,"Onda visible en la simulación")
 r.ofertas.clear();r.xp=0
 var anterior=r.gemas.size()
 for i in 200:r.baja(p,{"k":0,"p":p.p+Vector3(10,0,0)})
 check(r.gemas.size()<=r.MAX_GEMAS and r.gemas.reduce(func(acc,a):return acc+a.xp,0)>=400,"Piscina acotada conserva XP en 200 bajas")
 r.recoger_todo()
 check(r.pendiente(),"XP sobrante recogida al completar oleada")
 r.render(p)
 check(r.cristales.multimesh.instance_count==64 and r.beams.size()==18 and r.rings.size()==18,"Visuales preasignados y acotados")
 # Máxima build: prueba las cinco evoluciones y presupuesto CPU de sus poderes.
 r.ofertas.clear();r.xp=0;r.rangos.assign([5,5,5,5,5,5,5,5,5,5]);r.buscar_evoluciones()
 check(r.evolucionados.size()==5,"Cinco evoluciones combinables en la misma partida")
 d.ronda=4;d.empezar(p);sim.enemies.clear()
 d.actualizar(sim,.1)
 check(sim.enemies.any(func(e):return e.get("elite_arcade",false)),"Quinta ola incluye un élite")
 sim.enemies.clear();r.gemas.clear()
 for i in 36:
  var q=vecinos[i%vecinos.size()]
  sim.add_enemy(q,i%12);sim.enemies.back().life=1000000.
 var tiempos=[]
 for i in 120:
  r.xp=0;r.ofertas.clear();r.espera=[0.,0.,0.,0.]
  var inicio=Time.get_ticks_usec()
  r.actualizar(sim,d,p,.1);r.render(p)
  tiempos.append((Time.get_ticks_usec()-inicio)/1000.)
 tiempos.sort()
 print("CINCO PODERES · CPU pico simulado: mediana ",tiempos[60]," ms / p95 ",tiempos[114]," ms")
 check(r.efectos.size()<=r.MAX_FX and r.orbitas.multimesh.visible_instance_count==8,"Build máxima acota efectos y muestra ocho tercios")
 g.prepare()
 check(g.sim.arcade.resaca.nivel==1 and g.sim.arcade.resaca.rangos.max()==0,"Reinicio devuelve build a cero")
 g.queue_free();await process_frame
 print("ARCADE RESACA · ",errores," fallos")
 quit(errores)
