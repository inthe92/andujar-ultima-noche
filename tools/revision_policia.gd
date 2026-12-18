extends SceneTree
# Record the solo encounter with Godot's movie writer and the in-game sounds.
func _initialize():
	call_deferred("record")

func record():
	var game=load("res://noche/arena.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.state="play"
	var dt=1./60.
	for frame in 226:
		game.clock+=dt
		game.screen_damage.advance(dt)
		game.sim.step({},dt)
		game.reflect()
		game.update_view()
		await RenderingServer.frame_post_draw
	quit()
