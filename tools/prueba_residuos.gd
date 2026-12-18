extends SceneTree
func _initialize():run.call_deferred()
func run():
 var start=Time.get_ticks_msec()
 var game=load("res://noche/centro.tscn").instantiate()
 root.add_child(game)
 game.set_process(false)
 game.set_physics_process(false)
 var litter=game.get_node("Residuos")
 assert(litter.multimesh!=null and litter.total>0)
 var old=litter.densidad
 litter.densidad=0
 assert(litter.multimesh.visible_instance_count==0)
 litter.densidad=old
 print("Piezas ",litter.total," nodos ",get_node_count()," arranque ms ",Time.get_ticks_msec()-start)
 if DisplayServer.get_name()!="headless":
  game.state="play"
  for row in [["terraza",20,0,.7,-.46],["plaza",-6,20,-.3,-.55],["calle",40,-16,3.14,-.2]]:
   game.pos=Vector3(row[1],0,row[2])
   game.yaw=row[3]
   game.pitch=row[4]
   game.update_view()
   await RenderingServer.frame_post_draw
   await RenderingServer.frame_post_draw
   print(row[0]," visibles ",litter.multimesh.visible_instance_count," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
   root.get_texture().get_image().save_png("res://revision/"+row[0]+"36.png")
 quit()
