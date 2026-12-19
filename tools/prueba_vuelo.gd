extends SceneTree
var failures=0
func check(ok,label):
 if not ok:
  failures+=1
  push_error(label)
func _initialize():run.call_deferred()

func run():
 var g=preload("res://noche/centro.tscn").instantiate()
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
 var m=sim.rescue
 for size_ in range(1,5):
  check(m.boss_health(size_)==1400+700*(size_-1) and m.incoming(30,size_)==30+3*(size_-1),"Escalado "+str(size_))
 print("Objetivos ",m.civilians,m.hidden,m.caches)
 for target in m.civilians+m.hidden+m.caches:
  check(not l.blocked(target),"Punto bloqueado "+str(target))
 for off in m.PADS:check(not l.blocked(m.ZONE+off),"Lanzador bloqueado "+str(off))
 var a=sim.players[1]
 check(a.gun==0 and a.owned==1,"Pistola inicial")
 sim.step({1:{"dir":Vector2.ZERO,"axes":Vector2.ZERO,"jump":false,"gun":1,"fire":false}},.016)
 check(a.gun==0,"Escopeta bloqueada")
 for point in m.caches:
  a.p=point
  m.advance(sim,.02)
 check(a.owned==15 and m.secrets==3,"Armas y secretos")
 sim.spawn(1)
 a=sim.players[1]
 check(a.owned==15,"Reaparición")
 sim.spawn(2)
 var b=sim.players[2]
 check(b.owned==1,"Inventario independiente")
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
 a.p=m.ZONE
 for i in 10799:m.advance(sim,1./60)
 check(m.peak==0 and not sim.finished,"Defensa prematura")
 m.advance(sim,1./60)
 m.advance(sim,1./60)
 check(m.peak>0 and not sim.finished and m.wave==12,"Falta jefe")
 var copy=g.Match.new(l)
 var data=g.Packet.write(sim)
 check(g.Packet.apply(copy,data) and copy.rescue.peak==m.peak and copy.rescue.launched==15 and copy.players[1].owned==15 and copy.bells==31,"Réplica de entrada tardía")
 print("Paquete ",data.size()," jefe ",m.boss," aviso ",m.warning)
 sim.enemies.clear()
 check(m.entrance>0. and copy.rescue.entrance>0.,"Presentación sincronizada")
 sim.shoot(a,Vector3.BACK,Vector3.LEFT)
 check(m.boss.life==m.peak,"Protección durante presentación")
 g.yaw=PI
 g.pitch=.1
 for shot in [0.4,1.4,2.9,4.7]:
  while m.entrance>maxf(0.,m.INTRO-shot):sim.step({},1./60)
  if shot>m.INTRO:
   m.advance(sim,.01)
   m.advance(sim,.54)
  if DisplayServer.get_name()!="headless":
   g.reflect()
   g.beacon.update(sim,shot,false)
   g.update_view()
   for j in 3:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("res://revision/aljibe-"+str(shot)+".png")
 check(m.warning>0. and m.flight>m.warning,"Proyectil en vuelo")
 sim.tick+=1
 check(g.Packet.apply(copy,g.Packet.write(sim)) and absf(copy.rescue.warning-m.warning)<.002 and copy.rescue.muzzle.distance_to(m.muzzle)<.02,"Réplica de veneno")
 a.safe=0.
 a.armour=0
 var before=a.hp
 a.p=m.ZONE+Vector3.RIGHT*4.
 m.advance(sim,m.warning)
 check(a.hp==before and m.impact,"Esquiva")
 a.p=m.ZONE
 m.advance(sim,1.31)
 m.advance(sim,m.warning-.01)
 check(a.hp==before,"Daño anticipado")
 m.advance(sim,.02)
 check(a.hp==before-30,"Daño al impactar")
 for i in 150:
  a.mag=15
  a.cool=0.
  sim.shoot(a,Vector3.BACK,Vector3.LEFT)
  if m.boss.life<=0:break
 m.advance(sim,.02)
 check(m.chapter==1 and not sim.finished,"Acceso al refugio")
 var cmd={"dir":Vector2(PI,0),"axes":Vector2.UP,"jump":false,"fast":false,"gun":0,"fire":false}
 a.p=m.ZONE
 for i in 145:sim.step({1:cmd},1./60)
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
 for i in 182:sim.step({1:cmd},1./60)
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
 check(m.secrets==7 and m.kills==1,"Miliciano y baja del jefe")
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
 print("Vuelo · ",failures," fallos")
 quit(int(failures>0))
