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
 g.state="play"
 var m=sim.rescue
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
 check(a.owned==15,"Armas")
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
 if DisplayServer.get_name()!="headless":
  g.reflect()
  g.yaw=PI
  g.pitch=.1
  g.msg_time=0.
  g.beacon.update(sim,14.,false)
  g.update_view()
  for j in 3:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/vuelo46.png")
 for i in 150:
  a.mag=15
  a.cool=0.
  sim.shoot(a,Vector3.BACK,Vector3.LEFT)
  if m.boss.life<=0:break
 m.advance(sim,.02)
 check(sim.finished,"Derrota del jefe")
 g.start_over()
 check(g.sim.bells==0 and g.sim.rescue.held==0 and g.sim.players[1].owned==1,"Reinicio")
 print("Vuelo · ",failures," fallos")
 quit(int(failures>0))
