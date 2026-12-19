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
 var a=sim.players[1]
 a.p=l.GOALS[2]
 a.ammo=1
 sim.spawn(2)
 sim.players[2].p=l.GOALS[1]
 sim.players[2].armour=0
 for i in 55:sim.step({},1./60)
 check(sim.bells==0,"Rescate instantáneo")
 if DisplayServer.get_name()!="headless":
  g.pos=a.p+Vector3(0,0,2.4)
  g.yaw=0.
  g.pitch=-.18
  g.update_view()
  g.beacon.update(sim,1.,false)
  for j in 3:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/auxilio44.png")
 for i in 48:sim.step({},1./60)
 check(sim.bells==6 and a.ammo==17 and sim.players[2].armour==45,"Ayuda simultánea")
 sim.players[2].p=m.ZONE
 for i in 120:sim.step({},1./60)
 check(m.wave==1 and not sim.finished,"Primera oleada")
 var held=m.held
 sim.players.erase(2)
 for i in 50:sim.step({},1./60)
 check(m.held==held and not m.defending,"Pausa sin defensores")
 a.p=m.ZONE
 a.safe=25.
 for i in 600:sim.step({},1./60)
 var copy=g.Match.new(l)
 check(g.Packet.apply(copy,g.Packet.write(sim)) and copy.rescue.wave==2 and absf(copy.rescue.held-m.held)<.01 and copy.bells==6,"Réplica de entrada tardía")
 if DisplayServer.get_name()!="headless":
  g.reflect()
  g.yaw=2.98
  g.pitch=.38
  g.msg_time=0.
  g.beacon.update(sim,14.,false)
  g.update_view()
  for j in 3:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/vuelo44.png")
 for i in 250:sim.step({},1./60)
 check(sim.finished and m.wave==2,"Evacuación incompleta")
 g.start_over()
 check(g.sim.bells==0 and g.sim.rescue.held==0,"Reinicio")
 print("Vuelo · ",failures," fallos")
 quit(int(failures>0))
