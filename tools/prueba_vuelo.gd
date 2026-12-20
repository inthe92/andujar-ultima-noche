extends SceneTree
var failures=0
func check(ok,label):
 if not ok:
  failures+=1
  push_error(label)
func _initialize():run.call_deferred()

func capture(g,label):
 if DisplayServer.get_name()=="headless":return
 g.reflect()
 g.beacon.update(g.sim,g.clock,false)
 g.update_view()
 for j in 3:await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://revision/vuelo-"+label+".png")

func die(g,stage):
 var sim=g.sim
 sim.players[1].hp=0
 g.reflect()
 check(g.state=="dead","Pantalla de muerte")
 await process_frame
 var key=InputEventKey.new()
 key.keycode=KEY_ENTER
 key.pressed=true
 g.automatic=false
 g._input(key)
 g.automatic=true
 await process_frame
 check(g.state=="play" and sim.players[1].hp==100 and sim.rescue.stage()==stage,"Control "+str(stage))
 return sim.players[1]

func run():
 var g=preload("res://noche/centro.tscn").instantiate()
 g.sin_npc=false
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 var l=g.district
 var sim=g.sim
 check(sim.rescue!=null,"Falta --vuelo")
 if not sim.rescue:
  quit(1)
  return
 g.automatic=true
 g.state="play"
 g.muted=true
 var m=sim.rescue
 for size_ in range(1,5):
  check(m.boss_health(size_)==2100+1050*(size_-1) and m.incoming(30,size_)==30+3*(size_-1),"Escalado "+str(size_))
 print("Objetivos ",m.civilians,m.hidden,m.caches)
 for target in m.civilians+m.hidden+m.caches:
  check(not l.blocked(target),"Punto bloqueado "+str(target))
 for off in m.PADS:check(not l.blocked(m.ZONE+off),"Lanzador bloqueado "+str(off))
 var a=sim.players[1]
 a.p=m.Roof.BASE
 var toward=-m.Roof.FRAME.basis.x*.1
 m.Roof.move(a,toward,l,false,-1.,.02)
 check(not a.elevated,"Escalera cerrada antes de la defensa")
 a.p=m.civilians[0]
 m.advance(sim,1.7)
 a=await die(g,m.Stage.RESCUE)
 check(sim.bells==0 and m.aid[0]==0.,"Reinicio de rescates")
 check(a.gun==0 and a.owned==1,"Pistola inicial")
 sim.step({1:{"dir":Vector2.ZERO,"axes":Vector2.ZERO,"jump":false,"gun":1,"fire":false}},.016)
 check(a.gun==0,"Escopeta bloqueada")
 for point in m.caches:
  a.p=point
  m.advance(sim,.02)
 check(a.owned==13 and m.secrets==3,"Cajas sin escopeta")
 var door=m.car.position+Vector3.BACK*2.15
 check(not l.blocked(door),"Puerta accesible")
 a.p=door
 m.advance(sim,2.)
 a.p=g.get_node("CochePolicia7").position+Vector3.BACK*2.
 m.advance(sim,5.)
 check(m.lock_time==0. and a.owned==13,"Salir cancela y otro coche no abre")
 a.p=door
 g.yaw=0.
 g.pitch=-.22
 for i in 239:m.advance(sim,1./60)
 check(a.owned==13 and m.alarm==0.,"Cerradura antes de tiempo")
 await capture(g,"cerradura")
 var before_alarm=sim.next_id
 m.advance(sim,1./60)
 check(a.owned==15 and m.alarm>11. and sim.next_id>before_alarm and sim.enemies.size()<=45,"Escopeta, alarma y refuerzos")
 check(sim.enemies.back().awake and sim.enemies.back().last_seen==a.p,"Persecución")
 var packet=preload("res://noche/paquete.gd")
 var client=preload("res://noche/partida.gd").new(l)
 check(packet.apply(client,packet.write(sim)) and client.rescue.alarm>11. and client.players[1].owned==15,"Alarma en cooperativo")
 await capture(g,"alarma")
 g.beacon.update(sim,g.clock,true)
 check(g.beacon.siren.playing,"Reproducción de la alarma")
 sim.spawn(1)
 a=sim.players[1]
 check(a.owned==15,"Reaparición")
 sim.spawn(2)
 var b=sim.players[2]
 check(b.owned==1,"Inventario independiente")
 b.p=door
 m.advance(sim,.1)
 check(b.owned==3 and sim.next_id==before_alarm+4 and m.alarm<m.SIREN.get_length(),"Recogida sin repetir alarma")
 a.p=m.civilians[0]
 b.p=m.civilians[1]
 for i in 55:m.advance(sim,1./60)
 check(sim.bells==0,"Rescate instantáneo")
 for i in 48:m.advance(sim,1./60)
 check(sim.bells==3,"Rescate simultáneo")
 sim.players.erase(2)
 for i in range(2,5):
  a.p=m.civilians[i]
  m.advance(sim,1.7)
 check(sim.bells==31 and m.held==0,"Cinco rescates")
 a.p=m.hidden[0]
 m.advance(sim,.02)
 a=await die(g,m.Stage.FLARES)
 check(sim.bells==31 and m.found==0 and a.owned==15,"Control de bengalas")
 for point in m.hidden:
  a.p=point
  m.advance(sim,.02)
 check(m.found==15,"Bengalas")
 for off in m.PADS:
  a.p=m.ZONE+off
  m.advance(sim,.01)
 check(m.launched==15 and m.wave==1,"Lanzamiento")
 var held=m.held
 a.p=m.hidden[0]
 m.advance(sim,10.)
 check(m.held==held,"Pausa")
 a=await die(g,m.Stage.DEFENSE)
 check(m.launched==15 and m.held==0. and m.wave==0,"Control de defensa")
 sim.online=true
 sim.spawn(2)
 m.held=12.
 sim.players[2].hp=0
 sim.players[2].respawn=.01
 sim.step({},.02)
 check(sim.players[2].hp==100 and m.held>=12.,"Reaparición individual sin perder la fase")
 for p in sim.players.values():p.hp=0
 var tries=m.retries
 for i in 181:sim.step({},1./60)
 check(m.retries==tries+1 and m.held<.1 and sim.players[2].hp==100,"Reinicio de equipo")
 var peer=g.Match.new(l)
 check(g.Packet.apply(peer,g.Packet.write(sim)) and peer.rescue.retries==m.retries and peer.rescue.stage()==m.Stage.DEFENSE,"Control compartido")
 sim.players.erase(2)
 sim.online=false
 a=sim.players[1]
 a.p=m.ZONE
 for i in 10799:
  if m.held>=m.HOLD-.025:break
  m.advance(sim,1./60)
 check(m.peak==0 and not sim.finished,"Defensa prematura")
 m.advance(sim,1./60)
 m.advance(sim,1./60)
 check(m.peak==0 and m.held==m.HOLD and m.wave==12,"La defensa abre el andamio")
 var cmd={"dir":Vector2(-PI*.5+.16474,.35),"axes":Vector2.UP,"jump":false,"fast":false,"gun":0,"fire":false}
 a.p=Vector3(-39,0,94)
 g.reflect()
 g.yaw=-2.83
 g.pitch=.32
 g.msg_time=0.
 await capture(g,"fachada")
 a=await die(g,m.Stage.ROOF)
 g.yaw=cmd.dir.x
 g.pitch=.35
 g.msg_time=0.
 await capture(g,"andamio")
 for i in 360:
  sim.step({1:cmd},1./60)
  if i==120:
   check(a.on_ladder and a.p.y>3.,"Peldaños laterales")
   var height=a.p.y
   cmd.axes=Vector2.ZERO
   sim.step({1:cmd},1./60)
   check(a.p.y==height,"Pausa en la escalera")
   cmd.axes=Vector2.DOWN
   sim.step({1:cmd},1./60)
   check(a.p.y<height,"Marcha atrás en la escalera")
   cmd.axes=Vector2.UP
   await capture(g,"escaleras")
  if a.p.y>=m.Roof.HEIGHT and not a.on_ladder:break
 check(a.p.distance_to(m.Roof.PLATFORM)<.05,"Desembarco en plataforma")
 var waist=Vector3.UP*.8
 check(l.visible(m.Roof.PLATFORM+waist,m.Roof.TOP+waist),"Paso abierto entre el andamio y la azotea")
 var edge=m.Roof.PAD-m.Roof.FRAME.basis.z*5.
 check(not l.visible(m.Roof.PAD+waist,edge+waist),"Barandilla por encima del suelo")
 check(l.visible(m.Roof.PAD+Vector3.UP*1.48,edge+Vector3.UP*1.48),"Vista libre por encima del pasamanos")
 cmd.dir=Vector2(-PI+.16474,0.)
 for i in 140:
  sim.step({1:cmd},1./60)
  if m.Roof.on_deck(a.p) and sim.enemies.size()==2:break
 print("En la azotea ",a.p)
 check(m.Roof.on_deck(a.p) and sim.enemies.size()==2,"Subida y dos guardias")
 if sim.enemies.size()!=2:
  quit(1)
  return
 g.yaw=1.72
 g.pitch=0.
 await capture(g,"policias")
 if DisplayServer.get_name()!="headless":
  g.touch=true
  for size in [Vector2i(540,960),Vector2i(960,540)]:
   root.size=size
   await process_frame
   g.fit_window()
   await capture(g,"tactil-"+str(size.x))
  g.touch=false
 check(g.Packet.apply(peer,g.Packet.write(sim)) and peer.rescue.guards_spawned and peer.enemies.size()==2 and peer.players[1].p.distance_to(a.p)<.01,"Azotea compartida")
 a.p=m.Roof.PAD
 m.advance(sim,3.)
 check(m.peak==0,"Helipuerto bloqueado")
 for e in sim.enemies:
  check(e.k==4 and e.p.y==m.Roof.HEIGHT,"Policía en la azotea")
  var front=a.p.direction_to(e.p)
  a.dir.y=0.
  for j in 4:
   if e.life<=0:break
   a.cool=0.
   sim.shoot(a,front,front.cross(Vector3.UP))
  check(e.life<=0,"Disparos al policía")
 cmd.axes=Vector2.ZERO
 a.v=Vector3.ZERO
 for i in 60:sim.step({1:cmd},1./60)
 check(m.waiting>0.,"Comienza la espera")
 a.p=m.Roof.PAD+Vector3.RIGHT*4.
 m.advance(sim,.02)
 check(m.waiting==0.,"Salir de la H interrumpe la espera")
 a.p=m.Roof.PAD
 for i in 60:sim.step({1:cmd},1./60)
 cmd.axes=Vector2.UP
 check(m.peak==0 and m.waiting>0.,"Espera en la H")
 for i in 66:sim.step({},1./60)
 check(m.peak>0 and not sim.finished,"Falta jefe")
 var copy=g.Match.new(l)
 var data=g.Packet.write(sim)
 check(g.Packet.apply(copy,data) and copy.rescue.peak==m.peak and copy.rescue.launched==15 and copy.players[1].owned==15 and copy.bells==31,"Réplica de entrada tardía")
 print("Paquete ",data.size()," jefe ",m.boss," aviso ",m.warning)
 sim.enemies.clear()
 check(m.entrance>0. and copy.rescue.entrance>0.,"Presentación sincronizada")
 sim.shoot(a,Vector3.BACK,Vector3.LEFT)
 check(m.boss.life==m.peak,"Protección durante presentación")
 g.yaw=0.
 g.pitch=-.15
 for shot in [0.4,2.6,4.1,5.4,7.3]:
  while m.entrance>maxf(0.,m.INTRO-shot):sim.step({},1./60)
  if shot>m.INTRO:
   m.advance(sim,.01)
   m.advance(sim,m.Pose.RELEASE+.1)
  await capture(g,str(shot))
 check(m.warning>0. and m.flight>m.warning,"Proyectil en vuelo")
 sim.tick+=1
 check(g.Packet.apply(copy,g.Packet.write(sim)) and absf(copy.rescue.warning-m.warning)<.002 and copy.rescue.muzzle.distance_to(m.muzzle)<.02 and absf(copy.rescue.venom.y-m.Roof.HEIGHT)<.01,"Réplica de veneno")
 a.safe=0.
 a.armour=0
 var before=a.hp
 a.p=m.Roof.PAD+Vector3.RIGHT*4.
 m.advance(sim,m.warning)
 check(a.hp==before and m.impact,"Esquiva")
 a.p=m.Roof.PAD
 m.advance(sim,1.31)
 m.advance(sim,m.warning-.01)
 check(a.hp==before,"Daño anticipado")
 m.advance(sim,.02)
 check(a.hp==before-30,"Daño al impactar")
 m.boss.life=25
 a=await die(g,m.Stage.BOSS)
 check(m.boss.life==m.peak and m.entrance==0. and a.elevated and sim.enemies.is_empty(),"Reintento en el helipuerto")
 var aim=m.Pose.head(m,m.Pose.age(m)).origin-a.p
 var forward=Vector3(aim.x,0,aim.z).normalized()
 for i in 150:
  a.mag=15
  a.cool=0.
  sim.shoot(a,forward,forward.cross(Vector3.UP))
  if m.boss.life<=0:break
 m.advance(sim,.02)
 check(m.chapter==1 and not sim.finished,"Acceso al refugio")
 a.p=m.Roof.TOP
 cmd.dir=Vector2(.16474,0.)
 for i in 110:
  sim.step({1:cmd},1./60)
  if (m.Roof.FRAME.inverse()*a.p).z<=m.Roof.RUNG_Z:break
 cmd.dir=Vector2(PI*.5+.16474,0.)
 for i in 345:
  sim.step({1:cmd},1./60)
  if not a.elevated:break
 check(not a.elevated and a.p.y<.1,"Regreso por el andamio")
 for i in 5:sim.step({1:cmd},1./60)
 check(not a.on_ladder,"Salida de la escalera")
 cmd.dir=Vector2(PI,0)
 a.v=Vector3.ZERO
 a.p=m.ZONE
 for i in 540:
  sim.step({1:cmd},1./60)
  if a.p.z>=m.RACK.z-.65:break
 print("Descenso ",a.p)
 check(a.p.y< -3. and a.owned&16 and a.rifle==5 and a.reserve==25,"Bajada y Máuser")
 var health=a.hp
 a.safe=0.
 sim.wound(a,70,Vector3.RIGHT)
 check(a.hp==health,"Protección del refugio")
 cmd.gun=4
 cmd.fire=true
 for i in 30:sim.step({1:cmd},1./60)
 check(a.gun==4 and a.rifle==5 and not sim.finished,"Seguro en la galería")
 cmd.fire=false
 cmd.dir=Vector2.ZERO
 for i in 610:
  sim.step({1:cmd},1./60)
  if a.p.z<103.:break
 print("Regreso ",a.p)
 check(a.p.y>=0. and a.p.z<105.,"Regreso a la plaza")
 cmd.fire=true
 sim.step({1:cmd},1./60)
 check(a.rifle==4,"Disparo de Máuser")
 cmd.fire=false
 cmd.axes=Vector2.ZERO
 cmd.reload=true
 for i in 130:sim.step({1:cmd},1./60)
 check(a.rifle==5 and a.reserve==24,"Recarga de Máuser")
 check(g.Packet.apply(copy,g.Packet.write(sim)) and copy.players[1].reserve==24 and copy.rescue.chapter==1,"Réplica del refugio")
 a.p=m.PIT+Vector3(1,-3.6,8.15)
 sim.step({},.02)
 check(m.secrets==7 and m.kills==3,"Miliciano, guardias y baja del jefe")
 a.p=m.EXIT-Vector3(0,0,.1)
 sim.step({},.02)
 check(not sim.finished,"Final anticipado")
 a.p=m.EXIT
 sim.step({},.02)
 check(sim.finished,"Salida del pasadizo")
 check(g.Packet.apply(copy,g.Packet.write(sim)) and copy.finished and copy.rescue.secrets==m.secrets and copy.rescue.kills==m.kills and copy.rescue.total==m.total and abs(copy.rescue.elapsed-m.elapsed)<.01,"Resumen compartido")
 g.shelter_saved=true
 g.reflect()
 check(g.state=="won","Fundido")
 var event=InputEventKey.new()
 event.keycode=KEY_ENTER
 event.pressed=true
 g._input(event)
 check(g.state=="won","Bloqueo de reinicio accidental")
 g.clock+=5.
 g._input(event)
 check(g.state=="play" and g.sim.rescue.secrets==0 and g.sim.rescue.kills==0,"Repetir nivel")
 check(g.sim.bells==0 and g.sim.rescue.held==0 and g.sim.players[1].owned==1,"Reinicio")
 await process_frame
 for sound in g.fx:sound.stop()
 g.queue_free()
 await create_timer(.25).timeout
 print("Vuelo · ",failures," fallos")
 quit(int(failures>0))
