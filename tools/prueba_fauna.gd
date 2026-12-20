extends SceneTree

var failed=false

func check(result):
 if not result:
  failed=true
  push_error("Fallo en prueba de fauna: "+str(get_stack()))

func _initialize():
 run.call_deferred()

func run():
 var game=preload("res://noche/centro.tscn").instantiate()
 game.sin_npc=false
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 var l=game.district
 var sim=game.sim
 var birds=[]
 for e in sim.enemies:
  var group=game.Clan.Fauna.station(e.k)
  if e.k==game.Clan.BIRD:birds.append(e)
  if group<0:continue
  var distance=INF
  for a in l.stations[group]:distance=minf(distance,e.p.distance_to(a))
  print("Grupo ",group," ",e.p," distancia ",distance)
  check(distance<=11. and e.p in l.reachable)
 check(birds.size()==5 and game.crowd.people.size()==12)
 game.state="play"
 game.pos=l.STARTS[0]
 game.yaw=-2.56
 game.pitch=-.05
 game.foes=sim.enemies
 game.update_view()
 for a in game.crowd.people:
  game.camera.position=a.p+Vector3.UP
  var initial=a.p
  for j in 10:game.crowd.advance(sim,game.camera,.04)
  check(a.p.distance_to(initial)>1.)
 game.crowd.reset(game,l)
 game.update_view()
 game.crowd.advance(sim,game.camera,.016)
 if DisplayServer.get_name()!="headless":
  for j in 3:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/huida38.png")
 for id in [2,3,4]:sim.spawn(id)
 for id in sim.players:
  var spawn=sim.players[id].p
  print("Salida ",id," ",spawn)
  for other in sim.players:
   if other!=id:check(spawn.distance_to(sim.players[other].p)>=2.)
 for i in 9:sim.summon(l.STARTS[0],0)
 for i in 16:sim.bolts.append({"p":Vector3.ZERO,"kind":0})
 sim.loot_rng.seed=419
 for i in 100:
  sim.drop_loot({"k":0,"p":Vector3(-36.23+i*.02,14.2,98.31)})
 check(sim.drops.size()==sim.DROP_LIMIT)
 sim.tick=1
 var bytes=game.Packet.write(sim)
 print("Paquete ",bytes.size()," bytes · ",sim.enemies.size()," enemigos")
 check(bytes.size()<=1200)
 var copy=game.Match.new(l)
 check(game.Packet.apply(copy,bytes))
 check(copy.drops.size()==sim.drops.size())
 for i in copy.drops.size():
  check(copy.drops[i].kind==sim.drops[i].kind and copy.drops[i].p.distance_to(sim.drops[i].p)<.08)
 var player=sim.players[1]
 player.safe=0.
 var bird=birds[0]
 bird.p=player.p+Vector3.UP*1.3
 bird.delay=0.
 sim.fly(bird,.016)
 check(player.hp<100 and bird.delay>2.)
 bird.p=player.p+game.forward(game.yaw)*3.+Vector3.UP*1.2
 player.dir.y=0.
 sim.shoot(player,game.forward(game.yaw),game.side(game.yaw))
 check(bird.life<=0)
 game.carnage.impact(game,bird,bird.p)
 check(not game.carnage.remains.is_empty())
 if not failed:print("Huida, ataque y baja correctos")
 quit(int(failed))
