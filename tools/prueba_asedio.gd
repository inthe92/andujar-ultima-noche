extends SceneTree
func _initialize():
 run.call_deferred()

func run():
 var g=preload("res://noche/centro.tscn").instantiate()
 g.sin_npc=false
 root.add_child(g)
 g.set_process(false)
 g.set_physics_process(false)
 g.state="play"
 g.pos=g.district.STARTS[0]
 g.yaw=g.facing
 g.pitch=.0
 g.update_view()
 var a=g.siege
 print("Hogueras ",a.fires.size()," patrullas ",a.patrols.size())
 for i in 175:a.advance(.016,g.camera.position,g.yaw,true)
 if DisplayServer.get_name()!="headless":
  for i in 4:await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/aire39.png")
 for i in 100:a.advance(.1,g.camera.position,g.yaw,true)
 a.advance(.05,g.camera.position,g.yaw,false)
 print("Pausa ",a.sources[2].stream_paused," eventos ",a.next_boom," ",a.next_siren)
 for i in 500:a.advance(.1,g.camera.position,g.yaw,true)
 print("Pasadas ",a.wave)
 var failed=a.wave<2 or a.next_boom<60 or not a.sources[0].stream.loop
 a.reset()
 await create_timer(.4).timeout
 quit(int(failed))
