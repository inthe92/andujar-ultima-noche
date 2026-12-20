extends SceneTree
var errors=0
func check(ok,label):
 if not ok:
  errors+=1
  push_error(label)
func _initialize():run.call_deferred()
func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.automatic=true
 g.muted=true
 g.begin()
 var s=g.sim
 var fx=g.ghosts
 var l=g.district
 var lamp_color=fx.lamp.modulate
 check(s.enemies.size()==6,"Población inicial")
 var views=[Vector2(2,-82),Vector2(56,-22),Vector2(80,2),Vector2(32,22),Vector2(38,92),Vector2(-52,80),Vector2(36,-38),Vector2(76,-2),Vector2(-32,70),Vector2(2,12),Vector2(-10,76),Vector2(-34,94)]
 for i in 12:
  var k=i-6
  var target=s.enemies[i].p if i<6 else fx.anchors[k]
  check(not l.blocked(target,.48),"Obstáculo "+str(i))
  var eye=target+Vector3.UP*(1.63 if i==11 else 1.18)
  g.pos=Vector3(views[i].x,0,views[i].y)
  check(l.reachable.has(g.pos),"Acceso "+str(i))
  for step in 10:
   var aim=eye-g.pos-Vector3.UP*1.48
   g.yaw=atan2(aim.x,-aim.z)+.095
   g.pitch=atan2(aim.y,Vector2(aim.x,aim.z).length())
   g.update_view()
   g.pos=l.slide(g.pos,Vector3(aim.x,0,aim.z).normalized()*.04)
  check(fx.visible_from(g.camera,eye),"Visibilidad "+str(i))
  if i>=6:
   fx.used=63^(1<<k)
   for trial in 20:
    fx.consider(g.camera,s)
    if fx.active>=0:break
   check(fx.active==k,"Activación "+str(k))
   for tick in (28 if k==1 else 60):fx.advance(1./30.,g.camera,s)
   check(fx.figure.visible,"Figura "+str(k))
  if DisplayServer.get_name()!="headless":
   for frame in 3:await RenderingServer.frame_post_draw
   root.get_texture().get_image().save_png("res://revision/terror-%d.png"%i)
  if i>=6:
   if k==0:g.camera.position=target+Vector3(0,1.48,15)
   if k==4:g.camera.rotate_y(PI)
   for tick in (30 if k in [0,4] else 250):fx.advance(1./30.,g.camera,s)
   check(fx.active==-1 and fx.used==63 and not fx.figure.visible and fx.delay>55.,"Final "+str(k))
   check(fx.lamp.modulate==lamp_color,"Restaurar farola")
 for id in range(2,5):s.spawn(id)
 var size=g.Packet.write(s).size()
 check(size<=1200,"Paquete")
 for e in s.enemies:e.life=0
 for tick in 1500:s.monsters(.05)
 g.prepare()
 check(g.sim.enemies.is_empty(),"Reaparición")
 print("TERROR errores ",errors," bytes ",size)
 quit(int(errors>0))
