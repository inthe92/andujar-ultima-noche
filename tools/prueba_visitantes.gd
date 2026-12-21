extends SceneTree
# --script tools/prueba_visitantes.gd -- --centro --solo --visita --visita-fusilero
func _initialize():
 run.call_deferred()

func run():
 var g=load("res://noche/centro.tscn").instantiate()
 root.add_child(g)
 for i in 12:await process_frame
 var p=g.sim.players[1].p
 var actor=g.visita_actor
 var d=g.district
 var a=actor.global_position
 var ok=g.state=="play" and g.tour and g.sim.enemies.is_empty() and not d.blocked(p) and not d.blocked(a) and d.visible(p+Vector3.UP*1.5,a+Vector3.UP)
 print("VISTA ",actor.name," ",d.district(a)," ",p," ",a," ",g.camera.global_position," ",g.pitch," ",d.blocked(p)," ",d.blocked(a)," ",ok)
 if DisplayServer.get_name()!="headless":
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_png("res://revision/visita-"+actor.name.to_lower()+".png")
 quit(0 if ok else 1)
