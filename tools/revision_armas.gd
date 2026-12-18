extends SceneTree
# Fixed shooting range, real weapon state, damage, HUD and effects. Use --fixed-fps 60.
const Arms=preload("res://noche/armas.gd")
func _initialize():
	call_deferred("record")

func record():
	var game=load("res://noche/arena.tscn").instantiate()
	root.add_child(game)
	game.screenshots=false
	game.set_process(false)
	game.set_physics_process(false)
	game.state="play"
	var p=game.sim.players[1]
	var folder=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(folder)
	p.p=Vector3(40,0,58)
	p.gun=0
	game.sim.summon(Vector3(40,0,54.7),0)
	var dt=1./60.
	for frame in 345:
		game.clock+=dt
		if Arms.step(p,dt,int(frame>=126),frame in [12,26,151,204],frame in [30,211]):
			game.sim.shoot(p,Vector3.FORWARD,Vector3.RIGHT)
		for e in game.sim.enemies:
			e.flash=maxf(0.,e.flash-dt)
			e.dead=maxf(0.,e.dead-dt)
		p.hit=maxf(0.,p.hit-dt)
		game.pitch=-.37*smoothstep(275,324,frame)
		game.reflect()
		game.update_view()
		await RenderingServer.frame_post_draw
		var im=root.get_texture().get_image()
		im.save_png(folder.path_join("%03d.png"%frame))
		if frame in [0,12,15,26,50,55,63,151,172,267,344]:im.save_png("res://revision/arma_%03d.png"%frame)
	var fx=game.carnage
	for i in 12:fx.spray(p.p+Vector3.UP,24,.06)
	for i in 2000:fx.advance(.05,game)
	var ok=fx.seen.size()>=2 and fx.settling.is_empty() and fx.remains.size()>=9 and fx.remains.all(func(b):return b.rest and b.node.visible and b.node.position.y<.12)
	print("Bajas ",p.kills," · restos tras 100 s ",fx.remains.size()," · persistencia ",ok)
	fx.reset()
	quit(int(not ok or not fx.remains.is_empty()))
